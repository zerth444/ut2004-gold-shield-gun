class GoldShieldGun extends ShieldGun;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    Skins[0] = class'GoldShieldArt'.static.MetalMaterial();
}

function Tick(float DeltaTime)
{
    local Projectile Shot;
    local vector Plane, Facing;
    local float LookAhead;

    if (Role != ROLE_Authority || Instigator == None || Instigator.Controller == None
        || Instigator.Weapon != self || Instigator.Health <= 0
        || FireMode[1] == None || !FireMode[1].bIsFiring || AmmoAmount(1) < 2)
        return;

    Facing = vector(Instigator.GetViewRotation());
    Plane = Instigator.Location + vect(0,0,8) + Facing * 64;
    LookAhead = FClamp(DeltaTime * 1.5, 0.022, 0.095);

    foreach DynamicActors(class'Projectile', Shot)
        if (ProjectileCrossesShield(Shot, Plane, Facing, LookAhead))
            DeflectProjectile(Shot, Facing);
}

function bool ProjectileCrossesShield(Projectile Shot, vector Plane, vector Facing, float LookAhead)
{
    local float Depth, ApproachSpeed, ContactTime, Radius;
    local vector Hit, TraceLocation, TraceNormal;

    if (Shot.bDeleteMe || Shot.Instigator == Instigator || Shot.Damage <= 0
        || !Shot.bCollideActors || Shot.bSpecialCalcView || Shot.Base != None
        || (Shot.Physics != PHYS_Projectile && Shot.Physics != PHYS_Falling))
        return false;

    ApproachSpeed = -(Shot.Velocity dot Facing);
    Depth = (Shot.Location - Plane) dot Facing;
    if (ApproachSpeed <= 1 || Depth < -10 || Depth > ApproachSpeed * LookAhead)
        return false;

    ContactTime = FMax(0, Depth / ApproachSpeed);
    Hit = Shot.Location + Shot.Velocity * ContactTime;
    Radius = 48 + FMin(Shot.CollisionRadius, 14);
    if (VSize(Hit - Plane) > Radius)
        return false;

    return Trace(TraceLocation, TraceNormal, Hit, Instigator.Location + vect(0,0,8), false) == None
        && (ContactTime == 0 || Trace(TraceLocation, TraceNormal, Hit, Shot.Location, false) == None);
}

function DeflectProjectile(Projectile Shot, vector Facing)
{
    local int Cost;
    local Pawn OriginalShooter;
    local SeekingRocketProj Guided;

    Cost = Clamp(int(0.25 * Shot.Damage + 0.5), 2, 25);
    if (AmmoAmount(1) < Cost || !ConsumeAmmo(1, Cost))
        return;

    OriginalShooter = Shot.Instigator;
    if (Shot.Owner == OriginalShooter || (OriginalShooter != None && Shot.Owner == OriginalShooter.Weapon))
        Shot.SetOwner(Instigator);
    Shot.Instigator = Instigator;
    Shot.InstigatorController = Instigator.Controller;
    Shot.Velocity = MirrorVectorByNormal(Shot.Velocity, Facing);
    if (Shot.Physics == PHYS_Projectile)
        Shot.Acceleration = MirrorVectorByNormal(Shot.Acceleration, Facing);

    Guided = SeekingRocketProj(Shot);
    if (Guided != None)
    {
        Guided.Seeking = None;
        Guided.InitialDir = Normal(Shot.Velocity);
        Guided.Acceleration = vect(0,0,0);
    }

    Shot.SetRotation(rotator(Shot.Velocity));
    Shot.NetUpdateTime = Level.TimeSeconds - 1;
    DoReflectEffect(Cost);
}

defaultproperties
{
    ItemName="Gold Shield Gun"
    Description="A gold Shield Gun. Charges its impact attack faster and deflects incoming projectiles."
    FireModeClass(0)=class'GoldShieldFire'
    FireModeClass(1)=class'GoldShieldAltFire'
    AttachmentClass=class'GoldShieldAttachment'
    PickupClass=class'GoldShieldPickup'
    HighDetailOverlay=None
    Skins(0)=Texture'GoldShield2004.Art.GoldMetal'
    IconMaterial=Texture'GoldShield2004.Art.GoldWeaponIcon'
    IconCoords=(X1=2,Y1=2,X2=74,Y2=40)
    HudColor=(R=237,G=173,B=77,A=255)
    CustomCrosshairColor=(R=237,G=173,B=77,A=255)
}
