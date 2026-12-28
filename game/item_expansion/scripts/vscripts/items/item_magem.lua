item_magem = class({})
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
--function item_magem:GetIntrinsicModifierName() return "modifier_item_magem_onhit" end

--====================================================================================================================

--* Magem (Resonance) items all have the same type of functionality, so they all use this modifier as the basis of the proc attack
--* That means this modifier is like a mini lib for resonance procs. 
--* The handler for this modifier is in 'internal/modifiers'.
--! Magem items use the item's secondary charges for the onhit processing, so secondary charges can't be used elsewhere

--* Functions to overwrite

-- How much damage the magem proc does (optional)
--? ability:GetMagemDamage() -> float [S]

-- How long the magem proc lasts for (optional)
--? ability:GetMagemDuration() -> float [S]

-- what the cooldown of the magem proc is (optional)
--? ability:GetMagemCooldown() -> float [S]

-- Process any bonus effect to happen when the attack lands (eg; giving a modifier on proc) (optional)
--? ability:ProcMagemOnhitEffect( event ) -> nil [S]


--* Assumed KVs

-- defined as a regular ability KV, defines whether the handler will consider it as a resonance item
--> "ResonanceItem" "1"

-- AbilitySpecial; How much damage the proc will do, overwritten by the GetMagemDamage() function
-- default: 60 (optional)
--> "magem_damage"

-- AbilitySpecial; How long the magem proc will be available for after cast
-- default: 10 seconds (optional)
--> "magem_duration"

-- AbilitySpecial; cooldown between the procs being applied
-- default: 10 seconds (optional)
--> "magem_cooldown"

--====================================================================================================================

modifier_item_magem_onhit = class({})
function modifier_item_magem_onhit:IsHidden() return not self:IsMagemActive() end
function modifier_item_magem_onhit:IsPurgable() return false end
function modifier_item_magem_onhit:IsPermanent() return true end
function modifier_item_magem_onhit:DestroyOnExpire() return false end
function modifier_item_magem_onhit:GetTexture() return self:GetAbility():GetName() end
function modifier_item_magem_onhit:GetPriority() return MODIFIER_PRIORITY_HIGH end

function modifier_item_magem_onhit:IsMagemActive() return self:GetAbility():GetSecondaryCharges() == 1 end

