#version 460 core
#include <flutter/runtime_effect.glsl>
precision highp float;

// Drifting clouds seen from the ground: a noise layer in perspective,
// lit from the side of the sun or the moon.
uniform vec2 uSize;     // picture size
uniform float uTime;    // seconds
uniform float uCover;   // 0 clear … 1 overcast
uniform vec2 uLight;    // sun or moon, 0…1 in both directions
uniform vec3 uLit;
uniform vec3 uShade;
uniform float uHorizon; // 0…1, where the sky ends

out vec4 fragColor;

float hash(vec2 p) {
  vec3 q = fract(vec3(p.xyx) * 0.1031);
  q += dot(q, q.yzx + 33.33);
  return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 6; i++) {
    v += a * noise(p);
    p = mat2(1.6, 1.2, -1.2, 1.6) * p + 17.3;
    a *= 0.5;
  }
  return v;
}

float field(vec2 p) {
  // The wind carries the clouds, and they slowly change shape on the way.
  vec2 drift = vec2(uTime * 0.034, uTime * 0.004);
  p += drift;
  vec2 warp = vec2(fbm(p * 1.3 + 4.1 + uTime * 0.012), fbm(p * 1.3 + 9.7));
  return fbm(p + (warp - 0.5) * 0.75);
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float up = clamp((uHorizon - uv.y) / uHorizon, 0.0, 1.0);
  float depth = 1.0 / (up + 0.34);
  vec2 p = vec2((uv.x - 0.5) * depth * 1.5, depth * 2.1);

  float n = field(p);
  // Banks of clouds with clear sky between them, moving with the wind.
  float bank = noise(p * 0.55 + vec2(uTime * 0.019, 0.0) + 31.0) - 0.5;
  float edge = mix(0.66, 0.30, uCover) - bank * 0.26 * (1.0 - uCover * 0.75);
  float d = smoothstep(edge, edge + 0.20, n);

  vec2 to = uLight - uv;
  vec2 dir = normalize(to + vec2(0.0001)) * vec2(1.0, -1.0);
  float m = field(p + dir * 0.13);
  float lit = clamp(0.56 + (n - m) * 3.4 - (n - edge) * 0.9, 0.0, 1.0);

  float near = exp(-dot(to, to) * 9.0);
  vec3 color = mix(uShade, uLit, lit);
  color += uLit * near * (1.0 - d * 0.6) * 0.45;

  float haze = smoothstep(0.0, 0.30, up);
  float alpha = d * mix(0.35, 0.96, haze) * mix(0.86, 1.0, uCover);
  color = min(color, vec3(1.0));
  fragColor = vec4(color * alpha, alpha);
}
