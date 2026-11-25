package org.robobo.bridge;
import java.util.*;
public class TestNearest {
 static List<WorldData.Lamp> reference(){List<WorldData.Lamp> a=new ArrayList<WorldData.Lamp>(WorldData.ready.lamps);for(WorldData.Lamp l:a)l.distance=(l.x-WorldData.cx)*(l.x-WorldData.cx)+(l.y-WorldData.cy)*(l.y-WorldData.cy)+(l.z-WorldData.cz)*(l.z-WorldData.cz);Collections.sort(a,(x,y)->Double.compare(x.distance,y.distance));return a.subList(0,Config.maxLights);}
 public static void main(String[] args){
  WorldData.ready=new WorldData.Snapshot();WorldData.ready.lamps=new ArrayList<WorldData.Lamp>();Random r=new Random(42);
  for(int i=0;i<20000;i++)WorldData.ready.lamps.add(new WorldData.Lamp(r.nextInt(128)-64,r.nextInt(128)-64,r.nextInt(128)-64,16,new float[]{1,1,1}));
  for(int i=0;i<30;i++){WorldData.cx=i*.125;Config.maxLights=i%16+1;if(!reference().equals(WorldData.nearest()))throw new AssertionError("selection or tie order changed");if(WorldData.nearest()!=WorldData.nearest())throw new AssertionError("no reuse");}
  Config.maxLights=16;WorldData.nearest();for(int i=0;i<30;i++)reference();
  long start=System.nanoTime();for(int i=0;i<200;i++)reference();long old=System.nanoTime()-start;
  start=System.nanoTime();for(int i=0;i<200;i++)WorldData.nearest();long cached=System.nanoTime()-start;
  System.out.println("PASS 30 camera/limit cases; 200 repeated selections of 20000 lamps: old_ms="+old/1e6+" cached_ms="+cached/1e6);
 }
}
