package org.robobo.bridge;
import java.util.*;import java.nio.file.*;import net.fabricmc.loader.api.FabricLoader;
final class Climate {
 static float air=1,humidity=.6f,gravity=1,temperature=100;static boolean valid;
 static final Properties profiles=new Properties();static boolean initialized;
 static void init()throws Exception{if(initialized)return;initialized=true;Path p=FabricLoader.getInstance().getConfigDir().resolve("revival-atmospheres.properties");if(Files.exists(p)){try(java.io.Reader r=Files.newBufferedReader(p)){profiles.load(r);}}else{
  profiles.setProperty("ad_astra:venus","4.0,0.0");profiles.setProperty("ad_astra:mars","0.006,0.0");profiles.setProperty("ad_astra:glacio","0.5,0.15");
  try(java.io.Writer w=Files.newBufferedWriter(p)){profiles.store(w,"Visual density,humidity. Ad Astra exposes oxygen, not pressure. Profiles are artistic defaults; set humidity for cloud cover.");}
 }}
 static void read(Object world)throws Exception{init();valid=false;air=1;humidity=.6f;gravity=1;temperature=100;
  if(!FabricLoader.getInstance().isModLoaded("ad_astra"))return;
  Object api=Reflect.field(Reflect.cls("earth.terrarium.adastra.api.planets.PlanetApi"),"API");Object planet=Reflect.call(api,"getPlanet",world);if(planet==null)return;
  valid=true;boolean space=(Boolean)Reflect.call(planet,"isSpace"),oxygen=(Boolean)Reflect.call(planet,"oxygen");
  air=space?0:oxygen?1:0;humidity=oxygen?.6f:0;gravity=(float)Reflect.num(Reflect.call(planet,"gravity"));temperature=(float)Reflect.num(Reflect.call(planet,"temperature"));
  String id=String.valueOf(Reflect.call(Reflect.call(world,"method_27983"),"method_29177"));String profile=profiles.getProperty(id);
  if(!space&&profile!=null){String[] a=profile.split(",");air=Math.max(0,Math.min(4,Float.parseFloat(a[0])));humidity=Math.max(0,Math.min(1,Float.parseFloat(a[1])));if(!Float.isFinite(air)||!Float.isFinite(humidity)){air=0;humidity=0;}}
 }
}
