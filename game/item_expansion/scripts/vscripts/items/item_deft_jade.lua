item_deft_jade = class({})
LinkLuaModifier("modifier_item_deft_jade", "items/item_deft_jade", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_deft_jade:GetIntrinsicModifierName() return "modifier_item_deft_jade" end

--====================================================================================================================

modifier_item_deft_jade = class({})
function modifier_item_deft_jade:IsHidden() return true end
function modifier_item_deft_jade:IsPermanent() return true end
function modifier_item_deft_jade:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_deft_jade:OnCreated()
    self.agi = self:GetAbility():GetSpecialValueFor("agi")

    if not IsServer() then return end
    self.magem = self:GetParent():AddNewModifier(
        self:GetParent(), 
        self:GetAbility(), 
        "modifier_item_magem_onhit", 
        {}
    )
end
function modifier_item_deft_jade:OnDestroy() if IsServer() then self.magem:UpdateSource( self:GetAbility() ) end end
function modifier_item_deft_jade:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_AGILITY_BONUS} end
function modifier_item_deft_jade:GetModifierBonusStats_Agility() return self.agi end