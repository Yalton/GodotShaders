shader_type canvas_item;

uniform vec2 wave_direction = vec2(1.0, 0.5); // Direction of the wave
uniform float wave_speed = 2.0; // Speed of the wave animation
uniform float wave_frequency = 10.0; // Frequency of the waves
uniform float wave_amplitude = 0.03; // Amplitude of the displacement
uniform float line_thickness = 0.02; // Thickness of the wavy lines
uniform float contrast = 1.2; // Contrast enhancement
uniform vec4 light_color : source_color = vec4(0.7, 0.7, 0.7, 1.0); // Light grey color
uniform vec4 dark_color : source_color = vec4(0.1, 0.1, 0.1, 1.0); // Dark/black color

void fragment() {
    // Normalize wave direction
    vec2 normalized_direction = normalize(wave_direction);

    // Calculate wave distortion based on time
    float time_factor = TIME * wave_speed;
    float wave_value = sin(dot(UV, normalized_direction) * wave_frequency + time_factor);

    // Create displacement
    vec2 displacement = normalized_direction * wave_value * wave_amplitude;

    // Apply displacement to UV
    vec2 distorted_uv = UV + displacement;

    // Create base pattern (grid-like pattern with waves)
    float pattern = sin(distorted_uv.x * wave_frequency) * sin(distorted_uv.y * wave_frequency);

    // Add second wave layer for more complexity
    pattern += 0.5 * sin(distorted_uv.x * wave_frequency * 2.0 + time_factor) *
                    sin(distorted_uv.y * wave_frequency * 2.0 + time_factor);

    // Enhance contrast
    pattern = (pattern + 1.0) / 2.0; // Normalize to 0-1 range
    pattern = pow(pattern, contrast);

    // Create sharp lines
    float lines = smoothstep(0.5 - line_thickness, 0.5 + line_thickness, pattern);

    // Mix dark and light colors based on the pattern
    COLOR = mix(dark_color, light_color, lines);
}