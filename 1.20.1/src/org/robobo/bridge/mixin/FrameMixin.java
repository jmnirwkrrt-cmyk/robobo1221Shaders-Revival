package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.Mixin;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;import org.robobo.bridge.ModernBridge;
@Mixin(targets="net.irisshaders.iris.uniforms.FrameUpdateNotifier",remap=false)
public class FrameMixin {@Inject(method="onNewFrame",at=@At("TAIL"))private void frame(CallbackInfo ci){ModernBridge.frame();}}
