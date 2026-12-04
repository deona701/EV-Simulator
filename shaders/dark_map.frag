#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
};

layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D maskSource;

void main()
{
    vec4 tile = texture(source, qt_TexCoord0);
    float luminance = dot(tile.rgb, vec3(0.299, 0.587, 0.114));
    float detail = 1.0 - luminance;

    // Turn the light OSM canvas into an ink-black navigation surface while
    // retaining roads, boundaries, and labels as quiet silver linework.
    float linework = smoothstep(0.015, 0.98, detail);
    vec3 background = vec3(0.023, 0.030, 0.040);
    vec3 lineColor = vec3(0.27, 0.34, 0.40);
    vec3 mapColor = mix(background, lineColor, linework * 0.62);

    float mask = texture(maskSource, qt_TexCoord0).a;
    fragColor = vec4(mapColor, tile.a * mask) * qt_Opacity;
}
