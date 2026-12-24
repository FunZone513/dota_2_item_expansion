item_tainted_visage = class({})
LinkLuaModifier("modifier_item_tainted_visage", "items/item_tainted_visage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_tainted_visage_active", "items/item_tainted_visage", LUA_MODIFIER_MOTION_NONE)
function item_tainted_visage:GetIntrinsicModifierName() return "modifier_item_tainted_visage" end

function item_tainted_visage:OnSpellStart()
    self:GetCaster():AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_tainted_visage_active", 
        {duration = self:GetSpecialValueFor("duration")}
    )
    EmitSoundOn("DOTA_Item.MaskOfMadness.Activate", self:GetCaster())
end

--====================================================================================================================

modifier_item_tainted_visage = class({})
function modifier_item_tainted_visage:IsHidden() return true end
function modifier_item_tainted_visage:IsPermanent() return true end
function modifier_item_tainted_visage:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_tainted_visage:OnCreated()
    self.int = self:GetAbility():GetSpecialValueFor("int")
    self.mana = self:GetAbility():GetSpecialValueFor("mana")
    self.spell_vamp = self:GetAbility():GetSpecialValueFor("spell_vamp")
end
function modifier_item_tainted_visage:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_MAGICAL_LIFESTEAL
    }
end
function modifier_item_tainted_visage:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_tainted_visage:GetModifierManaBonus() return self.mana end
function modifier_item_tainted_visage:GetModifierProperty_MagicalLifesteal() return self.spell_vamp end

--====================================================================================================================

modifier_item_tainted_visage_active = class({})
function modifier_item_tainted_visage_active:IsHidden() return false end
function modifier_item_tainted_visage_active:IsPurgable() return true end
function modifier_item_tainted_visage_active:GetTexture() return "item_tainted_visage" end
function modifier_item_tainted_visage_active:CheckState() return {[MODIFIER_STATE_DISARMED] = true} end
function modifier_item_tainted_visage_active:GetEffectName() return "particles/tainted_visage.vpcf" end
function modifier_item_tainted_visage_active:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end
function modifier_item_tainted_visage_active:OnCreated()
    self.spell_amp = self:GetAbility():GetSpecialValueFor("spell_amp")
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
    self.cast_speed = self:GetAbility():GetSpecialValueFor("cast_speed")
    self.magic_res = self:GetAbility():GetSpecialValueFor("magic_res")

    if not IsServer() then return end
    self.disarm = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_heavens_halberd_debuff", {})
    self.disarm.IsHidden = function() return true end
end
function modifier_item_tainted_visage_active:OnRemoved() if self.disarm then self.disarm:Destroy() end end
function modifier_item_tainted_visage_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end
function modifier_item_tainted_visage_active:GetModifierSpellAmplify_Percentage() return self.spell_amp end
function modifier_item_tainted_visage_active:GetModifierMoveSpeedBonus_Percentage() return self.movespeed end
function modifier_item_tainted_visage_active:GetModifierPercentageCasttime() return self.cast_speed end
function modifier_item_tainted_visage_active:GetModifierMagicalResistanceBonus() return -self.magic_res end