// Thermal
// --- Réglages tonals (appliqués au gris avant le mapping) ---
uniform float gain     = 1.0;   // multiplie le gris (0..4)
uniform float offset   = 0.0;   // décale la rampe (-1..1)
uniform float contrast = 1.0;   // pivote autour de 0.5 (0..4)

// --- Palette : 7 paliers du plus froid (0) au plus chaud (1) ---
uniform float4 col0 = {0.00, 0.00, 0.00, 1.0}; // noir
uniform float4 col1 = {0.10, 0.00, 0.30, 1.0}; // bleu profond
uniform float4 col2 = {0.50, 0.00, 0.50, 1.0}; // violet/magenta
uniform float4 col3 = {0.90, 0.10, 0.10, 1.0}; // rouge
uniform float4 col4 = {1.00, 0.50, 0.00, 1.0}; // orange
uniform float4 col5 = {1.00, 0.90, 0.20, 1.0}; // jaune
uniform float4 col6 = {1.00, 1.00, 1.00, 1.0}; // blanc

float greyScale(float3 c) {
    return 0.29 * c.r + 0.60 * c.g + 0.11 * c.b;
}

// Mappe t (0..1) sur le dégradé à 7 paliers équirépartis
float3 palette(float t) {
    t = saturate(t) * 6.0;                 // 0..6
    if (t < 1.0) return lerp(col0.rgb, col1.rgb, t);
    if (t < 2.0) return lerp(col1.rgb, col2.rgb, t - 1.0);
    if (t < 3.0) return lerp(col2.rgb, col3.rgb, t - 2.0);
    if (t < 4.0) return lerp(col3.rgb, col4.rgb, t - 3.0);
    if (t < 5.0) return lerp(col4.rgb, col5.rgb, t - 4.0);
    return              lerp(col5.rgb, col6.rgb, t - 5.0);
}

float4 mainImage(VertData v_in) : TARGET
{
    float4 c = image.Sample(textureSampler, v_in.uv);

    float v = greyScale(c.rgb);

    // Pipeline tonal : gain (×) -> offset (+) -> contraste (autour de 0.5)
    v = v * gain;
    v = v + offset;
    v = (v - 0.5) * contrast + 0.5;
    v = saturate(v);

    float3 h = palette(v);
    return float4(h, c.a);
}
