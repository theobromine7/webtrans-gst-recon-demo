package com.rafai.WebTransV2;

import android.speech.tts.TextToSpeech;
import android.media.AudioManager;
import android.media.ToneGenerator;
import android.os.Bundle;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import java.util.Locale;
import java.util.ArrayList;
import java.util.List;

/** Uses Android's installed speech engine; no new library or network request. */
@CapacitorPlugin(name = "ScanVoice")
public class ScanVoicePlugin extends Plugin {
    private final List<PluginCall> preparing = new ArrayList<>();
    private TextToSpeech speech;
    private boolean ready = false;
    private boolean active = false;
    private String pending = null;
    private ToneGenerator tone;

    @PluginMethod
    public void prepare(PluginCall call) {
        getActivity().runOnUiThread(() -> {
            active = true;
            if (ready) { call.resolve(); return; }
            preparing.add(call);
            if (speech == null) {
                speech = new TextToSpeech(getContext(), status -> {
                    if (speech == null) return;
                    int language = status == TextToSpeech.SUCCESS ? speech.setLanguage(Locale.ENGLISH) : TextToSpeech.LANG_NOT_SUPPORTED;
                    if (status == TextToSpeech.SUCCESS && language < TextToSpeech.LANG_AVAILABLE) {
                        language = speech.setLanguage(Locale.getDefault());
                    }
                    ready = status == TextToSpeech.SUCCESS && language >= TextToSpeech.LANG_AVAILABLE;
                    if (!ready) {
                        pending = null;
                        for (PluginCall waiting : preparing) waiting.reject("No supported text-to-speech voice is installed.");
                        preparing.clear();
                        speech.shutdown(); speech = null; return;
                    }
                    for (PluginCall waiting : preparing) waiting.resolve();
                    preparing.clear();
                    if (ready) speech.setSpeechRate(1.15f);
                    if (ready && active && pending != null) say(pending);
                    pending = null;
                });
            }

        });
    }

    private void say(String text) {
        // Replace queued speech so rapid scans never build up a delayed voice queue.
        Bundle params = new Bundle();
        params.putInt(TextToSpeech.Engine.KEY_PARAM_STREAM, AudioManager.STREAM_MUSIC);
        params.putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, 1.0f);
        speech.speak(text, TextToSpeech.QUEUE_FLUSH, params, "webtrans-scan");
    }

    @PluginMethod
    public void scanned(PluginCall call) {
        getActivity().runOnUiThread(() -> {
            if (active) {
                if (ready && speech != null) say("Scanned");
                else pending = "Scanned";
            }
            call.resolve();
        });
    }

    /** Short confirmation beep for a successful scan, on the media volume like the voice. */
    @PluginMethod
    public void beep(PluginCall call) {
        getActivity().runOnUiThread(() -> {
            try {
                if (tone == null) tone = new ToneGenerator(AudioManager.STREAM_MUSIC, 90);
                tone.startTone(ToneGenerator.TONE_PROP_BEEP, 150);
                call.resolve();
            } catch (RuntimeException exception) {
                // ToneGenerator throws if the audio system cannot give it a track.
                tone = null;
                call.reject("Beep unavailable: " + exception.getMessage());
            }
        });
    }

    @PluginMethod
    public void duplicate(PluginCall call) {
        getActivity().runOnUiThread(() -> {
            if (active) {
                if (ready && speech != null) say("Already scanned");
                else pending = "Already scanned";
            }
            call.resolve();
        });
    }

    @PluginMethod
    public void invalidLr(PluginCall call) {
        getActivity().runOnUiThread(() -> {
            if (active) {
                if (ready && speech != null) say("Invalid LR");
                else pending = "Invalid LR";
            }
            call.resolve();
        });
    }

    @PluginMethod
    public void stop(PluginCall call) {
        getActivity().runOnUiThread(() -> { silence(); call.resolve(); });
    }

    private void silence() {
        active = false;
        pending = null;
        if (speech != null) speech.stop();
    }

    @Override
    protected void handleOnPause() { silence(); }

    @Override
    protected void handleOnDestroy() {
        silence();
        if (speech != null) speech.shutdown();
        speech = null;
        if (tone != null) tone.release();
        tone = null;
        ready = false;
        for (PluginCall waiting : preparing) waiting.reject("Voice was stopped.");
        preparing.clear();
    }
}
