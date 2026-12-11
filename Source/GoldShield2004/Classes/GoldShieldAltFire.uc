class GoldShieldAltFire extends ShieldAltFire;

function DrawMuzzleFlash(Canvas Canvas)
{
    Super(WeaponFire).DrawMuzzleFlash(Canvas);

    if (!bIsFiring || Weapon.AmmoAmount(1) <= 0)
        return;
    if (ShieldEffect == None)
        ShieldEffect = Weapon.Spawn(class'GoldShieldEffect', Instigator);

    if (ShieldEffect != None)
    {
        ShieldEffect.SetLocation(Weapon.GetEffectStart());
        ShieldEffect.SetRotation(Instigator.GetViewRotation());
        Canvas.DrawActor(ShieldEffect, false, false, Weapon.DisplayFOV);
    }
}
