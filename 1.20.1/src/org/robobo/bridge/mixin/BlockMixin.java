package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.*;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.*;import org.robobo.bridge.ModernBridge;
@Pseudo @Mixin(targets="net.minecraft.class_638",remap=false)
public class BlockMixin {@Inject(method="method_8413",at=@At("RETURN"))private void changed(@Coerce Object pos,@Coerce Object oldState,@Coerce Object newState,int flags,CallbackInfo ci){ModernBridge.changed(this,pos);}}
