class GoldShieldPickup extends ShieldGunPickup;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    Skins[0] = class'GoldShieldArt'.static.MetalMaterial();
}

defaultproperties
{
    InventoryType=class'GoldShieldGun'
    PickupMessage="You got the Gold Shield Gun."
    Skins(0)=Texture'GoldShield2004.Art.GoldMetal'
}
