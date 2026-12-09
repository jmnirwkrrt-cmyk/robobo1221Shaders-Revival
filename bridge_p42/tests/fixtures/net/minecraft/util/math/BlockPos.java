package net.minecraft.util.math;
public class BlockPos {
 public int x,y,z;public BlockPos(){}public BlockPos(int x,int y,int z){this.x=x;this.y=y;this.z=z;}
 public int getX(){return x;}public int getY(){return y;}public int getZ(){return z;}
 public static class MutableBlockPos extends BlockPos {public MutableBlockPos setPos(int x,int y,int z){this.x=x;this.y=y;this.z=z;return this;}}
}
