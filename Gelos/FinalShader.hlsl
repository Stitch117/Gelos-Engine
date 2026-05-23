#include "SharedDefines.h"

//--------------------------------------------------------------------------------------
// Constant Buffer Variables
//--------------------------------------------------------------------------------------
cbuffer ConstantBuffer : register(b0)
{
    float4x4 World;
    float4x4 View;
    float4x4 Projection;
}

struct LightStruct
{
    float4 LightPosition;
    float4 LightDirection;
    float4 LightColour;
    float Radius;
    float Intensity;
    float ConeAngle;
    float Padding0;
    uint Enabled;
    uint LightType;
    uint Padding1;
    uint Padding2;
};

cbuffer LightConstantBuffer : register(b1)
{
    LightStruct Lights[MAX_LIGHTS];
}

//--------------------------------------------------------------------------------------
// Variables
//--------------------------------------------------------------------------------------
Texture2D sceneTex : register(t0);
Texture2D lightTex : register(t1);
Texture2D shadowTex : register(t2);
SamplerState bilinearSampler : register(s0);

//--------------------------------------------------------------------------------------
// Structs
//--------------------------------------------------------------------------------------
struct PS_Input
{
    float4 Position : SV_Position;
    float2 TexCoord : TEXCOORD0;
};

//--------------------------------------------------------------------------------------
// Helper Functions
//--------------------------------------------------------------------------------------
float3 DoDirectionLight(LightStruct light) // Light type = 2
{
    float2 lightDirection = normalize(light.LightDirection.xy);
    float directionFactor = saturate(dot(float2(0, 1), -lightDirection));

    return light.LightColour.rgb * light.Intensity * directionFactor;
}

//--------------------------------------------------------------------------------------
// Vertex Shader
//--------------------------------------------------------------------------------------
PS_Input VS_Main(uint id : SV_VertexID)
{
    PS_Input output;
    
    // This create a full screen triangle for post processing
    float2 position[3] =
    {
        float2(-1.0f, -1.0f),
        float2(-1.0f, 3.0f),
        float2(3.0f, -1.0f)
    };

    float2 texCoord[3] =
    {
        float2(0.0f, 1.0f),
        float2(0.0f, -1.0f),
        float2(2.0f, 1.0f)
    };

    output.Position = float4(position[id], 0.0f, 1.0f);
    output.TexCoord = texCoord[id];
    
    return output;
}

//--------------------------------------------------------------------------------------
// Pixel Shader
//--------------------------------------------------------------------------------------
float4 PS_Main(PS_Input input) : SV_Target
{
    float3 sceneColour = sceneTex.Sample(bilinearSampler, input.TexCoord).rgb;
    float3 lightColour = lightTex.Sample(bilinearSampler, input.TexCoord).rgb;
    float shadowColour = shadowTex.Sample(bilinearSampler, input.TexCoord).r;
    
    // Does the global light (directional light)
    float3 globalLight = float3(0.0f, 0.0f, 0.0f);
    
    // Some ambient light for brightness
    float3 ambient = float3(0.2f, 0.2f, 0.2f);
    
    for (int i = 0; i < MAX_LIGHTS; i++)
    {
        if (!Lights[i].Enabled)
            continue;
        
        if (Lights[i].LightType == 2)
        {
            globalLight += DoDirectionLight(Lights[i]);
        }
    }
    
    // Combine lights with shadows
    float3 totalLight = lightColour + globalLight;
    float3 lit = totalLight * shadowColour;

    // Give ambient light to final light result
    float3 finalLightColour = ambient + lit;
    
    // Clamp the intensity
    finalLightColour = saturate(finalLightColour);
    
    // Apply lights/shadows to scene
    float3 finalColour = sceneColour * finalLightColour;
    
    // Output final result
    return float4(finalColour, 1.0f);
}