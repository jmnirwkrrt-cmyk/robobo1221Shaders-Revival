package net.minecraft.client;
public final class Minecraft {
 public static final Minecraft instance=new Minecraft();public Object world;public final Camera camera=new Camera();
 public static Minecraft getMinecraft(){return instance;}public Camera getRenderViewEntity(){return camera;}
 public static final class Camera{public double posX=0,posY=64,posZ=0;}
}
