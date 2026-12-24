item_orb_of_contagion = class({})
LinkLuaModifier("modifier_item_orb_of_contagion", "items/item_orb_of_contagion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_orb_of_contagion_burn", "items/item_orb_of_contagion", LUA_MODIFIER_MOTION_NONE)
function item_orb_of_contagion:GetIntrinsicModifierName() return "modifier_item_orb_of_contagion" end

--====================================================================================================================

modifier_item_orb_of_contagion = class({})
function modifier_item_orb_of_contagion:IsHidden() return true end
function modifier_item_orb_of_contagion:IsPermanent() return true end
function modifier_item_orb_of_contagion:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_orb_of_contagion:OnCreated()
    self.mana = self:GetAbility():GetSpecialValueFor("mana")
    self.int = self:GetAbility():GetSpecialValueFor("int")
    if IsServer() then self.tick_rate = self:GetAbility():GetSpecialValueFor("tick_rate") end
end

function modifier_item_orb_of_contagion:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    } 
end

function modifier_item_orb_of_contagion:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.unit:IsBuilding() then return end
    if keys.unit:IsMagicImmune() then return end

    if (keys.attacker == self:GetParent() or keys.attacker:GetPlayerOwner() == self:GetParent():GetPlayerOwner()) then
        if keys.inflictor and not keys.inflictor:IsItem() then
            if keys.unit:GetTeam() ~= self:GetParent():GetTeam() then
                if keys.unit:HasModifier("modifier_item_orb_of_contagion_burn") then
                    local mod = keys.unit:FindModifierByName("modifier_item_orb_of_contagion_burn")
                    if mod:GetRemainingTime() > (mod:GetDuration() - self.tick_rate) then return end
                end

                keys.unit:AddNewModifier(
                    self:GetParent(), 
                    self:GetAbility(), 
                    "modifier_item_orb_of_contagion_burn", 
                    {duration = self:GetAbility():GetSpecialValueFor("burn_duration")}
                )
            end
        end
    end
end

function modifier_item_orb_of_contagion:GetModifierManaBonus() return self.mana end
function modifier_item_orb_of_contagion:GetModifierBonusStats_Intellect() return self.int end

--====================================================================================================================

modifier_item_orb_of_contagion_burn = class({})
function modifier_item_orb_of_contagion_burn:GetTexture() return "item_orb_of_contagion" end
function modifier_item_orb_of_contagion_burn:GetEffectName() return "particles/items2_fx/orb_of_venom.vpcf" end

function modifier_item_orb_of_contagion_burn:OnCreated()
    local ticks = self:GetAbility():GetSpecialValueFor("burn_duration") / self:GetAbility():GetSpecialValueFor("tick_rate")
    
    if IsServer() then
        self.base_burn = self:GetAbility():GetSpecialValueFor("burn_damage")
        self.burn_damage = self.base_burn / ticks
        self:BurnDamage()
        self:StartIntervalThink(self:GetAbility():GetSpecialValueFor("tick_rate"))
    end
end

function modifier_item_orb_of_contagion_burn:OnIntervalThink() self:BurnDamage() end

function modifier_item_orb_of_contagion_burn:BurnDamage()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.burn_damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    })
end