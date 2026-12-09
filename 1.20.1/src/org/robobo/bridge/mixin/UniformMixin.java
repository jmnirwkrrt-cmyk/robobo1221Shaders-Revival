package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.*;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.*;import org.robobo.bridge.ModernBridge;import net.irisshaders.iris.gl.uniform.UniformHolder;
@Mixin(targets="net.irisshaders.iris.uniforms.CommonUniforms",remap=false)
public class UniformMixin {@Inject(method="addNonDynamicUniforms",at=@At("TAIL"))private static void add(UniformHolder h,@Coerce Object ids,@Coerce Object directives,@Coerce Object notifier,CallbackInfo ci){ModernBridge.uniforms(h);}}
