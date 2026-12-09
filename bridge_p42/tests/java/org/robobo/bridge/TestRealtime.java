package org.robobo.bridge;
import java.nio.*;import java.util.*;import net.minecraft.client.Minecraft;import net.minecraft.util.math.BlockPos;
public class TestRealtime {
 public static void main(String[] args)throws Exception{
  Random random=new Random(4512);
  for(int test=0;test<16;test++){
   WorldData.Snapshot s=new WorldData.Snapshot();s.size=32;s.voxels=ByteBuffer.allocateDirect(32*32*32*4);s.lamps=new ArrayList<>();
   for(int i=0;i<s.voxels.capacity();i+=4){s.voxels.put(i,(byte)255);s.voxels.put(i+1,(byte)255);s.voxels.put(i+2,(byte)255);if(random.nextInt(9)==0)s.voxels.put(i+3,(byte)255);if(random.nextInt(17)==0)for(int k=0;k<3;k++)s.voxels.put(i+k,(byte)random.nextInt(256));}
   for(int i=0;i<20;i++)s.lamps.add(new WorldData.Lamp(random.nextInt(32)+.5f,random.nextInt(32)+.5f,random.nextInt(32)+.5f,3+random.nextInt(14),new float[]{random.nextFloat(),random.nextFloat(),random.nextFloat()}));
   ReferenceFlood old=new ReferenceFlood(s);while(!old.step(System.nanoTime()+1000000L)){}
   LightFlood now=new LightFlood(s);while(!now.step(System.nanoTime()+1000000L)){}
   for(int i=0;i<now.rgb.capacity();i++)if(now.rgb.get(i)!=old.rgb.get(i))throw new AssertionError("Queue optimization changes result at case "+test+" byte "+i);
  }
  System.out.println("PASS: 16 mixed-source/filter worlds match unoptimized P44 flood byte for byte");
  TestPriority.World w=new TestPriority.World();Minecraft.instance.world=w;Config.cfg=null;Config.lights=true;WorldData.clear();while(WorldData.ready==null)WorldData.tick();
  int oneFrame=0,maxFrames=0;long maxNanos=0;
  for(int test=0;test<24;test++){
   int x=test%4;BlockPos p=new BlockPos(x,64,0);if((test/4)%2==0)w.placed.put(PriorityLight.key(x,64,0),new TestWorldScanner.State("minecraft:torch",14,false));else w.placed.remove(PriorityLight.key(x,64,0));
   PriorityLight.changed(w,p);int frames=0;
   while(PriorityLight.hasWork()){if(++frames>500)throw new AssertionError("Frame starvation");long start=System.nanoTime();PriorityLight.frame();maxNanos=Math.max(maxNanos,System.nanoTime()-start);}
   if(frames==1)oneFrame++;maxFrames=Math.max(maxFrames,frames);
   ReferenceFlood reference=new ReferenceFlood(WorldData.ready);while(!reference.step(System.nanoTime()+1000000L)){}
   for(int i=0;i<reference.rgb.capacity();i++)if(reference.rgb.get(i)!=WorldData.ready.flood.rgb.get(i))throw new AssertionError("Frame result differs at "+test+" byte "+i);
  }
  PriorityLight.enqueue(0,64,0);PriorityLight.Job previous=PriorityLight.job;PriorityLight.step(System.nanoTime()-1);if(PriorityLight.job!=null&&PriorityLight.job.cursor!=0)throw new AssertionError("expired budget consumed material work");PriorityLight.clear();
  System.out.println("PASS: frame-driven placement/removal; first-frame="+oneFrame+"/24 maxFrames="+maxFrames+" maxCallMs="+maxNanos/1e6+" (synthetic fixture, not FPS)");
 }
}
