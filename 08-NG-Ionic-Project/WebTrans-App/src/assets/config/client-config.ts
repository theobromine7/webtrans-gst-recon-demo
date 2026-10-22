// src/assets/config/client-config.ts

export const CLIENT_CONFIGS: Record<string, any> = {
  FML: {
    clientCode: 'FML',
    version: 'T.0.01.02',
    PROD_apiUrl: 'http://95.217.73.20:3090',
    apiUrl: 'http://localhost:53590',
    appName: 'App for FML',
    logo: 'assets/icon/logo.png',
    splashImage: 'assets/media/fml-splash.png',
    primaryColor: '#1976d2',
    footerText: '© 2025 FML'
  },
  ABC: {
    clientCode: 'ABC',
    version: 'T.0.02.01',
    PROD_apiUrl: 'http://95.217.73.20:4000',
    apiUrl: 'http://localhost:54000',
    appName: 'App for ABC',
    logo: 'assets/icon/abc-logo.png',
    splashImage: 'assets/media/abc-splash.png',
    primaryColor: '#e91e63',
    footerText: '© 2025 ABC'
  }
};
