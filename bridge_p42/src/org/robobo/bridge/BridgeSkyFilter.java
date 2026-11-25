/*
 * Decompiled with CFR 0.152.
 * 
 * Could not load the following classes:
 *  org.lwjgl.opengl.GL11
 */
package org.robobo.bridge;

import org.lwjgl.opengl.GL11;
import org.robobo.bridge.Celestial;
import org.robobo.bridge.NativeSky;
import org.robobo.bridge.Reflect;
import org.robobo.bridge.WorldData;

final class BridgeSkyFilter {
    private BridgeSkyFilter() {
    }

    private static boolean shouldMask() {
        if (!NativeSky.active) {
            return false;
        }
        if (Celestial.kind == 2) {
            return false;
        }
        if (Celestial.kind == 1) {
            return true;
        }
        return !WorldData.ar || WorldData.localDensity >= 0.3f;
    }

    static void draw(Object object) {
        boolean bl = BridgeSkyFilter.shouldMask();
        if (bl) {
            GL11.glPushAttrib((int)16640);
            GL11.glColorMask((boolean)false, (boolean)false, (boolean)false, (boolean)false);
            GL11.glDepthMask((boolean)false);
        }
        try {
            if (NativeSky.active && !bl) {
                NativeSky.observe(object);
            }
            Reflect.call(object, "draw|func_78381_a", new Object[0]);
        }
        catch (Exception exception) {
            throw new RuntimeException(exception);
        }
        finally {
            if (bl) {
                GL11.glPopAttrib();
            }
        }
    }

    static void skyList(Object object, int n) {
        if (BridgeSkyFilter.shouldMask()) {
            return;
        }
        if (NativeSky.active) {
            ++NativeSky.draws;
        }
        GL11.glCallList((int)n);
    }
}

