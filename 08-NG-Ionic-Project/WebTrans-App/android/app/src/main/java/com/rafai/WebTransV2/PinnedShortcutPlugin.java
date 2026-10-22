package com.rafai.WebTransV2;

import android.content.Context;
import android.content.Intent;
import android.content.pm.ShortcutInfo;
import android.content.pm.ShortcutManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.drawable.Icon;
import android.os.Build;
import android.util.Base64;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

/**
 * Pins a home-screen shortcut that opens this app with the client's icon. The launcher icon of the
 * app itself cannot change at runtime, so the neutral icon stays in the app drawer; the user
 * confirms the shortcut in the system dialog. Not every launcher supports pinning (isSupported).
 */
@CapacitorPlugin(name = "PinnedShortcut")
public class PinnedShortcutPlugin extends Plugin {

    @PluginMethod
    public void isSupported(PluginCall call) {
        JSObject ret = new JSObject();
        boolean ok = false;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            ShortcutManager manager = getContext().getSystemService(ShortcutManager.class);
            ok = manager != null && manager.isRequestPinShortcutSupported();
        }
        ret.put("supported", ok);
        call.resolve(ret);
    }

    /** request({ id, label, iconBase64 }) - iconBase64 is the raw base64 of a PNG/JPEG/WebP (no data: prefix). */
    @PluginMethod
    public void request(PluginCall call) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) { call.reject("Pinned shortcuts need Android 8 or newer."); return; }
        String id = call.getString("id");
        String label = call.getString("label");
        String iconBase64 = call.getString("iconBase64");
        if (id == null || label == null || iconBase64 == null) { call.reject("id, label and iconBase64 are required."); return; }
        try {
            Context context = getContext();
            ShortcutManager manager = context.getSystemService(ShortcutManager.class);
            if (manager == null || !manager.isRequestPinShortcutSupported()) { call.reject("This launcher does not support pinned shortcuts."); return; }
            byte[] bytes = Base64.decode(iconBase64, Base64.DEFAULT);
            Bitmap bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.length);
            if (bitmap == null) { call.reject("The icon image could not be decoded."); return; }
            Intent launch = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
            if (launch == null) { call.reject("Launch intent not found."); return; }
            launch.setAction(Intent.ACTION_MAIN);
            ShortcutInfo info = new ShortcutInfo.Builder(context, id)
                    .setShortLabel(label)
                    .setLongLabel(label)
                    .setIcon(Icon.createWithBitmap(bitmap))
                    .setIntent(launch)
                    .build();
            boolean accepted = manager.requestPinShortcut(info, null);
            JSObject ret = new JSObject();
            ret.put("requested", accepted);
            call.resolve(ret);
        } catch (Exception e) {
            call.reject("Could not request the shortcut: " + e.getMessage());
        }
    }
}
