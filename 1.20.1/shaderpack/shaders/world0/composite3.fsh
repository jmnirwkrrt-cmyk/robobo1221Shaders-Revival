#version 120
#define REVIVAL_WORLD0
#extension GL_ARB_shader_texture_lod : enable
#include "/lib/util/fastMath.glsl"

#define REVIVAL_BLOOM_SPARSE // P16: 61-tap near-lossless kernel (vs 100 original)
#define BLOOM									//Makes glow effect on bright stuffs.

const bool gcolorMipmapEnabled = true;

varying vec4 texcoord;

uniform sampler2D gcolor;

uniform float aspectRatio;
uniform float viewWidth;
uniform float viewHeight;

vec2 pixelSize = 1.0 / vec2(viewWidth, viewHeight);

#ifdef BLOOM
	vec3 makeBloom(const float lod, vec2 offset){

		offset = 0.5 * pixelSize + offset;

		float lodFactor = exp2(lod);

		vec3 bloom = vec3(0.0);
		vec2 scale = lodFactor * pixelSize;

		vec2 coord = (texcoord.xy-offset)*lodFactor;
		float totalWeight = 0.0;

		if (any(greaterThanEqual(abs(coord - 0.5), scale + 0.5)))
			return vec3(0.0);

#ifdef REVIVAL_BLOOM_SPARSE
        // Precompute the exact original radial weights. Skip only taps with
        // weight < 1e-4; total omitted normalized weight < 0.000213.
        // Preserve the original colour-space pow BEFORE aggregation.
        bloom += pow(texture2DLod(gcolor, coord + vec2(-4.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-4.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000244140625;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-4.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-3.0, -3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000115216026897;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-3.0, -2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-3.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-3.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0035527136788;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-3.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-3.0, 2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-3.0, 3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000115216026897;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-2.0, -3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-2.0, -2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00532588694477;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-2.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-2.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0316763520241;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-2.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-2.0, 2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00532588694477;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-2.0, 3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, -4.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, -3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, -2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0968750360046;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.201417238;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0968750360046;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, 2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, 3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(-1.0, 4.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, -4.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000244140625;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, -3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0035527136788;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, -2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0316763520241;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.201417238;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 1;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.201417238;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, 2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0316763520241;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, 3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0035527136788;
        bloom += pow(texture2DLod(gcolor, coord + vec2(0.0, 4.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000244140625;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, -4.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, -3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, -2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0968750360046;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.201417238;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0968750360046;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, 2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, 3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(1.0, 4.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom += pow(texture2DLod(gcolor, coord + vec2(2.0, -3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(2.0, -2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00532588694477;
        bloom += pow(texture2DLod(gcolor, coord + vec2(2.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(2.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0316763520241;
        bloom += pow(texture2DLod(gcolor, coord + vec2(2.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0195679963834;
        bloom += pow(texture2DLod(gcolor, coord + vec2(2.0, 2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00532588694477;
        bloom += pow(texture2DLod(gcolor, coord + vec2(2.0, 3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(3.0, -3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000115216026897;
        bloom += pow(texture2DLod(gcolor, coord + vec2(3.0, -2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(3.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(3.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.0035527136788;
        bloom += pow(texture2DLod(gcolor, coord + vec2(3.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.00239117531123;
        bloom += pow(texture2DLod(gcolor, coord + vec2(3.0, 2.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000754697606679;
        bloom += pow(texture2DLod(gcolor, coord + vec2(3.0, 3.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000115216026897;
        bloom += pow(texture2DLod(gcolor, coord + vec2(4.0, -1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom += pow(texture2DLod(gcolor, coord + vec2(4.0, 0.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000244140625;
        bloom += pow(texture2DLod(gcolor, coord + vec2(4.0, 1.0) * scale + lodFactor * pixelSize, lod).rgb, vec3(4.4)) * 0.000167775206636;
        bloom /= 2.53987948928;
#else
		for (int i = -5; i < 5; i++) {
			for (int j = -5; j < 5; j++) {
				
				float wg = pow(1.0-fLength(vec2(i,j)) * 0.125,12.0);

				bloom = pow(texture2DLod(gcolor,coord + vec2(i,j) * scale + lodFactor * pixelSize, lod).rgb,vec3(4.4))*wg + bloom;
				totalWeight += wg;

			}
		}

		bloom /= totalWeight;
#endif

		return bloom;
	}
#endif

void main() {
vec3 blur = vec3(0);
	#ifdef BLOOM
		blur += makeBloom(2.,vec2(0.0,0.0));
		blur += makeBloom(3.,vec2(0.3,0.0));
		blur += makeBloom(4.,vec2(0.0,0.3));
		blur += makeBloom(5.,vec2(0.1,0.3));
		blur += makeBloom(6.,vec2(0.2,0.3));
		blur += makeBloom(7.,vec2(0.3,0.3));
	#endif
/* DRAWBUFFERS:3 */
	gl_FragData[0] = vec4(pow(blur, vec3(1.0 / 4.4)),1.0);
}
