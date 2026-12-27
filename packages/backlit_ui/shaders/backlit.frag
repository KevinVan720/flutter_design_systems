#version 460 core
#include <flutter/runtime_effect.glsl>

// Backlit: one program for every piece with light.
//
// Outside (uShape.w = 0): a panel hangs a little in front of a wall, with a
// lamp above and one below behind it, and this is the light they throw on the
// wall round it. Close to the panel it is almost white, further out it takes
// the lamp's colour; it falls off fast at first and slowly afterwards. Nothing
// falls on the panel's own face.
//
// Inside (uShape.w = 1): an opening in the wall with the light in it: round
// its rim while it is in use, and filled from its start up to a value.
//
// Coordinates are the canvas's logical pixels on every backend. Opacity, the
// edges the light ends at and every state are numbers here, never a layer, a
// clip or another paint, so a backend builds one pipeline.

precision highp float;

uniform vec4 uBox;     // centre x, y, half width, half height
uniform vec4 uShape;   // corner radius, device pixels per logical, opacity, outside (0) or inside (1)
uniform vec4 uWall;    // the wall's colour, or the opening's; light look (0 or 1)
uniform vec4 uGlow;    // power, distance from the wall, how far the light reaches, how far its tail does
uniform vec4 uTouch;   // the light under a pointer: x, y from the centre, power, radius
uniform vec4 uRun;     // the light that runs round: place, power; how even an opening's light is; reading direction (1 or -1)
uniform vec4 uUp;      // the upper lamp's colour in linear light, its strength
uniform vec4 uLow;     // the lower lamp's colour in linear light, its strength
uniform vec4 uLevel;   // how far a filled opening is on (outside: 1 for its light on the wall), up to where, its axis (0 along, 1 upward), gain
uniform vec4 uClip;    // the wall's own outline: centre x, y, half width, half height
uniform vec4 uClipR;   // its corner radius (negative for none), how softly light ends at an edge
uniform vec4 uView;    // the edges of what the piece scrolls in: left, top, right, bottom
uniform vec4 uViewH;   // how much each of them counts, 0 to 1

out vec4 fragColor;

float hash2(vec2 p) {
  vec3 a = fract(vec3(p.xyx) * 0.1031);
  a += dot(a, a.yzx + 33.33);
  return fract((a.x + a.y) * a.z);
}

