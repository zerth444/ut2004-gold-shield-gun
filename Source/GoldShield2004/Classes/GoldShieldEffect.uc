class GoldShieldEffect extends ShieldEffect;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    Skins[0] = class'GoldShieldArt'.static.ShieldMaterial();
    Skins[1] = class'GoldShieldArt'.static.ImpactMaterial();
}

function Timer()
{
    Skins[0] = class'GoldShieldArt'.static.ShieldMaterial();
}
