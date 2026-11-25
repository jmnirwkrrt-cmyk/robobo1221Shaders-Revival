package org.robobo.bridge;
import java.nio.*;
// Minecraft-like six-neighbour propagation of coloured block light, not ray GI.
final class LightFlood {
 final ByteBuffer rgb=ByteBuffer.allocateDirect(WorldData.N*WorldData.N*WorldData.N*4);
 final WorldData.Snapshot snapshot;
 int[] queue=new int[65536];int head,tail,seedIndex;boolean seeded;
 LightFlood(WorldData.Snapshot s){snapshot=s;}
 void push(int v){if(tail==queue.length){if(head>0){System.arraycopy(queue,head,queue,0,tail-head);tail-=head;head=0;}else{int[] q=new int[queue.length*2];System.arraycopy(queue,0,q,0,tail);queue=q;}}queue[tail++]=v;}
 boolean step(long deadline){
  final int n=WorldData.N;
  if(!seeded){while(seedIndex<snapshot.lamps.size()){if((seedIndex&255)==0&&System.nanoTime()>=deadline)return false;WorldData.Lamp l=snapshot.lamps.get(seedIndex++);int x=(int)Math.floor(l.x)-snapshot.x,y=(int)Math.floor(l.y)-snapshot.y,z=(int)Math.floor(l.z)-snapshot.z;int cell=(z*n+y)*n+x;for(int k=0;k<3;k++)rgb.put(cell*4+k,(byte)Math.max(0,Math.min(255,Math.round((l.r-1)*17*l.rgb[k]))));push(cell);}seeded=true;}
  int iter=0;
  while(head<tail){
   if((iter++&255)==0&&System.nanoTime()>=deadline)return false;
   int cell=queue[head++],x=cell%n,y=(cell/n)%n,z=cell/(n*n);
   if(x>0)spread(cell,cell-1);if(x+1<n)spread(cell,cell+1);
   if(y>0)spread(cell,cell-n);if(y+1<n)spread(cell,cell+n);
   if(z>0)spread(cell,cell-n*n);if(z+1<n)spread(cell,cell+n*n);
  }
  queue=new int[0];return true;
 }
 void spread(int a,int b){int i=b*4;if((snapshot.voxels.get(i+3)&255)>127)return;boolean changed=false;
  for(int k=0;k<3;k++){int value=Math.max(0,(rgb.get(a*4+k)&255)-17)*(snapshot.voxels.get(i+k)&255)/255;if(value>(rgb.get(i+k)&255)){rgb.put(i+k,(byte)value);changed=true;}}
  if(changed)push(b);
 }
}
