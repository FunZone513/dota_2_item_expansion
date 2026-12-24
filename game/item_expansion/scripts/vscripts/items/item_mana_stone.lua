item_mana_stone = class({})
LinkLuaModifier("modifier_item_mana_stone", "items/item_mana_stone", LUA_MODIFIER_MOTION_NONE)
function item_mana_stone:GetIntrinsicModifierName() return "modifier_item_mana_stone" end

--====================================================================================================================

modifier_item_mana_stone = class({})
function modifier_item_mana_stone:IsHidden() return true end
function modifier_item_mana_stone:IsPermanent() return true end
function modifier_item_mana_stone:DeclareFunctions() return {MODIFIER_PROPERTY_MANA_BONUS} end
function modifier_item_mana_stone:GetModifierManaBonus() return self:GetAbility():GetSpecialValueFor("mana") end