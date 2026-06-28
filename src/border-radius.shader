// Coins arrondis (border-radius) pour n'importe quelle source OBS

uniform float radius = 40.0;      // rayon des coins, en pixels
uniform float smoothing = 1.5;    // anti-aliasing du bord, en pixels

// Signed distance function d'un rectangle arrondi
float sdRoundBox(float2 p, float2 b, float r)
{
    float2 q = abs(p) - b + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, float2(0.0, 0.0))) - r;
}

float4 mainImage(VertData v_in) : TARGET
{
    float4 color = image.Sample(textureSampler, v_in.uv);

    float2 size     = uv_size;               // taille de la source en pixels (built-in)
    float2 p        = (v_in.uv - 0.5) * size; // coordonnées pixel depuis le centre
    float2 halfSize = size * 0.5;

    // Empêche le rayon de dépasser la moitié du plus petit côté
    float r = min(radius, min(halfSize.x, halfSize.y));

    float dist  = sdRoundBox(p, halfSize, r);
    float alpha = 1.0 - smoothstep(-smoothing, smoothing, dist);

    color.a *= alpha;
    return color;
}
