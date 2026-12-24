item_sustain_ring = class({})
LinkLuaModifier("modifier_item_sustain_ring", "items/item_sustain_ring", LUA_MODIFIER_MOTION_NONE)
function item_sustain_ring:GetIntrinsicModifierName() return "modifier_item_sustain_ring" end

--====================================================================================================================

modifier_item_sustain_ring = class({})
function modifier_item_sustain_ring:IsHidden() return true end
function modifier_item_sustain_ring:IsPermanent() return true end
function modifier_item_sustain_ring:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_sustain_ring:OnCreated()
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.health_regen2 = self:GetAbility():GetSpecialValueFor("bonus_health_regen")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("mana_regen")
    self.threshold = self:GetAbility():GetSpecialValueFor("hp_threshold")/100
end
function modifier_item_sustain_ring:DeclareFunctions() 
    return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, MODIFIER_PROPERTY_MANA_REGEN_CONSTANT} 
end
function modifier_item_sustain_ring:GetModifierConstantHealthRegen()
    if (self:GetParent():GetHealth()/self:GetParent():GetMaxHealth()) < self.threshold then
        return self.health_regen + self.health_regen2
    else return self.health_regen end
end