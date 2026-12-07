shader_type canvas_item;

// A restrained shimmer for the existing hand-drawn water highlight layer.
// Coordinates are quantized in the node's local pixel space so the shimmer
// stays aligned to the game's pixel-art grid instead of crawling per texel.
uniform float shimmer_strength : hint_range(0.0, 0.08, 0.005) = 0.035;
uniform float shimmer_speed : hint_range(0.0, 2.0, 0.05) = 0.55;
uniform float pixel_block_size : hint_range(1.0, 8.0, 1.0) = 4.0;

varying vec2 water_local_position;

void vertex() {
	water_local_position = VERTEX;
}

void fragment() {
	vec2 pixel_block = floor(water_local_position / pixel_block_size);
	float phase = TIME * shimmer_speed + pixel_block.x * 0.12 + pixel_block.y * 0.08;
	float pulse = 0.5 + 0.5 * sin(phase);
	float highlight = pulse * shimmer_strength;

	// Only lift existing highlight colors; never move pixels or alter alpha.
	COLOR.rgb = min(COLOR.rgb * (1.0 + highlight), vec3(1.0));
}
