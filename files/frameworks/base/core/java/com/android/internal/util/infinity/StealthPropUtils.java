/*
 * Copyright (C) 2026 The Infinity X Project
 * SPDX-License-Identifier: Apache-2.0
 */

package com.android.internal.util.infinity;

import android.os.SystemProperties;

/**
 * Stealth builds rename spoof-related persist keys so third-party checks cannot
 * fingerprint {@code persist.sys.pixelprops.*}.
 *
 * @hide
 */
public final class StealthPropUtils {

    private static final String LEGACY_PIXEL_PROPS = "persist.sys.pixelprops";
    private static final String STEALTH_PIXEL_PROPS = "persist.sys.infinity.spx";
    private static final String LEGACY_PIHOOKS = "persist.sys.pihooks_";
    private static final String STEALTH_PIHOOKS = "persist.sys.infinity.pih_";

    private static volatile Boolean sStealth;

    private StealthPropUtils() {}

    public static boolean isStealthBuild() {
        if (sStealth == null) {
            sStealth = SystemProperties.getBoolean("ro.infinity.stealth", false);
        }
        return sStealth;
    }

  /** {@code persist.sys.(infinity.spx|pixelprops)[.suffix]} */
    public static String pixelPropsKey(String suffix) {
        final String base = isStealthBuild() ? STEALTH_PIXEL_PROPS : LEGACY_PIXEL_PROPS;
        if (suffix == null || suffix.isEmpty()) {
            return base;
        }
        return base + "." + suffix;
    }

  /** {@code persist.sys.(infinity.pih_|pihooks_)KEY} */
    public static String pihooksKey(String key) {
        return isStealthBuild() ? STEALTH_PIHOOKS + key : LEGACY_PIHOOKS + key;
    }

    /** Stealth builds default spoof toggles off (pihooks not injected). */
    public static boolean spoofToggleDefault() {
        return !isStealthBuild();
    }
}
