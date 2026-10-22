import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.rafai.WebTransV2',
  appName: 'Rafai Connect',
  webDir: 'www',
  server:{
    androidScheme:'http'
  }
  ,
  plugins: {
      Http: {
      enabled: true
    },
    // OS splash stays only until the web app paints its own splash (BrandSplashComponent hides it); 1.5 s is the hard cap.
    SplashScreen: {
      launchShowDuration: 1500,
      launchAutoHide: true,
      launchFadeOutDuration: 150,
      backgroundColor: '#FFFFFF',
      androidScaleType: 'CENTER_INSIDE',
      showSpinner: false,
    },
  }
};

export default config;
