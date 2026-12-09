
#define CLOUD_PLANE_2D

#ifdef CLOUD_PLANE_2D

	float subSurfaceScattering(vec3 lPos, vec3 uPos, float size){
		return pow(clamp(dot(lPos, uPos),0.0,1.0),size);
	}

	float cloudNoise(vec2 coord, vec2 wind){
		float noise = 1.0;

		coord -= wind * 0.8;

		noise = texture2D(noisetex, vec2(coord.y * 3.0, coord.x * 0.5) * 0.7).x * 2.0;
		noise /= noise + 1.0;
		noise -= 0.3;
		noise = max(noise, 0.0);

		coord = wind * 0.8 + coord;

		float deg0 = 90.0 - noise * 4.0;
		float rad0 = radians(deg0);
		mat2 rM0 = mat2(cos(rad0), -sin(rad0), sin(rad0), cos(rad0));

		vec2 rCoord0 = coord;
		rCoord0 = rM0 * rCoord0;
		rCoord0.y *= 3.0;
		rCoord0.x = 0.0;

		noise = 0.025 * texture2D(noisetex, (rCoord0 + wind * 0.5) * 8.0).x + noise;
		noise = 0.0125 * texture2D(noisetex, rCoord0 * 16.0).x + noise;

		coord.x *= 2.0;
		noise = 0.05 * texture2D(noisetex, coord * 4.0).x + noise;

		float cl = max(pow4(noise), 0.0) * 5.0;
		#if REVIVAL_WEATHER_DECOUPLE == 1
        cl *= (1.0 - revivalOvercast * 0.20);
#else
        cl *= (1.0 - rainStrength * 0.5);
#endif

		return cl;
	}

	vec3 getClouds(vec3 color, vec3 fpos, float land){

		if (land < 0.9){
			vec2 wind = abs(vec2(frameTimeCounter * 0.00005, 0.0));

            float cloudHeight=REVIVAL_CIRRUS_HEIGHT;
#ifdef REVIVAL_FORGE_BRIDGE
            if(revivalBridgeProtocolVersion>=3.0 && revivalBridgeAtmosphereValid==1)
                cloudHeight=min(cloudHeight,revivalBridgeAtmosphereTop-48.0);
#endif

			vec3 uVec = normalize(fpos);
			vec3 tPos = toWorldSpaceNoMAD(gbufferModelViewInverse, fpos);

            // Plane is only valid for upward rays.
            if (tPos.y <= 0.001) return color;
            float height = (cloudHeight-cameraPosition.y) / max(tPos.y, 0.001);
            if(height<=0.0)return color;
            vec3 cloudPosition = tPos * height;

			vec2 coord = (2.5 * cameraPosition.xz + cloudPosition.xz) * 0.000005 + wind;

			float totalcloud = cloudNoise(coord, wind) * (REVIVAL_CIRRUS_STRENGTH/.55);
#ifdef REVIVAL_FORGE_BRIDGE
            totalcloud *= revivalBridgeCirrus();
#endif
			
			float cosT = clamp(dot(uVec.rgb,upVec),0.0,1.0);

			float sunUpCos = clamp(dot(sunVec, upVec) * 0.95 + 0.15, 0.0, 1.0);
			float MoonUpCos = clamp(dot(moonVec, upVec) * 0.95 + 0.15, 0.0, 1.0);
            #ifdef REVIVAL_SKY_TIME_STABLE
                sunUpCos = clamp(revivalSunDaylightCos(worldTime)*0.95 + 0.15, 0.0, 1.0);
                MoonUpCos = clamp(-revivalSunDaylightCos(worldTime)*0.95 + 0.15, 0.0, 1.0);
            #endif

			vec3 dayTimeColor = sunlight * sunUpCos;
				 dayTimeColor *= subSurfaceScattering(sunVec, uVec.rgb, 5.0) * 10.0 * pow5(1.0 - totalcloud) + 1.0;

			vec3 nightTimeColor = moonlight * MoonUpCos * 3.0;
				 nightTimeColor *= subSurfaceScattering(moonVec, uVec.rgb, 5.0) * 10.0 * pow5(1.0 - totalcloud) + 1.0;

			vec3 cloudCol = dayTimeColor + nightTimeColor;
				 #if REVIVAL_WEATHER_DECOUPLE == 1
                 cloudCol = mix(cloudCol, ambientlight, clamp(revivalOvercast * 0.62 + rainStrength * 0.12, 0.0, 1.0));
#else
                 cloudCol = mix(cloudCol, ambientlight, rainStrength);
#endif

            #if REVIVAL_WEATHER_DECOUPLE == 1
            // Thin, cirrus-like 2D plane. Even if the lower deck is broken,
            // a clear profile must not retain a solid high-cloud sheet.
            float revivalCirrusCover = mix(.55,1.0,revivalCloudiness);
            return mix(color, max(cloudCol, vec3(0.0)), clamp(totalcloud * cosT * revivalCirrusCover, 0.0, REVIVAL_2D_CLOUD_COVER_LIMIT));
#else
            return mix(color, max(cloudCol, vec3(0.0)), clamp(totalcloud * cosT, 0.0, REVIVAL_2D_CLOUD_COVER_LIMIT));
#endif
		} else {
			return color;
		}

	}
#endif