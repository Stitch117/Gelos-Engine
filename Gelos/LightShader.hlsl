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
float2 WorldToUV(float3 worldPos)
{
    // Common ndc convertion
    // World to clip space
    float4 world = float4(worldPos, 1.0f);
    float4 viewPos = mul(world, View);
    float4 clipPos = mul(viewPos, Projection);

    // Ndc convertion
    float2 ndc = clipPos.xy / clipPos.w;

    float2 uv;
    uv.x = ndc.x * 0.5f + 0.5f;
    uv.y = 1.0f - (ndc.y * 0.5f + 0.5f);

    return uv;
}

float3 DoPointLight(PS_Input input, LightStruct light) // Light type = 0
{
    // World coord for light and tex coord (0, 1)
    float2 lightCoord = WorldToUV(light.LightPosition.xyz);
    float2 texCoord = input.TexCoord.xy;

    // Radius effected by screen size
    float screenRadius = light.Radius / 1920.0f;
    
    // Radial falloff algorithim
    float dis = distance(texCoord, lightCoord);
    float falloff = saturate(1.0f - dis / screenRadius);
    falloff *= falloff;

    // Final colour calculation
    float3 lightColour = light.LightColour.rgb * light.Intensity * falloff;
    return lightColour;
}

float3 DoSpotLight(PS_Input input, LightStruct light) // Light type = 1
{   
    // World coord for light and tex coord (0, 1)
    float2 lightCoord = WorldToUV(light.LightPosition.xyz);
    float2 texCoord = input.TexCoord.xy;
    
    // Radius effected by screen size
    float screenRadius = light.Radius / 1920.0f;
    
    // Radial falloff algorithim
    float dis = distance(texCoord, lightCoord);
    float falloff = saturate(1.0f - dis / screenRadius);
    falloff *= falloff;
    
    // Spot factor calculation
    float2 toPixel = normalize(texCoord - lightCoord);
    float2 spotDirection = normalize(light.LightDirection.xy);
    float cosAngle = dot(toPixel, spotDirection);
    
    // Cone
    float outerCone = cos(light.ConeAngle / 90.0f);
    float spotFactor = smoothstep(outerCone, 1.0f, cosAngle);
    
    // Final colour calculation
    float3 lightColour = light.LightColour.rgb * light.Intensity * falloff * spotFactor;
    return lightColour;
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
    // Defualt value for light
    float3 lightColour = float3(0.0f, 0.0f, 0.0f);
    
    // Adds lights depending if its active and what type
    for (int i = 0; i < MAX_LIGHTS; i++)
    {
        if (!Lights[i].Enabled)
            continue;
        
        if (Lights[i].LightType == 0)
        {
            lightColour += DoPointLight(input, Lights[i]);
        }
        else if (Lights[i].LightType == 1)
        {
            lightColour += DoSpotLight(input, Lights[i]);
        }
    }
    
    return float4(lightColour, 1.0f);
}