package com.rafai.WebTransV2;
import android.graphics.Color;
import android.graphics.Rect;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import androidx.core.content.ContextCompat;
import androidx.core.graphics.Insets;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import com.getcapacitor.BridgeActivity;
import com.google.android.gms.common.moduleinstall.ModuleInstall;
import com.google.android.gms.common.moduleinstall.ModuleInstallRequest;
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions;
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
public class MainActivity extends BridgeActivity {
 @Override public void onCreate(Bundle savedInstanceState) {
  registerPlugin(ScanVoicePlugin.class);
  registerPlugin(PinnedShortcutPlugin.class);
  registerPlugin(StoreLauncherPlugin.class);
  super.onCreate(savedInstanceState);
  applyEdgeToEdge();
  setupGestureExclusionBridge();
  prewarmDocumentScanner();
 }

 /**
  * The draggable WebTrans AI floating button can sit at the very left/right edge, where Android 10+
  * gesture navigation reads a touch as a system Back swipe — so dragging the button (or grabbing the
  * edge peek) would sometimes navigate back / close the app. The web layer reports the button's current
  * rectangle through this bridge and we mark it as a system-gesture exclusion, so touches there reach
  * the button instead of triggering Back. Rects arrive in physical pixels, in the WebView's own
  * coordinate space (web CSS px x devicePixelRatio). No-op below Android 10, where the API does not exist.
  */
 private void setupGestureExclusionBridge() {
  try {
   final WebView webView = getBridge().getWebView();
   webView.addJavascriptInterface(new Object() {
    @JavascriptInterface public void setRects(final String json) {
     if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return;
     webView.post(() -> {
      try {
       JSONArray arr = new JSONArray(json);
       List<Rect> rects = new ArrayList<>();
       for (int i = 0; i < arr.length(); i++) {
        JSONArray r = arr.getJSONArray(i);
        rects.add(new Rect(r.getInt(0), r.getInt(1), r.getInt(2), r.getInt(3)));
       }
       webView.setSystemGestureExclusionRects(rects);
      } catch (Exception ignored) { }
     });
    }
   }, "WebTransGestures");
  } catch (Exception ignored) { }
 }

 /**
  * The ML Kit document scanner (AI Scan-to-Create CN) ships as a Google Play Services module that is
  * downloaded on first use, which makes the very first scan on a phone slow. Ask Play Services to fetch
  * it in the background at launch instead. Non-blocking, a no-op once installed, and any failure (no
  * Play Services, offline) is ignored - the scanner then just downloads on first use as before.
  */
 private void prewarmDocumentScanner() {
  try {
   GmsDocumentScannerOptions options = new GmsDocumentScannerOptions.Builder()
     .setGalleryImportAllowed(false)
     .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_JPEG)
     .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_BASE)
     .setPageLimit(1)
     .build();
   ModuleInstallRequest request = ModuleInstallRequest.newBuilder()
     .addApi(GmsDocumentScanning.getClient(options))
     .build();
   ModuleInstall.getClient(this).installModules(request).addOnFailureListener(e -> { });
  } catch (Exception ignored) {
   // Never let the prewarm affect app start.
  }
 }

 /**
  * Apps targeting Android 15+ are always drawn edge-to-edge (Android 16 removes the opt-out), so the WebView
  * would slide under the status bar, the navigation bar and the keyboard. Capacitor 6 does not handle this, and
  * env(safe-area-inset-*) is not reliable in every Android WebView, so the WebView's container is padded by the
  * system bar, display cutout and keyboard insets instead - on every Android version, so the layout is the same
  * everywhere. The padded bands show system_bar_band (the hero blue) with light status/navigation icons.
  * The insets are consumed here, so the web app sees 0 safe-area insets and nothing is padded twice.
  */
 private void applyEdgeToEdge() {
  WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
  getWindow().setStatusBarColor(Color.TRANSPARENT);      // no effect from Android 15 on: bars are transparent there
  getWindow().setNavigationBarColor(Color.TRANSPARENT);
  WindowInsetsControllerCompat controller = WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
  controller.setAppearanceLightStatusBars(false);
  controller.setAppearanceLightNavigationBars(false);

  View container = (View) getBridge().getWebView().getParent();
  container.setBackgroundColor(ContextCompat.getColor(this, R.color.system_bar_band));
  ViewCompat.setOnApplyWindowInsetsListener(container, (view, insets) -> {
   Insets bars = insets.getInsets(WindowInsetsCompat.Type.systemBars() | WindowInsetsCompat.Type.displayCutout());
   Insets ime = insets.getInsets(WindowInsetsCompat.Type.ime());
   view.setPadding(bars.left, bars.top, bars.right, Math.max(bars.bottom, ime.bottom));
   return WindowInsetsCompat.CONSUMED;
  });
  ViewCompat.requestApplyInsets(container);
 }
}
