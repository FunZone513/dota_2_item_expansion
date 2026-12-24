item_weightless = class({})
LinkLuaModifier("modifier_item_weightless", "items/item_weightless", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_weightless_bonus", "items/item_weightless", LUA_MODIFIER_MOTION_NONE)
function item_weightless:GetIntrinsicModifierName() return "modifier_item_weightless" end

--====================================================================================================================

modifier_item_weightless = class({})
function modifier_item_weightless:IsHidden() return true end
function modifier_item_weightless:IsPermanent() return true end
function modifier_item_weightless:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_weightless:OnCreated() 
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
    self.evasion = self:GetAbility():GetSpecialValueFor("evasion")

    if not IsServer() then return end
    self.threshold = self:GetAbility():GetSpecialValueFor("threshold")
    self.delay = self:GetAbility():GetSpecialValueFor("delay")
    self.time = 0

    self.sanity = 0
    self.delta = 0.1
    self.leeway = 60 / 100
    self.previous_pos = self:GetParent():GetAbsOrigin()

    self:StartIntervalThink(self.delta)
end

function modifier_item_weightless:OnIntervalThink()
    local c_movespeed = self:GetParent():GetIdealSpeed()
    local current_pos = self:GetParent():GetAbsOrigin()
    
    -- not moving fast enough
    if c_movespeed < self.threshold then 
        self:RemoveBonus()
        self.previous_pos = current_pos
        return
    end
    
    -- distance moved compared to how far we could've
    local travelled = math.abs((current_pos - self.previous_pos):Length2D())
    local min_expected = math.abs((self:GetParent():GetForwardVector() * (c_movespeed * self.leeway * self.delta)):Length2D())
    self.previous_pos = current_pos

    if travelled >= min_expected then
        -- check for turning
        self.sanity = math.min(self.sanity + 1, 3)
        
        local mod = self:GetParent():FindModifierByName("modifier_item_weightless_bonus")
        if mod then

            -- add time if the mod is lingering, otherwise don't count this cycle
            if mod.__linger then
                self.time = self.time + self.delta
            else 
                self.time = 0 
            end

        -- add time if we don't have the mod
        else self.time = self.time + self.delta end
            
        -- if we should add the mod
        if self.time >= self.delay then
            local bonus = self:GetParent():AddNewModifier(
                self:GetCaster(), 
                self:GetAbility(), 
                "modifier_item_weightless_bonus", 
                {}
            )
            bonus.__linger = false
        end

    else

        -- check if we should remove the bonus
        if self.sanity <= 0 then
            self:RemoveBonus()
        else
            self.sanity = self.sanity - 1 
        end
    end
end

function modifier_item_weightless:RemoveBonus()
    local mod = self:GetParent():FindModifierByName("modifier_item_weightless_bonus")
    if mod then
        if not mod.__linger then
            mod:SetDuration(self:GetAbility():GetSpecialValueFor("linger"), true)
            mod.__linger = true
        end
    end

    self.time = 0
    self.sanity = 0
end

function modifier_item_weightless:OnRemoved() if IsServer() then self:RemoveBonus() end end

function modifier_item_weightless:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_EVASION_CONSTANT
    }
end

function modifier_item_weightless:GetModifierMoveSpeedBonus_Constant() return self.movespeed end
function modifier_item_weightless:GetModifierEvasion_Constant() return self.evasion end

--====================================================================================================================

modifier_item_weightless_bonus = class({})
function modifier_item_weightless_bonus:IsHidden() return false end
function modifier_item_weightless_bonus:IsPurgable() return false end
function modifier_item_weightless_bonus:IsPurgeException() return true end
function modifier_item_weightless_bonus:IsPermanent() return false end
function modifier_item_weightless_bonus:GetTexture() return "item_weightless" end
function modifier_item_weightless_bonus:OnCreated() self.slow_res = self:GetAbility():GetSpecialValueFor("slow_res") end
function modifier_item_weightless_bonus:DeclareFunctions() return {MODIFIER_PROPERTY_SLOW_RESISTANCE_STACKING} end
function modifier_item_weightless_bonus:GetModifierSlowResistance_Stacking() return self.slow_res end