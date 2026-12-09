package org.robobo.bridge;
import java.lang.reflect.*;
import java.util.*;
final class Reflect {
 static final Map<String,Method> methods=new HashMap<>();
 static final Map<String,Field> fields=new HashMap<>();
 static Class<?> cls(String name) throws Exception { return Class.forName(name); }
 static Object call(Object obj,String names,Object...args) throws Exception {
  Class<?> c=obj instanceof Class?(Class<?>)obj:obj.getClass();
  String key=c.getName()+":"+names;
  for(Object a:args) key+=":"+(a==null?"null":a.getClass().getName());
  Method m=methods.get(key);
  if(m==null){outer:for(String n:names.split("\\|"))methodLoop:for(Method x:c.getMethods()){
   if(!x.getName().equals(n)||x.getParameterTypes().length!=args.length)continue;
   Class<?>[] types=x.getParameterTypes();
   for(int i=0;i<types.length;i++){Class<?> t=types[i];if(t.isPrimitive())t=box(t);if(args[i]!=null&&!t.isInstance(args[i]))continue methodLoop;}
   m=x;break outer;
  }
  if(m==null)throw new NoSuchMethodException(key);m.setAccessible(true);methods.put(key,m);}
  return m.invoke(obj instanceof Class?null:obj,args);
 }
 static Class<?> box(Class<?> c){if(c==int.class)return Integer.class;if(c==float.class)return Float.class;if(c==double.class)return Double.class;if(c==long.class)return Long.class;if(c==boolean.class)return Boolean.class;return c;}
 static Object field(Object obj,String names)throws Exception{
  Class<?> c=obj instanceof Class?(Class<?>)obj:obj.getClass();String key=c.getName()+":"+names;Field f=fields.get(key);
  if(f==null){outer:for(String n:names.split("\\|"))for(Class<?> t=c;t!=null;t=t.getSuperclass())try{f=t.getDeclaredField(n);break outer;}catch(NoSuchFieldException e){}
   if(f==null)throw new NoSuchFieldException(key);f.setAccessible(true);fields.put(key,f);}
  return f.get(obj instanceof Class?null:obj);
 }
 static double num(Object o){return ((Number)o).doubleValue();}
 static Object mc()throws Exception{return call(cls("net.minecraft.client.Minecraft"),"getMinecraft|func_71410_x");}
}
