item_vanity_trident = class({})
LinkLuaModifier("modifier_item_vanity_trident", "items/item_vanity_trident", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vanity_trident_passive", "items/item_vanity_trident", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vanity_trident_target", "items/item_vanity_trident", LUA_MODIFIER_MOTION_NONE)
function item_vanity_trident:GetIntrinsicModifierName() return "modifier_item_vanity_trident" end

--====================================================================================================================

modifier_item_vanity_trident = class({})
function modifier_item_vanity_trident:IsHidden() return true end
function modifier_item_vanity_trident:IsPermanent() return true end
function modifier_item_vanity_trident:GetTexture() return "item_vanity_trident" end

function modifier_item_vanity_trident:OnCreated()
    local ability = self:GetAbility()
    self.agi = ability:GetSpecialValueFor("agi")
    self.damage = ability:GetSpecialValueFor("damage")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.threshold = ability:GetSpecialValueFor("threshold")
end

function modifier_item_vanity_trident:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PURE,
    }
end

function modifier_item_vanity_trident:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_vanity_trident:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_vanity_trident:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end

function modifier_item_vanity_trident:GetModifierProcAttack_BonusDamage_Pure(keys)
    local difference = keys.target:GetMaxHealth() - self:GetParent():GetMaxHealth()
    local bonus = self:GetAbility():GetSpecialValueFor("bonus_damage") * math.floor(difference / self.threshold)
    if difference <= 0 or bonus <= 0 then return 0 end

    if not keys.target:IsConsideredHero() then 
        bonus = math.min(bonus, self:GetAbility():GetSpecialValueFor("creep_cap"))
    end

    SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_PURE_DAMAGE, keys.target, bonus, nil)
    return bonus
end

--====================================================================================================================

--[[
modifier_item_vanity_trident_passive = class({})
function modifier_item_vanity_trident_passive:IsHidden() return true end
function modifier_item_vanity_trident_passive:IsPermanent() return true end

function modifier_item_vanity_trident_passive:OnCreated()
    if not IsServer() then return end
    self.crits = {}
end

function modifier_item_vanity_trident_passive:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_EVENT_ON_ATTACK_RECORD,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_item_vanity_trident_passive:OnAttackRecord(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() then return end
    self.crits[keys.record] = true
end

function modifier_item_vanity_trident_passive:OnAttackRecordDestroy(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    self.crits[keys.record] = nil
end

function modifier_item_vanity_trident_passive:GetModifierPreAttack_CriticalStrike(keys) 
    if not IsServer() then return end
    if keys.attacker == self:GetParent() then self.crits[keys.record] = nil end
    return 1
end

function modifier_item_vanity_trident_passive:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() then return end
    --if keys.attacker:IsIllusion() then return end

    if self:IsShielded(keys.target) then
        local proc_damage 
        if self.crits[keys.record] ~= nil then 
            proc_damage = self:GetAbility():GetSpecialValueFor("crit_bonus")
            self.crits[keys.record] = nil
        else 
            proc_damage = self:GetAbility():GetSpecialValueFor("bonus_damage") 
        end

        ApplyDamage({
            victim = keys.target,
            attacker = keys.attacker,
            damage = proc_damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = self:GetAbility()
        })

        SendOverheadEventMessage(
            nil,
            OVERHEAD_ALERT_BONUS_SPELL_DAMAGE,
            keys.target,
            proc_damage,
            self:GetCaster():GetPlayerOwner()
        )
        EmitSoundOn("Hero_DrowRanger.ProjectileImpact.Crit.Arcana", keys.target)
    end
end

function modifier_item_vanity_trident_passive:IsShielded(unit)
    local shield = false
    for i = 0, unit:GetModifierCount()-1, 1 do
        local name = unit:GetModifierNameByIndex(i)
        local mod = unit:FindModifierByName(name)
        if mod:HasFunction(MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_CONSTANT) or
           mod:HasFunction(MODIFIER_PROPERTY_INCOMING_SPELL_DAMAGE_CONSTANT) or
           mod:HasFunction(MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT) then
            shield = true
            break
        end
    end
    return shield
end
]]