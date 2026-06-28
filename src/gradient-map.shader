// Gradient Map / Courbe de transfert de dégradé — blend en %

uniform float4 color_shadow    = {0.05, 0.02, 0.20, 1.0}; // ombres
uniform float4 color_mid       = {0.80, 0.20, 0.45, 1.0}; // tons moyens
uniform float4 color_highlight = {1.00, 0.90, 0.60, 1.0}; // hautes lumières
uniform float  blend_percent   = 100.0;  // 0 % = original, 100 % = effet complet
uniform bool   preserve_luma   = false;

float4 mainImage(VertData v_in) : TARGET
{
    float4 color = image.Sample(textureSampler, v_in.uv);

    // Luminance perçue (Rec. 709)
    float lum = dot(color.rgb, float3(0.2126, 0.7152, 0.0722));

    // Remappage sur le dégradé à 3 paliers
    float3 mapped;
    if (lum < 0.5)
        mapped = lerp(color_shadow.rgb, color_mid.rgb, lum * 2.0);
    else
        mapped = lerp(color_mid.rgb, color_highlight.rgb, (lum - 0.5) * 2.0);

    // Option : conserver la luminosité d'origine
    if (preserve_luma)
    {
        float mappedLum = dot(mapped, float3(0.2126, 0.7152, 0.0722));
        mapped *= (mappedLum > 0.0001) ? (lum / mappedLum) : 1.0;
    }

    // Conversion % -> 0..1, borné pour éviter les valeurs aberrantes
    float blend = clamp(blend_percent, 0.0, 100.0) * 0.01;

    float3 outRgb = lerp(color.rgb, mapped, blend);
    return float4(outRgb, color.a);
}
