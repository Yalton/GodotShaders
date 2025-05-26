shader_type canvas_item;

// quadratic polynomial from https://iquilezles.org/articles/smin/
float smin( float a, float b, float k )
{
    k *= 4.0;
    float h = max( k-abs(a-b), 0.0 )/k;
    return min(a,b) - h*h*k*(1.0/4.0);
}

vec3 palette(float t) {
    return .5+.5*cos(vec3(1.0, 1.0, 0.5)*(t+vec3(.8,.9,.3)));
}

mat2 rot2D(float angle){
    float s = sin(angle);
    float c = cos(angle);
    return mat2(vec2(c, -s), vec2(s, c));
}

float sdSphere(vec3 p , float s){
	return length(p) - s;
}

float sdCutTopSphere(vec3 p , float cut_height, float r){
	if (p.y < cut_height){
		return length(p) - r;
	}else{
		return 1.0;
	}
}

float sdCylinder( vec3 p, float h, float r )
{
  vec2 d = abs(vec2(length(p.xz),p.y)) - vec2(r,h);
  return min(max(d.x,d.y),0.0) + length(max(d,0.0));
}

float sdSpenis(vec3 p){ //centered at origin and bounded in [-0.5, 0.5]^3
	float mixing = 0.1;
	float ball_radius = 0.05;

	float b1 = sdSphere(p - vec3(0.06, 0.18, 0.0), ball_radius);
	float b2 = sdSphere(p - vec3(-0.06, 0.23, 0.0), ball_radius);
	float shaft = sdCylinder(p - vec3(0.0, 0.05, 0.0), 0.18, ball_radius * 1.2);
	float head = sdCutTopSphere(p - vec3(0.0, -0.14, 0.0), ball_radius * 0.55, ball_radius * 1.5);

	return smin(min(b1, b2), smin(shaft, head, 0.01), 0.02);
}

float map(vec3 p){ //using SDF see if we hit the map/scene
	p.z += TIME * .4; // Forward movement
    // Space repetition
    p.xy = fract(p.xy) - .5;     // spacing: 1
    p.z =  mod(p.z, .8) - .4; // spacing: .25
    p.xy *= rot2D(TIME);
    return sdSpenis(p);
}

void fragment() {
    vec2 uv = 2.0 * UV.xy - 1.0; //normalized to [-1,1]^2

	//initialize raymarching
	vec3 ro = vec3(0, 0, -3); //ray origin
	vec3 rd = normalize(vec3(uv, 1)); //ray direction
	vec3 col = vec3(0); //final color

	float t = 0.0; //total distance traveled
	vec2 m = vec2(cos(TIME*.1), sin(TIME*.4));
	//raymarching here
	int i;
	float max_depth = 200.0;
	int max_iter = 500;
	for(int i = 0; i < max_iter; i++){
		vec3 p = ro + rd * t; //position along the ray

        p.xy *= rot2D(t*.15 * m.x);     // rotate ray around z-axis
        p.y += sin(t*(m.y+1.)*.5)*.35;  // wiggle ray

		float d = map(p); //distance to closest object in scene
		t+=d; //move along ray
		if(d < 0.001 || t > max_depth) break; //too close to object or too far from camera
	}
	//col = vec3(float(i) * t * 0.03) / float(max_iter);
	col = col = palette(t*.2 + float(i)*.5);
    COLOR = vec4(col, 1.0);
}