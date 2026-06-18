package org.lineageos.device.NubiaParts.gameswitch;

import android.accessibilityservice.AccessibilityService;
import android.content.Intent;
import android.util.Log;
import android.view.KeyEvent;
import android.view.accessibility.AccessibilityEvent;

/**
 * Fallback when game-switch sysfs is absent: physical slider reports as gpio-keys
 * (e.g. scan 398/399, Generic.kl PROG_RED / PROG_GREEN).
 */
public class GameSwitchAccessibilityService extends AccessibilityService {

    private static final String TAG = "GameSwitchA11y";
    private static final int SCAN_RED = 398;
    private static final int SCAN_GREEN = 399;

    @Override
    public void onAccessibilityEvent(AccessibilityEvent event) {
        // Key path only; ignore events.
    }

    @Override
    public void onInterrupt() {
    }

    @Override
    protected boolean onKeyEvent(KeyEvent event) {
        if (event.getAction() != KeyEvent.ACTION_DOWN) {
            return false;
        }
        int keyCode = event.getKeyCode();
        int scan = event.getScanCode();
        boolean match = keyCode == KeyEvent.KEYCODE_PROG_RED
                || keyCode == KeyEvent.KEYCODE_PROG_GREEN
                || scan == SCAN_RED
                || scan == SCAN_GREEN;
        if (!match) {
            return false;
        }
        Intent i = new Intent(this, KeyHandler.class);
        i.setAction(Constants.Intent.KEY_MONITOR_TRIGGER);
        try {
            startService(i);
        } catch (Exception e) {
            Log.e(TAG, "startService(KeyHandler)", e);
        }
        return false;
    }
}
