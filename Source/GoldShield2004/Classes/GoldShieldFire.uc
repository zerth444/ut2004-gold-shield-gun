class GoldShieldFire extends ShieldFire;

simulated function InitEffects()
{
    if (Level.NetMode != NM_DedicatedServer)
    {
        ChargingEmitter = Weapon.Spawn(class'GoldShieldCharge');
        if (ChargingEmitter != None)
            ChargingEmitter.mRegenPause = true;
    }
    bStartedChargingForce = false;
    Super(WeaponFire).InitEffects();
}

defaultproperties
{
    FullyChargedTime=1.35
    MinHoldTime=0.22
    FlashEmitterClass=class'GoldForceRingFirst'
}
