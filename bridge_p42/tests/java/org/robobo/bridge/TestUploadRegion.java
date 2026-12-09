package org.robobo.bridge;
import java.nio.*;
public class TestUploadRegion {
 public static void main(String[] a){WorldData.Snapshot s=new WorldData.Snapshot();s.x=-64;s.y=0;s.z=-64;s.voxels=ByteBuffer.allocateDirect(128*128*128*4);
  for(int z=0;z<128;z++)for(int y=0;y<128;y++)for(int x=0;x<128;x++){int i=((z*128+y)*128+x)*4;s.voxels.put(i,(byte)x);s.voxels.put(i+1,(byte)y);s.voxels.put(i+2,(byte)z);}
  VolumeUpload.mark(s,-61,5,-57,-58,9,-55);ByteBuffer b=VolumeUpload.pack(s.voxels,s.dirty);if(b.remaining()!=4*5*3*4)throw new AssertionError();
  for(int z=7;z<=9;z++)for(int y=5;y<=9;y++)for(int x=3;x<=6;x++){if((b.get()&255)!=x||(b.get()&255)!=y||(b.get()&255)!=z)throw new AssertionError("packing");b.get();}
  VolumeUpload.mark(s,-100,-2,-100,100,200,100);if(s.dirty[0]!=0||s.dirty[3]!=127||s.dirty[4]!=127)throw new AssertionError("clipping");VolumeUpload.finish(s);if(s.dirty[3]!=-1)throw new AssertionError("reset");System.out.println("PASS partial GPU upload packing, bounds, merged edits");
 }
}
