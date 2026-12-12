class GoldShieldArt extends Object abstract;

#exec TEXTURE IMPORT NAME=Aurum0 FILE=Textures\Aurum0.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=Aurum1 FILE=Textures\Aurum1.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=Aurum2 FILE=Textures\Aurum2.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=Aurum3 FILE=Textures\Aurum3.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=Aurum4 FILE=Textures\Aurum4.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=Aurum5 FILE=Textures\Aurum5.tga GROUP=Art LODSET=3

#exec TEXTURE IMPORT NAME=GoldMetal FILE=Textures\GoldMetal.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=GoldMetalSheen FILE=Textures\GoldMetalSheen.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=GoldWeaponIcon FILE=Textures\GoldWeaponIcon.tga GROUP=Art MIPS=OFF LODSET=0 UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP
#exec TEXTURE IMPORT NAME=GoldShieldFlow FILE=Textures\GoldShieldFlow.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=GoldShieldRipple FILE=Textures\GoldShieldRipple.tga GROUP=Art LODSET=3
#exec TEXTURE IMPORT NAME=GoldShieldSpark FILE=Textures\GoldShieldSpark.tga GROUP=Art LODSET=3 UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP
#exec TEXTURE IMPORT NAME=GoldImpactRing FILE=Textures\GoldImpactRing.tga GROUP=Art LODSET=3 UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP

var transient FinalBlend Live;
var transient FinalBlend Hit;
var transient Combiner Metal;

static function Combiner MetalMaterial()
{
    local Cubemap Studio;
    local TexEnvMap Reflection;

    if (default.Metal == None)
    {
        Studio = new(None) class'Cubemap';
        Studio.Faces[0] = Texture'GoldShield2004.Art.Aurum0';
        Studio.Faces[1] = Texture'GoldShield2004.Art.Aurum1';
        Studio.Faces[2] = Texture'GoldShield2004.Art.Aurum2';
        Studio.Faces[3] = Texture'GoldShield2004.Art.Aurum3';
        Studio.Faces[4] = Texture'GoldShield2004.Art.Aurum4';
        Studio.Faces[5] = Texture'GoldShield2004.Art.Aurum5';
        Reflection = new(None) class'TexEnvMap';
        Reflection.Material = Studio;
        Reflection.EnvMapType = EM_WorldSpace;
        default.Metal = new(None) class'Combiner';
        default.Metal.CombineOperation = CO_AlphaBlend_With_Mask;
        default.Metal.Material1 = Texture'GoldShield2004.Art.GoldMetal';
        default.Metal.FallbackMaterial = default.Metal.Material1;
        default.Metal.Material2 = Reflection;
        default.Metal.Mask = Texture'GoldShield2004.Art.GoldMetalSheen';
    }
    return default.Metal;
}

static function CopySettings(Object Destination, Object Source, string Settings)
{
    local array<string> Fields;
    local int Index;

    Split(Settings, " ", Fields);
    for (Index = 0; Index < Fields.Length; Index++)
        Destination.SetPropertyText(Fields[Index], Source.GetPropertyText(Fields[Index]));
}

static function TexPanner CopyPanner(TexPanner Original, Material Surface)
{
    local TexPanner Result;

    Result = new(None) class'TexPanner';
    Result.Material = Surface;
    CopySettings(Result, Original, "TexCoordSource TexCoordCount TexCoordProjected PanDirection PanRate");
    return Result;
}

static function FinalBlend WithBlend(FinalBlend Original, Material Surface)
{
    local FinalBlend Result;

    Result = new(None) class'FinalBlend';
    Result.Material = Surface;
    CopySettings(Result, Original, "FrameBufferBlending ZWrite ZTest AlphaTest TwoSided AlphaRef");
    return Result;
}

static function FinalBlend ShieldMaterial()
{
    local FinalBlend Stock;
    local Shader Original, Surface;
    local TexPanner Pan;
    local TexOscillator Oscillator;

    if (default.Live != None)
        return default.Live;

    Stock = FinalBlend(class'ShieldEffect'.default.Skins[0]);
    Original = Shader(Stock.Material);
    Pan = TexPanner(Original.Diffuse);
    Oscillator = new(None) class'TexOscillator';
    Oscillator.Material = Texture'GoldShield2004.Art.GoldShieldFlow';
    CopySettings(Oscillator, Pan.Material, "TexCoordSource TexCoordCount TexCoordProjected UOscillationRate VOscillationRate UOscillationPhase VOscillationPhase UOscillationAmplitude VOscillationAmplitude UOscillationType VOscillationType UOffset VOffset");

    Surface = new(None) class'Shader';
    Surface.Diffuse = CopyPanner(Pan, Oscillator);
    Surface.Opacity = Texture'GoldShield2004.Art.GoldShieldFlow';
    CopySettings(Surface, Original, "OutputBlending TwoSided Wireframe ModulateStaticLighting2X");
    default.Live = WithBlend(Stock, Surface);
    return default.Live;
}

static function FinalBlend ImpactMaterial()
{
    local FinalBlend Stock;
    local Combiner Original, Surface;

    if (default.Hit != None)
        return default.Hit;

    Stock = FinalBlend(class'ShieldEffect'.default.Skins[1]);
    Original = Combiner(Stock.Material);
    Surface = new(None) class'Combiner';
    Surface.Material1 = CopyPanner(TexPanner(Original.Material1), Texture'GoldShield2004.Art.GoldShieldRipple');
    Surface.Material2 = Original.Material2;
    Surface.Mask = Original.Mask;
    CopySettings(Surface, Original, "CombineOperation AlphaOperation InvertMask Modulate2X Modulate4X");
    default.Hit = WithBlend(Stock, Surface);
    return default.Hit;
}
