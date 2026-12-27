item_seraphim_globe = class({})
LinkLuaModifier("modifier_item_seraphim_globe", "items/item_seraphim_globe", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_seraphim_globe_aura", "items/item_seraphim_globe", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_seraphim_globe_passive", "items/item_seraphim_globe", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_seraphim_globe_tracker", "items/item_seraphim_globe", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_seraphim_globe_bonus", "items/item_seraphim_globe", LUA_MODIFIER_MOTION_NONE)
function item_seraphim_globe:GetIntrinsicModifierName() return "modifier_item_seraphim_globe" end

function item_seraphim_globe:Spawn() if IsServer() then self.wisp_list = {} end end

function item_seraphim_globe:CanSendWispTo(unit, source)
    if source == self then return false end
    if self.tracker.list[unit:entindex()] ~= nil then return false end
    --if unit == self:GetCaster() then return false end
    
    -- basically lifesteal auras
    local disallow = {
        item_vladmir = true,
        item_ristuls_devotion = true,
        skeleton_king_vampiric_spirit = false, --* I think its funny to have support WK with aghs / seraphim
        spawnlord_aura = true,
    }
    if disallow[source:GetAbilityName()] then return false end

    return true
end

function item_seraphim_globe:CreateWisp(target, proj_updater)
    self.tracker.list[target:entindex()] = self:GetSpecialValueFor("internal_cd")

    if target == self:GetCaster() then
        self:DoWispHeal( self:GetCaster() )
        return 
    end
    
    local wisp = ProjectileManager:CreateTrackingProjectile({
        Target = target,
        iMoveSpeed = self:GetSpecialValueFor("wisp_movespeed"),
        bDodgeable = false,
        bReplaceExisting = false,

        EffectName = "particles/seraphim_globe_glow.vpcf",
        Ability = self,
        Source = self:GetCaster(),
        flExpireTime = GameRules:GetGameTime() + 60, -- idk
    })

    self.wisp_list[wisp] = {
        target = target,
        pos = self:GetCaster():GetOrigin() 
    }
    proj_updater:StartIntervalThink(0.05)
end

function item_seraphim_globe:OnProjectileHit(unit, location)
    local closest = nil
    for wisp,data in pairs(self.wisp_list) do 
        if data.target == unit then 
            if closest == nil then 
                closest = wisp
            else
                if (data.pos - location):Length2D() < (self.wisp_list[closest].pos - location):Length2D() then
                    closest = wisp
                end
            end
        end
    end

    self.wisp_list[closest] = nil
    if not unit or not unit:IsAlive() then return true end

    self:DoWispHeal(unit)

    return true
end

function item_seraphim_globe:DoWispHeal( target )
    target:AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_seraphim_globe_bonus", 
        {duration = self:GetSpecialValueFor("duration")}
    )

    local heal = self:GetSpecialValueFor("wisp_heal")
    if target:IsBuilding() then heal = self:GetSpecialValueFor("wisp_building") end

    target:HealWithParams(heal, self, false, true, self:GetCaster(), false)
    SendOverheadEventMessage(
        nil,
        OVERHEAD_ALERT_HEAL,
        target, 
        heal,
        self:GetCaster()
    )
end

--====================================================================================================================

modifier_item_seraphim_globe = class({})
function modifier_item_seraphim_globe:IsHidden() return true end
function modifier_item_seraphim_globe:IsPermanent() return true end
function modifier_item_seraphim_globe:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_seraphim_globe:IsAura() return true end
function modifier_item_seraphim_globe:GetModifierAura() return "modifier_item_seraphim_globe_aura" end
function modifier_item_seraphim_globe:GetAuraRadius() return self.radius end
function modifier_item_seraphim_globe:GetAuraDuration() return 0.1 end
function modifier_item_seraphim_globe:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_seraphim_globe:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_seraphim_globe:GetAuraSearchFlags() return 0 end

function modifier_item_seraphim_globe:OnCreated()
    local ability = self:GetAbility()
    self.health = ability:GetSpecialValueFor("health")
    self.armour = ability:GetSpecialValueFor("armour")
    self.radius = ability:GetSpecialValueFor("radius")

    if IsServer() then
        self.mod = self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_item_seraphim_globe_passive", {})

        local caster = self:GetCaster()
        if caster:HasModifier("modifier_item_seraphim_globe_tracker") then
            ability.tracker = caster:FindModifierByName("modifier_item_seraphim_globe_tracker")
        else 
            ability.tracker = caster:AddNewModifier(caster, ability, "modifier_item_seraphim_globe_tracker", {})
        end
    end
