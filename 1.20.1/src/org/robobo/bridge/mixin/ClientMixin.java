package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.*;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.*;import org.robobo.bridge.ModernBridge;
@Pseudo @Mixin(targets="net.minecraft.class_310",remap=false)
public class ClientMixin {@Inject(method="method_1574",at=@At("TAIL"))private void tick(CallbackInfo ci){ModernBridge.tick();}}
