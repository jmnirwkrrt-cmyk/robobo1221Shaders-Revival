package org.robobo.bridge;
import java.util.Locale;
final class LightPalette {
 static float[] color(String id,String state){
  String s=state.toLowerCase(Locale.ROOT);float[] old=WorldData.defaultColor(id),next=old;
  if(id.startsWith("techguns:")&&id.contains("lamp")){
   if(s.contains("yellow"))next=new float[]{1,.72f,.4f};
   else if(s.contains("white"))next=new float[]{1,1,1};
  }else if(id.contains("mushroom")||id.contains("glowshroom")||id.contains("glowing_fungus"))next=new float[]{.12f,.55f,.42f};
  else if(id.contains("torch")&&!id.contains("redstone"))next=new float[]{1,.43f,.12f};
  if(Config.cfg==null)return next;
  // Existing user overrides win; migrate only values identical to P42 defaults.
  float[] configured=Config.light(id,old);
  boolean custom=false;for(int i=0;i<3;i++)if(Math.abs(configured[i]-old[i])>.0001f)custom=true;
  if(custom)return configured;
  String key=id+(id.startsWith("techguns:")?(s.contains("yellow")?".yellow":s.contains("white")?".white":".other"):"");
  String value=Config.cfg.get("lightColorsP43",key,next[0]+","+next[1]+","+next[2],"Linear RGB; per-state palette, overrides legacy default colors.").getString();
  try{String[] a=value.split(",");float[] c=new float[3];for(int i=0;i<3;i++){c[i]=Float.parseFloat(a[i]);if(!Float.isFinite(c[i])||c[i]<0||c[i]>1)return next;}return c;}catch(Exception e){return next;}
 }
}
