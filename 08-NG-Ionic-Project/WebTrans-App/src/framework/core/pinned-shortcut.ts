import { Capacitor, registerPlugin } from '@capacitor/core';

interface PinnedShortcutPlugin {
  isSupported(): Promise<{ supported: boolean }>;
  request(options: { id: string; label: string; iconBase64: string }): Promise<{ requested: boolean }>;
}

/** Native Android plugin (PinnedShortcutPlugin.java). Only available inside the APK. */
const PinnedShortcut = registerPlugin<PinnedShortcutPlugin>('PinnedShortcut');

export async function canPinShortcut(): Promise<boolean> {
  if (!Capacitor.isNativePlatform()) return false;
  try { return (await PinnedShortcut.isSupported()).supported; } catch { return false; }
}

/** Asks Android to pin a home-screen shortcut with the client icon; the user confirms in the system dialog. */
export async function pinClientShortcut(clientCode: string, label: string, iconDataUrl: string): Promise<boolean> {
  const iconBase64 = iconDataUrl.slice(iconDataUrl.indexOf(',') + 1);
  return (await PinnedShortcut.request({ id: `client-${clientCode}`, label, iconBase64 })).requested;
}
