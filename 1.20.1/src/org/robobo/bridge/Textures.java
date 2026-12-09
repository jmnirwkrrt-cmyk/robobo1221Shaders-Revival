package org.robobo.bridge;
import org.lwjgl.opengl.*;import java.nio.*;
final class Textures {
 static int voxels,diffuse;static boolean dirty;
 static void flush(){if(dirty&&WorldData.ready!=null){dirty=false;upload(WorldData.ready);}}
 static int voxelSampler(){flush();return voxels();}static int diffuseSampler(){flush();return diffuse();}
 static int create(){int t=GL11.glGenTextures();int old=GL11.glGetInteger(GL12.GL_TEXTURE_BINDING_3D);GL11.glBindTexture(GL12.GL_TEXTURE_3D,t);for(int p:new int[]{GL11.GL_TEXTURE_MIN_FILTER,GL11.GL_TEXTURE_MAG_FILTER})GL11.glTexParameteri(GL12.GL_TEXTURE_3D,p,GL11.GL_NEAREST);for(int p:new int[]{GL11.GL_TEXTURE_WRAP_S,GL11.GL_TEXTURE_WRAP_T,GL12.GL_TEXTURE_WRAP_R})GL11.glTexParameteri(GL12.GL_TEXTURE_3D,p,GL12.GL_CLAMP_TO_EDGE);GL12.glTexImage3D(GL12.GL_TEXTURE_3D,0,GL11.GL_RGBA8,128,128,128,0,GL11.GL_RGBA,GL11.GL_UNSIGNED_BYTE,(ByteBuffer)null);GL11.glBindTexture(GL12.GL_TEXTURE_3D,old);return t;}
 static int voxels(){if(voxels==0)voxels=create();return voxels;}static int diffuse(){if(diffuse==0)diffuse=create();return diffuse;}
 static void upload(WorldData.Snapshot s){dirty=false;int old=GL11.glGetInteger(GL12.GL_TEXTURE_BINDING_3D);try{GL11.glBindTexture(GL12.GL_TEXTURE_3D,voxels());VolumeUpload.sub(s,s.voxels);GL11.glBindTexture(GL12.GL_TEXTURE_3D,diffuse());VolumeUpload.sub(s,s.flood.rgb);VolumeUpload.finish(s);}finally{GL11.glBindTexture(GL12.GL_TEXTURE_3D,old);}}
}
