// Film Grain — grain pellicule animé, modulé par la luminance

uniform float amount     = 0.08;  // force du grain (0..0.3 typique)
uniform float grain_size = 1.5;   // taille du grain, en pixels
uniform float shadow_bias = 1.0;  // 0 = grain uniforme, 1 = surtout dans les tons sombres/moyens
uniform bool  colored    = false; // false = grain monochrome, true = grain RVB

// Bruit pseudo-aléatoire hashé à partir d'une coordonnée
float hash(float2 p)
{
    p = frac(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return frac(p.x * p.y);
}

float4 mainImage(VertData v_in) : TARGET
{
    float4 color = image.Sample(textureSampler, v_in.uv);

    // Coordonnée en "cellules de grain" : pixels / taille, indépendante de la résolution
    float2 cell = floor(v_in.uv * uv_size / max(grain_size, 0.5));

    // Animation : on décale le hash à chaque frame via elapsed_time
    float2 seed = cell + frac(elapsed_time) * 100.0;

    // Bruit centré sur 0 (intervalle [-0.5, 0.5])
    float n  = hash(seed) - 0.5;
    float3 noise;
    if (colored)
        noise = float3(n, hash(seed + 17.0) - 0.5, hash(seed + 41.0) - 0.5);
    else
        noise = float3(n, n, n);

    // Modulation par la luminance : le grain s'efface dans les hautes lumières
    float lum    = dot(color.rgb, float3(0.2126, 0.7152, 0.0722));
    float lumMod = lerp(1.0, 1.0 - lum, shadow_bias); // sombre -> ~1, clair -> ~0

    color.rgb += noise * amount * lumMod;

    return float4(saturate(color.rgb), color.a);
}
