#version 460 core

// ============================================================================
// Liquid Glass — 液态玻璃折射 shader
//
// 思路（Flutter 限制下的可行方案）：
//   Flutter 的 FragmentShader 无法直接读取 framebuffer 背景，
//   因此由 Dart 侧先把背景区域截成 ui.Image 作为纹理传入，
//   本 shader 对该纹理做「法线折射采样」，从而产生真实的背景扭曲。
//
// uniform 约定（顺序固定，Dart 侧按此顺序 setFloat）：
//   0-1  uSize           画布尺寸（逻辑像素）
//   2    uRadius         圆角半径
//   3    uBorderWidth    边缘厚度
//   4    uRefraction     折射强度（0 = 不扭曲）
//   5    uBlurRadius     边缘模糊半径
//   6    uHighlight      高光强度
//   7    uTintOpacity    玻璃染色透明度
//   8    uTime           动画时间（秒）
//   9-12 uTint           玻璃染色 RGBA
//   13-16 uAccent        品牌色 RGBA（用于内缘辉光）
//   17-18 uOffset        控件在背景纹理中的左上角像素坐标
//   19-20 uBackdropSize  背景纹理总尺寸（像素）
// ============================================================================

#include <flutter/runtime_effect.glsl>

uniform vec2  uSize;
uniform float uRadius;
uniform float uBorderWidth;
uniform float uRefraction;
uniform float uBlurRadius;
uniform float uHighlight;
uniform float uTintOpacity;
uniform float uTime;
uniform vec4  uTint;
uniform vec4  uAccent;
uniform vec2  uOffset;
uniform vec2  uBackdropSize;

uniform sampler2D uBackdrop;

out vec4 FragColor;

// Flutter 使用 main() 内 return 语义，见下方

// ---------------------------------------------------------------- 工具函数

// 圆角矩形有符号距离场（SDF）：内部为负，边界为 0
float sdRoundRect(vec2 p, vec2 halfSize, float r) {
    vec2 q = abs(p) - halfSize + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0))) - r;
}

// 平滑阶跃，用于抗锯齿
float smoothStepPx(float d, float px) {
    return 1.0 - smoothstep(-px, px, d);
}

// 简易噪声（用于玻璃表面的细微不均）
float hash21(vec2 p) {
    p = fract(p * vec2(234.34, 435.345));
    p += dot(p, p + 34.23);
    return fract(p.x * p.y);
}

float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
               u.y);
}

// ---------------------------------------------------------------- 主函数

void main() {
    vec2 uv = FlutterFragCoord().xy;
    vec2 center = uSize * 0.5;
    vec2 halfSize = uSize * 0.5;

    // 以中心为原点的坐标
    vec2 p = uv - center;

    // 圆角矩形 SDF
    float r = min(uRadius, min(halfSize.x, halfSize.y));
    float dist = sdRoundRect(p, halfSize, r);

    // 完全在外部 → 丢弃
    float aa = 1.0;
    float inside = smoothStepPx(dist, aa);
    if (inside <= 0.001) {
        FragColor = vec4(0.0);
        return;
    }

    // ---------------- 折射：沿 SDF 梯度偏移采样 ----------------
    // 梯度指向外部，取负得到向内的法线
    vec2 grad = vec2(
        sdRoundRect(p + vec2(0.75, 0.0), halfSize, r) - sdRoundRect(p - vec2(0.75, 0.0), halfSize, r),
        sdRoundRect(p + vec2(0.0, 0.75), halfSize, r) - sdRoundRect(p - vec2(0.0, 0.75), halfSize, r)
    );
    vec2 normal = normalize(grad + vec2(1e-6));

    // 边缘处折射最强，中心接近 0（模拟玻璃透镜效应）
    float edgeFactor = smoothstep(0.0, uBorderWidth * 3.0, -dist);
    float bend = (1.0 - edgeFactor) * uRefraction;

    // 采样背景：控件的像素 (uv) + 在整块背景中的偏移 (uOffset) → 背景纹理 UV
    // 注意：背景截图按 1.0x 像素密度生成，与逻辑像素一致
    vec2 backdropUv = (uOffset + uv + normal * bend) / uBackdropSize;
    backdropUv = clamp(backdropUv, vec2(0.001), vec2(0.999));

    // 边缘处做多次采样模拟模糊
    vec4 bg;
    if (bend > 0.0001) {
        vec4 acc = vec4(0.0);
        float total = 0.0;
        const int TAPS = 6;
        for (int i = 0; i < TAPS; i++) {
            float t = float(i) / float(TAPS - 1);
            float ang = t * 6.283184 + uTime * 0.12;
            vec2 off = vec2(cos(ang), sin(ang)) * uBlurRadius * bend * 0.02;
            vec2 su = clamp((uOffset + uv + off) / uBackdropSize, vec2(0.001), vec2(0.999));
            acc += texture(uBackdrop, su);
            total += 1.0;
        }
        bg = acc / total;
    } else {
        bg = texture(uBackdrop, backdropUv);
    }

    // ---------------- 玻璃本体着色 ----------------
    // 基础染色
    vec3 glass = mix(bg.rgb, uTint.rgb, uTint.a * uTintOpacity);

    // 边缘高光：菲涅尔项，越靠边越亮
    float fresnel = pow(1.0 - edgeFactor, 2.2);
    glass += vec3(fresnel) * uHighlight * 0.55;

    // 内缘辉光（品牌色）
    float rim = smoothstep(0.0, 3.0, -dist - (uBorderWidth - 1.0))
              * (1.0 - smoothstep(0.0, uBorderWidth * 2.5, -dist));
    glass = mix(glass, uAccent.rgb, rim * uAccent.a * 0.30);

    // 左上方向的整体高光（玻璃厚度感）
    vec2 lightDir = normalize(vec2(-0.6, -0.8));
    float ldot = max(dot(normalize(p + vec2(1e-6)), lightDir), 0.0);
    glass += vec3(ldot * ldot) * uHighlight * 0.10;

    // 表面细微不均（让玻璃不呆板）
    float grain = noise2(p * 0.06 + uTime * 0.05) - 0.5;
    glass += grain * 0.012;

    // ---------------- 描边 ----------------
    float border = smoothstep(0.0, uBorderWidth, -dist);
    vec3 borderCol = mix(vec3(1.0), uTint.rgb, 0.25);
    glass = mix(glass, borderCol, border * 0.55);

    // 抗锯齿边缘柔化
    float alpha = inside;

    FragColor = vec4(clamp(glass, 0.0, 1.0), alpha);
}
