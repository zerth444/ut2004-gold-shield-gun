class GoldShieldAttachment extends ShieldAttachment;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    Skins[0] = class'GoldShieldArt'.static.MetalMaterial();
}

function InitFor(Inventory I)
{
    Super(xWeaponAttachment).InitFor(I);
    ShieldEffect3rd = Spawn(class'GoldShieldEffectThird', I.Instigator);
    if (ShieldEffect3rd != None)
        ShieldEffect3rd.SetBase(I.Instigator);
}

simulated event ThirdPersonEffects()
{
    if (Level.NetMode != NM_DedicatedServer && FlashCount > 0 && FiringMode == 0)
    {
        if (ForceRing3rd == None)
        {
            ForceRing3rd = Spawn(class'GoldForceRingThird');
            if (ForceRing3rd != None)
                AttachToBone(ForceRing3rd, 'tip');
        }
        if (ForceRing3rd != None)
            ForceRing3rd.Fire();
    }
    Super(xWeaponAttachment).ThirdPersonEffects();
}

defaultproperties
{
    Skins(0)=Texture'GoldShield2004.Art.GoldMetal'
}
