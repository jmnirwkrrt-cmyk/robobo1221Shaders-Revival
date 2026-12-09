/*
 * Decompiled with CFR 0.152.
 * 
 * Could not load the following classes:
 *  org.lwjgl.opengl.GL11
 *  org.lwjgl.opengl.GL12
 *  org.lwjgl.opengl.GL13
 *  org.lwjgl.opengl.GL20
 */
package org.robobo.bridge;

import java.nio.ByteBuffer;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.lwjgl.opengl.GL11;
import org.lwjgl.opengl.GL12;
import org.lwjgl.opengl.GL13;
import org.lwjgl.opengl.GL20;
import org.robobo.bridge.BridgeSkyFilter;
import org.robobo.bridge.Celestial;
import org.robobo.bridge.Config;
import org.robobo.bridge.NativeSky;
import org.robobo.bridge.SkyPass;
import org.robobo.bridge.WorldData;

public final class Hooks {
    static final Map<Integer, Map<String, Integer>> uniforms = new HashMap<Integer, Map<String, Integer>>();
    static boolean compositeDraw;
    static boolean skyFailed;
    static int skyScope;
    static boolean uploading;
    static boolean enabled;
    static boolean failed;
    static int volume;
    static long frameEpoch;
    static int textureUnits;
    static final Map<Integer,Long> uploadedEpoch=new HashMap<Integer,Long>();
    static final boolean GL_DEBUG=Boolean.getBoolean("revival.bridge.glDebug");
    static int diffuseVolume;
    static long diffuseUploaded=-1;
    static long uploaded;
    static final Set<String> warnings;
    static long nextScan;
    static int scanCalls;
    static int scanErrors;
    static String lastScanError;
    public static int skyHookCalls;
    public static int skyBeginSuccess;
    public static int skyReadyFrames;

    static {
        uploaded = -1L;
        warnings = new HashSet<String>();
        lastScanError = "none";
    }

    static void warn(String string, Throwable throwable) {
        if (warnings.add(string)) {
            System.err.println("[RevivalBridge] " + string + ": " + throwable);
            throwable.printStackTrace();
        }
    }

    static String describe(Throwable throwable) {
        while (throwable.getCause() != null) {
            throwable = throwable.getCause();
        }
        return throwable.toString();
    }

    public static void tick() {
        long l = System.nanoTime();
        if (l < nextScan) {
            return;
        }
        nextScan = l + 45000000L;
        ++scanCalls;
        try {
            WorldData.tick();
        }
        catch (Throwable throwable) {
            ++scanErrors;
            lastScanError = Hooks.describe(throwable);
            Hooks.warn("world scan", throwable);
        }
    }

    public static void blockChanged(Object world,Object pos) { try { PriorityLight.changed(world,pos); } catch(Throwable e) { Hooks.warn("priority light",e); } }

    public static void beginForeignSky() { beginARSky(); if(NativeSky.active)++NativeSky.draws; }

    public static void beginARSky() {
        ++skyHookCalls;
        if (skyScope++ == 0 && Config.sky && !skyFailed) {
            try {
                NativeSky.begin();
                ++skyBeginSuccess;
            }
            catch (Throwable throwable) {
                skyFailed = true;
                Hooks.warn("native AR sky", throwable);
            }
        }
    }

    public static void endARSky() {
        if ((skyScope = Math.max(0, skyScope - 1)) == 0) {
            NativeSky.end();
            if (NativeSky.frameReady) {
                ++skyReadyFrames;
                ++frameEpoch;
            }
        }
    }

    public static void beginStar(Object object, int n) {
        Celestial.beginStar(object, n);
    }

    public static void beginPlanet() {
        Celestial.kind = 2;
        Celestial.pending = true;
    }

    public static void endBody() {
        Celestial.kind = 0;
        Celestial.pending = false;
    }

    public static void skyList(Object object, int n) {
        BridgeSkyFilter.skyList(object, n);
    }

    public static void beforeComposite() {
        compositeDraw = true;
        try {
            Hooks.upload();
        }
        finally {
            compositeDraw = false;
        }
    }

