item_scavenger_jewel = class({})
LinkLuaModifier("modifier_item_scavenger_jewel", "items/item_scavenger_jewel", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_scavenger_jewel_bonus", "items/item_scavenger_jewel", LUA_MODIFIER_MOTION_NONE)
function item_scavenger_jewel:GetIntrinsicModifierName() return "modifier_item_scavenger_jewel" end

function item_scavenger_jewel:OnSpellStart()
    if not IsServer() then return end

    local stack_amount = self:GetSpecialValueFor("active_heal")
    local stacks = self:GetCurrentCharges()

    local total_hp = self:GetSpecialValueFor("hp_regen_stack") * stacks * stack_amount
    local total_mana = self:GetSpecialValueFor("mana_regen_stack") * stacks * stack_amount

    self:GetCaster():Heal( total_hp , self)
    self:GetCaster():GiveMana(total_mana)

    self:SetCurrentCharges(0)

    EmitSoundOn("DOTA_Item.MagicWand.Activate", self:GetCaster()) 

    SendOverheadEventMessage(
        self:GetParent():GetPlayerOwner(),
        OVERHEAD_ALERT_HEAL, 
        self:GetParent(), 
        total_hp,
        self:GetParent():GetPlayerOwner()
    )
    local heal_fx =  ParticleManager:CreateParticle( 
        "particles/generic_gameplay/generic_lifesteal.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent() 
    )
    ParticleManager:ReleaseParticleIndex(heal_fx)

    SendOverheadEventMessage(
        self:GetParent():GetPlayerOwner(),
        OVERHEAD_ALERT_MANA_ADD, 
        self:GetParent(), 
        total_mana,
        self:GetParent():GetPlayerOwner()
    )
    local mana_fx =  ParticleManager:CreateParticle( 
        "particles/generic_gameplay/generic_lifesteal_blue.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent() 
    )
    ParticleManager:ReleaseParticleIndex(mana_fx)
end

--====================================================================================================================

modifier_item_scavenger_jewel = class({})
function modifier_item_scavenger_jewel:IsHidden() return true end
function modifier_item_scavenger_jewel:IsPermanent() return true end

function modifier_item_scavenger_jewel:OnCreated()
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed")
    self.stats = self:GetAbility():GetSpecialValueFor("stats")

    self.onhit_min = self:GetAbility():GetSpecialValueFor("onhit_min")
    self.onhit_perc = self:GetAbility():GetSpecialValueFor("onhit_perc")/100

    self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")

    if IsServer() then 
        self.bonus_mod = self:GetParent():AddNewModifier(
            self:GetParent(),
            self:GetAbility(),
            "modifier_item_scavenger_jewel_bonus",
            {}
        )
    end
end

function modifier_item_scavenger_jewel:OnDestroy()
    if IsServer() then if self.bonus_mod then self.bonus_mod:Destroy() end end
end

function modifier_item_scavenger_jewel:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_DEATH
    }
end

function modifier_item_scavenger_jewel:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if not keys.attacker:IsRealHero() then return end
    
    if keys.target:IsCreep() then
        local damage_amount = math.max(self.onhit_min, self.onhit_perc*keys.target:GetHealth())

        ApplyDamage({
            victim = keys.target,
            attacker = keys.attacker,
            damage = damage_amount,
            damage_type = DAMAGE_TYPE_PHYSICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NONE
        })
    end
end

function modifier_item_scavenger_jewel:OnDeath(keys)
    if not IsServer() then return end
    if keys.attacker:GetPlayerOwnerID() == self:GetParent():GetPlayerOwnerID() then
        if keys.unit:IsNeutralUnitType() then
            self:GetAbility():SetCurrentCharges( math.min(self:GetAbility():GetCurrentCharges()+1, self.max_stacks ) )
        end
    end
end

function modifier_item_scavenger_jewel:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end 
function modifier_item_scavenger_jewel:GetModifierBonusStats_Agility() return self.stats end 
function modifier_item_scavenger_jewel:GetModifierBonusStats_Intellect() return self.stats end 
function modifier_item_scavenger_jewel:GetModifierBonusStats_Strength() return self.stats end 

--====================================================================================================================

modifier_item_scavenger_jewel_bonus = class({})
function modifier_item_scavenger_jewel_bonus:IsHidden() return true end
function modifier_item_scavenger_jewel_bonus:IsPermanent() return true end
function modifier_item_scavenger_jewel_bonus:OnCreated()
    self.health_regen = self:GetAbility():GetSpecialValueFor("hp_regen_stack")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("mana_regen_stack")
end
function modifier_item_scavenger_jewel_bonus:DeclareFunctions()
    return { MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, MODIFIER_PROPERTY_MANA_REGEN_CONSTANT }
end
function modifier_item_scavenger_jewel_bonus:GetModifierConstantHealthRegen() 
    return self.health_regen * self:GetAbility():GetCurrentCharges() 
end
function modifier_item_scavenger_jewel_bonus:GetModifierConstantManaRegen() 
    return self.mana_regen * self:GetAbility():GetCurrentCharges() 
end
