package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.*;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.*;import org.robobo.bridge.ModernSamplers;
@Mixin(targets="net.irisshaders.iris.gl.program.ProgramSamplers$Builder",remap=false)
public class SamplerMixin {@Inject(method="build",at=@At("HEAD"))private void build(CallbackInfoReturnable<?> ci){ModernSamplers.add(this);}}
