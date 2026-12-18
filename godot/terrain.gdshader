shader_type canvas_item;
render_mode unshaded;
// TEXTURE: ownership map. RGB = faction color, A = 1 when owned, 0 when neutral.
uniform sampler2D previous_map : filter_linear, repeat_disable;
uniform float transition : hint_range(0.0, 1.0) = 1.0;
uniform vec2 grid_size = vec2(448.0,284.0);
uniform vec2 display_size = vec2(1000.0,620.0);
uniform vec2 map_km = vec2(80.5,51.0);
// Built-up areas (uv.x, uv.y, radius km, density) and parks (uv.x, uv.y, half-size km x/y).
uniform vec4 towns[48];
uniform int town_count = 0;
uniform vec4 parks[24];
uniform int park_count = 0;
uniform float tint = 0.7;

float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vnoise(vec2 p){
 vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(hash(i),hash(i+vec2(1.0,0.0)),f.x),mix(hash(i+vec2(0.0,1.0)),hash(i+vec2(1.0,1.0)),f.x),f.y);
}
float fbm(vec2 p){
 float v=0.0;float a=0.5;
 for(int i=0;i<5;i++){v+=a*vnoise(p);p=p*2.03+vec2(1.7,9.2);a*=0.5;}
 return v;
}
vec3 land_cover(vec2 uv){
 // Stylized land cover: forests, meadows and fields, then towns and parks on top.
 vec2 km=uv*map_km;
 float n=fbm(km*0.11);
 float m=fbm(km*0.37+vec2(5.2,1.3));
 vec3 forest=vec3(0.13,0.22,0.14);
 vec3 meadow=vec3(0.24,0.31,0.18);
 vec3 field=vec3(0.39,0.38,0.25);
 vec3 c=mix(forest,meadow,smoothstep(0.40,0.60,n));
 c=mix(c,field,smoothstep(0.56,0.70,m)*smoothstep(0.44,0.58,n));
 float urban=0.0;
 for(int i=0;i<town_count;i++){
  vec4 t=towns[i];
  vec2 d=(uv-t.xy)*map_km;
  urban+=t.w*exp(-dot(d,d)/(t.z*t.z));
 }
 urban=smoothstep(0.28,0.8,urban+(m-0.5)*0.35);
 // Street blocks appear only once there are enough pixels per kilometer.
 float px_per_km=display_size.x/map_km.x;
 vec2 g=km*2.2;
 float jitter=vnoise(g*0.35)*0.25;
 float street=max(step(0.84,fract(g.x+jitter)),step(0.84,fract(g.y-jitter)));
 street*=smoothstep(10.0,26.0,px_per_km);
 vec3 roofs=mix(vec3(0.33,0.33,0.33),vec3(0.46,0.44,0.40),hash(floor(g*2.0)));
 vec3 city=mix(mix(vec3(0.38,0.37,0.35),roofs,smoothstep(6.0,20.0,px_per_km)),vec3(0.52,0.50,0.46),street*0.22);
 c=mix(c,city,urban*0.9);
 float park=0.0;
 for(int i=0;i<park_count;i++){
  vec4 p=parks[i];
  vec2 d=(uv-p.xy)*map_km/max(p.zw,vec2(0.05));
  park=max(park,1.0-smoothstep(0.65,1.05,length(d)+(vnoise(km*1.3)-0.5)*0.25));
 }
 c=mix(c,vec3(0.09,0.21,0.11)+vec3(0.03)*vnoise(km*3.0),park*0.92);
 return c*(0.92+0.16*fbm(km*1.9));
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
 vec4 own = mix(texture(previous_map,boundary_uv(UV)),texture(TEXTURE,boundary_uv(UV)),t);
 vec3 ground = land_cover(UV);
 // Owned land is tinted with the faction color so the terrain still shows through.
 vec3 land = mix(ground, own.rgb, own.a*tint);
 // Thin, antialiased borders derived from ownership colors directly on the GPU.
 vec2 step_size = min(vec2(0.55)/grid_size,vec2(2.1)/display_size);
 vec4 e = mix(texture(previous_map,boundary_uv(UV+vec2(step_size.x,0.0))),texture(TEXTURE,boundary_uv(UV+vec2(step_size.x,0.0))),t);
 vec4 w = mix(texture(previous_map,boundary_uv(UV-vec2(step_size.x,0.0))),texture(TEXTURE,boundary_uv(UV-vec2(step_size.x,0.0))),t);
 vec4 n = mix(texture(previous_map,boundary_uv(UV+vec2(0.0,step_size.y))),texture(TEXTURE,boundary_uv(UV+vec2(0.0,step_size.y))),t);
 vec4 s = mix(texture(previous_map,boundary_uv(UV-vec2(0.0,step_size.y))),texture(TEXTURE,boundary_uv(UV-vec2(0.0,step_size.y))),t);
 float edge = smoothstep(0.016,0.14,max(length(e-w),length(n-s)));
 // The border takes the color of the owned side, also on the neutral side of the line.
 vec4 side = own;
 if (side.a < 0.5) {
  side = e.a > side.a ? e : side; side = w.a > side.a ? w : side;
  side = n.a > side.a ? n : side; side = s.a > side.a ? s : side;
 }
 // Bold outline a little brighter than the fill, like a clean political map.
 vec3 ink = clamp(side.rgb*1.15+vec3(0.08),0.0,1.0);
 COLOR = vec4(mix(land,ink,edge),1.0);
}
