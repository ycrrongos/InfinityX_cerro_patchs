/*
 * SPDX-FileCopyrightText: InfinityX / cerro maintainers
 * SPDX-License-Identifier: Apache-2.0
 */

package com.android.internal.util.infinity;

import android.content.ContentResolver;
import android.content.Context;
import android.os.SystemProperties;
import android.provider.Settings;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

/**
 * Manual hide-applist entries stored in {@link Settings.Secure#HIDE_APPLIST}.
 *
 * @hide
 */
public class HideAppListUtils {

    enum Action {
        ADD,
        REMOVE,
        SET
    }

    static boolean isBootCompleted() {
        return SystemProperties.getBoolean("sys.boot_completed", false);
    }

    public static Set<String> getApps(Context context) {
        if (context == null) {
            return new HashSet<>();
        }
        return getApps(context.getContentResolver());
    }

    private static Set<String> getApps(ContentResolver cr) {
        if (cr == null) {
            return new HashSet<>();
        }

        String apps = Settings.Secure.getString(cr, Settings.Secure.HIDE_APPLIST);
        if (apps != null && !apps.isEmpty() && !apps.equals(",")) {
            return new HashSet<>(Arrays.asList(apps.split(",")));
        }

        return new HashSet<>();
    }

    private static void putAppsForUser(
            Context context, String packageName, int userId, Action action) {
        if (context == null || userId < 0) {
            return;
        }

        final Set<String> apps = getApps(context);
        switch (action) {
            case ADD:
                apps.add(packageName);
                break;
            case REMOVE:
                apps.remove(packageName);
                break;
            case SET:
                break;
        }

        Settings.Secure.putStringForUser(
                context.getContentResolver(),
                Settings.Secure.HIDE_APPLIST,
                String.join(",", apps),
                userId);
    }

    public void addApp(Context context, String packageName, int userId) {
        if (context == null || packageName == null || userId < 0) {
            return;
        }
        putAppsForUser(context, packageName, userId, Action.ADD);
    }

    public void removeApp(Context context, String packageName, int userId) {
        if (context == null || packageName == null || userId < 0) {
            return;
        }
        putAppsForUser(context, packageName, userId, Action.REMOVE);
    }

    public void setApps(Context context, int userId) {
        if (context == null || userId < 0) {
            return;
        }
        putAppsForUser(context, null, userId, Action.SET);
    }
}
