package com.rafai.WebTransV2;

import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

/**
 * Opens this app's Google Play page so the user can install an update (AppUpdateService). Uses the Play Store app
 * when present, otherwise the Play website in the browser.
 */
@CapacitorPlugin(name = "StoreLauncher")
public class StoreLauncherPlugin extends Plugin {

    @PluginMethod
    public void open(PluginCall call) {
        String id = getContext().getPackageName();
        Intent store = new Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=" + id))
                .setPackage("com.android.vending")
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try {
            getActivity().startActivity(store);
            call.resolve();
            return;
        } catch (ActivityNotFoundException ignored) {
            // No Play Store app (some devices / emulators): fall back to the website.
        }
        try {
            getActivity().startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=" + id))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
            call.resolve();
        } catch (ActivityNotFoundException e) {
            call.reject("No app can open the Play Store link.");
        }
    }
}
