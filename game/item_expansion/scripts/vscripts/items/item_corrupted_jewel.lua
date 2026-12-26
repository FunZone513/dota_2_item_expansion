item_corrupted_jewel = class({})
LinkLuaModifier("modifier_item_corrupted_jewel", "items/item_corrupted_jewel", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_corrupted_jewel:GetIntrinsicModifierName() return "modifier_item_corrupted_jewel" end

--====================================================================================================================

modifier_item_corrupted_jewel = class({})
function modifier_item_corrupted_jewel:IsHidden() return true end
function modifier_item_corrupted_jewel:IsPermanent() return true end
function modifier_item_corrupted_jewel:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_corrupted_jewel:OnCreated() self.int = self:GetAbility():GetSpecialValueFor("int") end
function modifier_item_corrupted_jewel:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_INTELLECT_BONUS} end
function modifier_item_corrupted_jewel:GetModifierBonusStats_Intellect() return self.int end