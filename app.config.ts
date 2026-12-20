import type { ExpoConfig } from 'expo/config';

// 'development' se instala junto a la versión real porque usa otro identificador.
const isDev = process.env.APP_VARIANT === 'development';

const config: ExpoConfig = {
  name: isDev ? 'Renacer (dev)' : 'Renacer',
  slug: 'renacer',
  version: '0.1.0',
  scheme: 'renacer',
  orientation: 'portrait',
  userInterfaceStyle: 'automatic',
  icon: './assets/icon.png',
  backgroundColor: '#0D1220',
  android: {
    // PROVISIONAL: no se puede cambiar después de publicar en Google Play.
    package: isDev ? 'cl.renacer.app.dev' : 'cl.renacer.app',
    adaptiveIcon: {
      backgroundColor: '#0D1220',
      foregroundImage: './assets/android-icon-foreground.png',
      monochromeImage: './assets/android-icon-monochrome.png',
    },
    permissions: [],
    blockedPermissions: [
      'android.permission.RECORD_AUDIO',
      'android.permission.SYSTEM_ALERT_WINDOW',
      'android.permission.READ_EXTERNAL_STORAGE',
      'android.permission.WRITE_EXTERNAL_STORAGE',
    ],
    allowBackup: false,
  },
  web: { bundler: 'metro', output: 'single', favicon: './assets/favicon.png' },
  plugins: [
    'expo-router',
    'expo-font',
    'expo-secure-store',
    'expo-sqlite',
    [
      'expo-splash-screen',
      { image: './assets/splash-icon.png', imageWidth: 160, backgroundColor: '#0D1220' },
    ],
  ],
  // EXPO_BASE_URL solo se usa para la vista previa web publicada en GitHub Pages.
  experiments: { typedRoutes: true, baseUrl: process.env.EXPO_BASE_URL || undefined },
  extra: { eas: { projectId: process.env.EAS_PROJECT_ID } },
};

export default config;
