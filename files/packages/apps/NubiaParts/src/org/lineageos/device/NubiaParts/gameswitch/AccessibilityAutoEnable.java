package org.lineageos.device.NubiaParts.gameswitch;

import android.content.ComponentName;
import android.content.Context;
import android.provider.Settings;
import android.util.Log;

/**
 * Best-effort: turn on {@link GameSwitchAccessibilityService} so physical slider keys
 * work when sysfs is missing (e.g. some NX721J trees).
 */
public final class AccessibilityAutoEnable {

    private static final String TAG = "AccessibilityAutoEnable";

    private AccessibilityAutoEnable() {}

    public static void setEnabled(Context context, boolean enabled) {
        if (!enabled) return;
        try {
            ComponentName cn = new ComponentName(context, GameSwitchAccessibilityService.class);
            String flat = cn.flattenToString();
            String cur = Settings.Secure.getString(
                    context.getContentResolver(),
                    Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES);
            String needle = ":" + flat + ":";
            String hay = ":" + (cur == null ? "" : cur) + ":";
            if (hay.contains(needle)) {
                return;
            }
            String newVal = (cur == null || cur.isEmpty()) ? flat : cur + ":" + flat;
            Settings.Secure.putString(
                    context.getContentResolver(),
                    Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
                    newVal);
            int acc = Settings.Secure.getInt(
                    context.getContentResolver(),
                    Settings.Secure.ACCESSIBILITY_ENABLED,
                    0);
            if (acc != 1) {
                Settings.Secure.putInt(
                        context.getContentResolver(),
                        Settings.Secure.ACCESSIBILITY_ENABLED,
                        1);
            }
            Log.i(TAG, "Registered GameSwitchAccessibilityService in ENABLED_ACCESSIBILITY_SERVICES");
        } catch (Throwable t) {
            Log.w(TAG, "Could not auto-enable accessibility", t);
        }
    }
}
