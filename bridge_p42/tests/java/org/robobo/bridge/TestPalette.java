package org.robobo.bridge;
public class TestPalette {
 static void same(float[] a,float[] b){for(int i=0;i<3;i++)if(a[i]!=b[i])throw new AssertionError();}
 public static void main(String[] args){Config.cfg=null;
  same(LightPalette.color("techguns:lamp0","lamp_type=yellow"),new float[]{1,.72f,.4f});
  same(LightPalette.color("techguns:lamp0","lamp_type=white_lantern"),new float[]{1,1,1});
  same(LightPalette.color("minecraft:torch",""),new float[]{1,.43f,.12f});
  same(LightPalette.color("biomesoplenty:glowshroom",""),new float[]{.12f,.55f,.42f});
  same(LightPalette.color("minecraft:redstone_torch",""),new float[]{1,.045f,.02f});
  System.out.println("PASS: state-specific yellow/white, warm torch, mushroom, redstone");
 }
}
