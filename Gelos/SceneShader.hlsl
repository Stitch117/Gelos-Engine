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
    
    // World transformations
    output.Position = mul(input.Position, World);
    output.WorldPos = output.Position;
    output.Position = mul(output.Position, View);
    output.Position = mul(output.Position, Projection);
    
    output.TexCoord = input.TexCoord;
    
	return output;
}

//--------------------------------------------------------------------------------------
// Pixel Shader
//--------------------------------------------------------------------------------------
float4 PS_Main(PS_Input input) : SV_Target
{
    float4 texColour = diffuseTex.Sample(bilinearSampler, input.TexCoord);
    clip(texColour.a - 0.1f); // Gets rid of background for certain formats like .png
    
    float4 finalColour = texColour;
    return finalColour;
}