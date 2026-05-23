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

cbuffer ShadowConstantBuffer : register(b2)
{
    float4 EdgeA;
    float4 EdgeB;
    float4 LightPosition;
    float4 LightDirection;
    uint ShadowType; // 0 = Hard Shadows, 1 = Hard Shadows Plus, 2 = Soft Shadows, 3 = Soft Shadows Plus
    uint ShadowOccluded;
    uint LightType;
    float LightRadius;
}

//--------------------------------------------------------------------------------------
// Variables
//--------------------------------------------------------------------------------------
Texture2D diffuseTex : register(t0);
SamplerState bilinearSampler : register(s0);

//--------------------------------------------------------------------------------------
// Structs
//--------------------------------------------------------------------------------------
struct VS_Input
{
    float4 Position : POSITION;
    float2 TexCoord : TEXCOORD0;
};

struct PS_Input
{
    float4 Position : SV_Position;
    float4 WorldPos : POSITION;
    float2 TexCoord : TEXCOORD0;
};

//--------------------------------------------------------------------------------------
// Vertex Shader
//--------------------------------------------------------------------------------------
PS_Input VS_Main(VS_Input input)
{
    PS_Input output;
    
    // Selects the edge
    float3 edgePoint = lerp(EdgeA.xyz, EdgeB.xyz, input.TexCoord.x);
    
    // Calculates direction from the light to the edge point (point and spot)
    float3 direction = normalize(edgePoint - LightPosition.xyz);
        
    // This only extrudes the top edge
    float3 finalPos = edgePoint + direction * input.TexCoord.y * LightRadius;
    
    // Transform back to clip space
    float4 worldPos = float4(finalPos, 1.0f);
    output.WorldPos = worldPos;
    float4 viewPos = mul(worldPos, View);
    output.Position = mul(viewPos, Projection);
    
    output.TexCoord = input.TexCoord;
    
    return output;
}

//--------------------------------------------------------------------------------------
// Pixel Shader
//--------------------------------------------------------------------------------------
float PS_HardShadows(PS_Input input)
{
    float shadowAmount = 0.0f;
    return shadowAmount;
}

float PS_HardShadowsPlus(PS_Input input)
{
    //Shadow amount with fake graident
    float shadowAmount;
    
    shadowAmount = lerp(0.5f, 1.0f, input.TexCoord.y);
    shadowAmount += smoothstep(0.5f, 1.0f, input.TexCoord.y);
    
    return shadowAmount;
}

float PS_SoftShadows(PS_Input input)
{
    // Get light to edge points
    float2 lightToEdgeA = EdgeA.xy - LightPosition.xy;
    float2 lightToEdgeB = EdgeB.xy - LightPosition.xy;
    float2 lightToWorld = input.WorldPos.xy - LightPosition.xy;
        
    // Normalised directions
    float2 dirToEdgeA = normalize(lightToEdgeA);
    float2 dirToEdgeB = normalize(lightToEdgeB);
    float2 dirToWorld = normalize(lightToWorld);
        
    // Get angles through cross product
    float crossProA = dirToEdgeA.x * dirToWorld.y - dirToEdgeA.y * dirToWorld.x;
    float crossProB = dirToWorld.x * dirToEdgeB.y - dirToWorld.y * dirToEdgeB.x;
    
    // This check if there is any pixels in the shadows 
    // with small bias to avoid precision artefacts
    float bias = -0.001f;
    float pixelInsideShadow = step(bias, crossProA) * step(bias, crossProB);
        
    // Gives light distance and light radius
    float distToLight = length(lightToWorld);
    float lightRadius = LightRadius / 100; // Give light radius
        
    // Softness factor based on distance (0 near light and 1 is at max distance)
    float softnessFactor = saturate(distToLight / lightRadius);

    // Final combine
    float shadowAmount = 0.0f;
    if (ShadowOccluded == 0)
    {
        // Light in and is light edges to dark
        float distanceFade = saturate(1.0f - (distToLight / lightRadius)); // Needed for falloff
        float curve = pow(softnessFactor * distanceFade, 0.4f); // Blends the softness and fade
        shadowAmount = pixelInsideShadow * (1.0f - curve);
    }
    else
    {
        // Blocks light and is dark edges to light 
        shadowAmount = lerp(0.0f, 1.0f, pixelInsideShadow * softnessFactor);
    }
    
    return shadowAmount;
}

float PS_SoftShadowsPlus(PS_Input input)
{
    // Get light to edge points
    float2 lightToEdgeA = EdgeA.xy - LightPosition.xy;
    float2 lightToEdgeB = EdgeB.xy - LightPosition.xy;
    float2 lightToWorld = input.WorldPos.xy - LightPosition.xy;
        
    // Normalised directions
    float2 dirToEdgeA = normalize(lightToEdgeA);
    float2 dirToEdgeB = normalize(lightToEdgeB);
    float2 dirToWorld = normalize(lightToWorld);
        
    // Get angles through cross product
    float crossProA = dirToEdgeA.x * dirToWorld.y - dirToEdgeA.y * dirToWorld.x;
    float crossProB = dirToWorld.x * dirToEdgeB.y - dirToWorld.y * dirToEdgeB.x;
    
    // This check if there is any pixels in the shadows 
    // with small bias to avoid precision artefacts
    float bias = -0.001f;
    float pixelInsideShadow = step(bias, crossProA) * step(bias, crossProB);
    
    // Distance to edge
    float distanceToEdge = min(abs(crossProA), abs(crossProB));

    // How thick the shadow is 
    float softnessFactor = 0.8f;

    // The edge
    float softEdge = smoothstep(0.0f, softnessFactor, distanceToEdge);
    
    // Gives distance based softness
    float distToLight = length(lightToWorld);
    float lightRadius = LightRadius / 100; // Give light radius
    
    // Hard cutoff
    float radiusMask = step(distToLight, lightRadius);

    // Final shadow amout
    float shadowAmount = pixelInsideShadow * (1.0f - softEdge * radiusMask);
    return shadowAmount;
}

float4 PS_Main(PS_Input input) : SV_Target
{
    float shadowAmount = 0.0f;
        
    if (ShadowType == 0)
    {
        shadowAmount = PS_HardShadows(input);
    }
    else if (ShadowType == 1)
    {
        shadowAmount = PS_HardShadowsPlus(input);
    }
    else if (ShadowType == 2)
    {
        shadowAmount = PS_SoftShadows(input);
    }
    else if (ShadowType == 3)
    {
        shadowAmount = PS_SoftShadowsPlus(input);
    }

    return float4(shadowAmount, shadowAmount, shadowAmount, 1.0f);
}