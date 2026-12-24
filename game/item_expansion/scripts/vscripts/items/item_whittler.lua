item_whittler = class({})
LinkLuaModifier("modifier_item_whittler", "items/item_whittler", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_whittler_passive", "items/item_whittler", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_whittler_debuff", "items/item_whittler", LUA_MODIFIER_MOTION_NONE)
function item_whittler:GetIntrinsicModifierName() return "modifier_item_whittler" end

--====================================================================================================================

modifier_item_whittler = class({})
function modifier_item_whittler:IsHidden() return true end
function modifier_item_whittler:IsPermanent() return true end
function modifier_item_whittler:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_whittler:OnCreated()
    local ability = self:GetAbility()
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.int = ability:GetSpecialValueFor("int")
    self.mana_regen = ability:GetSpecialValueFor("mana_regen")

    if IsServer() then 
        self.mod = self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_item_whittler_passive", {})
    end
end
function modifier_item_whittler:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_whittler:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_item_whittler:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    --if keys.attacker:IsIllusion() then return end

    keys.target:AddNewModifier(
        self:GetParent(), 
        self:GetAbility(), 
        "modifier_item_whittler_debuff", 
        {duration = self:GetAbility():GetSpecialValueFor("duration")}
    )
end

function modifier_item_whittler:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_item_whittler:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_whittler:GetModifierConstantManaRegen() return self.mana_regen end

--====================================================================================================================

modifier_item_whittler_debuff = class({})
function modifier_item_whittler_debuff:IsDebuff() return true end
function modifier_item_whittler_debuff:IsPurgable() return true end
function modifier_item_whittler_debuff:GetTexture() return "item_whittler" end
function modifier_item_whittler_debuff:OnCreated() 
    self.armour = self:GetAbility():GetSpecialValueFor("armour_reduction")
end
function modifier_item_whittler_debuff:DeclareFunctions() return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS} end
function modifier_item_whittler_debuff:GetModifierPhysicalArmorBonus() return -self.armour end

--====================================================================================================================

modifier_item_whittler_passive = class({})
function modifier_item_whittler_passive:IsHidden() return true end
function modifier_item_whittler_passive:IsPermanent() return true end
function modifier_item_whittler_passive:DeclareFunctions() 
    return {MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL} 
end
function modifier_item_whittler_passive:GetModifierProcAttack_BonusDamage_Physical(keys) 
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() then return end
    if keys.attacker:IsIllusion() then return end

    return keys.target:GetHealth() * self:GetAbility():GetSpecialValueFor("health_damage")/100
end