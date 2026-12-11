// Smooth cursor: o cursor desliza da posição anterior até a nova,
// deixando um rastro curto que some. Só desenha durante a animação.

const float DURATION      = 0.13;  // segundos do deslize
const float TRAIL_OPACITY = 0.55;  // intensidade do rastro
const float MAX_JUMP      = 0.45;  // saltos maiores que isso (fração da tela) não animam (clear, scroll)

float sdBox(vec2 p, vec2 center, vec2 halfSize) {
    vec2 d = abs(p - center) - halfSize;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

// Distância até um segmento "grosso" que varre a caixa do cursor de a até b
float sdSweep(vec2 p, vec2 a, vec2 b, vec2 halfSize) {
    vec2 ba = b - a;
    float h = clamp(dot(p - a, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return sdBox(p, a + ba * h, halfSize);
}

float easeOutCubic(float t) { return 1.0 - pow(1.0 - t, 3.0); }

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);

    float t = (iTime - iTimeCursorChange) / DURATION;
    if (t >= 1.0 || iPreviousCursor.z <= 0.0) return;

    // xy = canto superior esquerdo; zw = largura/altura
    vec2 halfSize = iCurrentCursor.zw * 0.5;
    vec2 cur  = iCurrentCursor.xy  + vec2(halfSize.x, -halfSize.y);
    vec2 prev = iPreviousCursor.xy + vec2(iPreviousCursor.z, -iPreviousCursor.w) * 0.5;

    if (distance(cur, prev) > MAX_JUMP * length(iResolution.xy)) return;

    t = clamp(t, 0.0, 1.0);
    vec2 head = mix(prev, cur, easeOutCubic(t));   // ponta rápida
    vec2 tail = mix(prev, cur, t * t);             // cauda atrasada

    float d = sdSweep(fragCoord, tail, head, halfSize);
    float a = smoothstep(1.0, -1.0, d) * TRAIL_OPACITY * (1.0 - t);

    fragColor.rgb = mix(fragColor.rgb, iCurrentCursorColor.rgb, a);
}
