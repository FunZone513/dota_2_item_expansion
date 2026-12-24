item_magem = class({})
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_magem:GetIntrinsicModifierName() return "modifier_item_magem_onhit" end

--====================================================================================================================

--* Magem (Resonance) items all have the same type of functionality, so they all use this modifier as the basis of the proc attack
--* That means this modifier is like a mini lib for resonance procs
--! Magem items use the item's secondary charges for the onhit processing, so secondary charges can't be used elsewhere

--* Functions to overwrite

-- How much damage the magem proc does
--? buff:GetMagemDamage() -> float [S/C]

-- Process any bonus effect to happen when the attack lands (eg; giving a modifier on proc)
--? buff:ProcMagemOnhitEffect( event ) -> nil [S]

-- Handles the cooldown of the magem passive, defaults to the normal item cooldown.
--? buff:HandleCooldown( mod ) -> nil [S]


--* Assumed KVs

-- How much damage the proc will do, if the GetMagemDamage() function is overwritten then this isn't required
--> "magem_damage"

-- How long the magem proc will be available for after cast, defaults to 10 seconds if unset
--> "magem_duration"

modifier_item_magem_onhit = class({})
function modifier_item_magem_onhit:IsHidden() return not self:IsMagemActive() end
function modifier_item_magem_onhit:IsPurgable() return false end
function modifier_item_magem_onhit:IsPermanent() return true end
function modifier_item_magem_onhit:DestroyOnExpire() return false end
function modifier_item_magem_onhit:GetTexture() return "item_magem" end
function modifier_item_magem_onhit:OnRemoved() if IsServer() then self:UpdateSource(self:GetAbility()) end end

function modifier_item_magem_onhit:GetMagemDamage() return self:GetAbility():GetSpecialValueFor("magem_damage") end
function modifier_item_magem_onhit:ProcMagemOnhitEffect( keys ) end
function modifier_item_magem_onhit:HandleCooldown() self:GetAbility():UseResources(false, false, false, true) end

function modifier_item_magem_onhit:IsMagemActive() return self:GetAbility():GetSecondaryCharges() == 1 end
function modifier_item_magem_onhit:UpdateSource( old_source )
    
    -- commented out items don't use this modifier even if they're resonance items
    local magem_items = {
        item_magem = true,
        item_ruby = true,
        item_corrupted_jewel = true,
        item_deft_jade = true,
        item_warden_eye = true,
        --item_wrath_ruin = true,
        item_plight_bringer = true,
        --item_magical_effuser = true,
        item_recurve_bow = true,
        --item_hazer = true,
        item_mimic_star = true,
    }

    -- 0-5 are normal inventory slots, we don't care about backpack, neutral, or stash items
    for i=0, 5, 1 do
        local item = self:GetParent():GetItemInSlot(i)
        if item ~= nil then
            if magem_items[ item:GetAbilityName() ] and not slot == old_source then
                Timers:CreateTimer(function(self) 
                    self:GetParent():AddNewModifier(
                        self:GetParent(), 
                        self:GetAbility(),
                        "modifier_item_magem_onhit", 
                        {}
                    )
                end)
                break
            end
        end
    end

    self:Destroy()
end

function modifier_item_magem_onhit:OnIntervalThink()
    self.duration = self.duration - 0.1
    self:UpdateTooltipDamage()

    if self.duration <= 0 then
        self:GetAbility():SetSecondaryCharges(0)
        self:SetDuration(-1, true)
        self:StartIntervalThink(-1)
    end
end

function modifier_item_magem_onhit:AddCustomTransmitterData() return {dmg = self:GetMagemDamage()} end
function modifier_item_magem_onhit:HandleCustomTransmitterData(data) self.proc_damage = data.dmg end

function modifier_item_magem_onhit:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_TOOLTIP,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    }
end

function modifier_item_magem_onhit:OnAbilityFullyCast(keys)
    if not IsServer() then return end
    if keys.unit ~= self:GetParent() then return end
    if keys.ability:IsItem() or keys.ability:IsToggle() then return end
    if self:IsMagemActive() or not self:GetAbility():IsCooldownReady() then return end

    self:GetAbility():SetSecondaryCharges(1) -- proc is primed

    self.duration = self:GetAbility():GetSpecialValueFor("magem_duration")
    if not self.duration or self.duration <= 0 then self.duration = 10 end
    self:StartIntervalThink(0.1)
    self:SetDuration(self.duration + 0.1, true)
end

function modifier_item_magem_onhit:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return end
    if not self:IsMagemActive() then return end
    
    self:ProcMagemOnhitEffect( keys )

    local damage = self:GetMagemDamage()
    if keys.target:IsBuilding() then damage = damage * 0.5 end        

    local damage_done = ApplyDamage({
        victim = keys.target,
        attacker = self:GetParent(),
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    })

    SendOverheadEventMessage(
        nil,
        OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, 
        keys.target, 
        damage_done,
        nil
    )
    EmitSoundOn("DOTA_Item.Nullifier.Slow", keys.target)

    self.duration = 0
    self:OnIntervalThink()
    self:HandleCooldown()
end

function modifier_item_magem_onhit:UpdateTooltipDamage()
    self:SetHasCustomTransmitterData(true)
    self:SendBuffRefreshToClients()
end

function modifier_item_magem_onhit:OnTooltip() return self.proc_damage end