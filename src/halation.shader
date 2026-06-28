// Halation — débordement chaud des hautes lumières

uniform float  threshold = 0.65;          // seuil hautes lumières (0..1)
uniform float  radius    = 18.0;          // rayon du halo, en pixels
uniform float  intensity = 1.0;           // force du halo
uniform int    quality   = 32;            // nombre d'échantillons (8..64)
uniform float4 tint      = {1.0, 0.35, 0.12, 1.0}; // teinte du halo

// Extrait uniquement la part « hautes lumières » d'un pixel
float3 highlightAt(float2 uv)
{
    float3 c   = image.Sample(textureSampler, uv).rgb;
    float  lum = dot(c, float3(0.2126, 0.7152, 0.0722));
    float  mask = smoothstep(threshold, threshold + 0.15, lum);
    return c * mask;
}

float4 mainImage(VertData v_in) : TARGET
{
    float4 base  = image.Sample(textureSampler, v_in.uv);
    float2 texel = 1.0 / uv_size;
    const float goldenAngle = 2.39996323;

    float3 glow  = float3(0.0, 0.0, 0.0);
    float  total = 0.0;

    // Flou de disque par échantillonnage en spirale (angle d'or)
    for (int i = 0; i < quality; i++)
    {
        float  t = ((float)i + 0.5) / (float)quality;
        float  r = sqrt(t) * radius;
        float  a = (float)i * goldenAngle;
        float2 offset = float2(cos(a), sin(a)) * r * texel;

        float w = 1.0 - t;
        glow  += highlightAt(v_in.uv + offset) * w;
        total += w;
    }

    glow /= max(total, 0.0001);

    // Halo teinté, ajouté en blend « screen »
    float3 warmGlow = glow * tint.rgb * intensity;
    float3 outRgb   = base.rgb + warmGlow * (1.0 - base.rgb);

    return float4(outRgb, base.a);
}
