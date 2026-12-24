item_coven_mordiggian = class({})
LinkLuaModifier("modifier_item_coven_mordiggian", "items/item_coven_mordiggian", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_coven_mordiggian_passive", "items/item_coven_mordiggian", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_coven_mordiggian_active", "items/item_coven_mordiggian", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_coven_mordiggian_tracker", "items/item_coven_mordiggian", LUA_MODIFIER_MOTION_NONE)
function item_coven_mordiggian:GetIntrinsicModifierName() return "modifier_item_coven_mordiggian" end

function item_coven_mordiggian:ResetToggleOnRespawn() return true end

function item_coven_mordiggian:GetAbilityTextureName()
    if self:GetToggleState() then return "coven_mordiggian_active"
    else return "coven_mordiggian" end
end

function item_coven_mordiggian:OnToggle() 
    if IsServer() then
        local caster = self:GetCaster()

        if not self:GetToggleState() then
            if caster:HasModifier("modifier_item_coven_mordiggian_active") then
                caster:RemoveModifierByName("modifier_item_coven_mordiggian_active")
                EmitSoundOn("DOTA_Item.Armlet.DeActivate", caster)
            end
        else
            caster:AddNewModifier(
                caster, 
                self, 
                "modifier_item_coven_mordiggian_active", 
                {}
            )
            EmitSoundOn("DOTA_Item.Armlet.Activate", caster)
        end
    end
end

--====================================================================================================================

modifier_item_coven_mordiggian = class({})
function modifier_item_coven_mordiggian:IsHidden() return true end
function modifier_item_coven_mordiggian:IsPermanent() return true end

function modifier_item_coven_mordiggian:OnCreated()
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.armour = ability:GetSpecialValueFor("armour")
    self.health_regen = ability:GetSpecialValueFor("health_regen")
    self.movespeed = ability:GetSpecialValueFor("movespeed")

    if IsServer() then
        self.mod = self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_item_coven_mordiggian_passive", {})
    end
end
function modifier_item_coven_mordiggian:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_coven_mordiggian:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
    }
end

function modifier_item_coven_mordiggian:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_coven_mordiggian:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_item_coven_mordiggian:GetModifierPhysicalArmorBonus() return self.armour end
function modifier_item_coven_mordiggian:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_coven_mordiggian:GetModifierMoveSpeedBonus_Constant() return self.movespeed end

--====================================================================================================================

modifier_item_coven_mordiggian_passive = class({})
function modifier_item_coven_mordiggian_passive:IsHidden() return true end
function modifier_item_coven_mordiggian_passive:IsPermanent() return true end

function modifier_item_coven_mordiggian_passive:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.lifesteal = ability:GetSpecialValueFor("lifesteal")/100
    self.perc_lifesteal = ability:GetSpecialValueFor("perc_lifesteal")/100
    self.creep_lifesteal = ability:GetSpecialValueFor("creep_lifesteal")/100
end

function modifier_item_coven_mordiggian_passive:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_DEATH
    }
end

function modifier_item_coven_mordiggian_passive:OnDeath(keys) 
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.unit:IsBuilding() then return end

    local heal = keys.unit:GetMaxHealth() * self.perc_lifesteal
    if not keys.unit:IsConsideredHero() then heal = heal * (1- self.creep_lifesteal/100) end
    self:HealFor(heal)
end

function modifier_item_coven_mordiggian_passive:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.unit:IsBuilding() then return end
    if keys.damage_type ~= DAMAGE_TYPE_PHYSICAL then return end

    local heal = keys.damage * self.lifesteal
    if not keys.unit:IsConsideredHero() then heal = heal * (1- self.creep_lifesteal/100) end
    self:HealFor(heal)
end

function modifier_item_coven_mordiggian_passive:HealFor(amount)
    local parent = self:GetParent()
    parent:Heal( amount, parent )
    SendOverheadEventMessage(
        nil,
        OVERHEAD_ALERT_HEAL, 
        parent, 
        amount,
        parent:GetPlayerOwner()
    )
    local heal_fx =  ParticleManager:CreateParticle( 
        "particles/generic_gameplay/generic_lifesteal.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        parent 
    )
    ParticleManager:ReleaseParticleIndex(heal_fx)
end


--====================================================================================================================

