item_negator = class({})
LinkLuaModifier("modifier_item_negator", "items/item_negator",LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_negator_passive", "items/item_negator",LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_negator_active", "items/item_negator",LUA_MODIFIER_MOTION_NONE)
function item_negator:GetIntrinsicModifierName() return "modifier_item_negator" end

function item_negator:OnSpellStart()
    local target = self:GetCursorTarget()
    if not target then return end
    
	self:GetCaster():EmitSound("DOTA_Item.DiffusalBlade.Activate")
	target:EmitSound("DOTA_Item.DiffusalBlade.Target")

    if target:TriggerSpellAbsorb(self) then return end

    target:AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_negator_active", 
        {duration = self:GetSpecialValueFor("duration")}
    )
end

--====================================================================================================================

modifier_item_negator = class({})
function modifier_item_negator:IsHidden() return true end
function modifier_item_negator:IsPermanent() return true end
function modifier_item_negator:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_negator:OnCreated()
    self.agi = self:GetAbility():GetSpecialValueFor("agi")
    self.int = self:GetAbility():GetSpecialValueFor("int")
    self.health = self:GetAbility():GetSpecialValueFor("health")
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")

    if not IsServer() then return end
    self.bonus_mod = self:GetParent():AddNewModifier(
        self:GetParent(), 
        self:GetAbility(), 
        "modifier_item_negator_passive", 
        {}
    )        
end

function modifier_item_negator:OnRemoved() if self.bonus_mod then self.bonus_mod:Destroy() end end

function modifier_item_negator:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

function modifier_item_negator:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_negator:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_negator:GetModifierHealthBonus() return self.health end
function modifier_item_negator:GetModifierConstantHealthRegen() return self.health_regen end

--====================================================================================================================

modifier_item_negator_passive = class({})
function modifier_item_negator_passive:IsHidden() return true end
function modifier_item_negator_passive:IsPermanent() return true end

-- don't want to potentially have barrier ui
if IsServer() then 
    function modifier_item_negator_passive:OnCreated()
        if not IsServer() then return end
        self.chance = self:GetAbility():GetSpecialValueFor("block_chance")
        self.block = self:GetAbility():GetSpecialValueFor("block_damage")
        self.damage_per_mana = self:GetAbility():GetSpecialValueFor("damage_per_mana")
    end

    function modifier_item_negator_passive:DeclareFunctions() 
        return {
            MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
            MODIFIER_PROPERTY_PROCATTACK_FEEDBACK
        } 
    end

    function modifier_item_negator_passive:GetModifierIncomingDamageConstant(keys)
        if RollPercentage(self.chance) then return -self.block else return 0 end
    end

    function modifier_item_negator_passive:GetModifierProcAttack_Feedback(keys)
        if keys.attacker ~= self:GetParent() then return end
        if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return end
        --if keys.attacker:IsIllusion() then return end
        if not keys.target.GetMaxMana then return end 
        if keys.target:GetMaxMana() <= 0 then return end
        if keys.attacker:HasItemInInventory("item_diffusal_blade") or keys.attacker:HasItemInInventory("item_disperser") then return end
        if keys.target:IsMagicImmune() then return end

        local manaburn = self:GetAbility():GetSpecialValueFor("manaburn")
        local actual = math.min(keys.target:GetMana(), manaburn)
        keys.target:Script_ReduceMana(actual, self)

        ParticleManager:ReleaseParticleIndex(
            ParticleManager:CreateParticle(
                "particles/generic_gameplay/generic_manaburn.vpcf", 
                PATTACH_ABSORIGIN_FOLLOW, 
                keys.target
            )
        )

        ApplyDamage({
            victim = keys.target,
            attacker = keys.attacker,
            damage = actual * self.damage_per_mana,
            damage_type = DAMAGE_TYPE_PHYSICAL,
            damage_flags = DOTA_DAMAGE_FLAG_ATTACK_MODIFIER,
            ability = self:GetAbility(),
        })
    end
end

--====================================================================================================================

modifier_item_negator_active = class({})
function modifier_item_negator_active:IsHidden() return false end
function modifier_item_negator_active:IsDebuff() return true end
function modifier_item_negator_active:IsPurgable() return true end
function modifier_item_negator_active:GetTexture() return "item_mind_breaker" end
function modifier_item_negator_active:GetEffectName() return "particles/items_fx/diffusal_slow.vpcf" end
function modifier_item_negator_active:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_negator_active:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
    self.ticks = 5 
    self:StartIntervalThink(self:GetRemainingTime() / self.ticks)

    if not IsServer() then return end

    -- disable mana gain function doesn't work
    self.no_mana = self:GetParent():AddNewModifier(
        self:GetCaster(), 
        self:GetAbility(), 
        "modifier_antimage_empowered_mana_break_debuff", 
        {duration = self:GetRemainingTime()}
    )        
end

function modifier_item_negator_active:OnRemoved() if self.no_mana then self.no_mana:Destroy() end end

function modifier_item_negator_active:OnIntervalThink()
    self.ticks = math.max(1, self.ticks-1)
    self.slow = self.slow / self.ticks
end

function modifier_item_negator_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        --MODIFIER_PROPERTY_DISABLE_MANA_GAIN
    }
end

function modifier_item_negator_active:GetModifierMoveSpeedBonus_Percentage() return -self.slow end
--function modifier_item_negator_active:GetDisableManaGain() return 1 end