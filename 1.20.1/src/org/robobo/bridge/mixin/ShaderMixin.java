package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.*;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.*;import org.robobo.bridge.NativeSky;
@Mixin(targets="net.irisshaders.iris.pipeline.programs.ExtendedShader",remap=false)
public class ShaderMixin {@Inject(method="method_34586",at=@At("TAIL"))private void apply(CallbackInfo ci){NativeSky.program();}}
