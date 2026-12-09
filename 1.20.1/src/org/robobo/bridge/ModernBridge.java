package org.robobo.bridge;
import net.irisshaders.iris.gl.uniform.*;import org.joml.*;import java.util.*;
public final class ModernBridge {
 static List<WorldData.Lamp> lamps=Collections.emptyList();public static Vector3d shift=new Vector3d();static long lastError;
 public static boolean active(){try{return String.valueOf(Reflect.call(Reflect.cls("net.irisshaders.iris.Iris"),"getCurrentPackName")).toLowerCase(Locale.ROOT).contains("revival");}catch(Exception e){return false;}}
 public static void changed(Object w,Object p){try{PriorityLight.changed(w,p);lamps=WorldData.nearest();}catch(Exception e){System.err.println("[Revival Iris] block update: "+e);}}
 public static void frame(){try{if(!active()){WorldData.reset();lamps=Collections.emptyList();return;}
  if(PriorityLight.hasWork()){
   Object mc=Reflect.call(Reflect.cls("net.minecraft.class_310"),"method_1551");if(Reflect.field(mc,"field_1687")!=WorldData.world){WorldData.reset();lamps=Collections.emptyList();return;}
   PriorityLight.frame();
  }
 }catch(Throwable e){if(System.currentTimeMillis()-lastError>10000){lastError=System.currentTimeMillis();System.err.println("[Revival Iris] realtime light: "+e);}}}
 public static void tick(){try{if(!active()){WorldData.reset();return;}WorldData.tick();lamps=WorldData.nearest();}catch(Throwable e){if(System.currentTimeMillis()-lastError>10000){lastError=System.currentTimeMillis();System.err.println("[Revival Iris] scan/atmosphere failed: "+e);}}}
 static Vector4f position(int i){if(i>=lamps.size())return new Vector4f();WorldData.Lamp l=lamps.get(i);return new Vector4f((float)(l.x+shift.x),l.y,(float)(l.z+shift.z),l.r);}
 static Vector4f color(int i){if(i>=lamps.size())return new Vector4f();float[] c=lamps.get(i).rgb;return new Vector4f(c[0],c[1],c[2],1);}
 public static void uniforms(UniformHolder h){UniformUpdateFrequency f=UniformUpdateFrequency.PER_FRAME;
  h.uniform1f(f,"revivalBridgeProtocolVersion",(FloatSupplier)()->6f);
  h.uniform1i(f,"revivalBridgeAtmosphereValid",()->Climate.valid?1:0);
  h.uniform1f(f,"revivalBridgeAtmosphereDensity",(FloatSupplier)()->Climate.air);h.uniform1f(f,"revivalBridgeAtmosphereLocalDensity",(FloatSupplier)()->Climate.air);
  h.uniform1f(f,"revivalBridgeAtmosphereHeight",(FloatSupplier)()->Climate.air>0?1f:0f);h.uniform1f(f,"revivalBridgeAtmosphereTop",(FloatSupplier)()->456f);
  h.uniform1f(f,"revivalBridgeHumidity",(FloatSupplier)()->Climate.humidity);h.uniform1f(f,"revivalBridgeGravity",(FloatSupplier)()->Climate.gravity);h.uniform1f(f,"revivalBridgeTemperature",(FloatSupplier)()->Climate.temperature);
  h.uniform1i(f,"revivalBridgeVolumeReady",()->WorldData.ready!=null?1:0);h.uniform1i(f,"revivalBridgeLightCount",()->lamps.size());
  h.uniform3f(f,"revivalBridgeVolumeOrigin",()->WorldData.ready==null?new Vector3f():new Vector3f((float)(WorldData.ready.x+shift.x),WorldData.ready.y,(float)(WorldData.ready.z+shift.z)));
  h.uniform1i(f,"revivalBridgeSkyReady",()->NativeSky.ready?1:0);h.uniform1i(f,"revivalBridgeBodyCount",()->0);
  for(int i=0;i<16;i++){final int n=i;h.uniform4f(f,"revivalBridgeLightPosRadius["+i+"]",()->position(n));h.uniform4f(f,"revivalBridgeLightColors["+i+"]",()->color(n));}
 }
}
