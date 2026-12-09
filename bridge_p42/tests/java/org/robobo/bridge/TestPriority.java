package org.robobo.bridge;
import java.util.*;import net.minecraft.client.Minecraft;import net.minecraft.util.math.BlockPos;
public class TestPriority {
 public static class World extends TestWorldScanner.World {
  Map<Long,TestWorldScanner.State> placed=new HashMap<>();
  @Override public TestWorldScanner.State getBlockState(BlockPos p){TestWorldScanner.State s=placed.get(PriorityLight.key(p.x,p.y,p.z));return s==null?air:s;}
 }
 static void verify(String name)throws Exception{
  int ticks=0;long t=System.nanoTime();while(PriorityLight.job!=null||!PriorityLight.pending.isEmpty()){if(++ticks>1000)throw new AssertionError("priority stalled");PriorityLight.step(System.nanoTime()+6000000L);}
  WorldData.Snapshot s=WorldData.ready;LightFlood reference=new LightFlood(s);while(!reference.step(System.nanoTime()+6000000L)){}
  for(int i=0;i<reference.rgb.capacity();i++)if(reference.rgb.get(i)!=s.flood.rgb.get(i))throw new AssertionError(name+" differs at "+i+": "+(reference.rgb.get(i)&255)+" vs "+(s.flood.rgb.get(i)&255));
  System.out.println("PASS "+name+" equals full flood; local work calls="+ticks+" including reference ms="+(System.nanoTime()-t)/1e6);
 }
 public static void main(String[] args)throws Exception{
  World w=new World();Minecraft.instance.world=w;Config.cfg=null;Config.lights=true;WorldData.clear();
  w.placed.put(PriorityLight.key(0,64,0),new TestWorldScanner.State("minecraft:sea_lantern",15,false));
  while(WorldData.ready==null)WorldData.tick();
  BlockPos p=new BlockPos(4,64,0);w.placed.put(PriorityLight.key(4,64,0),new TestWorldScanner.State("minecraft:torch",14,false));
  PriorityLight.changed(w,p);
  if(WorldData.nearest().size()!=2)throw new AssertionError("new lamp not immediately visible");
  if(WorldData.building!=null)throw new AssertionError("old scan can overwrite edit");
  long count=PriorityLight.updates;PriorityLight.changed(w,p);if(PriorityLight.updates!=count)throw new AssertionError("duplicate notification not coalesced");
  verify("placement near existing lamp");
  w.placed.remove(PriorityLight.key(4,64,0));PriorityLight.changed(w,p);if(WorldData.nearest().size()!=1)throw new AssertionError("removed lamp remains");verify("removal");
  w.placed.put(PriorityLight.key(2,64,0),new TestWorldScanner.State("minecraft:stained_glass",0,false));PriorityLight.changed(w,new BlockPos(2,64,0));verify("glass replacement");
  // A second edit during an unfinished priority job must not publish a stale result.
  w.placed.put(PriorityLight.key(4,64,0),new TestWorldScanner.State("minecraft:torch",14,false));PriorityLight.changed(w,p);PriorityLight.step(System.nanoTime());w.placed.remove(PriorityLight.key(4,64,0));PriorityLight.changed(w,p);verify("rapid place/remove");
  PriorityLight.enqueue(0,64,0);WorldData.clear();if(!PriorityLight.pending.isEmpty()||PriorityLight.job!=null)throw new AssertionError("dimension leak");
 }
}
