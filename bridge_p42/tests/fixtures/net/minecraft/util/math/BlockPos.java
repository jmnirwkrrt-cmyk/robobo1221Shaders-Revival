package net.minecraft.util.math;
public class BlockPos {
 public int x,y,z;public BlockPos(){}public BlockPos(int x,int y,int z){this.x=x;this.y=y;this.z=z;}
 public static class MutableBlockPos extends BlockPos {public MutableBlockPos setPos(int x,int y,int z){this.x=x;this.y=y;this.z=z;return this;}}
}
