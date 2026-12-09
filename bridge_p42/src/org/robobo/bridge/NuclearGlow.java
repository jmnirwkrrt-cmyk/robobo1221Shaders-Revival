package org.robobo.bridge;
import java.util.*;
final class NuclearGlow {
 static final float[] GREEN={.018f,.055f,.025f},BLUE={.025f,.28f,.65f};
 static boolean enabled(){return Config.cfg==null||Config.cfg.get("effects","nuclearGlow",true).getBoolean();}
 // Static, unmodified hazard entries only: never infer radioactivity from a block name.
 static boolean radioactive(Object block,Object state,String id){
  if(!id.startsWith("hbm:")||!enabled())return false;
  try{
   int meta=((Number)Reflect.call(block,"getMetaFromState|func_176201_c",state)).intValue();
   Object stack=Reflect.cls("net.minecraft.item.ItemStack").getConstructor(Reflect.cls("net.minecraft.block.Block"),int.class,int.class).newInstance(block,1,meta);
   Iterable<?> hazards=(Iterable<?>)Reflect.call(Reflect.cls("com.hbm.hazard.HazardSystem"),"getHazardsFromStack",stack);
   double threshold=Config.cfg==null?100:Config.cfg.get("effects","radioactiveGlowThreshold",100.0).getDouble();
   for(Object h:hazards)if(Reflect.call(h,"getType").getClass().getName().equals("com.hbm.hazard.type.HazardTypeRadiation") && ((List<?>)Reflect.field(h,"mods")).isEmpty() && Reflect.num(Reflect.field(h,"baseLevel"))>=threshold)return true;
  }catch(Exception incompatible){/* Optional API: unsupported variants do not glow. */}
  return false;
 }
 static boolean active(Object tile,String name){
  try{
   if(name.equals("com.hbm.tileentity.machine.rbmk.TileEntityRBMKRod")||name.equals("com.hbm.tileentity.machine.rbmk.TileEntityRBMKRodReaSim"))
    return (Boolean)Reflect.field(tile,"hasRod")&&Reflect.num(Reflect.field(tile,"fluxOut"))>0;
   if(name.startsWith("ic2.core.block.reactor.tileentity.TileEntityNuclearReactor"))
    return (Boolean)Reflect.call(tile,"getActive") && Reflect.num(Reflect.call(tile,"getReactorEUEnergyOutput"))>0;
  }catch(Exception unavailable){}
  return false;
 }
 static void append(WorldData.Snapshot s,Object world){
  if(!enabled())return;
  try{
   for(Object tile:(List<?>)Reflect.field(world,"loadedTileEntityList|field_147482_g")){
    String name=tile.getClass().getName();
    if(!(name.startsWith("com.hbm.tileentity.machine.rbmk.TileEntityRBMKRod")||name.startsWith("ic2.core.block.reactor.tileentity.TileEntityNuclearReactor")))continue;
    if(!active(tile,name))continue;
    Object p=Reflect.call(tile,"getPos|func_174877_v");
    int x=((Number)Reflect.call(p,"getX|func_177958_n")).intValue(),y=((Number)Reflect.call(p,"getY|func_177956_o")).intValue(),z=((Number)Reflect.call(p,"getZ|func_177952_p")).intValue();
    if(name.startsWith("com.hbm.")){
     // The fuel column's visible opening is at the top, not at its buried controller.
     // Fail closed for covered columns; shielding must not become transparent to light.
     if((Boolean)Reflect.call(tile,"hasLid"))continue;
     int height=((Number)Reflect.call(Reflect.cls("com.hbm.tileentity.machine.rbmk.RBMKDials"),"getColumnHeight",world)).intValue();
     if(height<0||height>64)continue;
     y+=height;
    }
    if(x<s.x||y<s.y||z<s.z||x>=s.x+128||y>=s.y+128||z>=s.z+128)continue;
    s.lamps.add(new WorldData.Lamp(x+.5f,y+.5f,z+.5f,7,BLUE));
   }
  }catch(Exception unavailable){/* Missing client state is not proof of an active reactor. */}
 }
}
