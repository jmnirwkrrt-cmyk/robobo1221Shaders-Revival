package org.robobo.bridge;
import net.irisshaders.iris.gl.sampler.SamplerHolder;import net.irisshaders.iris.gl.texture.TextureType;
public final class ModernSamplers {public static void add(Object object){SamplerHolder s=(SamplerHolder)object;s.addDynamicSampler(TextureType.TEXTURE_3D,Textures::voxelSampler,null,"revivalBridgeVoxels");s.addDynamicSampler(TextureType.TEXTURE_3D,Textures::diffuseSampler,null,"revivalBridgeDiffuse");s.addDynamicSampler(NativeSky::texture,"revivalBridgeSky");}}