float sdRR(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

// How far along the outline a point lies, clockwise from the start of the top
// side, and how long the outline is.
vec2 along(vec2 p, vec2 b, float r) {
  vec2 c = max(b - r, 0.0);
  float h = 1.5707963;
  float qa = h * r;
  float L = 4.0 * (c.x + c.y) + 4.0 * qa;
  vec2 a = abs(p) - c;
  float s;
  if (a.x > 0.0 && a.y > 0.0) {
    float g = atan(a.y, a.x);
    if (p.x > 0.0 && p.y <= 0.0) s = 2.0 * c.x + (h - g) * r;
    else if (p.x > 0.0) s = 2.0 * c.x + qa + 2.0 * c.y + g * r;
    else if (p.y > 0.0) s = 4.0 * c.x + 2.0 * qa + 2.0 * c.y + (h - g) * r;
    else s = 4.0 * c.x + 3.0 * qa + 4.0 * c.y + g * r;
  } else if (abs(p.y) - b.y > abs(p.x) - b.x) {
    float x = clamp(p.x, -c.x, c.x);
    s = p.y < 0.0 ? x + c.x : 2.0 * c.x + 2.0 * qa + 2.0 * c.y + (c.x - x);
  } else {
    float y = clamp(p.y, -c.y, c.y);
    s = p.x > 0.0 ? 2.0 * c.x + qa + (y + c.y) : 4.0 * c.x + 3.0 * qa + 2.0 * c.y + (c.y - y);
  }
  return vec2(s, max(L, 1.0));
}

vec3 toLinear(vec3 c) { return pow(max(c, 0.0), vec3(2.2)); }
vec3 toScreen(vec3 c) { return pow(max(c, 0.0), vec3(0.4545454)); }

// How much light there is at a point: the lamp's own, what a pointer adds
// near it, and the light that runs round a piece at work.
float power(vec2 p, float x) {
  float v = uGlow.x;
  if (uTouch.z > 0.001) {
    vec2 d = p - uTouch.xy;
    float s = uTouch.w * uTouch.w;
    v += uTouch.z * s / (s + dot(d, d));
  }
  if (uRun.y > 0.001) {
    vec2 at = along(p, uBox.zw, uShape.x);
    float back = mod(uRun.x * at.y - at.x, at.y);
    float front = at.y - back;
    float tail = at.y * 0.2;
    v += uRun.y * max(exp(-back / tail) * smoothstep(at.y, at.y * 0.8, back),
        exp(-front * front / (220.0 + x * x * 2.2)));
  }
  return v;
}

// Light at x from an edge that hangs d in front of the wall: the bright seam
// at the panel, the light round it and a faint wide rest. The three are read
// off photographs of signs lit from behind.
float fall(float x, float d, bool pale) {
  float t = x / d;
  float u = t / (3.0 * uGlow.w);
  float mid = pow(1.0 + t * t, -1.7);
  float far = pow(1.0 + u * u, -1.5);
  return pale
      ? exp(-x / (d * 0.16 + 0.8)) + 0.75 * mid + 0.13 * far
      : 2.4 * exp(-x / (d * 0.22 + 0.9)) + mid + 0.09 * far;
}

float edges(vec2 v) {
  float soft = max(uClipR.y, 0.5);
  float a = uClipR.x < 0.0 ? 1.0 : smoothstep(0.0, soft, -sdRR(v - uClip.xy, uClip.zw, uClipR.x));
  vec4 d = vec4(v.x - uView.x, v.y - uView.y, uView.z - v.x, uView.w - v.y);
  vec4 s = mix(vec4(1.0), smoothstep(vec4(0.0), vec4(soft), d), uViewH);
  return a * s.x * s.y * s.z * s.w;
}

void main() {
  vec2 v = FlutterFragCoord().xy;
  float dpr = uShape.y;
  float r = uShape.x;
  vec2 b = uBox.zw;
  vec2 p = v - uBox.xy;
  float sd = sdRR(p, b, r);
  bool inside = uShape.w > 0.5;
  bool pale = uWall.w > 0.5;
  vec2 px = floor(v * dpr);
  float n = (hash2(px) + hash2(px.yx + 19.19) - 1.0) / 255.0;

  // Which lamp a point sees: the upper one from above and from the start of
  // the line, the lower one from below and from its end.
  float ax = clamp(p.y / b.y * 0.62 + p.x * uRun.w / b.x * 0.38, -1.0, 1.0);
  float m = smoothstep(0.1, 0.9, 0.5 + 0.5 * ax) * uRun.z;
  float two = mix(1.0, 0.25 + 0.75 * smoothstep(0.0, 0.8, abs(ax)), uRun.z);
  float strength = mix(uUp.w, uLow.w, m);
  vec3 c = mix(uUp.rgb, uLow.rgb, m);
  // Where both lamps meet, warm and cool light make white, not a third colour.
  float meet = 3.2 * m * (1.0 - m) * uRun.z;
  float grey = dot(c, vec3(0.34, 0.40, 0.26));
  vec3 lamp = mix(c, vec3(grey * 1.2 + 0.08), meet);
  vec3 near = mix(vec3(1.0), lamp, 0.08);
  vec3 tint = pow(lamp, vec3(0.4));

  if (!inside) {
    float x = max(sd, 0.0);
    float reach = uGlow.z;
    float win = 1.0 - smoothstep(reach * 0.3, reach, x);
    float I = power(p, x) * fall(x, uGlow.y, pale) * win * two * strength * uLevel.w;
    float cov = edges(v) * uShape.z * smoothstep(-1.5, -0.5, sd);
    if (I * cov < 0.0004) {
      fragColor = vec4(0.0);
      return;
    }
    vec3 wall = uWall.rgb;
    vec3 lit;
    vec3 pre;
    float a;
    if (pale) {
      // A bright wall has little room for more light, so there the colour
      // shows as a tint.
      vec3 col = mix(tint, near, (1.0 - 0.6 * uLevel.x) * exp(-x / (uGlow.y * 0.35 + 1.0)));
      lit = toScreen(mix(col, toLinear(wall), exp(-I * 3.5)));
      // As little cover as gives the wall this colour: dark words of the page
      // under a menu's light stay dark.
      vec3 e = 1.0 - lit / max(wall, 0.02);
      a = clamp(max(e.r, max(e.g, e.b)), 0.0, 1.0);
      // A little more than that, for the grain that hides the steps between
      // two shades: it goes both ways.
      float grain = smoothstep(0.0, 0.002, I);
      a = min(a + 0.006 * grain, 1.0);
      pre = lit - wall * (1.0 - a) + n * grain;
    } else {
      vec3 w = toLinear(wall);
      // What an opening lets out has its colour from the start.
      float white = mix(0.75, 0.12, uLevel.x);
      vec3 pure = pow(max(lamp, 0.0001), vec3(0.3));
      vec3 l = mix(lamp, pure, 0.07 + white * exp(-x / (uGlow.y * 0.4 + 1.0)));
      lit = toScreen(1.0 - (1.0 - w) * exp(-I * l));
      vec3 e = (lit - wall) / max(1.0 - wall, 0.02);
      a = clamp(max(e.r, max(e.g, e.b)), 0.0, 1.0);
      pre = clamp(lit - wall * (1.0 - a) + n * smoothstep(0.0, 0.01, a), 0.0, a);
    }
    fragColor = vec4(pre, a) * cov;
    return;
  }

  float cov = clamp(0.5 - sd * dpr, 0.0, 1.0) * uShape.z;
  if (cov < 0.002) {
    fragColor = vec4(0.0);
    return;
  }
  float i = max(-sd, 0.0);
  vec3 open = toLinear(uWall.rgb);
  vec3 col = open;
  // Light at a rim stays close to it, so that the words stand on the dark.
  float far = i / (uGlow.y * 0.55);
  float fallen = 2.0 * exp(-i / (uGlow.y * 0.16 + 0.8)) + 0.6 * pow(1.0 + far * far, -1.7);
  float I = power(p, i) * fallen * two * strength * uLevel.w;
  if (I > 0.0004) {
    if (pale) {
      vec3 t = mix(tint, near, exp(-i / (uGlow.y * 0.35 + 1.0)));
      col = mix(col, t, 1.0 - exp(-I * 1.6));
    } else {
      vec3 l = mix(lamp, vec3(1.0), 0.02 + 0.13 * exp(-i / (uGlow.y * 0.16 + 0.8)));
      col = 1.0 - (1.0 - col) * exp(-I * l * 0.6);
    }
  }
  float on = uLevel.x;
  if (on > 0.001) {
    // Filled: brightest where the value ends, a little of it beyond. The
    // brighter a lamp is, the paler its colour, as in a photograph.
    float cut = uLevel.y;
    vec2 h = b;
    vec2 k = vec2(0.0);
    float t;
    if (uLevel.z < 0.5) {
      h.x = max(b.x * cut, r);
      k.x = (h.x - b.x) * uRun.w;
      t = (p.x * uRun.w + b.x) / (2.0 * h.x);
    } else {
      h.y = max(b.y * cut, r);
      k.y = b.y - h.y;
      t = (b.y - p.y) / (2.0 * h.y);
    }
    float whole = smoothstep(0.985, 1.0, cut);
    float s = sdRR(p - k, h, r);
    float full = clamp(0.5 - s * dpr, 0.0, 1.0);
    float rim = exp(-i / 5.0);
    float lead = mix(pow(clamp(t, 0.0, 1.0), 1.5), 0.62 + 0.38 * rim, whole);
    vec3 lit;
    vec3 past;
    if (pale) {
      lit = pow(c, vec3(mix(0.45, 0.95, lead)));
      past = mix(col, pow(c, vec3(0.45)), 0.30 * exp(-max(s, 0.0) / 7.0) * (1.0 - whole));
    } else {
      lit = pow(c, vec3(mix(0.92, 0.2, lead))) * mix(0.92, 1.0, lead);
      past = 1.0 - (1.0 - col) * exp(-lamp * 0.55 * exp(-max(s, 0.0) / 7.0) * (1.0 - whole));
    }
    float dim = clamp(strength * uLevel.w, 0.0, 1.0);
    col = mix(col, mix(past, mix(col, lit, 0.55 + 0.45 * dim), full), on);
  }
  fragColor = vec4(clamp(toScreen(col) + n, 0.0, 1.0) * cov, cov);
}