modifier_item_coven_mordiggian_active = class({})
function modifier_item_coven_mordiggian_active:GetTexture() return "item_coven_mordiggian_active" end
function modifier_item_coven_mordiggian_active:IsPermanent() return true end
function modifier_item_coven_mordiggian_active:RemoveOnDeath() return true end
function modifier_item_coven_mordiggian_active:GetEffectName() return "particles/coven_mordiggian.vpcf" end
function modifier_item_coven_mordiggian_active:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_coven_mordiggian_active:OnCreated()
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("active_damage")
    self.attack_speed = ability:GetSpecialValueFor("active_attack_speed")
    self.slow_res = ability:GetSpecialValueFor("active_slow_res")

    local str_gain_time = 0.6
    self.total_str = ability:GetSpecialValueFor("active_str")
    self.str_tick = self.total_str / (str_gain_time/0.1)
    self.str = 0
    self:StartIntervalThink(0.1)

    self.tracker_s = "modifier_item_coven_mordiggian_tracker"

    if not IsServer() then return end

    self.tracker = self:GetParent():AddNewModifier( self:GetParent(), ability, self.tracker_s, {} )

    local drain_rate = 0.11
    self.health_drain = ability:GetSpecialValueFor("active_drain")
    self.drain_timer = Timers:CreateTimer(drain_rate, function()
        if self:GetParent():IsInvulnerable() then return drain_rate end

        local m_hp = self:GetParent():GetMaxHealth()
        local hp_reduce = (m_hp * self.health_drain/100) * drain_rate
        self:GetParent():SetHealth( math.max(1, self:GetParent():GetHealth() - hp_reduce) )

        return drain_rate
    end)
end

function modifier_item_coven_mordiggian_active:OnIntervalThink()
    self.str = math.min(self.total_str, self.str + self.str_tick)
    if IsServer() then self:GetParent():CalculateStatBonus(true) end
    if self.str == self.total_str then self:StartIntervalThink(-1) end
end

function modifier_item_coven_mordiggian_active:OnDestroy()
    if not IsServer() then return end
    Timers:RemoveTimer(self.drain_timer)
    if self.tracker then self.tracker:Destroy() end
end

function modifier_item_coven_mordiggian_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_SLOW_RESISTANCE
    }
end

function modifier_item_coven_mordiggian_active:GetModifierPreAttack_BonusDamage() return self:IStat(self.damage) end
function modifier_item_coven_mordiggian_active:GetModifierAttackSpeedBonus_Constant() return self:IStat(self.attack_speed) end
function modifier_item_coven_mordiggian_active:GetModifierBonusStats_Strength() return self:IStat(self.str) end
function modifier_item_coven_mordiggian_active:GetModifierSlowResistance() return self:IStat(self.slow_res) end
function modifier_item_coven_mordiggian_active:IStat(stat)
    return math.ceil(stat * self:GetParent():GetModifierStackCount(self.tracker_s, self:GetParent())/100)
end

--====================================================================================================================

modifier_item_coven_mordiggian_tracker = class({})
function modifier_item_coven_mordiggian_tracker:IsHidden() return true end
function modifier_item_coven_mordiggian_tracker:IsPermanent() return true end

function modifier_item_coven_mordiggian_tracker:OnCreated()
    self:SetStackCount(100)
    if not IsServer() then return end

    local ability = self:GetAbility()
    self.increase = 100 + ability:GetSpecialValueFor("increase")
    self.hero_increase = 100 + ability:GetSpecialValueFor("hero_increase")
    self.increase_duration = ability:GetSpecialValueFor("increase_duration")

    self.target_stacks = 100
    self.tracked_units = {}
    self.particle = nil
    self:StartIntervalThink(0.1)

    self.timer = Timers:CreateTimer(0.1, function()
        local stack_tick = math.ceil((self.target_stacks - self:GetStackCount()) / 10)
        self:SetStackCount(math.min( self:GetStackCount() + stack_tick, self.target_stacks ))
        if stack_tick ~= 0 then self:GetParent():CalculateStatBonus(true) end
        return 0.1
    end)
end

function modifier_item_coven_mordiggian_tracker:OnDestroy()
    if IsServer() then
        Timers:RemoveTimer(self.timer) 
        if self.particle ~= nil then ParticleManager:DestroyParticle(self.particle, false) end 
    end
end

function modifier_item_coven_mordiggian_tracker:OnIntervalThink()
    if #self.tracked_units > 0 then
        local hero = false
        for i,info in ipairs(self.tracked_units) do
            local n_time = info.time - 0.1
            --print(i, info.unit:GetUnitName(), info.time)
            if n_time <= 0 then
                table.remove(self.tracked_units, i)
            else
                if info.unit:IsRealHero() then hero = true end
                self.tracked_units[i].time = n_time
            end
        end

        if hero then self.target_stacks = self.hero_increase else self.target_stacks = self.increase end
        
        if self.particle == nil then
            self.particle = ParticleManager:CreateParticle(
                "particles/coven_mordiggian_overhead.vpcf", 
                PATTACH_CENTER_FOLLOW, 
                self:GetParent()
            )
        end
    
    else
        if self.target_stacks ~= 100 then self.target_stacks = 100 end

        if self.particle ~= nil then
            ParticleManager:DestroyParticle(self.particle, false)
            self.particle = nil
        end
    end
end

function modifier_item_coven_mordiggian_tracker:DeclareFunctions() return {MODIFIER_EVENT_ON_DEATH} end

function modifier_item_coven_mordiggian_tracker:OnDeath(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end

    table.insert(self.tracked_units, {unit = keys.unit, time = self.increase_duration})
    if #self.tracked_units < 2 then 
        self:GetParent():EmitSoundParams("DOTA_Item.MaskOfMadness.Activate", 0.3, 0.2, 0) 
    end    
end