#version 460 core
#include <flutter/runtime_effect.glsl>

// Draws uChild as seen through a pill-shaped glass lens: magnified in the
// middle, bent inwards near the rim, with a slight colour fringe there.
// All lengths are logical pixels.

precision highp float;

uniform vec2 uSize;    // size uChild covers
uniform vec2 uCenter;  // lens centre
uniform vec2 uHalf;    // lens half size
uniform float uLift;   // 0 = flat (no distortion), 1 = full lens
uniform float uZoom;
uniform sampler2D uChild;

out vec4 fragColor;

const float kBezel = 14.0;
const float kBend = 8.0;
const float kFringe = 0.18;

vec4 sampleAt(vec2 p) {
  vec2 uv = p / uSize;
  if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return vec4(0.0);
  return texture(uChild, uv);
}

void main() {
  vec2 q = FlutterFragCoord().xy - uCenter;

  // Signed distance to the pill, and the direction out of it.
  float r = min(uHalf.x, uHalf.y);
  vec2 v = q - clamp(q, -(uHalf - r), uHalf - r);
  float len = length(v);
  vec2 n = len > 0.001 ? v / len : vec2(0.0);

  float t = clamp(1.0 - (r - len) / kBezel, 0.0, 1.0);
  vec2 bend = n * (t * t * kBend * uLift);
  vec2 base = uCenter + q / uZoom;

  vec4 red = sampleAt(base - bend * (1.0 - kFringe));
  vec4 green = sampleAt(base - bend);
  vec4 blue = sampleAt(base - bend * (1.0 + kFringe));

  // Where only some channels hit the icon, the others show light glass: that
  // makes the fringe a bright tint rather than a dark outline.
  float a = max(green.a, max(red.a, blue.a));
  vec3 rgb = vec3(red.r, green.g, blue.b) + a - vec3(red.a, green.a, blue.a);
  fragColor = vec4(rgb, a);
}