end

function modifier_item_seraphim_globe:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_seraphim_globe:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_seraphim_globe:GetModifierHealthBonus() return self.health end
function modifier_item_seraphim_globe:GetModifierPhysicalArmorBonus() return self.armour end

--====================================================================================================================

modifier_item_seraphim_globe_passive = class({})
function modifier_item_seraphim_globe_passive:IsHidden() return true end 
function modifier_item_seraphim_globe_passive:IsPermanent() return true end
function modifier_item_seraphim_globe_passive:DeclareFunctions() return {MODIFIER_EVENT_ON_HEAL_RECEIVED} end

function modifier_item_seraphim_globe_passive:OnIntervalThink()
    local ability = self:GetAbility()

    if #ability.wisp_list <= 0 then 
        self:StartIntervalThink(-1)
        return
    end

    for wisp,data in ipairs(ability.wisp_list) do
        local newPos = ProjectileManager:GetTrackingProjectileLocation(wisp)

        if not newPos then ability.wisp_list[wisp] = nil end
        if not data.target or not data.target:IsAlive() then ability.wisp_list[wisp] = nil end

        ability.wisp_list[wisp].pos = newPos
    end
end

function modifier_item_seraphim_globe_passive:OnHealReceived(keys)
    if not IsServer() then return end
    if not keys.inflictor then return end
    if keys.unit:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then return end
    --if keys.unit:IsBuilding() then return end
    if keys.inflictor:GetCaster() ~= self:GetParent() then return end
    if not self:GetParent():IsAlive() then return end

    --TODO fix allies healing themselves triggering

    if self:GetAbility():CanSendWispTo(keys.unit, keys.inflictor) then
        self:GetAbility():CreateWisp(keys.unit, self)
    end
end

--====================================================================================================================

modifier_item_seraphim_globe_tracker = class({})
function modifier_item_seraphim_globe_tracker:IsHidden() return true end
function modifier_item_seraphim_globe_tracker:IsPurgable() return false end
function modifier_item_seraphim_globe_tracker:IsPermanent() return true end
function modifier_item_seraphim_globe_tracker:OnCreated() 
    if IsServer() then 
        self.list = {}
        self:StartIntervalThink(0.1)
    end
end
function modifier_item_seraphim_globe_tracker:OnIntervalThink()
    for index,cd in pairs(self.list) do
        local unit = EntIndexToHScript(index)
        if unit and unit:IsAlive() then
            self.list[index] = cd - 0.1

            if self.list[index] <= 0 then
                self.list[index] = nil
            end
        end
    end
end

--====================================================================================================================

modifier_item_seraphim_globe_bonus = class({})
function modifier_item_seraphim_globe_bonus:IsHidden() return false end
function modifier_item_seraphim_globe_bonus:IsPurgable() return true end
function modifier_item_seraphim_globe_bonus:GetTexture() return "item_seraphim_globe_2" end
function modifier_item_seraphim_globe_bonus:OnCreated() self.amp = self:GetAbility():GetSpecialValueFor("heal_amp") end
function modifier_item_seraphim_globe_bonus:DeclareFunctions() return {MODIFIER_PROPERTY_RESTORATION_AMPLIFICATION} end
function modifier_item_seraphim_globe_bonus:GetModifierPropertyRestorationAmplification() return self.amp end

--====================================================================================================================

modifier_item_seraphim_globe_aura = class({})
function modifier_item_seraphim_globe_aura:IsHidden() return false end
function modifier_item_seraphim_globe_aura:IsPurgable() return true end
function modifier_item_seraphim_globe_aura:GetTexture() return "item_seraphim_globe_2" end
function modifier_item_seraphim_globe_aura:OnCreated() self.regen = self:GetAbility():GetSpecialValueFor("aura_regen") end
function modifier_item_seraphim_globe_aura:DeclareFunctions() return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT} end
function modifier_item_seraphim_globe_aura:GetModifierConstantHealthRegen() return self.regen end