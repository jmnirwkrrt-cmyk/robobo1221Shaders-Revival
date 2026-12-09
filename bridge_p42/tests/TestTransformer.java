package org.robobo.bridge;
import java.nio.file.*;import java.util.*;import java.util.jar.*;import java.io.*;
import org.objectweb.asm.*;import org.objectweb.asm.tree.*;import org.objectweb.asm.tree.analysis.*;
public final class TestTransformer {
 static int hooks(ClassNode c,String method){int n=0;for(Object o:c.methods)for(AbstractInsnNode a:((MethodNode)o).instructions.toArray())if(a instanceof MethodInsnNode&&((MethodInsnNode)a).owner.equals(Transformer.H)&&((MethodInsnNode)a).name.equals(method))n++;return n;}
 static ClassNode verify(byte[] bytes)throws Exception{ClassNode c=new ClassNode();new ClassReader(bytes).accept(c,0);for(Object o:c.methods){MethodNode m=(MethodNode)o;new Analyzer(new BasicVerifier()).analyze(c.name,m);}return c;}
 public static void main(String[] args)throws Exception {
  Transformer t=new Transformer();int total=0;
  for(String name:new String[]{"net.minecraft.world.World","net.minecraft.client.multiplayer.WorldClient"})for(String method:new String[]{"notifyBlockUpdate","func_184138_a"}){
   ClassWriter fw=new ClassWriter(0);fw.visit(Opcodes.V1_8,Opcodes.ACC_PUBLIC,name.replace('.','/'),null,"java/lang/Object",null);
   MethodVisitor fm=fw.visitMethod(Opcodes.ACC_PUBLIC,method,"(Lnet/minecraft/util/math/BlockPos;Lnet/minecraft/block/state/IBlockState;Lnet/minecraft/block/state/IBlockState;I)V",null,null);fm.visitCode();fm.visitInsn(Opcodes.RETURN);fm.visitMaxs(0,5);fm.visitEnd();fw.visitEnd();
   byte[] changed=t.transform(name,name,fw.toByteArray());ClassNode node=verify(changed);if(hooks(node,"blockChanged")!=1)throw new AssertionError("Missing block update hook "+name+method);
   if(!Arrays.equals(changed,t.transform(name,name,changed)))throw new AssertionError("Duplicate block update hook");
  }

  for(String name:new String[]{"micdoodle8.mods.galacticraft.core.client.SkyProviderMoon","micdoodle8.mods.galacticraft.planets.mars.client.SkyProviderMars","cr0s.warpdrive.render.RenderSpaceSky"}){
   ClassWriter fw=new ClassWriter(0);fw.visit(Opcodes.V1_8,Opcodes.ACC_PUBLIC,name.replace('.','/'),null,"java/lang/Object",null);
   MethodVisitor fm=fw.visitMethod(Opcodes.ACC_PUBLIC,"render","(FLnet/minecraft/client/multiplayer/WorldClient;Lnet/minecraft/client/Minecraft;)V",null,null);fm.visitCode();fm.visitInsn(Opcodes.RETURN);fm.visitMaxs(0,4);fm.visitEnd();fw.visitEnd();
   byte[] b=t.transform(name,name,fw.toByteArray());ClassNode f=verify(b);
   if(hooks(f,"beginForeignSky")!=1||hooks(f,"endARSky")!=1)throw new AssertionError(name);
   if(!Arrays.equals(b,t.transform(name,name,b)))throw new AssertionError("foreign hooks duplicated");
  }

  try(JarFile j=new JarFile(args[0])){for(Enumeration<JarEntry> es=j.entries();es.hasMoreElements();){JarEntry e=es.nextElement();if(!e.getName().startsWith("zmaster587/advancedRocketry/client/render/planet/Render")||!e.getName().endsWith(".class"))continue;
   byte[] in=read(j.getInputStream(e));String name=e.getName().replace('/','.').replace(".class","");ClassNode c=verify(t.transform(name,name,in));int n=hooks(c,"drawSky");System.out.println(name+": capture="+n+", clear="+hooks(c,"clearSky"));total+=n;}}
  if(total<20)throw new AssertionError("Missing AR sky hooks "+total);
  ClassWriter w=new ClassWriter(0);w.visit(Opcodes.V1_8,Opcodes.ACC_PUBLIC,"net/optifine/shaders/Shaders",null,"java/lang/Object",null);
  for(String n:new String[]{"beginRender","useProgram","uninit","drawComposite"}){MethodVisitor m=w.visitMethod(Opcodes.ACC_PUBLIC|Opcodes.ACC_STATIC,n,"()V",null,null);m.visitCode();m.visitInsn(Opcodes.RETURN);m.visitMaxs(0,0);m.visitEnd();}w.visitEnd();
  ClassNode c=verify(t.transform("net.optifine.shaders.Shaders","net.optifine.shaders.Shaders",w.toByteArray()));
  if(hooks(c,"beginFrame")!=1||hooks(c,"upload")!=1||hooks(c,"reset")!=1||hooks(c,"beforeComposite")!=1)throw new AssertionError("OptiFine seams");
  if(args.length>1)try(JarFile j=new JarFile(args[1])){
   for(String path:new String[]{"net/optifine/shaders/Shaders.class","optifine/OptiFineClassTransformer.class"}){
    byte[] original=read(j.getInputStream(j.getJarEntry(path)));String name=path.replace('/','.').replace(".class","");
    byte[] changed=t.transform(name,name,original);ClassNode actual=verify(changed);
    if(path.contains("/Shaders")){
     if(hooks(actual,"clockAngle")!=1)throw new AssertionError("Clock shadow hook missing");
     if(hooks(actual,"upload")==0||hooks(actual,"beforeComposite")==0)throw new AssertionError("Real G5 hooks missing");
     if(!Arrays.equals(changed,t.transform(name,name,changed)))throw new AssertionError("Non-idempotent G5 transform");
    }
    System.out.println("Verified real G5: "+path);
   }
  }
  System.out.println("PASS: actual AR bytecode verifier; OptiFine synthetic seams (not a game launch)");
 }
 static byte[] read(InputStream i)throws Exception{try(InputStream in=i;ByteArrayOutputStream b=new ByteArrayOutputStream()){byte[] x=new byte[8192];int n;while((n=in.read(x))>0)b.write(x,0,n);return b.toByteArray();}}
}
