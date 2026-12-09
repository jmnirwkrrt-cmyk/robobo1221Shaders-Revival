package org.robobo.bridge;
import java.nio.*;
import java.util.*;
final class WorldData {
 static final int N=128;
 static final class Lamp {float x,y,z,r;float[] rgb;double distance;Lamp(float x,float y,float z,float r,float[] rgb){this.x=x;this.y=y;this.z=z;this.r=r;this.rgb=rgb;}}
 static final class Snapshot {int[] dirty={128,128,128,-1,-1,-1};int size=N;int x,y,z,loaded;ByteBuffer voxels;LightFlood flood;List<Lamp> lamps;long generation;}
 static Snapshot ready,building;
 static Object world,lastWorld;
 static boolean loggedSnapshot;static int cursor;static int slice;static long generation;
 static final Map<Object,float[]> colors=new IdentityHashMap<>();
 static final Map<Object,byte[]> materials=new IdentityHashMap<>();
 static final Set<Object> radioactiveStates=Collections.newSetFromMap(new IdentityHashMap<Object,Boolean>());
 static final Set<Object> airStates=Collections.newSetFromMap(new IdentityHashMap<Object,Boolean>());
 static final byte[] EMPTY={(byte)255,(byte)255,(byte)255,0},SOLID={0,0,0,(byte)255};
 static Object pos;
 static double cx,cy,cz;
 static void clear(){PriorityLight.clear();ScanAccess.current=null;nearestSnapshot=null;nearestCache=Collections.emptyList();ready=null;building=null;slice=0;world=null;lastWorld=null;resetClimate();}
 static boolean context()throws Exception{
  Object mc=Reflect.mc();world=Reflect.field(mc,"world|field_71441_e");
  Object camera=Reflect.call(mc,"getRenderViewEntity|func_175606_aa");
  if(world==null||camera==null){clear();return false;}
  cx=Reflect.num(Reflect.field(camera,"posX|field_70165_t"));cy=Reflect.num(Reflect.field(camera,"posY|field_70163_u"));cz=Reflect.num(Reflect.field(camera,"posZ|field_70161_v"));
  if(world!=lastWorld){PriorityLight.clear();nearestSnapshot=null;nearestCache=Collections.emptyList();ready=null;building=null;lastWorld=world;loggedSnapshot=false;resetClimate();}
  if(pos==null)pos=Reflect.cls("net.minecraft.util.math.BlockPos$MutableBlockPos").getConstructor().newInstance();
  return true;
 }
 static void tick()throws Exception{
  if(!context())return;
  if(!Config.lights){ready=null;PriorityLight.clear();return;}
  long deadline=System.nanoTime()+6000000L;
  if(PriorityLight.hasWork())return;
  if(building==null||Math.abs(cx-(building.x+64))>32||Math.abs(cy-(building.y+64))>32||Math.abs(cz-(building.z+64))>32){
   building=new Snapshot();building.x=(int)Math.floor(cx)-64;building.y=(int)Math.floor(cy)-64;building.z=(int)Math.floor(cz)-64;
   building.voxels=ByteBuffer.allocateDirect(N*N*N*4).order(ByteOrder.nativeOrder());building.lamps=new ArrayList<>();slice=0;cursor=0;
  }
  Object scanWorld=world;
  ScanAccess access=ScanAccess.forWorld(scanWorld,pos);
  access.beginSlice(building.x,building.z);
  int processed=0;
  while(cursor<N*N*N && processed++<24576){
   if((processed&63)==0 && System.nanoTime()>=deadline)break;
   int cell=cursor++,x=cell%N,y=(cell/N)%N;slice=cell/(N*N);
   int wx=building.x+x,wy=building.y+y,wz=building.z+slice,idx=((slice*N+y)*N+x)*4;
   try{
   access.position(wx,wy,wz);
   boolean loaded=wy>=0&&wy<=255&&access.loaded(wx,wz);
   if(!loaded){put(idx,SOLID);continue;}
   building.loaded++;
   Object state=access.state();
   if(airStates.contains(state)){put(idx,EMPTY);continue;}
   Object block=access.block(state);
   byte[] mat=materials.get(state);
   if(mat==null){
    String id=String.valueOf(Reflect.call(block,"getRegistryName"));
    if(id.equals("minecraft:air")){airStates.add(state);put(idx,EMPTY);continue;}
    boolean solid=(Boolean)Reflect.call(state,"isOpaqueCube|func_185914_p");
    mat=new byte[]{(byte)255,(byte)255,(byte)255,(byte)(solid?255:0)};
    if(id.equals("minecraft:stained_glass")||id.equals("minecraft:stained_glass_pane")){
     Map<?,?> props=(Map<?,?>)Reflect.call(state,"getProperties|func_177228_b");
     for(Object v:props.values())if(v.getClass().getName().endsWith("EnumDyeColor")){
      float[] rgb=(float[])Reflect.call(v,"getColorComponentValues|func_193349_f");
      for(int k=0;k<3;k++)mat[k]=(byte)Math.round(Math.max(0.02,Math.pow(rgb[k],2.2))*255);
     }
    }
    materials.put(state,mat);
    if(NuclearGlow.radioactive(block,state,id))radioactiveStates.add(state);
   }
   put(idx,mat);
   int light=access.light(state);
   if(light==0&&radioactiveStates.contains(state))building.lamps.add(new Lamp(wx+.5f,wy+.5f,wz+.5f,3,NuclearGlow.GREEN));
   if(light>0){float[] col=colors.get(state);if(col==null){String id=String.valueOf(Reflect.call(block,"getRegistryName"));col=LightPalette.color(id,String.valueOf(state));
    if(id.startsWith("biomesoplenty:") && (id.equals("biomesoplenty:blue_fire") || String.valueOf(state).contains("blue_fire")))col=new float[]{.08f,.3f,1};colors.put(state,col);}
    building.lamps.add(new Lamp(wx+0.5f,wy+0.5f,wz+0.5f,light+1,col));}
   }catch(Exception cellError){cellErrors++;Hooks.lastScanError="cell "+wx+","+wy+","+wz+": "+Hooks.describe(cellError);Hooks.warn("scan cell",cellError);put(idx,SOLID);}
  }
  if(cursor==N*N*N){
   slice=N;
   if(building.flood==null){NuclearGlow.append(building,world);building.flood=new LightFlood(building);}
   if(!building.flood.step(deadline))return;
   ((Buffer)building.voxels).position(0);building.generation=++generation;ready=building;building=null;if(!loggedSnapshot){loggedSnapshot=true;System.out.println("[RevivalBridge] first voxel snapshot ready; emitters="+ready.lamps.size());}if(Config.cfg!=null&&Config.cfg.hasChanged())try{Config.cfg.save();}catch(Exception configError){Hooks.warn("config save",configError);}}
 }
 static void put(int idx,byte[] m){for(int k=0;k<4;k++)building.voxels.put(idx+k,m[k]);}
 static Snapshot nearestSnapshot;
 static double nearestX,nearestY,nearestZ;
 static int nearestLimit;
 static List<Lamp> nearestCache=Collections.emptyList();
 static List<Lamp> nearest(){
  if(ready==null)return Collections.emptyList();
  int limit=Config.maxLights;
  if(ready==nearestSnapshot && cx==nearestX && cy==nearestY && cz==nearestZ && limit==nearestLimit)return nearestCache;
  // Stable insertion retains the old stable-sort order for equidistant lamps.
  List<Lamp> selected=new ArrayList<Lamp>(limit);
  for(Lamp l:ready.lamps){
   l.distance=(l.x-cx)*(l.x-cx)+(l.y-cy)*(l.y-cy)+(l.z-cz)*(l.z-cz);
   int i=selected.size();while(i>0 && l.distance<selected.get(i-1).distance)i--;
   if(i<limit){selected.add(i,l);if(selected.size()>limit)selected.remove(limit);}
  }
  nearestSnapshot=ready;nearestX=cx;nearestY=cy;nearestZ=cz;nearestLimit=limit;nearestCache=selected;return selected;
 }
 static float[] defaultColor(String id){
  if(id.equals("biomesoplenty:blue_fire")||id.equals("biomesoplenty:blue_fire_jar"))return new float[]{.08f,.3f,1};
  if(id.contains("redstone"))return new float[]{1,.045f,.02f};
  if(id.contains("sea_lantern")||id.contains("end_rod"))return new float[]{1,1,1};
  if(id.contains("portal"))return new float[]{.48f,.08f,1};
  if(id.contains("lava")||id.contains("fire"))return new float[]{1,.22f,.035f};
  if(id.contains("torch")||id.contains("glowstone")||id.contains("lit_pumpkin"))return new float[]{1,.55f,.19f};
  return new float[]{1,1,1};
 }
 static float atmosphereTop=456;static int cellErrors;static int dimension;static float humidity=.5f;static float density=1,localDensity=1,gravity=1,temperature=100;static boolean ar;
 static long climateTime;static boolean climateReady;
 static void resetClimate(){density=localDensity=gravity=1;temperature=100;humidity=.5f;ar=false;climateReady=false;climateTime=0;}
 static void atmosphere()throws Exception{
  if(!context())return;
  if(!Config.atmosphere){resetClimate();return;}
  // Dedicated position: climate sampling must never depend on the voxel scan cursor.
  Object climatePos=Reflect.cls("net.minecraft.util.math.BlockPos").getConstructor(int.class,int.class,int.class).newInstance((int)Math.floor(cx),(int)Math.floor(cy),(int)Math.floor(cz));
  Object provider=Reflect.field(world,"provider|field_73011_w");
  int newDimension=((Number)Reflect.call(provider,"getDimension")).intValue();
  float newHumidity=humidity,newDensity=1,newLocalDensity=1,newGravity=1,newTemperature=100;
  Object biome=Reflect.call(world,"getBiome|func_180494_b",climatePos);
  newHumidity=Math.max(0,Math.min(1,((Number)Reflect.call(biome,"getRainfall|func_76727_i")).floatValue()));
  if(Config.cfg!=null){double override=Config.cfg.get("humidityByDimension",String.valueOf(newDimension),-1.0,"-1=local biome rainfall, otherwise 0..1").getDouble();if(override>=0)newHumidity=(float)Math.min(1,override);}
  float[] foreign=SpaceCompat.climate(provider,world,newDimension,cx,cy,cz);
  Object properties=null;
  try{properties=Reflect.call(provider,"getDimensionProperties",climatePos);}catch(NoSuchMethodException absent){
   if(newDimension==0)try{properties=Reflect.field(Reflect.cls("zmaster587.advancedRocketry.dimension.DimensionManager"),"overworldProperties");}catch(ClassNotFoundException noAR){}
  }
  if(foreign==null&&properties==null&&climateReady&&ar)return; // transient AR property lookup: retain this world's last valid climate
  boolean newAR=properties!=null;
  if(newAR){
   newDensity=(float)(Reflect.num(Reflect.call(properties,"getAtmosphereDensity"))/100.0);
   newLocalDensity=(float)Reflect.num(Reflect.call(properties,"getAtmosphereDensityAtHeight",cy));
   try{newLocalDensity=(float)Reflect.num(Reflect.call(provider,"getAtmosphereDensityFromHeight",cy,climatePos));}catch(NoSuchMethodException absent){}
   try{newGravity=(float)Reflect.num(Reflect.call(properties,"getGravitationalMultiplier"));}catch(NoSuchMethodException absent){}
   try{newTemperature=(float)Reflect.num(Reflect.field(properties,"averageTemperature"));}catch(NoSuchFieldException absent){}
   if(provider.getClass().getName().endsWith("WorldProviderSpace")){newDensity=0;newLocalDensity=0;}
  }
  if(foreign!=null){newAR=true;newDensity=foreign[0];newLocalDensity=foreign[1];if(foreign[2]==0)newHumidity=0;}
  if(!Float.isFinite(newDensity)||!Float.isFinite(newLocalDensity)||!Float.isFinite(newHumidity))throw new IllegalStateException("non-finite climate data");
  long now=System.nanoTime();double dt=climateTime==0?0:Math.min(1,(now-climateTime)/1e9);
  float blend=climateReady?(float)(1-Math.exp(-dt/2.0)):1;
  float nextHumidity=humidity+(newHumidity-humidity)*blend;
  if(newAR&&(newDensity<=0||newLocalDensity<=0))nextHumidity=0;
  // Publish together only after all required reads succeeded. An exception retains the previous frame.
  dimension=newDimension;density=Math.max(0,newDensity);localDensity=Math.max(0,newLocalDensity);gravity=newGravity;temperature=newTemperature;humidity=nextHumidity;ar=newAR;climateReady=true;climateTime=now;
 }
}
