item_warden_eye = class({})
LinkLuaModifier("modifier_item_warden_eye", "items/item_warden_eye", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_warden_eye_shield", "items/item_warden_eye", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_warden_eye:GetIntrinsicModifierName() return "modifier_item_warden_eye" end

function item_warden_eye:GetMagemDamage()
    local base = self:GetSpecialValueFor("magem_damage")
    local bonus = self:GetSpecialValueFor("magem_bonus_damage")/100
    return base + (self:GetCaster():GetMaxHealth() * bonus)
end

function item_warden_eye:ProcMagemOnhitEffect(keys)
    self:GetCaster():AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_warden_eye_shield", 
        {duration = self:GetSpecialValueFor("duration")}
    )
end

--====================================================================================================================

modifier_item_warden_eye = class({})
function modifier_item_warden_eye:IsHidden() return true end
function modifier_item_warden_eye:IsPermanent() return true end
function modifier_item_warden_eye:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_warden_eye:OnCreated()
    local ability = self:GetAbility()
    self.health_regen = ability:GetSpecialValueFor("health_regen")
    self.armour = ability:GetSpecialValueFor("armour")
    self.str = ability:GetSpecialValueFor("str")
end

function modifier_item_warden_eye:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS
    }
end

function modifier_item_warden_eye:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_warden_eye:GetModifierPhysicalArmorBonus() return self.armour end
function modifier_item_warden_eye:GetModifierBonusStats_Strength() return self.str end

--====================================================================================================================

modifier_item_warden_eye_shield = class({})
function modifier_item_warden_eye_shield:GetTexture() return "item_warden_eye" end
function modifier_item_warden_eye_shield:OnCreated()
    self.ms = self:GetAbility():GetSpecialValueFor("movespeed")
    self.slow_res = self:GetAbility():GetSpecialValueFor("slow_res")
    self.initial_duration = self:GetDuration()

    if not IsServer() then return end
    self.shield = self:GetAbility():GetSpecialValueFor("shield")/100
    self:OnIntervalThink()
    self:StartIntervalThink(0.1)
end

function modifier_item_warden_eye_shield:OnIntervalThink() 
    self:SetBarrierMaxHealth(self:GetParent():GetMaxHealth() * self.shield * self:GetDecay())
end

function modifier_item_warden_eye_shield:GetDecay() return self:GetRemainingTime()/self.initial_duration end
function modifier_item_warden_eye_shield:GetBarrierType() return DAMAGE_TYPE_PURE end

function modifier_item_warden_eye_shield:DeclareFunctions() 
    return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE, MODIFIER_PROPERTY_SLOW_RESISTANCE_STACKING}
end
function modifier_item_warden_eye_shield:GetModifierMoveSpeedBonus_Percentage() 
    return self.ms * self:GetDecay()
end
function modifier_item_warden_eye_shield:GetModifierSlowResistance_Stacking() 
    return self.slow_res * self:GetDecay()
end
CustomBarriers:TurnModifierIntoBarrier( modifier_item_warden_eye_shield )