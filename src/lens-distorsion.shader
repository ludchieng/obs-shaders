// Lens Distortion — barillet / coussinet + aberration chromatique

uniform float amount      = 0.30;  // < 0 = coussinet, 0 = neutre, > 0 = barillet
uniform float zoom        = 1.0;   // recadre pour cacher les bords (1.0 = aucun)
uniform float chromatic   = 0.30;  // décalage RVB sur les bords (0 = désactivé)

// Applique la distorsion radiale à une coordonnée centrée, scalée par k
float2 distort(float2 cc, float k)
{
    float r2 = dot(cc, cc);                 // distance² au centre
    return cc * (1.0 + k * r2);             // déplacement croissant vers les bords
}

float4 mainImage(VertData v_in) : TARGET
{
    // Coordonnées centrées sur [-1, 1], corrigées du ratio d'image
    float2 center = v_in.uv - 0.5;
    float  aspect = uv_size.x / uv_size.y;
    center.x *= aspect;

    center /= zoom;

    // Échantillonnage RVB séparé : chaque canal a une force légèrement différente
    float kR = amount * (1.0 + 0.10 * chromatic);
    float kG = amount;
    float kB = amount * (1.0 - 0.10 * chromatic);

    float2 uvR = distort(center, kR);
    float2 uvG = distort(center, kG);
    float2 uvB = distort(center, kB);

    // Retour en coordonnées texture [0, 1]
    uvR.x /= aspect; uvR += 0.5;
    uvG.x /= aspect; uvG += 0.5;
    uvB.x /= aspect; uvB += 0.5;

    float r = image.Sample(textureSampler, uvR).r;
    float g = image.Sample(textureSampler, uvG).g;
    float b = image.Sample(textureSampler, uvB).b;

    // Alpha pris sur le canal vert (la géométrie de référence)
    float a = image.Sample(textureSampler, uvG).a;

    // Coupe ce qui sort du cadre pour éviter le bord étiré/répété
    float2 outOfBounds = step(uvG, float2(0.0, 0.0)) + step(float2(1.0, 1.0), uvG);
    if (outOfBounds.x + outOfBounds.y > 0.0)
        a = 0.0;

    return float4(r, g, b, a);
}
