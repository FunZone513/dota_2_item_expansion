item_full_staff = class({})
LinkLuaModifier("modifier_item_full_staff", "items/item_full_staff", LUA_MODIFIER_MOTION_NONE)
function item_full_staff:GetIntrinsicModifierName() return "modifier_item_full_staff" end

--====================================================================================================================

modifier_item_full_staff = class({})
function modifier_item_full_staff:IsHidden() return true end
function modifier_item_full_staff:IsPermanent() return true end
function modifier_item_full_staff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_full_staff:OnCreated()
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed")
    self.proc_damage = self:GetAbility():GetSpecialValueFor("proc_damage")
end

function modifier_item_full_staff:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL
    } 
end

function modifier_item_full_staff:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_full_staff:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_item_full_staff:GetModifierProcAttack_BonusDamage_Physical(keys)
    if not IsServer() then return 0 end
    if keys.target:IsBuilding() then return end
    local chance = self:GetAbility():GetSpecialValueFor("proc_chance")
    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, keys.attacker) then
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, keys.target, self.proc_damage, nil)
        return self.proc_damage
    end
    return 0
end