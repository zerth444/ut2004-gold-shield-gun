class GoldShieldEffectThird extends ShieldEffect3rd;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    Skins[0] = class'GoldShieldArt'.static.ShieldMaterial();
    Skins[1] = class'GoldShieldArt'.static.ImpactMaterial();
}

simulated function Flash(int Drain)
{
    if (Sparks == None && Level.NetMode != NM_DedicatedServer)
        Sparks = Spawn(class'GoldShieldSparks');
    Super.Flash(Drain);
}

simulated function Timer()
{
    Skins[0] = class'GoldShieldArt'.static.ShieldMaterial();
}