function modifier_item_magem_onhit:OnCreated()
    LinkLuaModifier("modifier_item_magem_onhit_cooldown", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
    if not IsServer() then return end
    if not self:GetAbility() then return self:Destroy() end
    self:GetAbility():SetSecondaryCharges(0)

    -- on hit bonus effect
    self.__DoProc = function(self, keys) 
        if self:GetAbility().ProcMagemOnhitEffect then 
            self:GetAbility():ProcMagemOnhitEffect(keys)
        end
    end
    
    -- proc damage
    self.__ProcDamage = function(self)
        local damage = 60
        if self:GetAbility().GetMagemDamage then 
            damage = self:GetAbility():GetMagemDamage() 
        elseif self:GetAbility():GetSpecialValueFor("magem_damage") ~= 0 then
            damage = self:GetAbility():GetSpecialValueFor("magem_damage") 
        end
        return damage
    end
    
    -- proc duration
    self.__ProcDuration = function(self)
        local duration = 10
        if self:GetAbility().GetProcDuration then 
            duration = self:GetAbility():GetProcDuration() 
        elseif self:GetAbility():GetSpecialValueFor("magem_duration") ~= 0 then
            duration = self:GetAbility():GetSpecialValueFor("magem_duration") 
        end
        return duration
    end

    -- proc cooldown
    self.__ProcCooldown = function(self)
        local cooldown = 10
        if self:GetAbility().GetProcCooldown then 
            cooldown = self:GetAbility():GetProcCooldown() 
        elseif self:GetAbility():GetSpecialValueFor("magem_cooldown") ~= 0 then
            cooldown = self:GetAbility():GetSpecialValueFor("magem_cooldown") 
        end
        return cooldown
    end
end

function modifier_item_magem_onhit:OnIntervalThink()
    --[[ if self:GetAbility():GetItemState() == 0 then
        self:GetParent():FindModifierByName("modifier_resonance_handler"):CheckSources()
    end ]]
    
    if self.duration <= 0 then
        self.duration = 0
        self:GetAbility():SetSecondaryCharges(0)
        self:SetDuration(-1, true)
        self:StartIntervalThink(-1)
    end

    self.duration = self.duration - 0.1
    self:UpdateTooltipDamage()
end

function modifier_item_magem_onhit:OnRemoved() 
    if not IsServer() then return end
    if self:GetAbility() then self:GetAbility():SetSecondaryCharges(0) end
    self:SetDuration(-1, true)
end

function modifier_item_magem_onhit:AddCustomTransmitterData() return {dmg = self:__ProcDamage()} end
function modifier_item_magem_onhit:HandleCustomTransmitterData(data) self.proc_damage = data.dmg end

function modifier_item_magem_onhit:DeclareFunctions() 
    return {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_TOOLTIP,
    }
end

function modifier_item_magem_onhit:OnAbilityFullyCast(keys)
    if not IsServer() then return end
    if keys.unit ~= self:GetParent() then return end
    if keys.ability:IsItem() or keys.ability:IsToggle() then return end
    if self:GetParent():HasModifier("modifier_item_magem_onhit_cooldown") then return end
    if self:GetAbility():GetItemState() == 0 then return end

    -- filter out some edge case abilities
    local filter = {
        ability_capture = true,
        abyssal_underlord_portal_warp = true,
        twin_gate_portal_warp = true,
        ability_lamp_use = true,
        ability_pluck_famango = true,
        invoker_quas = true,
        invoker_wex = true,
        invoker_exort = true,
        shadow_demon_shadow_poison_release = true,
    }
    if filter[keys.ability:GetAbilityName()] then return end

    -- cooldown modifier
    self:GetParent():AddNewModifier(
        self:GetParent(), 
        self:GetAbility(), 
        "modifier_item_magem_onhit_cooldown", 
        {duration = self:__ProcCooldown()}
    )

    -- set proc visibility
    self:GetAbility():SetSecondaryCharges(1)
    self.duration = self:__ProcDuration()
    self:StartIntervalThink(0.1)
    self:SetDuration(self.duration + 0.1, true)
end

function modifier_item_magem_onhit:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return end
    if not self:IsMagemActive() then return end

    -- apply the extra onhit effects
    self:__DoProc(keys)

    -- adjust damage for buildings
    local damage = self:__ProcDamage()
    if keys.target:IsBuilding() then damage = damage * 0.5 end        

    -- apply damage and visuals
    local damage_done = ApplyDamage({
        victim = keys.target,
        attacker = self:GetParent(),
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    })
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, keys.target, damage_done, nil)
    EmitSoundOn("DOTA_Item.Nullifier.Slow", keys.target)

    -- remove duration tracker and update
    self.duration = 0
    self:OnIntervalThink()
end

function modifier_item_magem_onhit:UpdateTooltipDamage()
    self:SetHasCustomTransmitterData(true)
    self:SendBuffRefreshToClients()
end

function modifier_item_magem_onhit:OnTooltip() return self.proc_damage end

--====================================================================================================================

modifier_item_magem_onhit_cooldown = class({})
function modifier_item_magem_onhit_cooldown:IsHidden() return false end
function modifier_item_magem_onhit_cooldown:IsDebuff() return true end
function modifier_item_magem_onhit_cooldown:IsPurgable() return false end
function modifier_item_magem_onhit_cooldown:GetTexture() return "item_magem" end
function modifier_item_magem_onhit_cooldown:GetPriority() return MODIFIER_PRIORITY_HIGH end