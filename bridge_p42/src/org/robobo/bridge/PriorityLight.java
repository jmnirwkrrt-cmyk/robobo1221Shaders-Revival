package org.robobo.bridge;
import java.nio.*;import java.util.*;
// Client block notifications update direct light immediately, then rebuild only the
// affected diffuse region using a 16-block halo. Full scans remain the fallback.
final class PriorityLight {
 static final LinkedHashMap<Long,int[]> pending=new LinkedHashMap<>();static Job job;static long updates,completed;
 static final ByteBuffer materialWorkspace=ByteBuffer.allocateDirect(64*64*64*4),lightWorkspace=ByteBuffer.allocateDirect(64*64*64*4);
 static int frameBudgetMs=8;static int lastFrameCompletions;
 static boolean hasWork(){return job!=null||!pending.isEmpty();}
 static void frame(){long deadline=System.nanoTime()+frameBudgetMs*1000000L;long before=completed;
  while(hasWork()&&System.nanoTime()<deadline)step(deadline);
  lastFrameCompletions=(int)(completed-before);
 }
 static long key(int x,int y,int z){return ((long)x&0x3ffffffL)<<38|((long)z&0x3ffffffL)<<12|(y&4095);}
 static void clear(){pending.clear();job=null;}
 static byte[] material(Object state,Object block)throws Exception{
  byte[] m=WorldData.materials.get(state);if(m!=null)return m;
  String id=String.valueOf(Reflect.call(block,"getRegistryName"));
  boolean solid=(Boolean)Reflect.call(state,"isOpaqueCube|func_185914_p");m=new byte[]{(byte)255,(byte)255,(byte)255,(byte)(solid?255:0)};
  if(id.equals("minecraft:stained_glass")||id.equals("minecraft:stained_glass_pane"))for(Object v:((Map<?,?>)Reflect.call(state,"getProperties|func_177228_b")).values())if(v.getClass().getName().endsWith("EnumDyeColor")){
   float[] c=(float[])Reflect.call(v,"getColorComponentValues|func_193349_f");for(int k=0;k<3;k++)m[k]=(byte)Math.round(Math.max(.02,Math.pow(c[k],2.2))*255);
  }
  WorldData.materials.put(state,m);return m;
 }
 static void enqueue(int x,int y,int z){pending.put(key(x,y,z),new int[]{x,y,z});while(pending.size()>32)pending.remove(pending.keySet().iterator().next());}
 static void changed(Object w,Object p)throws Exception{
  WorldData.Snapshot s=WorldData.ready;if(!Config.lights||w!=WorldData.world||s==null)return;
  int x=((Number)Reflect.call(p,"getX|func_177958_n")).intValue(),y=((Number)Reflect.call(p,"getY|func_177956_o")).intValue(),z=((Number)Reflect.call(p,"getZ|func_177952_p")).intValue();
  if(x<s.x||y<s.y||z<s.z||x>=s.x+128||y>=s.y+128||z>=s.z+128)return;
  Object state=Reflect.call(w,"getBlockState|func_180495_p",p),block=Reflect.call(state,"getBlock|func_177230_c");byte[] mat=material(state,block);
  int light;try{light=((Number)Reflect.call(state,"getLightValue",w,p)).intValue();}catch(NoSuchMethodException absent){light=((Number)Reflect.call(state,"getLightValue|func_185906_d")).intValue();}
  String id=String.valueOf(Reflect.call(block,"getRegistryName"));float[] color=LightPalette.color(id,String.valueOf(state));
  if(id.startsWith("biomesoplenty:")&&(id.equals("biomesoplenty:blue_fire")||String.valueOf(state).contains("blue_fire")))color=new float[]{.08f,.3f,1};
  if(light==0&&NuclearGlow.radioactive(block,state,id)){light=2;color=NuclearGlow.GREEN;}
  int at=(((z-s.z)*128+y-s.y)*128+x-s.x)*4;boolean changed=false;for(int k=0;k<4;k++)if(s.voxels.get(at+k)!=mat[k])changed=true;
  WorldData.Lamp previous=null;for(WorldData.Lamp l:s.lamps)if((int)Math.floor(l.x)==x&&(int)Math.floor(l.y)==y&&(int)Math.floor(l.z)==z){previous=l;break;}
  if(previous==null?light>0:light==0||previous.r!=light+1||!Arrays.equals(previous.rgb,color))changed=true;
  if(!changed)return;
  for(int k=0;k<4;k++)s.voxels.put(at+k,mat[k]);
  for(Iterator<WorldData.Lamp> it=s.lamps.iterator();it.hasNext();){WorldData.Lamp l=it.next();if((int)Math.floor(l.x)==x&&(int)Math.floor(l.y)==y&&(int)Math.floor(l.z)==z)it.remove();}
  if(light>0)s.lamps.add(new WorldData.Lamp(x+.5f,y+.5f,z+.5f,light+1,color));
  VolumeUpload.mark(s,x,y,z,x,y,z);
  s.generation=++WorldData.generation;WorldData.nearestSnapshot=null;WorldData.building=null;updates++;
  if(job!=null){enqueue(job.x,job.y,job.z);job=null;}enqueue(x,y,z);
 }
 static boolean step(long deadline){
  if(job!=null&&job.base!=WorldData.ready){job=null;pending.clear();}
  if(job==null&&!pending.isEmpty()){
   Iterator<int[]> it=pending.values().iterator();int[] p=it.next();it.remove();if(WorldData.ready!=null)job=new Job(WorldData.ready,p[0],p[1],p[2]);
  }
  if(job==null)return false;
  if(job.step(deadline)){job.publish();job=null;completed++;}
  return true;
 }
 static final class Job {
  final WorldData.Snapshot base,local=new WorldData.Snapshot();final int x,y,z;int cursor;
  Job(WorldData.Snapshot s,int x,int y,int z){base=s;this.x=x;this.y=y;this.z=z;local.size=64;
   local.x=Math.max(s.x,Math.min(s.x+64,x-32));local.y=Math.max(s.y,Math.min(s.y+64,y-32));local.z=Math.max(s.z,Math.min(s.z+64,z-32));local.voxels=materialWorkspace;local.lamps=new ArrayList<>();
   for(WorldData.Lamp l:s.lamps)if(l.x>=local.x&&l.x<local.x+64&&l.y>=local.y&&l.y<local.y+64&&l.z>=local.z&&l.z<local.z+64)local.lamps.add(l);
  }
  boolean step(long deadline){
   ByteBuffer src=base.voxels.duplicate(),dst=local.voxels.duplicate();
   while(cursor<64*64*64){if((cursor&4095)==0&&System.nanoTime()>=deadline)return false;
    int y=cursor/64%64+local.y-base.y,z=cursor/4096+local.z-base.z,at=((z*128+y)*128+local.x-base.x)*4;
    ((Buffer)src).limit(src.capacity());((Buffer)src).position(at);((Buffer)src).limit(at+64*4);((Buffer)dst).position(cursor*4);dst.put(src);cursor+=64;
   }
   if(local.flood==null){if(System.nanoTime()>=deadline)return false;local.flood=new LightFlood(local,lightWorkspace);}
   return local.flood.step(deadline);
  }
  void publish(){if(base!=WorldData.ready||base.flood==null)return;
   ByteBuffer srcView=local.flood.rgb.duplicate(),dstView=base.flood.rgb.duplicate();
   int xx=Math.max(base.x,x-15),endX=Math.min(base.x+127,x+15),bytes=(endX-xx+1)*4;
   for(int zz=Math.max(base.z,z-15);zz<=Math.min(base.z+127,z+15);zz++)for(int yy=Math.max(base.y,y-15);yy<=Math.min(base.y+127,y+15);yy++){
    int dst=(((zz-base.z)*128+yy-base.y)*128+xx-base.x)*4,src=(((zz-local.z)*64+yy-local.y)*64+xx-local.x)*4;
    ((Buffer)srcView).limit(srcView.capacity());((Buffer)srcView).position(src);((Buffer)srcView).limit(src+bytes);((Buffer)dstView).position(dst);dstView.put(srcView);
   }
   VolumeUpload.mark(base,x-15,y-15,z-15,x+15,y+15,z+15);
   base.generation=++WorldData.generation;
  }
 }
}
