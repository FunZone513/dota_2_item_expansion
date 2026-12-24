item_thaumic_hood = class({})
LinkLuaModifier("modifier_item_thaumic_hood", "items/item_thaumic_hood", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_thaumic_hood_passive", "items/item_thaumic_hood", LUA_MODIFIER_MOTION_NONE)
function item_thaumic_hood:GetIntrinsicModifierName() return "modifier_item_thaumic_hood" end

function item_thaumic_hood:GetAbilityTextureName()
    if self:GetToggleState() then return "thaumic_hood_debuff"
    else return "thaumic_hood_buff" end
end

function item_thaumic_hood:OnToggle() if IsServer() then
    if not self:IsCooldownReady() then return end
    self:StartCooldown(self:GetEffectiveCooldown(1)) end
end

--====================================================================================================================

modifier_item_thaumic_hood = class({})
function modifier_item_thaumic_hood:IsHidden() return true end
function modifier_item_thaumic_hood:IsPermanent() return true end
function modifier_item_thaumic_hood:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_thaumic_hood:OnCreated()
    local ability = self:GetAbility()
    self.health_regen = ability:GetSpecialValueFor("health_regen")
    self.mana = ability:GetSpecialValueFor("mana")
    self.magic_res = ability:GetSpecialValueFor("magic_res")
    self.health = ability:GetSpecialValueFor("health")
    if IsServer() then 
        self.mod = self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_item_thaumic_hood_passive", {})
    end
end
function modifier_item_thaumic_hood:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_thaumic_hood:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end

function modifier_item_thaumic_hood:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_thaumic_hood:GetModifierManaBonus() return self.mana end
function modifier_item_thaumic_hood:GetModifierHealthBonus() return self.health end
function modifier_item_thaumic_hood:GetModifierMagicalResistanceBonus() return self.magic_res end

--====================================================================================================================

modifier_item_thaumic_hood_passive = class({})
function modifier_item_thaumic_hood_passive:IsHidden() return true end
function modifier_item_thaumic_hood_passive:IsPermanent() return true end
function modifier_item_thaumic_hood_passive:OnCreated() 
    if IsServer() then self.increase = 1+ self:GetAbility():GetSpecialValueFor("bonus_duration")/100 end
end
function modifier_item_thaumic_hood_passive:DeclareFunctions() return {MODIFIER_EVENT_ON_MODIFIER_ADDED} end
function modifier_item_thaumic_hood_passive:OnModifierAdded(keys)
    if not IsServer() then return end
    if keys.added_buff:GetCaster() ~= self:GetCaster() then return end

    if keys.added_buff:GetRemainingTime() > 0 then

        local buffs = not self:GetAbility():GetToggleState()
        local is_buff = not keys.added_buff:IsDebuff()
        local teammate = keys.unit:GetTeamNumber() == self:GetParent():GetTeamNumber()

        if (is_buff and buffs and teammate ) or -- ally buffs
        (not is_buff and not buffs and not teammate) then -- enemy debuffs
            keys.added_buff:SetDuration( keys.added_buff:GetDuration() * self.increase , true)
        end
    end
end