class GoldShieldMutator extends Mutator;

function PreBeginPlay()
{
    Super.PreBeginPlay();
    if (Level.NetMode != NM_Standalone)
        AddToPackageMap();
}

function string GetInventoryClassOverride(string InventoryClassName)
{
    InventoryClassName = Super.GetInventoryClassOverride(InventoryClassName);
    if (InventoryClassName ~= "XWeapons.ShieldGun")
        return "GoldShield2004.GoldShieldGun";
    return InventoryClassName;
}

function class<Weapon> GetDefaultWeapon()
{
    local class<Weapon> Result;

    Result = Super.GetDefaultWeapon();
    if (Result == class'ShieldGun')
        return class'GoldShieldGun';
    return Result;
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    local xWeaponBase WeaponBase;
    local WeaponLocker Locker;
    local int Index;

    WeaponBase = xWeaponBase(Other);
    if (WeaponBase != None && WeaponBase.WeaponType == class'ShieldGun')
        WeaponBase.WeaponType = class'GoldShieldGun';

    Locker = WeaponLocker(Other);
    if (Locker != None)
        for (Index = 0; Index < Locker.Weapons.Length; Index++)
            if (Locker.Weapons[Index].WeaponClass == class'ShieldGun')
                Locker.Weapons[Index].WeaponClass = class'GoldShieldGun';

    if (Other.Class == class'ShieldGunPickup')
        return !ReplaceWith(Other, "GoldShield2004.GoldShieldPickup");
    return Super.CheckReplacement(Other, bSuperRelevant);
}

defaultproperties
{
    FriendlyName="Gold Shield Gun"
    Description="A gold Shield Gun with faster charging and a projectile-deflecting shield."
    GroupName="GoldShieldGun"
}
