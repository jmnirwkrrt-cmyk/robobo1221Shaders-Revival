package org.robobo.bridge;
import java.nio.*;import java.util.*;import java.lang.reflect.*;
final class WorldData {
 static final int N=128;
 static final class Lamp {float x,y,z,r;float[] rgb;double distance;Lamp(float x,float y,float z,float r,float[] rgb){this.x=x;this.y=y;this.z=z;this.r=r;this.rgb=rgb;}}
 static final class Snapshot {int[] dirty={128,128,128,-1,-1,-1};int size=N;int x,y,z;ByteBuffer voxels;LightFlood flood;List<Lamp> lamps=new ArrayList<>();long generation;}
 static Snapshot ready,building;static Object world,pos;static int cursor;static long generation;static double cx,cy,cz;
 static Method stateAt,move,loaded;static int bottom,top;
 static final class Material {int light;byte[] rgba;float[] color;}
 static final Map<Object,Material> states=new IdentityHashMap<>();
 static void reset(){PriorityLight.clear();world=null;ready=building=null;states.clear();NativeSky.ready=false;}
 static Material material(Object state)throws Exception{
  Material m=states.get(state);if(m!=null)return m;m=new Material();
  String s=state.toString().toLowerCase(Locale.ROOT);
  m.light=((Number)Reflect.call(state,"method_26213")).intValue();
  boolean opaque=(Boolean)Reflect.call(state,"method_26225");
  m.rgba=new byte[]{(byte)255,(byte)255,(byte)255,(byte)(opaque?255:0)};
  if(s.contains("stained_glass")){
   String[] names={"white","orange","magenta","light_blue","yellow","lime","pink","gray","light_gray","cyan","purple","blue","brown","green","red","black"};
   int[] colors={0xF9FFFE,0xF9801D,0xC74EBD,0x3AB3DA,0xFED83D,0x80C71F,0xF38BAA,0x474F52,0x9D9D97,0x169C9C,0x8932B8,0x3C44AA,0x835432,0x5E7C16,0xB02E26,0x1D1D21};
   for(int i=0;i<names.length;i++)if(s.contains(":"+names[i]+"_stained_glass"))for(int k=0;k<3;k++)m.rgba[k]=(byte)Math.round(Math.max(.02,Math.pow(((colors[i]>>(16-8*k))&255)/255.0,2.2))*255);
  }
  m.color=new float[]{1,1,1};
  if(s.contains("soul_"))m.color=new float[]{.08f,.3f,1};
  else if(s.contains("redstone"))m.color=new float[]{1,.045f,.02f};
  else if(s.contains("torch"))m.color=new float[]{1,.43f,.12f};
  else if(s.contains("glowshroom")||s.contains("mushroom"))m.color=new float[]{.12f,.55f,.42f};
  else if(s.contains("lava")||s.contains("fire"))m.color=new float[]{1,.22f,.035f};
  else if(s.contains("glowstone")||s.contains("lantern" )&&!s.contains("sea_lantern"))m.color=new float[]{1,.65f,.3f};
  states.put(state,m);return m;
 }
 static void tick()throws Exception{
  Object mc=Reflect.call(Reflect.cls("net.minecraft.class_310"),"method_1551"),w=Reflect.field(mc,"field_1687");
  if(w==null){reset();return;}
  Object camera=Reflect.call(mc,"method_1560");if(camera==null)return;
  cx=Reflect.num(Reflect.call(camera,"method_23317"));cy=Reflect.num(Reflect.call(camera,"method_23318"));cz=Reflect.num(Reflect.call(camera,"method_23321"));
  if(w!=world){reset();world=w;Class<?> bp=Reflect.cls("net.minecraft.class_2338");pos=Reflect.cls("net.minecraft.class_2338$class_2339").getConstructor().newInstance();move=pos.getClass().getMethod("method_10103",int.class,int.class,int.class);stateAt=w.getClass().getMethod("method_8320",bp);loaded=w.getClass().getMethod("method_8393",int.class,int.class);bottom=((Number)Reflect.call(w,"method_31607")).intValue();top=((Number)Reflect.call(w,"method_31600")).intValue();}
  Climate.read(world);
  if(PriorityLight.hasWork())return;
  if(building==null||Math.abs(cx-building.x-64)>32||Math.abs(cy-building.y-64)>32||Math.abs(cz-building.z-64)>32){building=new Snapshot();building.x=(int)Math.floor(cx)-64;building.y=(int)Math.floor(cy)-64;building.z=(int)Math.floor(cz)-64;building.voxels=ByteBuffer.allocateDirect(N*N*N*4);cursor=0;}
  byte[] chunks=new byte[81];int bx=building.x>>4,bz=building.z>>4;
  long deadline=System.nanoTime()+6000000L;int count=0;
  while(cursor<N*N*N && count++<24576){if((count&63)==0&&System.nanoTime()>deadline)break;
   int cell=cursor++,x=building.x+cell%N,y=building.y+(cell/N)%N,z=building.z+cell/(N*N),i=cell*4;
   if(y<bottom||y>=top){building.voxels.put(i+3,(byte)255);continue;}
   int ch=((z>>4)-bz)*9+(x>>4)-bx;if(chunks[ch]==0)chunks[ch]=(byte)((Boolean)loaded.invoke(w,x>>4,z>>4)?1:2);
   if(chunks[ch]==2){building.voxels.put(i+3,(byte)255);continue;}
   move.invoke(pos,x,y,z);Material m=material(stateAt.invoke(w,pos));for(int k=0;k<4;k++)building.voxels.put(i+k,m.rgba[k]);
   if(m.light>0)building.lamps.add(new Lamp(x+.5f,y+.5f,z+.5f,m.light+1,m.color));
  }
  if(cursor==N*N*N){if(building.flood==null)building.flood=new LightFlood(building);if(building.flood.step(deadline)){building.generation=++generation;ready=building;building=null;Textures.upload(ready);}}
 }
 static List<Lamp> nearest(){if(ready==null)return Collections.emptyList();List<Lamp> out=new ArrayList<>();for(Lamp l:ready.lamps){l.distance=(l.x-cx)*(l.x-cx)+(l.y-cy)*(l.y-cy)+(l.z-cz)*(l.z-cz);int i=out.size();while(i>0&&l.distance<out.get(i-1).distance)i--;if(i<16){out.add(i,l);if(out.size()>16)out.remove(16);}}return out;}
}
