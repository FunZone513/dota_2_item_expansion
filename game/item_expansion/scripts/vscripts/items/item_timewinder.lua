item_timewinder = class({})
LinkLuaModifier("modifier_item_timewinder", "items/item_timewinder", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_timewinder_passive", "items/item_timewinder", LUA_MODIFIER_MOTION_NONE)
function item_timewinder:GetIntrinsicModifierName() return "modifier_item_timewinder" end

--====================================================================================================================

modifier_item_timewinder = class({})
function modifier_item_timewinder:IsHidden() return true end
function modifier_item_timewinder:IsPermanent() return true end
function modifier_item_timewinder:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_timewinder:OnCreated()
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.str = ability:GetSpecialValueFor("str")
    self.agi = ability:GetSpecialValueFor("agi")
    self.int = ability:GetSpecialValueFor("int")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("mana_regen")

    if IsServer() then 
        self.mod = self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_item_timewinder_passive", {})
    end
end

function modifier_item_timewinder:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_timewinder:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_item_timewinder:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_item_timewinder:GetModifierBonusStats_Strength() return self.str end
function modifier_item_timewinder:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_timewinder:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_timewinder:GetModifierConstantManaRegen() return self.mana_regen end

--====================================================================================================================

modifier_item_timewinder_passive = class({})
function modifier_item_timewinder_passive:IsHidden() return true end
function modifier_item_timewinder_passive:IsPermanent() return true end
function modifier_item_timewinder_passive:OnCreated() 
    if not IsServer() then return end
    self.hero_max = self:GetAbility():GetSpecialValueFor("hero_max")
    self.creep_max = self:GetAbility():GetSpecialValueFor("creep_max")
    self.damage = self:GetAbility():GetSpecialValueFor("proc_damage")
    self.procs = {}
end

function modifier_item_timewinder_passive:DeclareFunctions() 
    return {MODIFIER_EVENT_ON_ATTACK_RECORD, MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL} 
end

function modifier_item_timewinder_passive:OnAttackRecord(keys)
    if not IsServer() then return end
    if keys.attacker == self:GetParent() and not self:GetParent():IsIllusion() then
        if self.procs ~= nil then 
            local chance = self:GetAbility():GetSpecialValueFor("chance")
            if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, keys.attacker) then
                table.insert(self.procs, keys.record)
            end
        end
    end
end

function modifier_item_timewinder_passive:GetModifierProcAttack_BonusDamage_Physical(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.attacker:IsIllusion() then return end
    if keys.target:IsBuilding() then return end

    for i,record in ipairs(self.procs) do
        if keys.record == record then
            table.remove(self.procs, i)

            self:ProcessProc( keys.target )

            SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, keys.target, self.damage, nil)
            return self.damage
        end
    end
end

function modifier_item_timewinder_passive:ProcessProc( target )
    local abilities = {}
    local parent = self:GetParent()
    for i=0, parent:GetAbilityCount()-1, 1 do
        local check = parent:GetAbilityByIndex(i)
        if check and check:GetCooldownTimeRemaining() > 1 then
            table.insert(abilities, check)
        end
    end

    if #abilities <= 0 then return end

    local pick = abilities[RandomInt(1, #abilities)]
    local cooldown = pick:GetCooldownTimeRemaining()
    local adjust = cooldown * self:GetAbility():GetSpecialValueFor("cooldown")/100

    if target:IsHero() then 
        adjust = math.min(adjust, self.hero_max) 
    else adjust = math.min(adjust, self.creep_max) end

    pick:EndCooldown()
    pick:StartCooldown(cooldown - adjust)
end