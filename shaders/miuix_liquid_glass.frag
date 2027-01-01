#version 320 es
// Miuix liquid glass backdrop filter for Flutter/Impeller.
// Adapted from the optical ideas of Miuix's glass shaders (Apache-2.0),
// but written as a compact Flutter ImageFilter shader for this project.
//
// Uniform layout matters for ImageFilter.shader:
//   0..1  u_size       (set by the engine to the input texture size)
//   sampler            (first sampler is bound to the backdrop by the engine)
//   2     u_refraction (maximum rim displacement, physical pixels)
//   3     u_dispersion (per-channel spread, fraction of the displacement)
//   4     u_radius     (squircle corner radius, physical pixels)
//   5     u_edge       (bevel band width, physical pixels)
//   6     u_specular   (rim glint strength)

#include <flutter/runtime_effect.glsl>

uniform vec2 u_size;
uniform sampler2D u_texture;
uniform float u_refraction;
uniform float u_dispersion;
uniform float u_radius;
uniform float u_edge;
uniform float u_specular;

out vec4 frag_color;

float rounded_box(vec2 p, vec2 half_size, float radius) {
  vec2 q = abs(p) - half_size + radius;
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / u_size;
#ifdef IMPELLER_TARGET_OPENGLES
  // The OpenGL(ES) Impeller backend flips the backdrop vertically.
  uv.y = 1.0 - uv.y;
#endif

  vec2 p = (uv - 0.5) * u_size;
  vec2 half_size = u_size * 0.5;
  float radius = min(u_radius, min(half_size.x, half_size.y));
  float sd = rounded_box(p, half_size, radius);

  // 1 at the outer contour, falling to 0 at the bevel boundary.
  float depth = clamp(-sd / max(u_edge, 0.001), 0.0, 1.0);
  float rim = 1.0 - depth;
  float bend = rim * rim;

  // Numerical gradient of the rounded-box SDF gives an outward normal that
  // is well behaved in the flat interior as well as on the curved corners.
  float eps = 1.0;
  vec2 grad = vec2(
    rounded_box(p + vec2(eps, 0.0), half_size, radius) -
        rounded_box(p - vec2(eps, 0.0), half_size, radius),
    rounded_box(p + vec2(0.0, eps), half_size, radius) -
        rounded_box(p - vec2(0.0, eps), half_size, radius)
  );
  vec2 normal = grad / max(length(grad), 0.0001);

  // Lens effect: the interior stays optically flat, while the meniscus band
  // pulls samples toward the rim. A tiny radial offset keeps the flat area
  // from looking dead while avoiding background wobble in long text runs.
  vec2 offset = normal * (u_refraction * bend);
  vec2 center = p + offset;

  // Chromatic dispersion: red and blue sample slightly different radii than
  // green. Clamping keeps samples inside the captured backdrop texture.
  vec2 pr = clamp(center + normal * (u_refraction * bend * u_dispersion),
                  -half_size, half_size);
  vec2 pg = clamp(center, -half_size, half_size);
  vec2 pb = clamp(center - normal * (u_refraction * bend * u_dispersion),
                  -half_size, half_size);

  vec3 color = vec3(
    texture(u_texture, pr / u_size + 0.5).r,
    texture(u_texture, pg / u_size + 0.5).g,
    texture(u_texture, pb / u_size + 0.5).b
  );

  // Restrained cool-white glint on the light-facing side of the bevel.
  float facing = max(dot(normal, normalize(vec2(-0.55, -0.85))), 0.0);
  float glint = pow(facing, 8.0) * bend * u_specular;
  color += vec3(glint);

  frag_color = vec4(color, 1.0);
}
