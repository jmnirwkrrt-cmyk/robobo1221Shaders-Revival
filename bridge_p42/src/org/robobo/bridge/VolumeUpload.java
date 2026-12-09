package org.robobo.bridge;
import java.nio.*;import org.lwjgl.opengl.*;
final class VolumeUpload {
 static WorldData.Snapshot last;
 static void mark(WorldData.Snapshot s,int x0,int y0,int z0,int x1,int y1,int z1){
  s.dirty[0]=Math.min(s.dirty[0],Math.max(0,x0-s.x));s.dirty[1]=Math.min(s.dirty[1],Math.max(0,y0-s.y));s.dirty[2]=Math.min(s.dirty[2],Math.max(0,z0-s.z));
  s.dirty[3]=Math.max(s.dirty[3],Math.min(127,x1-s.x));s.dirty[4]=Math.max(s.dirty[4],Math.min(127,y1-s.y));s.dirty[5]=Math.max(s.dirty[5],Math.min(127,z1-s.z));
 }
 static ByteBuffer pack(ByteBuffer source,int[] b){int w=b[3]-b[0]+1,h=b[4]-b[1]+1,d=b[5]-b[2]+1;ByteBuffer out=ByteBuffer.allocateDirect(w*h*d*4),view=source.duplicate();for(int z=b[2];z<=b[5];z++)for(int y=b[1];y<=b[4];y++){int at=((z*128+y)*128+b[0])*4;((Buffer)view).limit(view.capacity());((Buffer)view).position(at);((Buffer)view).limit(at+w*4);out.put(view);}((Buffer)out).flip();return out;}
 static void sub(WorldData.Snapshot s,ByteBuffer source){int[] b=s==last&&s.dirty[3]>=0?s.dirty:new int[]{0,0,0,127,127,127};int w=b[3]-b[0]+1,h=b[4]-b[1]+1,d=b[5]-b[2]+1;
  ByteBuffer data=w==128&&h==128&&d==128?source:pack(source,b);
  int[] names={GL11.GL_UNPACK_ROW_LENGTH,GL12.GL_UNPACK_IMAGE_HEIGHT,GL11.GL_UNPACK_SKIP_PIXELS,GL11.GL_UNPACK_SKIP_ROWS,GL12.GL_UNPACK_SKIP_IMAGES},old=new int[names.length];
  for(int i=0;i<names.length;i++){old[i]=GL11.glGetInteger(names[i]);GL11.glPixelStorei(names[i],0);}
  try{GL12.glTexSubImage3D(GL12.GL_TEXTURE_3D,0,b[0],b[1],b[2],w,h,d,GL11.GL_RGBA,GL11.GL_UNSIGNED_BYTE,data);}finally{for(int i=0;i<names.length;i++)GL11.glPixelStorei(names[i],old[i]);}
 }
 static void finish(WorldData.Snapshot s){last=s;s.dirty=new int[]{128,128,128,-1,-1,-1};}
}
