package micdoodle8.mods.galacticraft.api.prefab.world.gen;
public class WorldProviderSpace {
 public final Body body=new Body();public Body getCelestialBody(){return body;}
 public static class Body {public final Air atmosphere=new Air();}
 public static class Air {public float density=1;public boolean vacuum,wet=true;public boolean hasNoGases(){return vacuum;}public float relativeDensity(){return density;}public boolean hasPrecipitation(){return wet;}}
}
