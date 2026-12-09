import java.util.*;import java.util.jar.*;import java.nio.file.*;import org.objectweb.asm.*;import org.objectweb.asm.tree.*;import org.objectweb.asm.tree.analysis.*;
public class VerifyTargets {
 static ClassNode read(JarFile j,String n)throws Exception{ClassNode c=new ClassNode();new ClassReader(j.getInputStream(j.getJarEntry(n+".class"))).accept(c,0);return c;}
 static void target(JarFile j,String c,String m,String desc)throws Exception{ClassNode n=read(j,c);for(MethodNode method:n.methods)if(method.name.equals(m)&&(desc==null||method.desc.equals(desc))){System.out.println("PASS target "+c+"."+m+method.desc);return;}throw new AssertionError(c+"."+m);}
 public static void main(String[] args)throws Exception{
  try(JarFile i=new JarFile("modern/deps/iris.jar");JarFile a=new JarFile("modern/deps/ad-astra.jar");JarFile b=new JarFile("modern/robobo-revival-iris-1.20.1-P1.jar")){
   target(i,"net/irisshaders/iris/uniforms/CommonUniforms","addNonDynamicUniforms","(Lnet/irisshaders/iris/gl/uniform/UniformHolder;Lnet/irisshaders/iris/shaderpack/IdMap;Lnet/irisshaders/iris/shaderpack/properties/PackDirectives;Lnet/irisshaders/iris/uniforms/FrameUpdateNotifier;)V");
   target(i,"net/irisshaders/iris/gl/program/ProgramSamplers$Builder","build","()Lnet/irisshaders/iris/gl/program/ProgramSamplers;");
   target(i,"net/irisshaders/iris/uniforms/CameraUniforms$CameraPositionTracker","getCurrentCameraPosition","()Lorg/joml/Vector3d;");
   target(i,"net/irisshaders/iris/pipeline/programs/ExtendedShader","method_34586","()V");
   target(a,"earth/terrarium/adastra/client/dimension/ModSkyRenderer","render","(Lnet/minecraft/class_638;FLnet/minecraft/class_4587;Lnet/minecraft/class_4184;Lorg/joml/Matrix4f;ZLjava/lang/Runnable;)V");
   for(String method:new String[]{"isSpace","oxygen","gravity","temperature"})target(a,"earth/terrarium/adastra/api/planets/Planet",method,null);
   int count=0;for(var es=b.entries();es.hasMoreElements();){var e=es.nextElement();if(!e.getName().endsWith(".class"))continue;ClassNode n=read(b,e.getName().replace(".class",""));for(MethodNode m:n.methods){new Analyzer<BasicValue>(new BasicVerifier()).analyze(n.name,m);count++;}}
   System.out.println("PASS bridge bytecode methods="+count+"; target checks are not a Mixin runtime or Minecraft playtest");
  }
 }
}
