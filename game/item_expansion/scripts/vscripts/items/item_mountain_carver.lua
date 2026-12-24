item_mountain_carver = class({})
LinkLuaModifier("modifier_item_mountain_carver", "items/item_mountain_carver", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_mountain_carver_active", "items/item_mountain_carver", LUA_MODIFIER_MOTION_NONE)
function item_mountain_carver:GetIntrinsicModifierName() return "modifier_item_mountain_carver" end

function item_mountain_carver:GetAOERadius() return self:GetSpecialValueFor("active_aoe") end

function item_mountain_carver:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster then return end

    local active_aoe = self:GetSpecialValueFor("active_aoe")
    GridNav:DestroyTreesAroundPoint(caster:GetAbsOrigin(), active_aoe, false)

    local big_ring = ParticleManager:CreateParticle("particles/mountain_carver_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(big_ring, 1, Vector(active_aoe, 0, 0))
    ParticleManager:ReleaseParticleIndex(big_ring)

    local lil_ring = ParticleManager:CreateParticle("particles/mountain_carver_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(lil_ring, 1, Vector(active_aoe*0.6, 0, 0))
    ParticleManager:ReleaseParticleIndex(lil_ring)
    
    EmitSoundOn("Hero_PhantomAssassin.FanOfKnives.Cast", caster)

    local nearby = FindUnitsInRadius(
        caster:GetTeam(), 
        caster:GetAbsOrigin(), 
        nil, 
        active_aoe, 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, 
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE, 
        FIND_ANY_ORDER, 
        false
    )
    local dmg_mod = caster:AddNewModifier(caster, self, "modifier_item_mountain_carver_active", {})
    for _,enemy in ipairs(nearby) do
        caster:PerformAttack(enemy, false, false, true, true, false, false, true)
        self:DoCarveCleave(enemy, caster:GetAttackDamage())
    end
    dmg_mod:Destroy()
end

function item_mountain_carver:DoCarveCleave(unit, damage)
    local caster = self:GetCaster()

    local damage_info = {
        attacker = caster,
        damage = damage * self:GetSpecialValueFor("cleave_damage")/100,
        damage_type = DAMAGE_TYPE_PHYSICAL
    }

    local nearby = FindUnitsInRadius(
        caster:GetTeam(), 
        unit:GetAbsOrigin(), 
        nil, 
        self:GetSpecialValueFor("cleave_aoe"), 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, 
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 
        FIND_ANY_ORDER, 
        false
    )
    for _,enemy in ipairs(nearby) do
        if enemy ~= unit then 
            damage_info.victim = enemy
            ApplyDamage(damage_info)
        end
    end
    
    local fx = ParticleManager:CreateParticle("particles/mountain_carver_cleave.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
    ParticleManager:SetParticleControl(fx, 1, Vector(self:GetSpecialValueFor("cleave_aoe"), 0, 0))
    ParticleManager:ReleaseParticleIndex(fx)

    EmitSoundOn("DOTA_Item.BattleFury", unit)
end

--====================================================================================================================

modifier_item_mountain_carver = class({})
function modifier_item_mountain_carver:IsHidden() return true end
function modifier_item_mountain_carver:IsPermanent() return true end
function modifier_item_mountain_carver:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_mountain_carver:OnCreated()
    local ability = self:GetAbility()

    self.damage = ability:GetSpecialValueFor("damage")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.health_regen = ability:GetSpecialValueFor("health_regen")
    self.mana_regen = ability:GetSpecialValueFor("mana_regen")
end

function modifier_item_mountain_carver:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_item_mountain_carver:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.attacker:IsIllusion() then return end
    if keys.attacker:IsOnlyRangedAttacker() then return end
    if keys.target:IsBuilding() then return end
    if keys.target:GetTeam() == self:GetParent():GetTeam() then return end

    self:GetAbility():DoCarveCleave(keys.target, keys.original_damage)
end

function modifier_item_mountain_carver:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_mountain_carver:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_item_mountain_carver:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_mountain_carver:GetModifierConstantManaRegen() return self.mana_regen end

--====================================================================================================================

modifier_item_mountain_carver_active = class({})
function modifier_item_mountain_carver_active:IsHidden() return true end
function modifier_item_mountain_carver_active:IsPermanent() return true end
function modifier_item_mountain_carver_active:DeclareFunctions() return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE} end
function modifier_item_mountain_carver_active:GetModifierPreAttack_BonusDamage()
	if IsServer() then
        local cDamage = self:GetParent():GetAttackDamage() 
        local damage = cDamage - (cDamage * (self:GetAbility():GetSpecialValueFor("active_damage")/100 ))
        return -damage
    else return 0 end
end