item_nimble_edge = class({})
LinkLuaModifier("modifier_item_nimble_edge", "items/item_nimble_edge", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_nimble_edge_bonus", "items/item_nimble_edge", LUA_MODIFIER_MOTION_NONE)
function item_nimble_edge:GetIntrinsicModifierName() return "modifier_item_nimble_edge" end

--====================================================================================================================

modifier_item_nimble_edge = class({})
function modifier_item_nimble_edge:IsHidden() return true end
function modifier_item_nimble_edge:IsPermanent() return true end
function modifier_item_nimble_edge:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_nimble_edge:OnCreated() 
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
end
function modifier_item_nimble_edge:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end
function modifier_item_nimble_edge:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_nimble_edge:GetModifierMoveSpeedBonus_Constant() return self.movespeed end
function modifier_item_nimble_edge:OnAttackLanded(keys) 
    if not IsServer() then return end
    if not self:GetAbility():IsCooldownReady() then return end

    if keys.attacker == self:GetParent() then 
        if keys.target:GetTeam() == self:GetParent():GetTeam() then return end
        self:GetParent():AddNewModifier(
            self:GetParent(), 
            self:GetAbility(),
            "modifier_item_nimble_edge_bonus",
            {duration = self:GetAbility():GetSpecialValueFor("duration")}
        )
        
        local heal = self:GetAbility():GetSpecialValueFor("heal")
        self:GetParent():Heal( heal, self:GetParent())
        SendOverheadEventMessage(
            self:GetParent():GetPlayerOwner(),
            OVERHEAD_ALERT_HEAL, 
            self:GetParent(), 
            heal,
            self:GetParent():GetPlayerOwner()
        )
        EmitSoundOn("Hero_Hoodwink.Scurry.End", self:GetParent())

        self:GetAbility():UseResources(false, false, false, true)
    end
end

--====================================================================================================================

modifier_item_nimble_edge_bonus = class({})
function modifier_item_nimble_edge_bonus:IsPurgable() return true end
function modifier_item_nimble_edge_bonus:GetTexture() return "item_nimble_edge" end
function modifier_item_nimble_edge_bonus:GetEffectName() 
    return "particles/econ/events/fall_2021/phase_boots_fall_2021_streaks.vpcf"
end
function modifier_item_nimble_edge_bonus:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end
function modifier_item_nimble_edge_bonus:OnCreated() self.ms = self:GetAbility():GetSpecialValueFor("bonus_movespeed") end
function modifier_item_nimble_edge_bonus:DeclareFunctions() return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE} end
function modifier_item_nimble_edge_bonus:GetModifierMoveSpeedBonus_Percentage() return self.ms end