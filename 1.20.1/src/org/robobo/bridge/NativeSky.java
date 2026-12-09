package org.robobo.bridge;
import org.lwjgl.opengl.*;import org.lwjgl.BufferUtils;import java.nio.*;
public final class NativeSky {
 static int fbo,texture,depth,width,height,oldFbo;static IntBuffer viewport=BufferUtils.createIntBuffer(4);static boolean active,ready;
 public static int texture(){if(texture==0){texture=GL11.glGenTextures();int old=GL11.glGetInteger(GL11.GL_TEXTURE_BINDING_2D);GL11.glBindTexture(GL11.GL_TEXTURE_2D,texture);GL11.glTexParameteri(GL11.GL_TEXTURE_2D,GL11.GL_TEXTURE_MIN_FILTER,GL11.GL_LINEAR);GL11.glTexParameteri(GL11.GL_TEXTURE_2D,GL11.GL_TEXTURE_MAG_FILTER,GL11.GL_LINEAR);GL11.glTexParameteri(GL11.GL_TEXTURE_2D,GL11.GL_TEXTURE_WRAP_S,GL12.GL_CLAMP_TO_EDGE);GL11.glTexParameteri(GL11.GL_TEXTURE_2D,GL11.GL_TEXTURE_WRAP_T,GL12.GL_CLAMP_TO_EDGE);GL11.glTexImage2D(GL11.GL_TEXTURE_2D,0,GL30.GL_RGBA16F,1,1,0,GL11.GL_RGBA,GL11.GL_FLOAT,(ByteBuffer)null);GL11.glBindTexture(GL11.GL_TEXTURE_2D,old);}return texture;}
 public static boolean start(){if(!ModernBridge.active())return false;if(Climate.valid&&Climate.air>=.3f){ready=false;return true;}
  oldFbo=GL11.glGetInteger(GL30.GL_DRAW_FRAMEBUFFER_BINDING);viewport.clear();GL11.glGetIntegerv(GL11.GL_VIEWPORT,viewport);int w=viewport.get(2),h=viewport.get(3),oldTex=GL11.glGetInteger(GL11.GL_TEXTURE_BINDING_2D),oldDepth=GL11.glGetInteger(GL30.GL_RENDERBUFFER_BINDING);
  try{if(fbo==0)fbo=GL30.glGenFramebuffers();GL30.glBindFramebuffer(GL30.GL_DRAW_FRAMEBUFFER,fbo);
   if(width!=w||height!=h){GL11.glBindTexture(GL11.GL_TEXTURE_2D,texture());GL11.glTexImage2D(GL11.GL_TEXTURE_2D,0,GL30.GL_RGBA16F,w,h,0,GL11.GL_RGBA,GL11.GL_FLOAT,(ByteBuffer)null);GL30.glFramebufferTexture2D(GL30.GL_DRAW_FRAMEBUFFER,GL30.GL_COLOR_ATTACHMENT0,GL11.GL_TEXTURE_2D,texture,0);if(depth==0)depth=GL30.glGenRenderbuffers();GL30.glBindRenderbuffer(GL30.GL_RENDERBUFFER,depth);GL30.glRenderbufferStorage(GL30.GL_RENDERBUFFER,GL14.GL_DEPTH_COMPONENT24,w,h);GL30.glFramebufferRenderbuffer(GL30.GL_DRAW_FRAMEBUFFER,GL30.GL_DEPTH_ATTACHMENT,GL30.GL_RENDERBUFFER,depth);width=w;height=h;}
   GL11.glDrawBuffer(GL30.GL_COLOR_ATTACHMENT0);if(GL30.glCheckFramebufferStatus(GL30.GL_DRAW_FRAMEBUFFER)!=GL30.GL_FRAMEBUFFER_COMPLETE)throw new IllegalStateException("Sky framebuffer incomplete");
   // glClearBuffer respects masks/scissor: preserve and temporarily enable writes.
   boolean sc=GL11.glIsEnabled(GL11.GL_SCISSOR_TEST),dw=GL11.glGetBoolean(GL11.GL_DEPTH_WRITEMASK);ByteBuffer mask=BufferUtils.createByteBuffer(4);GL11.glGetBooleanv(GL11.GL_COLOR_WRITEMASK,mask);GL11.glDisable(GL11.GL_SCISSOR_TEST);GL11.glColorMask(true,true,true,true);GL11.glDepthMask(true);
   GL30.glClearBufferfv(GL11.GL_COLOR,0,new float[]{0,0,0,0});GL30.glClearBufferfv(GL11.GL_DEPTH,0,new float[]{1});
   GL11.glColorMask(mask.get(0)!=0,mask.get(1)!=0,mask.get(2)!=0,mask.get(3)!=0);GL11.glDepthMask(dw);if(sc)GL11.glEnable(GL11.GL_SCISSOR_TEST);active=true;ready=false;
  }finally{GL11.glBindTexture(GL11.GL_TEXTURE_2D,oldTex);GL30.glBindRenderbuffer(GL30.GL_RENDERBUFFER,oldDepth);if(!active)GL30.glBindFramebuffer(GL30.GL_DRAW_FRAMEBUFFER,oldFbo);}
  return false;
 }
 public static void program(){if(active)GL30.glBindFramebuffer(GL30.GL_DRAW_FRAMEBUFFER,fbo);int p=GL11.glGetInteger(GL20.GL_CURRENT_PROGRAM);if(p>0){int loc=GL20.glGetUniformLocation(p,"revivalBridgeCapturingSky");if(loc>=0)GL20.glUniform1i(loc,active?1:0);}}
 public static void end(){if(!active)return;active=false;ready=true;GL30.glBindFramebuffer(GL30.GL_DRAW_FRAMEBUFFER,oldFbo);GL11.glViewport(viewport.get(0),viewport.get(1),viewport.get(2),viewport.get(3));program();}
}
