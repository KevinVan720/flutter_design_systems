#include <flutter/runtime_effect.glsl>
precision highp float;

// A gradient along a line, or out from a point. Skia reads the dithering that keeps its own from showing stripes out of a small picture, and a
// shader that reads a picture takes an iPhone's browser a fifth of a second to compile, one that reads none a hundredth. Here it is worked out.
uniform vec4 uWay;       // where it starts, and the way it goes over the square of its length; of a round one its middle and one over its radius
uniform vec4 uHow;       // whether it is round, how many colours it has, and pixels to a point
uniform float uStops[16];
uniform vec4 uInks[16];  // not multiplied by their opacity, as Skia blends them
out vec4 frag;

// Which of a square of two pixels by two gets its next shade first.
float among(vec2 pixel) {
  vec2 p = mod(floor(pixel), 2.0);
  return fract(p.x * 0.5 + p.y * 0.75);
}

void main() {
  vec2 at = FlutterFragCoord().xy, way = at - uWay.xy, pixel = at * uHow.z;
  float t = uHow.x > 0.5 ? length(way) * uWay.z : dot(way, uWay.zw);
  vec4 ink = uInks[0];
  for (int i = 1; i < 16; i++) {
    if (float(i) >= uHow.y) break;
    ink = mix(ink, uInks[i], clamp((t - uStops[i - 1]) / max(uStops[i] - uStops[i - 1], 1e-5), 0.0, 1.0));
  }
  float first = among(pixel) + among(pixel * 0.5) * 0.25 + among(pixel * 0.25) * 0.0625 - 0.4922;
  frag = vec4(clamp(ink.rgb * ink.a + first / 255.0, 0.0, ink.a), ink.a);
}
