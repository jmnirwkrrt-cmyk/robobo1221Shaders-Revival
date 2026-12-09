package org.robobo.bridge;
import java.lang.reflect.*;
import java.util.*;
// Resolve scan hot-path methods once, without per-cell string lookup keys.
final class ScanAccess {
 static ScanAccess current;
 final byte[] loadedChunks=new byte[81];int chunkX,chunkZ;
 void beginSlice(int x,int z){chunkX=x>>4;chunkZ=z>>4;Arrays.fill(loadedChunks,(byte)0);}
 boolean loaded(int x,int z)throws Exception{int i=((z>>4)-chunkZ)*9+(x>>4)-chunkX;
  if(i<0||i>=81)return loaded();
  if(loadedChunks[i]==0)loadedChunks[i]=(byte)(loaded()?1:2);
  return loadedChunks[i]==1;
 }
 final Object world,pos;
 final Method setPos,isLoaded,getState;
 final Map<Class<?>,Method> blocks=new HashMap<Class<?>,Method>();
 Class<?> lastState;Method lastBlock;
 Class<?> lightClass;Method lightMethod,lightFallback;
 int light(Object state)throws Exception{
  if(lightClass!=state.getClass()){
   lightClass=state.getClass();lightMethod=null;lightFallback=null;
   try{lightMethod=find(state,"getLightValue",2);}catch(NoSuchMethodException e){}
   try{lightFallback=find(state,"getLightValue|func_185906_d",0);}catch(NoSuchMethodException e){}
  }
  if(lightMethod!=null)try{return ((Number)lightMethod.invoke(state,world,pos)).intValue();}catch(Exception e){if(lightFallback==null)throw e;}
  if(lightFallback!=null)return ((Number)lightFallback.invoke(state)).intValue();
  throw new NoSuchMethodException("state light value");
 }
 ScanAccess(Object w,Object p)throws Exception{world=w;pos=p;setPos=find(p,"setPos|func_181079_c",3);isLoaded=find(w,"isBlockLoaded|func_175667_e",1);getState=find(w,"getBlockState|func_180495_p",1);}
 static ScanAccess forWorld(Object w,Object p)throws Exception{if(current==null||current.world!=w||current.pos!=p)current=new ScanAccess(w,p);return current;}
 static Method find(Object o,String names,int count)throws Exception{
  for(String name:names.split("\\|"))for(Method m:o.getClass().getMethods())if(m.getName().equals(name)&&m.getParameterTypes().length==count){
   // MutableBlockPos has both double and int overloads; choose the integer one.
   if(count==3&&m.getParameterTypes()[0]!=int.class)continue;
   m.setAccessible(true);return m;
  }
  throw new NoSuchMethodException(names);
 }
 void position(int x,int y,int z)throws Exception{setPos.invoke(pos,x,y,z);}
 boolean loaded()throws Exception{return (Boolean)isLoaded.invoke(world,pos);}
 Object state()throws Exception{return getState.invoke(world,pos);}
 Object block(Object state)throws Exception{
  Class<?> c=state.getClass();if(c!=lastState){lastBlock=blocks.get(c);if(lastBlock==null){lastBlock=find(state,"getBlock|func_177230_c",0);blocks.put(c,lastBlock);}lastState=c;}
  return lastBlock.invoke(state);
 }
}
