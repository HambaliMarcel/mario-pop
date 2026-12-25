shader_type canvas_item;

// A cover with a round hole. "open" goes from 0, all covered, to 1, nothing covered.

uniform vec2 center = vec2(640.0, 360.0);
uniform float open : hint_range(0.0, 1.0) = 1.0;

const float FARTHEST = 1500.0;

varying vec2 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float radius = open * FARTHEST - 2.0;
	COLOR.a = smoothstep(radius - 1.0, radius + 1.0, distance(place, center));
}
