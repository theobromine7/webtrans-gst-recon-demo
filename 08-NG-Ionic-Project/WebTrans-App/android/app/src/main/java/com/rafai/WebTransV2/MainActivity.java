package com.rafai.WebTransV2;
import android.graphics.Color;
import android.os.Bundle;
import android.view.View;
import androidx.core.content.ContextCompat;
import androidx.core.graphics.Insets;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import com.getcapacitor.BridgeActivity;
public class MainActivity extends BridgeActivity {
 @Override public void onCreate(Bundle savedInstanceState) {
  registerPlugin(ScanVoicePlugin.class);
  registerPlugin(PinnedShortcutPlugin.class);
  registerPlugin(StoreLauncherPlugin.class);
  super.onCreate(savedInstanceState);
  applyEdgeToEdge();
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
