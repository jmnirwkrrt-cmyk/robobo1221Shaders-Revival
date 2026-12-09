package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.*;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.*;import org.robobo.bridge.NativeSky;
@Pseudo @Mixin(targets="earth.terrarium.adastra.client.dimension.ModSkyRenderer",remap=false)
public class AdAstraMixin {
 @Inject(method="render",at=@At("HEAD"),cancellable=true)private void begin(CallbackInfo ci){if(NativeSky.start())ci.cancel();}
 @Inject(method="render",at=@At("RETURN"))private void end(CallbackInfo ci){NativeSky.end();}
}