    public static void beginFrame() {
        ++frameEpoch;
        NativeSky.end();
        if(PriorityLight.hasWork()){
            try { if(WorldData.context()&&Config.lights)PriorityLight.frame();else PriorityLight.clear(); }
            catch(Throwable e){Hooks.warn("realtime light",e);}
        } else Hooks.tick();
        updateHeldLight();
        Celestial.beginFrame();
        skyScope = 0;
        NativeSky.frame();
        try {
            WorldData.atmosphere();
        }
        catch (Throwable throwable) {
            Hooks.warn("AR2 atmosphere; retaining last valid climate", throwable);
        }
    }

    public static void reset() {
        enabled = false;
        failed = false;
        skyFailed = false;
        uniforms.clear();
        uploadedEpoch.clear();textureUnits=0;
        uploaded = -1L;
        NativeSky.reset();
        SkyPass.reset();
        if (volume != 0) {
            GL11.glDeleteTextures((int)volume);
        }
        volume = 0;
        if(diffuseVolume!=0)GL11.glDeleteTextures(diffuseVolume);
        diffuseVolume=0;diffuseUploaded=-1;
    }

    public static void drawBody(Object object) {
        Hooks.drawSky(object);
    }

    public static void drawSky(Object object) {
        BridgeSkyFilter.draw(object);
    }

    public static void clearSky(int n) {
        GL11.glClear(NativeSky.active ? n & ~GL11.GL_COLOR_BUFFER_BIT : n);
    }

    static int loc(int n, String string) {
        Integer n2;
        Map<String, Integer> map = uniforms.get(n);
        if (map == null) {
            map = new HashMap<String, Integer>();
            uniforms.put(n, map);
        }
        if ((n2 = map.get(string)) == null) {
            n2 = GL20.glGetUniformLocation((int)n, (CharSequence)string);
            map.put(string, n2);
        }
        return n2;
    }

    static void f(int n, String string, float f) {
        GL20.glUniform1f((int)Hooks.loc(n, string), (float)f);
    }

    static void i(int n, String string, int n2) {
        GL20.glUniform1i((int)Hooks.loc(n, string), (int)n2);
    }

    // OptiFine G5 rebases cameraPosition by multiples of 1000 blocks.
    // Lamp positions AND voxel origin must use that same coordinate system.
    static boolean blueHeld;
    static void updateHeldLight(){
        blueHeld=false;
        try{
            Object player=Reflect.field(Reflect.mc(),"player|field_71439_g");
            if(player==null)return;
            for(String method:new String[]{"getHeldItemMainhand|func_184614_ca","getHeldItemOffhand|func_184592_cb"}){
                Object stack=Reflect.call(player,method);
                Object item=Reflect.call(stack,"getItem|func_77973_b");
                String id=String.valueOf(Reflect.call(item,"getRegistryName"));
                String name=String.valueOf(Reflect.call(stack,"getUnlocalizedName|func_77977_a")).toLowerCase(java.util.Locale.ROOT).replace("_","");
                if(id.startsWith("biomesoplenty:") && (id.contains("blue_fire")||name.contains("bluefire")))blueHeld=true;
            }
        }catch(Exception e){warn("held blue flame detection",e);}
    }
    public static float clockAngle(Object world,float partial) {
        ++frameEpoch; // camera origin is refreshed before the shadow camera phase
        try { return (float)(((Number)Reflect.call(world,"getWorldTime|func_72820_D")).longValue()%24000L+partial+18000.0)/24000.0f%1.0f; }
        catch(Exception e){warn("clock shadow angle",e);return 0;}
    }
    static int[] cameraOffset() {
        try {
            Class<?> shaders = Reflect.cls("net.optifine.shaders.Shaders");
            return new int[]{((Number)Reflect.field(shaders,"cameraOffsetX")).intValue(),
                             ((Number)Reflect.field(shaders,"cameraOffsetZ")).intValue()};
        } catch (Exception e) {
            warn("OptiFine camera offset unavailable", e);
            return new int[]{0,0};
        }
    }

    static void checkGl(String stage) {
        if(!GL_DEBUG)return;
        int error = GL11.glGetError();
        if(error != 0 && warnings.add("GL:"+stage+":"+error))
            System.err.println("[RevivalBridge P40] GL error="+error+" stage="+stage);
    }

