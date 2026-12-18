shader_type canvas_item;
render_mode unshaded;
// TEXTURE: ownership map. RGB = faction color, A = 1 when owned, 0 when neutral.
uniform sampler2D previous_map : filter_linear, repeat_disable;
uniform float transition : hint_range(0.0, 1.0) = 1.0;
uniform vec2 grid_size = vec2(448.0,284.0);
uniform vec2 display_size = vec2(1000.0,620.0);
uniform vec2 map_km = vec2(80.5,51.0);
// Built-up areas (uv.x, uv.y, radius km, density) and parks (uv.x, uv.y, half-size km x/y).
uniform vec4 towns[64];
uniform int town_count = 0;
uniform vec4 parks[32];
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
 vec3 roofs=mix(vec3(0.33,0.33,0.33),vec3(0.46,0.44,0.40),vnoise(g*1.6));
 vec3 city=mix(mix(vec3(0.38,0.37,0.35),roofs,smoothstep(6.0,20.0,px_per_km)),vec3(0.52,0.50,0.46),street*0.22);
 c=mix(c,city,urban*0.9);
 float park=0.0;
 for(int i=0;i<park_count;i++){
  vec4 p=parks[i];
  vec2 d=(uv-p.xy)*map_km/max(p.zw,vec2(0.05));
  park=max(park,1.0-smoothstep(0.65,1.05,length(d)+(vnoise(km*1.3)-0.5)*0.25));
 }
 c=mix(c,vec3(0.09,0.21,0.11)+vec3(0.03)*vnoise(km*3.0),park*0.92);
 return c*(0.95+0.08*fbm(km*1.9));
}
// Pick the ownership label with the largest smoothed weight among the 3x3
// nearest grid points (quadratic B-spline weights). This turns the coarse
// ownership grid into smooth, rounded, resolution-independent contours.
void classify(vec4 col[9], float w[9], out vec4 top, out vec4 sec, out float margin){
 float best=-1.0; int bi=0;
 for(int i=0;i<9;i++){
  if(w[i]<=0.0) continue;
  float sum=0.0;
  for(int j=0;j<9;j++){ if(distance(col[i],col[j])<0.004) sum+=w[j]; }
  if(sum>best){best=sum;bi=i;}
 }
 top=col[bi];sec=top;
 float second=0.0;
 for(int i=0;i<9;i++){
  if(w[i]<=0.0 || distance(col[i],top)<0.004) continue;
  float sum=0.0;
  for(int j=0;j<9;j++){ if(distance(col[i],col[j])<0.004) sum+=w[j]; }
  if(sum>second){second=sum;sec=col[i];}
 }
 margin=best-second;
}
vec3 paint(vec4 top, vec4 sec, float px, vec3 ground){
 // Owned land gets the faction color over the terrain; neutral land is slightly muted.
 vec3 land = top.a>0.5 ? mix(ground, top.rgb, tint) : mix(ground, vec3(0.60,0.60,0.55), 0.16);
 if (top.a<0.5 && sec.a<0.5){
  // Border between two neutral local groups: thin, soft gray.
  float edge = 1.0-smoothstep(0.8,1.8,px);
  return mix(land, vec3(0.84,0.82,0.74), edge*0.7);
 }
 vec4 side = top.a>0.5 ? top : sec;
 // Bold outline a little brighter than the fill, like a clean political map.
 vec3 ink = clamp(side.rgb*1.15+vec3(0.08),0.0,1.0);
 float edge = 1.0-smoothstep(1.3,2.5,px);
 return mix(land, ink, edge);
}
void fragment() {
 float t = smoothstep(0.0,1.0,transition);
 vec3 ground = land_cover(UV);
 vec2 cell = UV*grid_size-vec2(0.5);
 vec2 c0 = floor(cell+vec2(0.5));
 vec2 d = cell-c0;
 vec3 wx = vec3(0.5*(0.5-d.x)*(0.5-d.x), 0.75-d.x*d.x, 0.5*(0.5+d.x)*(0.5+d.x));
 vec3 wy = vec3(0.5*(0.5-d.y)*(0.5-d.y), 0.75-d.y*d.y, 0.5*(0.5+d.y)*(0.5+d.y));
 ivec2 hi = ivec2(grid_size)-ivec2(1);
 vec4 now_c[9]; vec4 old_c[9]; float w[9];
 for(int j=0;j<3;j++){
  for(int i=0;i<3;i++){
   ivec2 p = clamp(ivec2(c0)+ivec2(i-1,j-1),ivec2(0),hi);
   int k = j*3+i;
   now_c[k] = texelFetch(TEXTURE,p,0);
   old_c[k] = texelFetch(previous_map,p,0);
   w[k] = wx[i]*wy[j];
  }
 }
 vec4 top; vec4 sec; float margin;
 classify(now_c,w,top,sec,margin);
 vec4 ptop; vec4 psec; float pmargin;
 classify(old_c,w,ptop,psec,pmargin);
 // Distance to the border in screen pixels, from how fast the margin changes.
 float px = margin/max(fwidth(margin),1e-4);
 float ppx = pmargin/max(fwidth(pmargin),1e-4);
 vec3 now = paint(top,sec,px,ground);
 vec3 before = paint(ptop,psec,ppx,ground);
 COLOR = vec4(mix(before,now,t),1.0);
}
