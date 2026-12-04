#version 330

// Hand Outline -- draws a white outline plus a soft glow around the item you hold in first person.
//
// The idea is taken from the "item_aura" shader of SoberClient (GPL-3.0): the hand is the only thing
// drawn after the depth buffer is cleared, so "depth < 1.0" marks exactly the pixels of the held item.
// Around those pixels we look in 24 directions to find the edge ring and a wider glow.
// See NOTICE.md.

uniform sampler2D InSampler;       // the finished frame (color)
uniform sampler2D InDepthSampler;  // the main depth buffer

layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 InSize;
};

layout(std140) uniform OutlineConfig {
    vec4 OutlineColor;  // rgb = outline color, a = overall strength
    float Width;        // outline thickness in pixels at 1080p
    float Glow;         // extra soft glow size in pixels at 1080p
};

in vec2 texCoord;

out vec4 fragColor;

// 24 directions, 15 degrees apart (cos, sin), so no trigonometry runs per pixel
const vec2 DIRS[24] = vec2[24](
    vec2(1.0, 0.0), vec2(0.9659258, 0.2588190), vec2(0.8660254, 0.5), vec2(0.7071068, 0.7071068),
    vec2(0.5, 0.8660254), vec2(0.2588190, 0.9659258), vec2(0.0, 1.0), vec2(-0.2588190, 0.9659258),
    vec2(-0.5, 0.8660254), vec2(-0.7071068, 0.7071068), vec2(-0.8660254, 0.5), vec2(-0.9659258, 0.2588190),
    vec2(-1.0, 0.0), vec2(-0.9659258, -0.2588190), vec2(-0.8660254, -0.5), vec2(-0.7071068, -0.7071068),
    vec2(-0.5, -0.8660254), vec2(-0.2588190, -0.9659258), vec2(0.0, -1.0), vec2(0.2588190, -0.9659258),
    vec2(0.5, -0.8660254), vec2(0.7071068, -0.7071068), vec2(0.8660254, -0.5), vec2(0.9659258, -0.2588190)
);

// 1.0 where the held item was drawn, 0.0 everywhere else
float coverage(vec2 uv) {
    return step(texture(InDepthSampler, uv).r, 0.99999);
}

void main() {
    vec4 scene = texture(InSampler, texCoord);

    // Inside the item itself: leave the picture untouched.
    if (coverage(texCoord) > 0.5) {
        fragColor = vec4(scene.rgb, 1.0);
        return;
    }

    vec2 px = 1.0 / OutSize;
    float scale = max(OutSize.y / 1080.0, 1.0);
    float width = Width * scale;
    float glow = Glow * scale;

    // Quick look first: nearly all of the screen is far from the item, so a few samples decide that.
    float near = 0.0;
    for (int i = 0; i < 24; i += 3) {
        vec2 d = DIRS[i] * px;
        near = max(near, coverage(texCoord + d * width * 0.5));
        near = max(near, coverage(texCoord + d * width));
        near = max(near, coverage(texCoord + d * (width + glow * 0.45)));
        near = max(near, coverage(texCoord + d * (width + glow)));
    }
    if (near < 0.5) {
        fragColor = vec4(scene.rgb, 1.0);
        return;
    }

    float edge = 0.0;
    float soft = 0.0;
    for (int i = 0; i < 24; i++) {
        vec2 d = DIRS[i] * px;
        edge = max(edge, coverage(texCoord + d * width));
        edge = max(edge, coverage(texCoord + d * width * 0.5));
        soft += coverage(texCoord + d * (width + glow * 0.45)) * 0.6 + coverage(texCoord + d * (width + glow)) * 0.4;
    }
    soft /= 24.0;

    float alpha = max(edge, clamp(soft * 2.4, 0.0, 1.0) * 0.7) * OutlineColor.a;
    vec3 color = mix(OutlineColor.rgb, vec3(1.0), edge * 0.12);
    fragColor = vec4(mix(scene.rgb, color, alpha), 1.0);
}
