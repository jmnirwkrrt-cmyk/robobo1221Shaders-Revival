package org.robobo.bridge;
import java.util.*;
import net.minecraft.client.Minecraft;
import net.minecraft.util.math.BlockPos;
public final class TestWorldScanner {
 public static class Block {String id;Block(String id){this.id=id;}public String getRegistryName(){return id;}}
 public enum EnumDyeColor {RED;public float[] getColorComponentValues(){return new float[]{1,.1f,.05f};}}
 public static class State {
  Block block;int light;boolean broken;State(String id,int light,boolean broken){block=new Block(id);this.light=light;this.broken=broken;}
  public Block getBlock(){return block;}public boolean isOpaqueCube(){if(broken)throw new IllegalStateException("deliberately broken mod block");return light>0;}
  public Map<String,Object> getProperties(){return Collections.<String,Object>singletonMap("color",EnumDyeColor.RED);}
  public int getLightValue(World w,BlockPos p){return light;}
 }
 public static class World {
  State air=new State("minecraft:air",0,false),lamp=new State("minecraft:sea_lantern",15,false),glass=new State("minecraft:stained_glass",0,false),bad=new State("test:bad",0,true);
  public int loadCalls;public boolean isBlockLoaded(BlockPos p){loadCalls++;return true;}
  public State getBlockState(BlockPos p){if(p.y!=64||p.z!=0)return air;return p.x==0?lamp:p.x==1?glass:p.x==2?bad:air;}
 }
 public static void main(String[] args)throws Exception {
  World w=new World();Minecraft.instance.world=w;Config.cfg=null;Config.lights=true;Config.slices=4;
  int ticks=0;long start=System.nanoTime();for(;ticks<20000 && WorldData.ready==null;ticks++)WorldData.tick();
  System.out.println("Scan ticks="+ticks+" loaded checks="+w.loadCalls+" time ms="+(System.nanoTime()-start)/1e6);
  if(w.loadCalls>100000)throw new AssertionError("Chunk cache ineffective");
  if(WorldData.ready==null)throw new AssertionError("volume unpublished");
  if(WorldData.nearest().size()!=1)throw new AssertionError("emitter missing");
  WorldData.Snapshot s=WorldData.ready;int ix=(((64)*128+64)*128+65)*4;
  if((s.voxels.get(ix)&255)!=255||(s.voxels.get(ix+1)&255)>6)throw new AssertionError("red filter missing");
  for(int i=0;i<20000 && WorldData.ready.generation<=s.generation;i++)WorldData.tick();if(WorldData.ready.generation<=s.generation)throw new AssertionError("scan stalled");
  if(WorldData.cellErrors!=2)throw new AssertionError("cell errors not isolated");
  System.out.println("PASS: actual scanner publishes lights and glass through broken-cell exceptions, two complete refreshes");
 }
}
