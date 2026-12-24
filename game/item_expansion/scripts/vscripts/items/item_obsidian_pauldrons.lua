item_obsidian_pauldrons = class({})
LinkLuaModifier("modifier_item_obsidian_pauldrons", "items/item_obsidian_pauldrons", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_obsidian_pauldrons_active", "items/item_obsidian_pauldrons", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_obsidian_pauldrons_slow", "items/item_obsidian_pauldrons", LUA_MODIFIER_MOTION_NONE)
function item_obsidian_pauldrons:GetIntrinsicModifierName() return "modifier_item_obsidian_pauldrons" end

function item_obsidian_pauldrons:GetAOERadius() return self:GetSpecialValueFor("damage_radius") end

function item_obsidian_pauldrons:OnSpellStart()
    self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_item_obsidian_pauldrons_active",
        {duration = self:GetSpecialValueFor("speed_duration")}
    )
    
    EmitSoundOn("DOTA_Item.RepairKit.Target", self:GetParent())
end

--====================================================================================================================

modifier_item_obsidian_pauldrons = class({})
function modifier_item_obsidian_pauldrons:IsHidden() return true end
function modifier_item_obsidian_pauldrons:IsPermanent() return true end
function modifier_item_obsidian_pauldrons:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_obsidian_pauldrons:OnCreated()
    self.str = self:GetAbility():GetSpecialValueFor("str")
    self.armour = self:GetAbility():GetSpecialValueFor("armour")
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
end

function modifier_item_obsidian_pauldrons:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
    }
end

function modifier_item_obsidian_pauldrons:GetModifierBonusStats_Strength() return self.str end
function modifier_item_obsidian_pauldrons:GetModifierPhysicalArmorBonus() return self.armour end
function modifier_item_obsidian_pauldrons:GetModifierMoveSpeedBonus_Constant() return self.movespeed end

--====================================================================================================================

modifier_item_obsidian_pauldrons_active = class({})
function modifier_item_obsidian_pauldrons_active:IsHidden() return false end
function modifier_item_obsidian_pauldrons_active:IsPurgable() return true end
function modifier_item_obsidian_pauldrons_active:GetTexture() return "item_obsidian_pauldrons" end
function modifier_item_obsidian_pauldrons_active:GetEffectName() 
    return "particles/units/heroes/hero_primal_beast/primal_beast_onslaught_charge_trails.vpcf" 
end
function modifier_item_obsidian_pauldrons_active:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_obsidian_pauldrons_active:OnCreated()
    local ability = self:GetAbility()
    self.time_till_max = ability:GetSpecialValueFor("time_till_max")/100 * ability:GetSpecialValueFor("speed_duration")
    self.ticks = math.floor(self.time_till_max / ability:GetSpecialValueFor("tick_rate"))

    self.base_damage = ability:GetSpecialValueFor("base_damage")
    self.damage_conversion = ability:GetSpecialValueFor("damage_conversion")/100

    self.base_ms = ability:GetSpecialValueFor("initial_active_ms")
    self.target_ms = ability:GetSpecialValueFor("max_active_ms")
    self.ms_per_tick = (self.base_ms + self.target_ms) / self.ticks
    self.current_ms = self.base_ms

    self.turnrate = ability:GetSpecialValueFor("turnrate")
    self.damage_radius = ability:GetSpecialValueFor("damage_radius")
    self.collision_radius = ability:GetSpecialValueFor("collision_radius")
    self.collision = false

    if IsServer() then 
        self.disarm = self:GetParent():AddNewModifier(self:GetCaster(), ability, "modifier_disarmed", {})
    end
    
    self:StartIntervalThink(ability:GetSpecialValueFor("tick_rate"))
end

function modifier_item_obsidian_pauldrons_active:OnDestroy()
    if IsServer() then
        local parent = self:GetParent()
        StopSoundOn("DOTA_Item.RepairKit.Target", parent)
        if self.disarm and not self.disarm:IsNull() then self.disarm:Destroy() end

        if self.collision then
            EmitSoundOnLocationWithCaster(parent:GetAbsOrigin(), "Hero_PrimalBeast.RockThrow.Impact", parent)
            local effect = ParticleManager:CreateParticle( 
                "particles/units/heroes/hero_primal_beast/primal_beast_rock_throw_impact_dust.vpcf", 
                PATTACH_WORLDORIGIN, 
                nil 
            )
            ParticleManager:SetParticleControl(effect, 3, parent:GetAbsOrigin())
            ParticleManager:ReleaseParticleIndex(effect)
        end
    end
