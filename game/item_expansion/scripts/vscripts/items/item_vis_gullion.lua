item_vis_gullion = class({})
LinkLuaModifier("modifier_item_vis_gullion", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vis_gullion_bonus", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vis_gullion_enemy", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vis_gullion_ally", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
function item_vis_gullion:GetIntrinsicModifierName() return "modifier_item_vis_gullion" end

--[[ function item_vis_gullion:CastFilterResultTarget( hTarget )
    local filter_result = UnitFilter(
        hTarget, 
        DOTA_UNIT_TARGET_TEAM_BOTH, 
        DOTA_UNIT_TARGET_HERO, 
        DOTA_UNIT_TARGET_FLAG_NONE, 
        self:GetCaster():GetTeamNumber()
    )
    if filter_result ~= UF_SUCCESS then return filter_result end
    
	if hTarget == self:GetCaster() then return UF_FAIL_CUSTOM end
	return UF_SUCCESS
end

function item_vis_gullion:GetCustomCastErrorTarget( hTarget )
    if hTarget == self:GetCaster() then return "#dota_hud_error_item_vis_gullion" end
	return ""
end ]]

function item_vis_gullion:OnSpellStart()
    if not IsServer() then return end

    local target = self:GetCursorTarget()
    if target == nil or not target or target:IsMagicImmune() then return end

    local caster = self:GetCaster()
    if caster == nil or not caster then return end

    if target:GetTeamNumber() == caster:GetTeamNumber() then
        target:AddNewModifier(
            caster, 
            self, 
            "modifier_item_vis_gullion_ally", 
            {duration = self:GetSpecialValueFor("duration")}
        )
        EmitSoundOn("Item.StarEmblem.Friendly", target)

    else
        target:AddNewModifier(
            caster, 
            self, 
            "modifier_item_vis_gullion_enemy", 
            {duration = self:GetSpecialValueFor("duration")}
        )
        EmitSoundOn("Item.StarEmblem.Enemy", target)
    end    
end

--====================================================================================================================

modifier_item_vis_gullion = class({})
function modifier_item_vis_gullion:IsHidden() return true end
function modifier_item_vis_gullion:IsPermanent() return true end

function modifier_item_vis_gullion:OnCreated()
    local ability = self:GetAbility()
    self.mana = ability:GetSpecialValueFor("mana")
    self.mana_regen = ability:GetSpecialValueFor("mana_regen")
   
    if IsServer() then 
        self.mod = self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_item_vis_gullion_bonus", {})
    end
end
function modifier_item_vis_gullion:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_vis_gullion:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end
function modifier_item_vis_gullion:GetModifierManaBonus() return self.mana end
function modifier_item_vis_gullion:GetModifierConstantManaRegen() return self.mana_regen end

--====================================================================================================================

modifier_item_vis_gullion_bonus = class({})
function modifier_item_vis_gullion_bonus:IsHidden() return true end
function modifier_item_vis_gullion_bonus:IsPermanent() return true end
function modifier_item_vis_gullion_bonus:OnCreated()
    self.cast_range = self:GetAbility():GetSpecialValueFor("cast_range")
    self.aoe_bonus = self:GetAbility():GetSpecialValueFor("aoe_bonus")
end

function modifier_item_vis_gullion_bonus:DeclareFunctions() 
    return {MODIFIER_PROPERTY_CAST_RANGE_BONUS, MODIFIER_PROPERTY_AOE_BONUS_CONSTANT} 
end

function modifier_item_vis_gullion_bonus:GetModifierCastRangeBonus() return self.cast_range end
function modifier_item_vis_gullion_bonus:GetModifierAoEBonusConstant() return self.aoe_bonus end

--====================================================================================================================

modifier_item_vis_gullion_enemy = class({})
function modifier_item_vis_gullion_enemy:IsPurgable() return true end
function modifier_item_vis_gullion_enemy:IsDebuff() return true end
function modifier_item_vis_gullion_enemy:GetTexture() return "item_vis_gullion" end
function modifier_item_vis_gullion_enemy:GetEffectName() return "particles/vis_gullion_brokenshield.vpcf" end
function modifier_item_vis_gullion_enemy:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

function modifier_item_vis_gullion_enemy:OnCreated() 
    self.mana_use = self:GetAbility():GetSpecialValueFor("mana_use")
    self.armour = self:GetAbility():GetSpecialValueFor("active_armour")
end
function modifier_item_vis_gullion_enemy:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE, 
        MODIFIER_PROPERTY_MANA_DRAIN_AMPLIFY_PERCENTAGE,
    }
end
function modifier_item_vis_gullion_enemy:GetModifierPercentageManacost() return -self.mana_use end
function modifier_item_vis_gullion_enemy:GetModifierManaDrainAmplify_Percentage() return self.mana_use end

--====================================================================================================================

modifier_item_vis_gullion_ally = class({})
function modifier_item_vis_gullion_ally:IsPurgable() return true end
function modifier_item_vis_gullion_ally:IsDebuff() return false end
function modifier_item_vis_gullion_ally:GetTexture() return "item_vis_gullion" end
function modifier_item_vis_gullion_ally:GetEffectName() return "particles/vis_gullion_shield.vpcf" end
function modifier_item_vis_gullion_ally:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

function modifier_item_vis_gullion_ally:OnCreated() 
    self.mana_use = self:GetAbility():GetSpecialValueFor("mana_use")
end
function modifier_item_vis_gullion_ally:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE, 
        MODIFIER_PROPERTY_MANA_DRAIN_AMPLIFY_PERCENTAGE
    }
end
function modifier_item_vis_gullion_ally:GetModifierPercentageManacost() return self.mana_use end
function modifier_item_vis_gullion_ally:GetModifierManaDrainAmplify_Percentage() return -self.mana_use end