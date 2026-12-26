// What stands round her (after common.gdshaderinc), shared by the stones (rock.gdshader)
uniform float clear_k = 0.0;                                                  // at the end the water clears
uniform vec4 body = vec4(5.7, -9.8, -11.0, 1.0);      // the same as the sea's: y, where what stands in it ends
vec3 deep_c(vec3 p, float dw) {                                               // what a stone's colour comes to, deep down, so that the sea, which makes rose and mauve of what lies deep in it, shows only its own water there: near sea.gdshaderinc's colour where the look goes in
	float v = dot(p.xz, ev) + 1.732 * dw, m = smoothstep(0.0, 0.80, 1.0 - (1.0 - smoothstep(0.0, 17.0, dw)) * smoothstep(body.y - 0.15, min(body.y + 4.8, sea - 0.6), p.y)); vec3 w = mix(mix(vec3(0.40, 0.78, 0.80), vec3(0.235, 0.68, 0.75), smoothstep(-2.0, 13.0, v)), vec3(0.245, 0.575, 0.735), smoothstep(5.0, 36.0, v)); return clamp((w - vec3(0.54, 0.27, 0.53) * m) / (1.0 - 0.5 * m), vec3(0.0), vec3(1.0));
}
