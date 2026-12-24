--MARK: Potency
modifier_generic_potency = class({})
function modifier_generic_potency:IsHidden() return true end
function modifier_generic_potency:IsPurgable() return false end
function modifier_generic_potency:RemoveOnDeath() return true end
function modifier_generic_potency:DeclareFunctions() return {MODIFIER_PROPERTY_ATTACK_POTENCY} end
function modifier_generic_potency:GetModifierPropertyAttackPotency() 
    return self:GetAbility():GetSpecialValueFor("attack_potency") - 100
end

--====================================================================================================================

-- MARK: Revealed
modifier_generic_revealed = class({})
function modifier_generic_revealed:IsHidden() return true end
function modifier_generic_revealed:IsPurgable() return false end
function modifier_generic_revealed:RemoveOnDeath() return true end
function modifier_generic_revealed:DeclareFunctions() return {MODIFIER_PROPERTY_PROVIDES_FOW_POSITION} end
function modifier_generic_revealed:GetModifierProvidesFOWVision() return 1 end