    public static void upload() {
        if (NativeSky.active) {
            GL20.glUseProgram((int)0);
            return;
        }
        if (uploading || failed) {
            return;
        }
        int n = GL11.glGetInteger((int)35725);
        if (n == 0) {
            return;
        }
        if (Hooks.loc(n, "revivalBridgeProtocolVersion") < 0 && Hooks.loc(n, "revivalBridgeLightCount") < 0 && Hooks.loc(n, "revivalBridgeAtmosphereLocalDensity") < 0 && Hooks.loc(n, "revivalBridgeSkyReady") < 0) {
            return;
        }
        Long previous=uploadedEpoch.get(n);
        WorldData.Snapshot currentSnapshot=WorldData.ready;
        if(previous!=null && previous.longValue()==frameEpoch &&
           (currentSnapshot==null || uploaded==currentSnapshot.generation)){
            // Other mods may disturb texture bindings; restore those even
            // when uniforms are unchanged for this program and frame.
            int active=GL11.glGetInteger(GL13.GL_ACTIVE_TEXTURE);
            GL13.glActiveTexture(33984+16);GL11.glBindTexture(GL12.GL_TEXTURE_3D,volume);
            GL13.glActiveTexture(33984+18);GL11.glBindTexture(GL12.GL_TEXTURE_3D,diffuseVolume);
            GL13.glActiveTexture(33984+17);GL11.glBindTexture(GL11.GL_TEXTURE_2D,NativeSky.texture);
            GL13.glActiveTexture(active);
            return;
        }
        checkGl("before bridge upload (upstream)");
        uploading = true;
        int n2 = GL11.glGetInteger((int)34016);
        try {
            try {
                int n3;
                if(textureUnits==0)textureUnits=GL11.glGetInteger(34930);
                if (textureUnits < 19) {
                    throw new IllegalStateException("Bridge needs at least 19 fragment texture units");
                }
                enabled = true;
                i(n,"revivalBridgeBlueHeld",blueHeld?1:0);
                Hooks.f(n, "revivalBridgeProtocolVersion", 6.0f);
                Hooks.f(n, "revivalBridgeAtmosphereTop", WorldData.atmosphereTop);
                Hooks.i(n, "revivalBridgeDimension", WorldData.dimension);
                Hooks.f(n, "revivalBridgeHumidity", WorldData.humidity);
                Celestial.upload(n);
                Hooks.i(n, "revivalBridgeAtmosphereValid", WorldData.ar ? 1 : 0);
                Hooks.f(n, "revivalBridgeAtmosphereDensity", WorldData.density);
                Hooks.f(n, "revivalBridgeAtmosphereLocalDensity", WorldData.localDensity);
                Hooks.f(n, "revivalBridgeAtmosphereHeight", WorldData.density > 0.0f ? WorldData.localDensity / WorldData.density : 0.0f);
                Hooks.f(n, "revivalBridgeGravity", WorldData.gravity);
                Hooks.f(n, "revivalBridgeTemperature", WorldData.temperature);
                WorldData.Snapshot snapshot = WorldData.ready;
                List<WorldData.Lamp> list = WorldData.nearest();
                int[] offset = cameraOffset();
                Hooks.i(n, "revivalBridgeLightCount", list.size());
                Hooks.i(n, "revivalBridgeVolumeReady", snapshot == null ? 0 : 1);
                n3 = 0;
                for (WorldData.Lamp lamp : list) {
                    GL20.glUniform4f((int)Hooks.loc(n, "revivalBridgeLightPosRadius[" + n3 + "]"), (float)(lamp.x-offset[0]), (float)lamp.y, (float)(lamp.z-offset[1]), (float)lamp.r);
                    GL20.glUniform4f((int)Hooks.loc(n, "revivalBridgeLightColors[" + n3 + "]"), (float)lamp.rgb[0], (float)lamp.rgb[1], (float)lamp.rgb[2], (float)1.0f);
                    ++n3;
                }
                checkGl("lamp uniforms");
                if (snapshot != null) {
                    GL20.glUniform3f((int)Hooks.loc(n, "revivalBridgeVolumeOrigin"), (float)(snapshot.x-offset[0]), (float)snapshot.y, (float)(snapshot.z-offset[1]));
                    GL13.glActiveTexture((int)34000);
                    if (volume == 0) {
                        volume = GL11.glGenTextures();
                    }
                    GL11.glBindTexture((int)32879, (int)volume);
                    if (uploaded != snapshot.generation) {
                        GL11.glTexParameteri((int)32879, (int)10241, (int)9728);
                        GL11.glTexParameteri((int)32879, (int)10240, (int)9728);
                        GL11.glTexParameteri((int)32879, (int)10242, (int)33071);
                        GL11.glTexParameteri((int)32879, (int)10243, (int)33071);
                        GL11.glTexParameteri((int)32879, (int)32882, (int)33071);
                        n3 = GL11.glGetInteger((int)3317);
                        GL11.glPixelStorei((int)3317, (int)1);
                        if(uploaded<0)GL12.glTexImage3D((int)32879, (int)0, (int)32856, (int)128, (int)128, (int)128, (int)0, (int)6408, (int)5121, (ByteBuffer)snapshot.voxels);
                        else VolumeUpload.sub(snapshot,snapshot.voxels);
                        GL11.glPixelStorei((int)3317, (int)n3);
                        uploaded = snapshot.generation;
                    }
                }
                if(snapshot!=null){
                    GL13.glActiveTexture(33984+18);
                    if(diffuseVolume==0)diffuseVolume=GL11.glGenTextures();
                    GL11.glBindTexture(GL12.GL_TEXTURE_3D,diffuseVolume);
                    if(diffuseUploaded!=snapshot.generation){
                        GL11.glTexParameteri(GL12.GL_TEXTURE_3D,GL11.GL_TEXTURE_MIN_FILTER,GL11.GL_NEAREST);
                        GL11.glTexParameteri(GL12.GL_TEXTURE_3D,GL11.GL_TEXTURE_MAG_FILTER,GL11.GL_NEAREST);
                        GL11.glTexParameteri(GL12.GL_TEXTURE_3D,GL11.GL_TEXTURE_WRAP_S,GL12.GL_CLAMP_TO_EDGE);
                        GL11.glTexParameteri(GL12.GL_TEXTURE_3D,GL11.GL_TEXTURE_WRAP_T,GL12.GL_CLAMP_TO_EDGE);
                        GL11.glTexParameteri(GL12.GL_TEXTURE_3D,GL12.GL_TEXTURE_WRAP_R,GL12.GL_CLAMP_TO_EDGE);
                        if(diffuseUploaded<0)GL12.glTexImage3D(GL12.GL_TEXTURE_3D,0,GL11.GL_RGBA8,128,128,128,0,GL11.GL_RGBA,GL11.GL_UNSIGNED_BYTE,snapshot.flood.rgb);
                        else VolumeUpload.sub(snapshot,snapshot.flood.rgb);
                        diffuseUploaded=snapshot.generation;
                    }
                }
                if(snapshot!=null)VolumeUpload.finish(snapshot);
                i(n,"revivalBridgeDiffuse",18);
                checkGl("voxel texture");
                Hooks.i(n, "revivalBridgeVoxels", 16);
                GL13.glActiveTexture((int)34001);
                GL11.glBindTexture((int)3553, (int)NativeSky.texture);
                Hooks.i(n, "revivalBridgeSky", 17);
                Hooks.i(n, "revivalBridgeSkyReady", Config.sky && NativeSky.frameReady ? 1 : 0);
                checkGl("sky texture");
                uploadedEpoch.put(n,frameEpoch);
            }
            catch (Throwable throwable) {
                Hooks.f(n, "revivalBridgeProtocolVersion", 0.0f);
                enabled = false;
                failed = true;
                SkyPass.ready = false;
                Hooks.warn("bridge disabled until shader reload", throwable);
                GL13.glActiveTexture((int)n2);
                uploading = false;
            }
        }
        finally {
            GL13.glActiveTexture((int)n2);
            uploading = false;
        }
    }

    public static String skyDiagnostics() {
        return "AR capture hooks=" + skyHookCalls + " started=" + skyBeginSuccess + " frames=" + skyReadyFrames + " enabled=" + enabled + " skyConfig=" + Config.sky + " failed=" + skyFailed + " active=" + NativeSky.active;
    }
}

