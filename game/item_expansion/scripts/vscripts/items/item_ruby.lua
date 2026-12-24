item_ruby = class({})
LinkLuaModifier("modifier_item_ruby", "items/item_ruby", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_ruby:GetIntrinsicModifierName() return "modifier_item_ruby" end

--====================================================================================================================

modifier_item_ruby = class({})
function modifier_item_ruby:IsHidden() return true end
function modifier_item_ruby:IsPermanent() return true end
function modifier_item_ruby:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_ruby:OnCreated()
    self.str = self:GetAbility():GetSpecialValueFor("str")

    if not IsServer() then return end
    self.magem = self:GetParent():AddNewModifier(
        self:GetParent(), 
        self:GetAbility(), 
        "modifier_item_magem_onhit", 
        {}
    )
end
function modifier_item_ruby:OnDestroy() if IsServer() then self.magem:UpdateSource( self:GetAbility() ) end end
function modifier_item_ruby:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_STRENGTH_BONUS} end
function modifier_item_ruby:GetModifierBonusStats_Strength() return self.str end