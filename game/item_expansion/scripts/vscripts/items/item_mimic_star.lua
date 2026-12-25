item_mimic_star = class({})
LinkLuaModifier("modifier_item_mimic_star", "items/item_mimic_star", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_potency", "internal/modifiers", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_mimic_star:GetIntrinsicModifierName() return "modifier_item_mimic_star" end

function item_mimic_star:ProcMimic(target)
    local caster = self:GetCaster()
    --if caster:IsIllusion() then return end

    Timers:CreateTimer(0.2, function()
        local potency = caster:AddNewModifier(caster, self, "modifier_generic_potency", {})
        if not potency then return end
        local break_mod = nil
        if caster:HasAbility("luna_moon_glaive") then break_mod = caster:AddNewModifier(caster, self, "modifier_break", {}) end
        caster:PerformAttack(target, true, true, true, false, false, true, true)
        if break_mod ~= nil then break_mod:Destroy() end
        potency:Destroy()
    end)
end

--====================================================================================================================

modifier_item_mimic_star = class({})
function modifier_item_mimic_star:IsHidden() return true end
function modifier_item_mimic_star:IsPermanent() return true end
--function modifier_item_mimic_star:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_mimic_star:OnCreated()
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.agi = ability:GetSpecialValueFor("agi")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.melee = ability:GetSpecialValueFor("attack_range_melee")
    
    if not IsServer() then return end
    self.proc_damage = ability:GetSpecialValueFor("proc_damage")
    self.magem = self:GetParent():AddNewModifier(
        self:GetParent(), 
        ability, 
        "modifier_item_magem_onhit", 
        {}
    )

    self.magem.ProcMagemOnhitEffect = function(self, keys)
        ability:ProcMimic(keys.target)
    end
end
function modifier_item_mimic_star:OnDestroy() if IsServer() then self.magem:UpdateSource( self:GetAbility() ) end end

function modifier_item_mimic_star:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    } 
end

function modifier_item_mimic_star:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_mimic_star:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_mimic_star:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end

function modifier_item_mimic_star:OnAttackLanded(keys)
    if not IsServer() then return 0 end
    if keys.target:IsBuilding() then return end
    local chance = self:GetAbility():GetSpecialValueFor("chance")
    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, keys.attacker) then
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, keys.target, self.proc_damage, nil)
        self:GetAbility():ProcMimic(keys.target)
        
        ApplyDamage(
            victim = keys.target,
            attacker = keys.attacker,
            damage = self.proc_damage,
            damage_type = DAMAGE_TYPE_PHYSICAL,
            ability = self:GetAbility()
        )
    end
end