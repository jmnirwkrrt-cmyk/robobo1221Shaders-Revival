package org.robobo.bridge;
import net.minecraft.launchwrapper.IClassTransformer;
import org.objectweb.asm.*;
import org.objectweb.asm.tree.*;
public final class Transformer implements IClassTransformer, Opcodes {
 public static byte[] afterOptifine(String n,String t,byte[] b){return new Transformer().transform(n,t,b);}
 static final String H="org/robobo/bridge/Hooks";
 public byte[] transform(String n,String tn,byte[] bytes){
  if(bytes==null)return null;
  boolean of=tn.equals("net.optifine.shaders.Shaders")||tn.equals("shadersmod.client.Shaders");
  boolean ar=tn.startsWith("zmaster587.advancedRocketry.client.render.planet.Render");
  boolean oft=tn.equals("optifine.OptiFineClassTransformer");
  boolean updates=tn.equals("net.minecraft.world.World")||tn.equals("net.minecraft.client.multiplayer.WorldClient");
  boolean foreign=SpaceCompat.renderer(tn);
  if(!of&&!ar&&!oft&&!foreign&&!updates)return bytes;
  try {
   ClassNode c=new ClassNode();new ClassReader(bytes).accept(c,0);int count=0;
   for(Object o:c.methods)for(AbstractInsnNode a:((MethodNode)o).instructions.toArray())if(a instanceof MethodInsnNode && ((MethodInsnNode)a).owner.equals(H))return bytes;
   for(Object method:c.methods){ MethodNode m=(MethodNode)method;
    if(updates && (m.name.equals("notifyBlockUpdate")||m.name.equals("func_184138_a")) && m.desc.endsWith("I)V")){
     for(AbstractInsnNode exit:m.instructions.toArray())if(exit.getOpcode()==RETURN){InsnList l=new InsnList();l.add(new VarInsnNode(ALOAD,0));l.add(new VarInsnNode(ALOAD,1));l.add(new MethodInsnNode(INVOKESTATIC,H,"blockChanged","(Ljava/lang/Object;Ljava/lang/Object;)V",false));m.instructions.insertBefore(exit,l);count++;}
    }
    if(foreign && m.name.equals("render") && m.desc.startsWith("(F")){
     m.instructions.insert(new MethodInsnNode(INVOKESTATIC,H,"beginForeignSky","()V",false));
     for(AbstractInsnNode exit:m.instructions.toArray())if(exit.getOpcode()==RETURN)m.instructions.insertBefore(exit,new MethodInsnNode(INVOKESTATIC,H,"endARSky","()V",false));
     count+=2;
    }
    if(of&&m.name.equals("setCameraShadow"))for(AbstractInsnNode a:m.instructions.toArray())if(a instanceof MethodInsnNode){
     MethodInsnNode call=(MethodInsnNode)a;
     if(call.getOpcode()==INVOKEVIRTUAL && call.desc.equals("(F)F") && (call.name.equals("c")||call.name.equals("getCelestialAngle")||call.name.equals("func_72826_c"))){
      m.instructions.set(call,new MethodInsnNode(INVOKESTATIC,H,"clockAngle","(Ljava/lang/Object;F)F",false));count++;
     }
    }
    if(of&&m.name.equals("useProgram"))for(AbstractInsnNode i:m.instructions.toArray())if(i.getOpcode()==RETURN){m.instructions.insertBefore(i,new MethodInsnNode(INVOKESTATIC,H,"upload","()V",false));count++;}
    if(oft&&m.name.equals("transform"))for(AbstractInsnNode i:m.instructions.toArray())if(i.getOpcode()==ARETURN){
     int temp=m.maxLocals++;InsnList l=new InsnList();l.add(new VarInsnNode(ASTORE,temp));l.add(new VarInsnNode(ALOAD,1));l.add(new VarInsnNode(ALOAD,2));l.add(new VarInsnNode(ALOAD,temp));l.add(new MethodInsnNode(INVOKESTATIC,"org/robobo/bridge/Transformer","afterOptifine","(Ljava/lang/String;Ljava/lang/String;[B)[B",false));m.instructions.insertBefore(i,l);count++;
    }
    if(of&&m.name.equals("drawComposite")){m.instructions.insert(new MethodInsnNode(INVOKESTATIC,H,"beforeComposite","()V",false));count++;}
    if(of&&m.name.equals("beginRender")){m.instructions.insert(new MethodInsnNode(INVOKESTATIC,H,"beginFrame","()V",false));count++;}
    if(of&&m.name.equals("uninit")){m.instructions.insert(new MethodInsnNode(INVOKESTATIC,H,"reset","()V",false));count++;}
    if(ar){
     if(m.name.equals("render") && m.desc.startsWith("(F")){
      m.instructions.insert(new MethodInsnNode(INVOKESTATIC,H,"beginARSky","()V",false));
      for(AbstractInsnNode exit:m.instructions.toArray())if(exit.getOpcode()==RETURN)
       m.instructions.insertBefore(exit,new MethodInsnNode(INVOKESTATIC,H,"endARSky","()V",false));
     }
     if(m.name.equals("drawStar")&&m.desc.contains("StellarBody")){
      InsnList l=new InsnList();l.add(new VarInsnNode(ALOAD,2));l.add(new VarInsnNode(ILOAD,4));l.add(new MethodInsnNode(INVOKESTATIC,H,"beginStar","(Ljava/lang/Object;I)V",false));m.instructions.insert(l);
      for(AbstractInsnNode a:m.instructions.toArray())if(a.getOpcode()==RETURN)m.instructions.insertBefore(a,new MethodInsnNode(INVOKESTATIC,H,"endBody","()V",false));
     }
     if(m.name.equals("renderPlanet2")&&m.desc.contains("DimensionProperties")){
      m.instructions.insert(new MethodInsnNode(INVOKESTATIC,H,"beginPlanet","()V",false));
      for(AbstractInsnNode a:m.instructions.toArray())if(a.getOpcode()==RETURN)m.instructions.insertBefore(a,new MethodInsnNode(INVOKESTATIC,H,"endBody","()V",false));
     }
     // Restrict capture to celestial geometry; atmospheric domes remain AR-owned.
     boolean celestial=m.name.equals("render")||m.name.contains("Planet")||m.name.equals("drawStar")||m.name.equals("renderStar")||m.name.equals("renderSphere")||m.name.equals("renderplanetbelow");
     for(AbstractInsnNode i:m.instructions.toArray())if(i instanceof MethodInsnNode){MethodInsnNode a=(MethodInsnNode)i;
      if(m.name.equals("render")&&a.name.equals("glCallList")&&a.desc.equals("(I)V")){
       InsnList l=new InsnList();l.add(new VarInsnNode(ALOAD,0));l.add(new InsnNode(SWAP));m.instructions.insertBefore(a,l);m.instructions.set(a,new MethodInsnNode(INVOKESTATIC,H,"skyList","(Ljava/lang/Object;I)V",false));count++;
      }else if(celestial&&(a.name.equals("draw")||a.name.equals("func_78381_a"))&&a.desc.equals("()V")&&a.getOpcode()==INVOKEVIRTUAL){
       m.instructions.set(a,new MethodInsnNode(INVOKESTATIC,H,m.name.equals("renderSphere")?"drawBody":"drawSky","(Ljava/lang/Object;)V",false));count++;
      }else if((a.name.equals("glClear")||a.name.equals("clear")||a.name.equals("func_179086_m"))&&a.desc.equals("(I)V")){
       m.instructions.set(a,new MethodInsnNode(INVOKESTATIC,H,"clearSky","(I)V",false));count++;
      }
     }
    }
   }
   if(count==0)return bytes;
   ClassWriter w=new ClassWriter(ClassWriter.COMPUTE_MAXS);c.accept(w);
   System.out.println("[RevivalBridge] hooks="+count+" in "+tn);return w.toByteArray();
  }catch(Throwable e){System.err.println("[RevivalBridge] transformer failed: "+tn);e.printStackTrace();return bytes;}
 }
}
