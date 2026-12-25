item_vanity_trident = class({})
LinkLuaModifier("modifier_item_vanity_trident", "items/item_vanity_trident", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vanity_trident_passive", "items/item_vanity_trident", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vanity_trident_target", "items/item_vanity_trident", LUA_MODIFIER_MOTION_NONE)
function item_vanity_trident:GetIntrinsicModifierName() return "modifier_item_vanity_trident" end

--====================================================================================================================

modifier_item_vanity_trident = class({})
function modifier_item_vanity_trident:IsHidden() return self:GetStackCount() == 0 end
function modifier_item_vanity_trident:IsPermanent() return true end
function modifier_item_vanity_trident:IsPurgable() return false end
function modifier_item_vanity_trident:DestroyOnExpire() return false end
function modifier_item_vanity_trident:GetTexture() return "item_vanity_trident" end

function modifier_item_vanity_trident:OnCreated()
    local ability = self:GetAbility()
    self.agi = ability:GetSpecialValueFor("agi")
    self.damage = ability:GetSpecialValueFor("damage")
    --self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.proc_count = ability:GetSpecialValueFor("proc_count")
    self.bat = ability:GetSpecialValueFor("bat")

    if not IsServer() then return end
    self.procs = {}
    self.proc_damage_stacked = ability:GetSpecialValueFor("proc_damage_stacked")
    self.proc_decay = ability:GetSpecialValueFor("proc_decay")
    self.proc_duration = ability:GetSpecialValueFor("proc_duration")
end

function modifier_item_vanity_trident:OnIntervalThink()
    self:SetStackCount(0)
    self:SetDuration(-1, true)
    self:StartIntervalThink(-1)
end

function modifier_item_vanity_trident:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        --MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_RECORD,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PURE,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
        MODIFIER_PROPERTY_BASE_ATTACK_TIME_PERCENTAGE 
    }
end

function modifier_item_vanity_trident:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_vanity_trident:GetModifierPreAttack_BonusDamage() return self.damage end
--function modifier_item_vanity_trident:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end

function modifier_item_vanity_trident:OnAttackRecord(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:GetClassname() == "dota_item_drop" then return end
    if keys.target:IsBuilding() then return end

    if self.procs ~= nil then 
        local chance = self:GetAbility():GetSpecialValueFor("proc_chance")
        if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, keys.attacker) then
            table.insert(self.procs, keys.record)
        end
    end
end

function modifier_item_vanity_trident:GetModifierProcAttack_BonusDamage_Pure(keys)
    if not IsServer() then return end
    for i,record in ipairs(self.procs) do
        if keys.record == record then
            self:SetStackCount(math.min(self:GetStackCount() + 1, self.proc_count))

            local damage = self:GetAbility():GetSpecialValueFor("proc_damage")
            local duration = self.proc_decay

            if self:GetStackCount() >= self.proc_count then
                damage = self:GetAbility():GetSpecialValueFor("proc_damage_stacked")
                duration = self.proc_duration
            end 
            
            self:SetDuration(duration + 0.1, true)
            self:StartIntervalThink(duration)
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, keys.target, damage, nil)
            return damage
        end
    end
end

function modifier_item_vanity_trident:OnAttackRecordDestroy(keys)
    if not IsServer() then return end
    for i,record in ipairs(self.procs) do
        if keys.record == record then
            table.remove(self.procs, i)
        end
    end
end

function modifier_item_vanity_trident:GetModifierBaseAttackTimePercentage()
    if self:GetStackCount() >= self.proc_count then return -self.bat else return 0 end
end 

--[[
--====================================================================================================================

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