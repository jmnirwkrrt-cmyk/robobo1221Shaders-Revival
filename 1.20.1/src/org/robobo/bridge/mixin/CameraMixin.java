package org.robobo.bridge.mixin;
import org.spongepowered.asm.mixin.*;import org.spongepowered.asm.mixin.injection.*;import org.spongepowered.asm.mixin.injection.callback.*;import org.robobo.bridge.ModernBridge;import net.irisshaders.iris.uniforms.CameraUniforms;import org.joml.Vector3d;
@Mixin(targets="net.irisshaders.iris.uniforms.CameraUniforms$CameraPositionTracker",remap=false)
public class CameraMixin {@Inject(method="getCurrentCameraPosition",at=@At("RETURN"))private void camera(CallbackInfoReturnable<Vector3d> ci){ModernBridge.shift=new Vector3d(ci.getReturnValue()).sub(CameraUniforms.getUnshiftedCameraPosition());}}
