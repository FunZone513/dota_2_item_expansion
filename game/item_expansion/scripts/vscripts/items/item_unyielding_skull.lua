item_unyielding_skull = class({})
LinkLuaModifier("modifier_item_unyielding_skull", "items/item_unyielding_skull", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_unyielding_skull_active", "items/item_unyielding_skull", LUA_MODIFIER_MOTION_NONE)
function item_unyielding_skull:GetIntrinsicModifierName() return "modifier_item_unyielding_skull" end

function item_unyielding_skull:OnSpellStart()
    self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_item_unyielding_skull_active",
        {duration = self:GetSpecialValueFor("duration")}
    )

    if IsServer() then
        self:GetCaster():Purge(false, true, false, false, false)
        self:GetCaster():EmitSoundParams("n_creep_dragonspawnOverseer.Death", 0, 4, 0) 
    end
end

--====================================================================================================================

modifier_item_unyielding_skull = class({})
function modifier_item_unyielding_skull:IsHidden() return (self:GetParent():GetHealth()/self:GetParent():GetMaxHealth()) >= self.hp_threshold end
function modifier_item_unyielding_skull:IsPermanent() return true end
function modifier_item_unyielding_skull:GetTexture() return "item_unyielding_skull" end
function modifier_item_unyielding_skull:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_unyielding_skull:OnCreated()
    self.str = self:GetAbility():GetSpecialValueFor("str")
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.restoration = self:GetAbility():GetSpecialValueFor("health_restoration") + 100
    self.hp_threshold = self:GetAbility():GetSpecialValueFor("hp_threshold")/100
end
function modifier_item_unyielding_skull:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_RESTORATION_AMPLIFICATION_UNIQUE
    }
end

function modifier_item_unyielding_skull:GetModifierBonusStats_Strength() return self.str end
function modifier_item_unyielding_skull:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_unyielding_skull:GetModifierConstantManaRegen() return self.mana_regen end
function modifier_item_unyielding_skull:GetModifierPropertyRestorationAmplificationUnique() 
    if (self:GetParent():GetHealth()/self:GetParent():GetMaxHealth()) < self.hp_threshold then
        return self.restoration 
    else 
        return 0 
    end
end

--====================================================================================================================

modifier_item_unyielding_skull_active = class({})
function modifier_item_unyielding_skull_active:IsPurgable() return false end
function modifier_item_unyielding_skull_active:GetTexture() return "item_unyielding_skull" end
function modifier_item_unyielding_skull_active:GetStatusEffectName() 
    return "particles/status_fx/status_effect_doom.vpcf" 
end
function modifier_item_unyielding_skull_active:OnCreated()
    self.tenacity = self:GetAbility():GetSpecialValueFor("tenacity") 
    if IsServer() then 
        self.bonus = self:GetAbility():GetSpecialValueFor("bonus_duration")
        self.max_duration = self:GetAbility():GetSpecialValueFor("max_duration")
        self.current_duration = self:GetDuration()
        self.tracked = {}
    end
end
function modifier_item_unyielding_skull_active:DeclareFunctions() 
    return {MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING, MODIFIER_EVENT_ON_MODIFIER_ADDED} 
end
function modifier_item_unyielding_skull_active:GetModifierStatusResistanceStacking() return self.tenacity end
function modifier_item_unyielding_skull_active:OnModifierAdded(keys)
    if not IsServer() then return end
    if keys.unit == self:GetParent() then
        if keys.added_buff:IsDebuff() then 
            if self.current_duration < self.max_duration then
                if self.tracked[keys.added_buff:GetName()] ~= nil then return end

                local new_duration = math.min(self.current_duration + self.bonus, self.max_duration)
                self:SetDuration( new_duration, true )
                self.current_duration = new_duration
                self.tracked[keys.added_buff:GetName()] = true
            end
        end
    end
end