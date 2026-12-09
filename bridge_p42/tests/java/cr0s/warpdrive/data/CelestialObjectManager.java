package cr0s.warpdrive.data;
public class CelestialObjectManager {
 public static Body body=new Body();public static Body get(boolean remote,int dim,int x,int z){if(!remote)throw new AssertionError();return body;}
 public static class Body {public boolean air;public boolean hasAtmosphere(){return air;}}
}