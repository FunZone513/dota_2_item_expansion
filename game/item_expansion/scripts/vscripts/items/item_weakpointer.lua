item_weakpointer = class({})
LinkLuaModifier("modifier_item_weakpointer", "items/item_weakpointer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_weakpointer_active", "items/item_weakpointer", LUA_MODIFIER_MOTION_NONE)
function item_weakpointer:GetIntrinsicModifierName() return "modifier_item_weakpointer" end

function item_weakpointer:OnSpellStart()
    local target = self:GetCursorTarget()
    local caster = self:GetCaster()

    ProjectileManager:CreateTrackingProjectile({
        Ability = self,
        Source = caster,
        EffectName = "",
        Target = target,
        iMoveSpeed = self:GetSpecialValueFor("proj_ms"),
        bDodgeable = true,
    })

    self.benis = ParticleManager:CreateParticle(
        "particles/econ/items/ancient_apparition/aa_2021_immortal/aa_2021_immortal_chilling_projectile_head.vpcf", 
        PATTACH_CUSTOMORIGIN,
        nil
    )

    EmitSoundOn("Hero_Visage.SoulAssumption.Cast", caster)
end

function item_weakpointer:OnProjectileHit(target, pos)
    if not IsServer() then return end

    ParticleManager:DestroyParticle(self.benis, true)
    if not target or target:TriggerSpellAbsorb(self) or target:TriggerSpellReflect( self ) then return true end
    if target:IsMagicImmune() then return true end
    
    target:AddNewModifier( self:GetCaster(), self, "modifier_item_weakpointer_active", {duration=self:GetSpecialValueFor("duration")})
    EmitSoundOn("Hero_Abaddon.DeathCoil.Target", target)
    return true
end

function item_weakpointer:OnProjectileThink(pos) ParticleManager:SetParticleControl(self.benis, 3, pos) end

--====================================================================================================================

modifier_item_weakpointer = class({})
function modifier_item_weakpointer:IsHidden() return true end
function modifier_item_weakpointer:IsPermanent() return true end
--function modifier_item_weakpointer:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_weakpointer:OnCreated()
    local ability = self:GetAbility()
    self.health_regen = ability:GetSpecialValueFor("health_regen")
    self.mana_regen = ability:GetSpecialValueFor("mana_regen")
    self.mana = ability:GetSpecialValueFor("mana")
    self.cast_range = ability:GetSpecialValueFor("cast_range")
    self.regen_mult = ability:GetSpecialValueFor("regen_mult")

    if not IsServer() then return end
    self.radius = ability:GetSpecialValueFor("radius")
    self:StartIntervalThink(0.1)
end

function modifier_item_weakpointer:OnIntervalThink()
    local units = FindUnitsInRadius(
        self:GetParent():GetTeam(), 
        self:GetParent():GetAbsOrigin(), 
        nil, 
        self.radius, 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO, --DOTA_UNIT_TARGET_CREEP
        DOTA_UNIT_TARGET_FLAG_NONE, 
        FIND_CLOSEST, 
        false
    )
    self:SetStackCount(#units)
end

function modifier_item_weakpointer:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_CAST_RANGE_BONUS
    }
end

function modifier_item_weakpointer:GetModifierConstantHealthRegen() 
    if self:GetStackCount() > 0 then return self.health_regen else return self.health_regen * self.regen_mult end
end
function modifier_item_weakpointer:GetModifierConstantManaRegen() 
    if self:GetStackCount() > 0 then return self.mana_regen else return self.mana_regen * self.regen_mult end
end

function modifier_item_weakpointer:GetModifierManaBonus() return self.mana end
function modifier_item_weakpointer:GetModifierCastRangeBonus() return self.cast_range end

--====================================================================================================================

modifier_item_weakpointer_active = class({})
function modifier_item_weakpointer_active:IsPurgable() return true end
function modifier_item_weakpointer_active:IsDebuff() return true end
function modifier_item_weakpointer_active:GetTexture() return "item_weakpointer" end
function modifier_item_weakpointer_active:GetStatusEffectName() return "particles/items3_fx/status_effect_mage_slayer_debuff.vpcf" end 
function modifier_item_weakpointer_active:CheckState() return {[MODIFIER_STATE_PASSIVES_DISABLED] = true} end