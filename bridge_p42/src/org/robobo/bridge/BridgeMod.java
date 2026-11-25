package org.robobo.bridge;
import net.minecraftforge.fml.common.Mod;
import net.minecraftforge.fml.common.event.FMLPreInitializationEvent;
import net.minecraftforge.fml.common.eventhandler.SubscribeEvent;
import net.minecraftforge.fml.common.gameevent.TickEvent;
import net.minecraftforge.common.MinecraftForge;
@Mod(modid="revivalbridge",name="Robobo Revival Bridge",version="0.3.0",clientSideOnly=true,acceptableRemoteVersions="*")
public final class BridgeMod {
 @Mod.EventHandler public void init(FMLPreInitializationEvent e){Config.load(e.getSuggestedConfigurationFile());MinecraftForge.EVENT_BUS.register(this);System.out.println("[RevivalBridge] client events registered; lights="+Config.lights+" sky="+Config.sky);}
 @SubscribeEvent public void overlay(net.minecraftforge.client.event.RenderGameOverlayEvent.Text e){try{
  Object settings=Reflect.field(Reflect.mc(),"gameSettings|field_71474_y");if(!(Boolean)Reflect.field(settings,"showDebugInfo|field_74330_P"))return;
  e.getLeft().add("Revival Bridge 0.3: lamps="+WorldData.nearest().size()+" volume="+(WorldData.ready!=null)+" sky meshes="+NativeSky.draws+" bodies="+Celestial.bodies.size());
  e.getLeft().add("AR2="+WorldData.ar+" air="+WorldData.localDensity+" humidity="+WorldData.humidity+" scan="+WorldData.slice+"/128");
  e.getLeft().add("scan calls="+Hooks.scanCalls+" errors="+Hooks.scanErrors+" cells failed="+WorldData.cellErrors+" loaded="+(WorldData.ready==null?0:WorldData.ready.loaded)+" lights enabled="+Config.lights);
  if(!Hooks.lastScanError.equals("none"))e.getLeft().add("Bridge error: "+Hooks.lastScanError);
 }catch(Exception ignored){}}
 @SubscribeEvent public void tick(TickEvent.ClientTickEvent e){if(e.phase==TickEvent.Phase.END)Hooks.tick();}
}
