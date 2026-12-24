item_vindictive_serape = class({})
LinkLuaModifier("modifier_item_vindictive_serape", "items/item_vindictive_serape", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vindictive_serape_active", "items/item_vindictive_serape", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vindictive_serape_target", "items/item_vindictive_serape", LUA_MODIFIER_MOTION_NONE)
function item_vindictive_serape:GetIntrinsicModifierName() return "modifier_item_vindictive_serape" end

function item_vindictive_serape:CastFilterResultTarget(hTarget)
	if self:GetCaster() == hTarget then
		return UF_FAIL_CUSTOM
	else
		return UnitFilter(
            hTarget, 
            DOTA_UNIT_TARGET_TEAM_BOTH, 
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_CUSTOM, 
            DOTA_UNIT_TARGET_FLAG_NONE, 
            self:GetCaster():GetTeamNumber()
        )
	end
end

function item_vindictive_serape:GetCustomCastErrorTarget(hTarget)
    if self:GetCaster() == hTarget then 
        return "#dota_hud_error_cant_cast_on_self"
    end

    return ""
end

function item_vindictive_serape:OnSpellStart()
    local target = self:GetCursorTarget()
    local caster = self:GetCaster()
    
    if target:GetTeamNumber() ~= caster:GetTeamNumber() then
	    if target:TriggerSpellAbsorb(self) then return nil end
    end

    caster:AddNewModifier(
        caster,
        self,
        "modifier_item_vindictive_serape_active",
        {duration = self:GetSpecialValueFor("duration"), target = target:entindex()}
    )

    EmitSoundOn("Hero_Abaddon.Curse.Proc", self:GetCaster())
end

--====================================================================================================================

modifier_item_vindictive_serape = class({})
function modifier_item_vindictive_serape:IsHidden() return true end
function modifier_item_vindictive_serape:IsPermanent() return true end
function modifier_item_vindictive_serape:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_vindictive_serape:OnCreated()
    local ability = self:GetAbility()

    self.stats = ability:GetSpecialValueFor("all_stats")
    self.health_regen = ability:GetSpecialValueFor("health_regen")
    self.magic_res = ability:GetSpecialValueFor("magic_res")
end

function modifier_item_vindictive_serape:OnRemoved()
    if not IsServer() then return end
    local mod = self:GetParent():FindModifierByName("modifier_item_vindictive_serape_active")
    if mod then mod:Destroy() end
end

function modifier_item_vindictive_serape:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, 
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end

function modifier_item_vindictive_serape:GetModifierBonusStats_Strength() return self.stats end
function modifier_item_vindictive_serape:GetModifierBonusStats_Agility() return self.stats end
function modifier_item_vindictive_serape:GetModifierBonusStats_Intellect() return self.stats end
function modifier_item_vindictive_serape:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_vindictive_serape:GetModifierMagicalResistanceBonus() return self.magic_res end

--====================================================================================================================

modifier_item_vindictive_serape_active = class({})
function modifier_item_vindictive_serape_active:IsHidden() return false end
function modifier_item_vindictive_serape_active:IsPurgable() return true end
function modifier_item_vindictive_serape_active:RemoveOnDeath() return true end
function modifier_item_vindictive_serape_active:GetTexture() return "item_vindictive_serape" end

function modifier_item_vindictive_serape_active:OnCreated(kv)
    if not IsServer() then return end
    self.target = EntIndexToHScript(kv.target)
    
    self.ally = self.target:GetTeamNumber() == self:GetCaster():GetTeamNumber()
    if not self.ally then
        self.redirect = self:GetAbility():GetSpecialValueFor("enemy_redirect")
    else self.redirect = self:GetAbility():GetSpecialValueFor("ally_redirect") end

    self.target:AddNewModifier(
        self:GetCaster(), 
        self:GetAbility(), 
        "modifier_item_vindictive_serape_target", 
        {duration = self:GetRemainingTime()}
    )

    self.damage_table = {
        victim = self.target,
        attacker = self:GetCaster(),
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = DOTA_DAMAGE_FLAG_REFLECTION,
        ability = self:GetAbility()
    }

    if self.ally then
        self.damage_table.damage_flags = self.damage_table.damage_flags + DOTA_DAMAGE_FLAG_NON_LETHAL
    end
end

function modifier_item_vindictive_serape_active:OnRemoved()
    if not IsServer() then return end
    if self.target and self.target:IsAlive() then
        local mod = self.target:FindModifierByNameAndCaster("modifier_item_vindictive_serape_target", self:GetCaster())
        if mod then mod:Destroy() end
    end
end

function modifier_item_vindictive_serape_active:DeclareFunctions() return {MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE} end
function modifier_item_vindictive_serape_active:GetModifierIncomingDamage_Percentage(keys)
    if not IsServer() then return 0 end
    if keys.damage_type ~= DAMAGE_TYPE_MAGICAL then return 0 end
    if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION ) == DOTA_DAMAGE_FLAG_REFLECTION then return end

    if self:CheckTarget() == nil then return self:Destroy() end

    self.damage_table.damage = keys.damage * self.redirect/100

    ApplyDamage(self.damage_table)

    return -self.redirect
end

function modifier_item_vindictive_serape_active:CheckTarget()
    if self.target == nil then return end
    if not self.target:IsAlive() then return end
    if not self.target:FindModifierByNameAndCaster("modifier_item_vindictive_serape_target", self:GetCaster()) then return end

    return true
end

--====================================================================================================================

modifier_item_vindictive_serape_target = class({})
function modifier_item_vindictive_serape_target:IsHidden() return false end
function modifier_item_vindictive_serape_target:IsDebuff() return true end
function modifier_item_vindictive_serape_target:IsPurgable() return true end
function modifier_item_vindictive_serape_target:RemoveOnDeath() return true end
function modifier_item_vindictive_serape_target:GetTexture() return "item_vindictive_serape" end

function modifier_item_vindictive_serape_target:OnRemoved()
    if not IsServer() then return end
    if self:GetCaster() and self:GetCaster():IsAlive() then
        local mod = self:GetCaster():FindModifierByNameAndCaster("modifier_item_vindictive_serape_active", self:GetCaster())
        if mod then mod:Destroy() end
    end
end