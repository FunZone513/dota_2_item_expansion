item_quarter_staff_c = class({})
LinkLuaModifier("modifier_item_quarter_staff_c", "items/item_quarter_staff_c", LUA_MODIFIER_MOTION_NONE)
function item_quarter_staff_c:GetIntrinsicModifierName() return "modifier_item_quarter_staff_c" end

--====================================================================================================================

modifier_item_quarter_staff_c = class({})
function modifier_item_quarter_staff_c:IsHidden() return true end
function modifier_item_quarter_staff_c:IsPermanent() return true end
function modifier_item_quarter_staff_c:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_quarter_staff_c:OnCreated() self.proc_damage = self:GetAbility():GetSpecialValueFor("proc_damage") end
function modifier_item_quarter_staff_c:DeclareFunctions() return {MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL} end
function modifier_item_quarter_staff_c:GetModifierProcAttack_BonusDamage_Physical(keys)
    if not IsServer() then return 0 end
    if keys.target:IsBuilding() then return end
    local chance = self:GetAbility():GetSpecialValueFor("proc_chance")
    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, keys.attacker) then
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, keys.target, self.proc_damage, nil)
        return self.proc_damage
    end
    return 0
end