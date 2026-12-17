shader_type canvas_item;
render_mode unshaded;
uniform sampler2D previous_map : filter_linear, repeat_disable;
uniform float transition : hint_range(0.0, 1.0) = 1.0;
uniform vec2 grid_size = vec2(264.0,168.0);
uniform vec2 display_size = vec2(1000.0,620.0);

vec3 terrain_shade(vec2 uv) {
 // Small low-frequency relief pattern: stylized background, not actual elevation.
 float a = sin(uv.x*93.0 + sin(uv.y*37.0)*1.7) * cos(uv.y*83.0);
 float b = sin(uv.x*19.0-uv.y*24.0)*cos(uv.y*32.0+uv.x*29.0);
 return vec3(a*0.014+b*0.031);
}
vec2 boundary_uv(vec2 uv) {
 // Rounded interpolation band across ownership samples softens visible stair steps while retaining clear borders.
 vec2 cell = uv * grid_size - vec2(0.5);
 vec2 band = clamp(grid_size / max(display_size, vec2(1.0))*1.2, vec2(0.27), vec2(0.49));
 vec2 sub = smoothstep(vec2(0.5)-band,vec2(0.5)+band,fract(cell));
 return (floor(cell)+sub+vec2(0.5))/grid_size;
}
void fragment() {
 float t = smoothstep(0.0,1.0,transition);
 vec3 now = texture(TEXTURE, boundary_uv(UV)).rgb;
 vec3 before = texture(previous_map, boundary_uv(UV)).rgb;
 vec3 land = mix(before,now,t);
 // Thin, antialiased borders derived from ownership colors directly on the GPU.
 // The two-cell gradient is resolved in screen space rather than showing a tile grid.
 vec2 step_size = min(vec2(0.48)/grid_size,vec2(1.35)/display_size);
 vec3 e = mix(texture(previous_map, boundary_uv(UV+vec2(step_size.x,0.0))).rgb,texture(TEXTURE, boundary_uv(UV+vec2(step_size.x,0.0))).rgb,t);
 vec3 w = mix(texture(previous_map, boundary_uv(UV-vec2(step_size.x,0.0))).rgb,texture(TEXTURE, boundary_uv(UV-vec2(step_size.x,0.0))).rgb,t);
 vec3 n = mix(texture(previous_map, boundary_uv(UV+vec2(0.0,step_size.y))).rgb,texture(TEXTURE, boundary_uv(UV+vec2(0.0,step_size.y))).rgb,t);
 vec3 s = mix(texture(previous_map, boundary_uv(UV-vec2(0.0,step_size.y))).rgb,texture(TEXTURE, boundary_uv(UV-vec2(0.0,step_size.y))).rgb,t);
 float edge = smoothstep(0.016,0.14,max(length(e-w),length(n-s)));
 vec3 ink = clamp(land*1.38+vec3(0.19),0.0,1.0);
 COLOR = vec4(mix(land+terrain_shade(UV),ink,edge*0.88),1.0);
}
