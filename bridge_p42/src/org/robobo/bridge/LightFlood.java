package org.robobo.bridge;
import java.nio.*;
// Minecraft-like six-neighbour propagation of coloured block light, not ray GI.
final class LightFlood {
 final ByteBuffer rgb;
 final WorldData.Snapshot snapshot;
 final java.util.BitSet queued;
 int[] queue=new int[65536];int head,tail,seedIndex;boolean seeded;
 LightFlood(WorldData.Snapshot s){this(s,null);}
 LightFlood(WorldData.Snapshot s,ByteBuffer reuse){snapshot=s;int bytes=s.size*s.size*s.size*4;rgb=reuse==null?ByteBuffer.allocateDirect(bytes):reuse;queued=new java.util.BitSet(bytes/4);if(reuse!=null)for(int i=0;i<bytes;i+=8)rgb.putLong(i,0L);}
 void push(int v){if(queued.get(v))return;queued.set(v);if(tail==queue.length){if(head>0){System.arraycopy(queue,head,queue,0,tail-head);tail-=head;head=0;}else{int[] q=new int[queue.length*2];System.arraycopy(queue,0,q,0,tail);queue=q;}}queue[tail++]=v;}
 boolean step(long deadline){
  final int n=snapshot.size;
  if(!seeded){while(seedIndex<snapshot.lamps.size()){if((seedIndex&255)==0&&System.nanoTime()>=deadline)return false;WorldData.Lamp l=snapshot.lamps.get(seedIndex++);int x=(int)Math.floor(l.x)-snapshot.x,y=(int)Math.floor(l.y)-snapshot.y,z=(int)Math.floor(l.z)-snapshot.z;int cell=(z*n+y)*n+x;for(int k=0;k<3;k++)rgb.put(cell*4+k,(byte)Math.max(rgb.get(cell*4+k)&255,Math.max(0,Math.min(255,Math.round((l.r-1)*17*l.rgb[k])))));rgb.put(cell*4+3,(byte)Math.max(rgb.get(cell*4+3)&255,Math.min(15,Math.round(l.r-1))));push(cell);}seeded=true;}
  int iter=0;
  while(head<tail){
   if((iter++&255)==0&&System.nanoTime()>=deadline)return false;
   int cell=queue[head++],x=cell%n,y=(cell/n)%n,z=cell/(n*n);queued.clear(cell);
   if(x>0)spread(cell,cell-1);if(x+1<n)spread(cell,cell+1);
   if(y>0)spread(cell,cell-n);if(y+1<n)spread(cell,cell+n);
   if(z>0)spread(cell,cell-n*n);if(z+1<n)spread(cell,cell+n*n);
  }
  queue=new int[0];return true;
 }
 void spread(int a,int b){int i=b*4,from=a*4,level=rgb.get(from+3)&255;
  if(level<=1||(snapshot.voxels.get(i+3)&255)>127)return;
  int next=level-1;boolean changed=false;
  // Shared attenuation preserves the source hue instead of clipping blue/green first.
  for(int k=0;k<3;k++){int value=Math.round((rgb.get(from+k)&255)*(float)next/level)*(snapshot.voxels.get(i+k)&255)/255;
   if(value>(rgb.get(i+k)&255)){rgb.put(i+k,(byte)value);changed=true;}}
  if(next>(rgb.get(i+3)&255)){rgb.put(i+3,(byte)next);changed=true;}
  if(changed)push(b);
 }
}
