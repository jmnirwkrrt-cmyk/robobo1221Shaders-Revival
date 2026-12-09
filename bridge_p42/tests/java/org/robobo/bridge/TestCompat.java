package org.robobo.bridge;
import micdoodle8.mods.galacticraft.api.prefab.world.gen.WorldProviderSpace;
import cr0s.warpdrive.world.AbstractWorldProvider;
import cr0s.warpdrive.data.CelestialObjectManager;
public class TestCompat {
 public static class RBMK {public boolean hasRod;public double fluxOut;}
 public static class IC2 {public boolean active;public double output;public boolean getActive(){return active;}public double getReactorEUEnergyOutput(){return output;}}
 public static void main(String[] args)throws Exception{
  WorldProviderSpace gc=new WorldProviderSpace();gc.body.atmosphere.density=.1f;gc.body.atmosphere.wet=false;
  float[] c=SpaceCompat.climate(gc,null,3,0,64,0);if(c[0]!=.1f||c[2]!=0)throw new AssertionError("thin dry atmosphere");
  gc.body.atmosphere.vacuum=true;c=SpaceCompat.climate(gc,null,3,0,64,0);if(c[0]!=0)throw new AssertionError("vacuum");
  AbstractWorldProvider warp=new AbstractWorldProvider();c=SpaceCompat.climate(warp,null,-2,0,64,0);if(c[0]!=0)throw new AssertionError();
  CelestialObjectManager.body.air=true;c=SpaceCompat.climate(warp,null,-2,0,64,0);if(c[0]!=1)throw new AssertionError();
  if(SpaceCompat.climate(new Object(),null,0,0,64,0)!=null)throw new AssertionError("vanilla claimed");
  String rn="com.hbm.tileentity.machine.rbmk.TileEntityRBMKRod";RBMK rod=new RBMK();if(NuclearGlow.active(rod,rn))throw new AssertionError();rod.hasRod=true;rod.fluxOut=10;if(!NuclearGlow.active(rod,rn))throw new AssertionError();rod.fluxOut=0;if(NuclearGlow.active(rod,rn))throw new AssertionError("shutdown");
  IC2 ic=new IC2();String in="ic2.core.block.reactor.tileentity.TileEntityNuclearReactorElectric";ic.active=true;if(NuclearGlow.active(ic,in))throw new AssertionError("hot inactive reactor");ic.output=5;if(!NuclearGlow.active(ic,in))throw new AssertionError();
  System.out.println("PASS: foreign atmosphere, absent mods, running/stopped reactor adapters");
 }
}
