package org.robobo.bridge;
final class SpaceCompat {
 static boolean extendsClass(Object o,String name){for(Class<?> c=o.getClass();c!=null;c=c.getSuperclass())if(c.getName().equals(name))return true;return false;}
 // Null means this provider belongs to neither integration. No hard mod dependencies.
 static float[] climate(Object provider,Object world,int dimension,double x,double y,double z)throws Exception{
  if(extendsClass(provider,"micdoodle8.mods.galacticraft.api.prefab.world.gen.WorldProviderSpace")){
   Object body=Reflect.call(provider,"getCelestialBody"),air=Reflect.field(body,"atmosphere");
   float density=(Boolean)Reflect.call(air,"hasNoGases")?0:(float)Reflect.num(Reflect.call(air,"relativeDensity"));
   float wet=(Boolean)Reflect.call(air,"hasPrecipitation")?1:0;
   return new float[]{density,density,wet};
  }
  if(extendsClass(provider,"cr0s.warpdrive.world.AbstractWorldProvider")){
   Object body=Reflect.call(Reflect.cls("cr0s.warpdrive.data.CelestialObjectManager"),"get",true,dimension,(int)Math.floor(x),(int)Math.floor(z));
   if(body==null)return new float[]{0,0,0};
   float density=(Boolean)Reflect.call(body,"hasAtmosphere")?1:0;
   // WarpDrive exposes a boolean, not pressure. 1 is an Earth-like visual fallback.
   return new float[]{density,density,density};
  }
  return null;
 }
 static boolean renderer(String name){return name.equals("cr0s.warpdrive.render.RenderSpaceSky") ||
  name.startsWith("micdoodle8.mods.galacticraft.") && name.contains(".client.") && name.substring(name.lastIndexOf('.')+1).startsWith("SkyProvider");}
}
