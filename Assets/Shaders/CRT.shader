// source https://www.shadertoy.com/view/XsjSzR by Timothy Lottes (public domain)

Shader "Hidden/Custom/CRT"
{
    HLSLINCLUDE

    #include "Packages/com.unity.postprocessing/PostProcessing/Shaders/StdLib.hlsl"

    TEXTURE2D_SAMPLER2D(_MainTex, sampler_MainTex);
    SamplerState sampler_Point_Clamp;
    float4 _MainTex_TexelSize;

    float _HardScan;
    float _HardPix;
    float _WarpX;
    float _WarpY;
    float _MaskDark;
    float _MaskLight;
    float _ResolutionDivisor;

    struct Varyings
    {
        float4 vertex : SV_POSITION;
        float2 texcoord : TEXCOORD0;
        float2 texcoordStereo : TEXCOORD1;
    };

    Varyings Vert(AttributesDefault v)
    {
        Varyings o;
        o.vertex = float4(v.vertex.xy, 0.0, 1.0);
        float2 texcoord = TransformTriangleVertexToUV(v.vertex.xy);

        #if UNITY_UV_STARTS_AT_TOP
            texcoord = texcoord * float2(1.0, -1.0) + float2(0.0, 1.0);
        #endif

        o.texcoordStereo = TransformStereoScreenSpaceTex(texcoord, 1.0);
        o.texcoord = texcoord;
        return o;
    }

    float ToLinear1(float c)
    {
        return (c <= 0.04045) ? (c / 12.92) : pow((c + 0.055) / 1.055, 2.4);
    }

    float3 ToLinear(float3 c)
    {
        return float3(ToLinear1(c.r), ToLinear1(c.g), ToLinear1(c.b));
    }

    float ToSrgb1(float c)
    {
        return (c < 0.0031308) ? (c * 12.92) : (1.055 * pow(c, 0.41666) - 0.055);
    }

    float3 ToSrgb(float3 c)
    {
        return float3(ToSrgb1(c.r), ToSrgb1(c.g), ToSrgb1(c.b));
    }

    float2 EmuRes()
    {
        return max(_MainTex_TexelSize.zw / max(_ResolutionDivisor, 1.0), 1.0);
    }

    float3 Fetch(float2 pos, float2 off)
    {
        float2 res = EmuRes();
        pos = floor(pos * res + off) / res;
        if (max(abs(pos.x - 0.5), abs(pos.y - 0.5)) > 0.5)
            return 0.0;

        return ToLinear(SAMPLE_TEXTURE2D_LOD(_MainTex, sampler_Point_Clamp, pos, -16.0).rgb);
    }

    float2 Dist(float2 pos)
    {
        float2 res = EmuRes();
        pos = pos * res;
        return -((pos - floor(pos)) - 0.5);
    }

    float Gaus(float pos, float scale)
    {
        return exp2(scale * pos * pos);
    }

    float3 Horz3(float2 pos, float off)
    {
        float3 b = Fetch(pos, float2(-1.0, off));
        float3 c = Fetch(pos, float2( 0.0, off));
        float3 d = Fetch(pos, float2( 1.0, off));
        float dst = Dist(pos).x;
        float scale = _HardPix;
        float wb = Gaus(dst - 1.0, scale);
        float wc = Gaus(dst + 0.0, scale);
        float wd = Gaus(dst + 1.0, scale);
        return (b * wb + c * wc + d * wd) / (wb + wc + wd);
    }

    float3 Horz5(float2 pos, float off)
    {
        float3 a = Fetch(pos, float2(-2.0, off));
        float3 b = Fetch(pos, float2(-1.0, off));
        float3 c = Fetch(pos, float2( 0.0, off));
        float3 d = Fetch(pos, float2( 1.0, off));
        float3 e = Fetch(pos, float2( 2.0, off));
        float dst = Dist(pos).x;
        float scale = _HardPix;
        float wa = Gaus(dst - 2.0, scale);
        float wb = Gaus(dst - 1.0, scale);
        float wc = Gaus(dst + 0.0, scale);
        float wd = Gaus(dst + 1.0, scale);
        float we = Gaus(dst + 2.0, scale);
        return (a * wa + b * wb + c * wc + d * wd + e * we) / (wa + wb + wc + wd + we);
    }

    float Scan(float2 pos, float off)
    {
        float dst = Dist(pos).y;
        return Gaus(dst + off, _HardScan);
    }

    float3 Tri(float2 pos)
    {
        float3 a = Horz3(pos, -1.0);
        float3 b = Horz5(pos,  0.0);
        float3 c = Horz3(pos,  1.0);
        float wa = Scan(pos, -1.0);
        float wb = Scan(pos,  0.0);
        float wc = Scan(pos,  1.0);
        return a * wa + b * wb + c * wc;
    }

    float2 Warp(float2 pos)
    {
        float2 warp = float2(_WarpX, _WarpY);
        pos = pos * 2.0 - 1.0;
        pos *= float2(1.0 + (pos.y * pos.y) * warp.x, 1.0 + (pos.x * pos.x) * warp.y);
        return pos * 0.5 + 0.5;
    }

    float3 Mask(float2 pos)
    {
        pos.x += pos.y * 3.0;
        float3 mask = float3(_MaskDark, _MaskDark, _MaskDark);
        pos.x = frac(pos.x / 6.0);
        if (pos.x < 0.333) mask.r = _MaskLight;
        else if (pos.x < 0.666) mask.g = _MaskLight;
        else mask.b = _MaskLight;
        return mask;
    }

    float4 Frag(Varyings i) : SV_Target
    {
        float2 pos = Warp(i.texcoord);
        float3 rgbLin = Tri(pos);

        float2 fragCoord = i.texcoord * _MainTex_TexelSize.zw;
        rgbLin *= Mask(fragCoord);

        float3 rgb = ToSrgb(rgbLin);
        return float4(saturate(rgb), 1.0);
    }

    ENDHLSL

    SubShader
    {
        Cull Off
        ZWrite Off
        ZTest Always

        Pass
        {
            HLSLPROGRAM
                #pragma vertex Vert
                #pragma fragment Frag
            ENDHLSL
        }
    }

    Fallback Off
}
