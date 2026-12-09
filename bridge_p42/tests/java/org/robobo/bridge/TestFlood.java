package org.robobo.bridge;
import java.nio.*;import java.util.*;
public class TestFlood {
 static int at(int x,int y,int z){return ((z*128+y)*128+x)*4;}
 static void open(WorldData.Snapshot s,int x,int y,int z){int i=at(x,y,z);s.voxels.put(i,(byte)255);s.voxels.put(i+1,(byte)255);s.voxels.put(i+2,(byte)255);s.voxels.put(i+3,(byte)0);}
 public static void main(String[] args){
  WorldData.Snapshot s=new WorldData.Snapshot();s.voxels=ByteBuffer.allocateDirect(128*128*128*4);s.lamps=new ArrayList<WorldData.Lamp>();
  for(int i=3;i<s.voxels.capacity();i+=4)s.voxels.put(i,(byte)255);
  for(int x=60;x<=65;x++)open(s,x,64,64);for(int z=64;z<=68;z++)open(s,65,64,z);
  s.lamps.add(new WorldData.Lamp(60.5f,64.5f,64.5f,16,new float[]{1,1,1}));
  LightFlood f=new LightFlood(s);while(!f.step(System.nanoTime()+1000000L)){}
  int i=at(65,64,68);int red=f.rgb.get(i)&255;
  if(red==0||red!=(f.rgb.get(i+1)&255)||red!=(f.rgb.get(i+2)&255))throw new AssertionError("White lost around corner");
  if((f.rgb.get(at(63,65,64))&255)!=0)throw new AssertionError("Leak through solid");
  int filter=at(63,64,64);s.voxels.put(filter+1,(byte)30);s.voxels.put(filter+2,(byte)10);
  f=new LightFlood(s);while(!f.step(System.nanoTime()+1000000L)){}
  if((f.rgb.get(i)&255)==0||(f.rgb.get(i+1)&255)>red*.2||(f.rgb.get(i+2)&255)>red*.1)throw new AssertionError("Glass filter failed");
  // Warm light must keep green and blue at the end of a long tunnel.
  s.lamps.clear();s.lamps.add(new WorldData.Lamp(60.5f,64.5f,64.5f,16,new float[]{1,.43f,.12f}));open(s,63,64,64);
  for(int x=60;x<=74;x++)open(s,x,64,64);
  f=new LightFlood(s);while(!f.step(System.nanoTime()+1000000L)){}
  for(int x=61;x<=74;x++){int j=at(x,64,64),r=f.rgb.get(j)&255,g=f.rgb.get(j+1)&255,b=f.rgb.get(j+2)&255;
   if(r==0||Math.abs(g/(float)r-.43f)>.06f||Math.abs(b/(float)r-.12f)>.06f)throw new AssertionError("Hue trail at "+x+": "+r+","+g+","+b);}
  System.out.println("PASS 128-cube flood: corner transport, opaque wall, spectral glass");
 }
}