end

function modifier_item_obsidian_pauldrons_active:OnIntervalThink()
    if self:GetRemainingTime() >= ( self:GetDuration() - self.time_till_max ) then 
        self.current_ms = math.min(self.target_ms, self.current_ms + self.ms_per_tick)
    end

    if IsServer() then
        GridNav:DestroyTreesAroundPoint(self:GetParent():GetAbsOrigin(), self.collision_radius, true)
    end
end

function modifier_item_obsidian_pauldrons_active:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        --MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE
    }
end

function modifier_item_obsidian_pauldrons_active:GetModifierMoveSpeedBonus_Percentage()
    if IsServer() then
        if self.checking_speed then return self.current_ms end

        local detect = FindUnitsInRadius(
            self:GetParent():GetTeam(), 
            self:GetParent():GetAbsOrigin(), 
            nil, 
            self.collision_radius, 
            DOTA_UNIT_TARGET_TEAM_ENEMY, 
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BUILDING, --DOTA_UNIT_TARGET_CREEP
            DOTA_UNIT_TARGET_FLAG_NONE, 
            FIND_CLOSEST, 
            false
        )

        if detect[1] then self:Collide( detect[1] ) end
    end

    return self.current_ms 
end
function modifier_item_obsidian_pauldrons_active:GetModifierIgnoreMovespeedLimit() return 1 end
--function modifier_item_obsidian_pauldrons_active:GetModifierTurnRate_Percentage() return -self.turnrate end

function modifier_item_obsidian_pauldrons_active:Collide(unit)
    local parent = self:GetParent()
    local ability = self:GetAbility()

    local units = FindUnitsInRadius(
        parent:GetTeam(), 
        parent:GetAbsOrigin(), 
        nil, 
        ability:GetSpecialValueFor("damage_radius"), 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP + DOTA_UNIT_TARGET_BUILDING, 
        DOTA_UNIT_TARGET_FLAG_NONE, 
        FIND_ANY_ORDER, 
        false
    )

    self.checking_speed = true
    local damage = self.base_damage + (parent:GetIdealSpeed() * self.damage_conversion)

    local dmg_table = {
        victim = "",
        attacker = parent,
        damage = damage,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = ability
    }

    for _,unit in ipairs(units) do
        if not unit:IsMagicImmune() then
            local mod = unit:AddNewModifier(
                parent, 
                ability, 
                "modifier_item_obsidian_pauldrons_slow", 
                {duration = ability:GetSpecialValueFor("slow_duration")}
            )

            dmg_table.victim = unit
            ApplyDamage(dmg_table)

            local effect = ParticleManager:CreateParticle( 
                "particles/units/heroes/hero_primal_beast/primal_beast_rock_throw_impact_rock_debris.vpcf", 
                PATTACH_WORLDORIGIN, 
                nil 
            )
            ParticleManager:SetParticleControl(effect, 3, unit:GetAbsOrigin())
        end
    end

    self.collision = true
    self:Destroy() 
end

--====================================================================================================================

modifier_item_obsidian_pauldrons_slow = class({})
function modifier_item_obsidian_pauldrons_slow:IsHidden() return false end
function modifier_item_obsidian_pauldrons_slow:IsPurgable() return true end
function modifier_item_obsidian_pauldrons_slow:IsDebuff() return true end
function modifier_item_obsidian_pauldrons_slow:GetTexture() return "item_obsidian_pauldrons" end

function modifier_item_obsidian_pauldrons_slow:OnCreated() self.slow = self:GetAbility():GetSpecialValueFor("slow") end
function modifier_item_obsidian_pauldrons_slow:DeclareFunctions() return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE} end
function modifier_item_obsidian_pauldrons_slow:GetModifierMoveSpeedBonus_Percentage() return -self.slow end