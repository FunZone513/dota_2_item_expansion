item_trappers_gear = class({})
LinkLuaModifier("modifier_item_trappers_gear", "items/item_trappers_gear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_trappers_gear_trap", "items/item_trappers_gear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_trappers_gear_debuff", "items/item_trappers_gear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_revealed", "internal/modifiers", LUA_MODIFIER_MOTION_NONE)
function item_trappers_gear:GetIntrinsicModifierName() return "modifier_item_trappers_gear" end

function item_trappers_gear:GetAOERadius() return self:GetSpecialValueFor("radius") end

function item_trappers_gear:OnAbilityPhaseStart()
    if not IsServer() then return end
    EmitSoundOnLocationForAllies(self:GetCursorPosition(), "item_foragers_kit.harvest", self:GetCaster()) 
end

function item_trappers_gear:OnSpellStart()
    local target = self:GetCursorTarget()
    if not target then return end

    local pos = target:GetAbsOrigin()
    local trap = CreateUnitByName(
        "npc_dota_trappers_gear_trap", 
        pos,
        false, 
        self:GetCaster(), 
        self:GetCaster(), 
        self:GetCaster():GetTeamNumber()
    )
    local mod = trap:AddNewModifier(self:GetCaster(), self, "modifier_item_trappers_gear_trap", {})
    mod.__tree = target
    trap:AddNewModifier(self:GetCaster(), self, "modifier_kill", {duration = self:GetSpecialValueFor("duration")})
end

--====================================================================================================================

modifier_item_trappers_gear = class({})
function modifier_item_trappers_gear:IsHidden() return true end
--function modifier_item_trappers_gear:GetTexture() return "item_trappers_gear" end
function modifier_item_trappers_gear:IsPermanent() return true end
function modifier_item_trappers_gear:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_trappers_gear:OnCreated()
    self.stats = self:GetAbility():GetSpecialValueFor("all_stats")
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("mana_regen")
end

function modifier_item_trappers_gear:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_item_trappers_gear:GetModifierBonusStats_Strength() return self.stats end
function modifier_item_trappers_gear:GetModifierBonusStats_Agility() return self.stats end
function modifier_item_trappers_gear:GetModifierBonusStats_Intellect() return self.stats end
function modifier_item_trappers_gear:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_trappers_gear:GetModifierConstantManaRegen() return self.mana_regen end

--====================================================================================================================

modifier_item_trappers_gear_trap = class({})
function modifier_item_trappers_gear_trap:IsHidden() return true end
function modifier_item_trappers_gear_trap:IsPermanent() return true end
function modifier_item_trappers_gear_trap:RemoveOnDeath() return true end

function modifier_item_trappers_gear_trap:CheckState()
    return {
        --[MODIFIER_STATE_ATTACK_IMMUNE] = not self.revealed,
        [MODIFIER_STATE_NO_HEALTH_BAR_FOR_ENEMIES] = not self.revealed,
        [MODIFIER_STATE_INVISIBLE] = not self.revealed,
        [MODIFIER_STATE_TRUESIGHT_IMMUNE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_SPECIALLY_DENIABLE] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_IGNORING_MOVE_AND_ATTACK_ORDERS] = true,
        --[MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true,
        [MODIFIER_STATE_NEUTRALS_DONT_ATTACK ] = true,
    }
end

function modifier_item_trappers_gear_trap:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()

    parent:SetBlockCreepSpawn(false)
    parent:SetDayTimeVisionRange(ability:GetSpecialValueFor("reveal_radius"))
    parent:SetNightTimeVisionRange(ability:GetSpecialValueFor("reveal_radius"))
    parent:SetForwardVector( -self:GetCaster():GetForwardVector() )

    self.root_duration = ability:GetSpecialValueFor("root")
    self.reveal_duration = ability:GetSpecialValueFor("reveal_duration")
    self.trigger_radius = ability:GetSpecialValueFor("radius")
    self.reveal_radius = ability:GetSpecialValueFor("reveal_radius")

    self.pos = self:GetParent():GetAbsOrigin()
    self.revealed = false
    self:StartIntervalThink(0.15)

    -- one for each team so its coloured
    local radiant_vfx = ParticleManager:CreateParticleForTeam(
        "particles/trappers_gear_trap.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent(), 
        DOTA_TEAM_GOODGUYS
    )
    local dire_vfx = ParticleManager:CreateParticleForTeam(
        "particles/trappers_gear_trap.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent(), 
        DOTA_TEAM_BADGUYS
    )
    ParticleManager:SetParticleShouldCheckFoW(radiant_vfx, true)
    ParticleManager:SetParticleShouldCheckFoW(dire_vfx, true)
    ParticleManager:SetParticleControl(radiant_vfx, 2, Vector(self.trigger_radius, 0, 0))
    ParticleManager:SetParticleControl(dire_vfx, 2, Vector(self.trigger_radius, 0, 0))

    -- change the colour hue by a magic number to shift from green to red :shrug:
    if parent:GetTeam() == DOTA_TEAM_GOODGUYS then
        ParticleManager:SetParticleControl(dire_vfx, 1, Vector(270, 0, 0))
    else ParticleManager:SetParticleControl(radiant_vfx, 1, Vector(270, 0, 0)) end
    
    self:AddParticle(radiant_vfx, true, false, 0, false, false)
    self:AddParticle(dire_vfx, true, false, 0, false, false)
    ParticleManager:ReleaseParticleIndex(radiant_vfx)
    ParticleManager:ReleaseParticleIndex(dire_vfx)
end

function modifier_item_trappers_gear_trap:OnDestroy() self:RemoveTrap() end

function modifier_item_trappers_gear_trap:OnIntervalThink()
    -- check if the parent or tree exists
    if not self:GetParent():IsAlive() then return self:RemoveTrap() end
    local destroy = true
    for _,tree in ipairs(GridNav:GetAllTreesAroundPoint(self.pos, 30, false)) do
        if tree == self.__tree then 
            destroy = false
            break
        end
    end
    if destroy then return self:RemoveTrap() end
    
    -- check if someone is nearby
    local enemies = FindUnitsInRadius(
        self:GetCaster():GetTeamNumber(), 
        self.pos, 
        nil, 
        math.max(self.trigger_radius, self.reveal_radius), -- in case trigger is bigger than reveal radius
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 
        DOTA_UNIT_TARGET_FLAG_NONE, 
        FIND_CLOSEST, 
        false
    )

    if enemies[1] == nil then 
        if self.revealed then 
            self.revealed = false
            if self:GetParent():HasModifier("modifier_generic_revealed") then
                self:GetParent():FindModifierByName("modifier_generic_revealed"):Destroy()
            end
        end
        return
    end

    local distance = (enemies[1]:GetAbsOrigin() - self.pos):Length2D()
    if distance < self.trigger_radius then return self:TriggerTrap(enemies) end
    if distance <= self.reveal_radius then 
        self.revealed = true 
        if not self:GetParent():HasModifier("modifier_generic_revealed") then 
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetParent(), "modifier_generic_revealed", {})
        end
    end
end

function modifier_item_trappers_gear_trap:TriggerTrap(enemies)
    for _,enemy in ipairs(enemies) do
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_trappers_gear_debuff", {duration = self.reveal_duration})
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_rooted", {duration = self.root_duration})
        EmitSoundOn("Hero_Hoodwink.Bushwhack.Target", enemy)
    end

    self:RemoveTrap()
end

function modifier_item_trappers_gear_trap:RemoveTrap()
    if not IsServer() then return end
    if not self:GetParent():IsNull() then UTIL_Remove(self:GetParent()) end
    GridNav:DestroyTreesAroundPoint(self.pos, 30, false)
end


function modifier_item_trappers_gear_trap:DeclareFunctions() 
    return {MODIFIER_PROPERTY_HEALTHBAR_PIPS, MODIFIER_PROPERTY_VISUAL_Z_DELTA} 
end
function modifier_item_trappers_gear_trap:GetModifierHealthBarPips() return 1 end
function modifier_item_trappers_gear_trap:GetVisualZDelta() return 10 end

--====================================================================================================================

modifier_item_trappers_gear_debuff = class({})
function modifier_item_trappers_gear_debuff:IsDebuff() return true end
function modifier_item_trappers_gear_debuff:IsPurgable() return true end
function modifier_item_trappers_gear_debuff:GetTexture() return "item_clumsy_net" end

function modifier_item_trappers_gear_debuff:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow_perc")
    self.root = self:GetAbility():GetSpecialValueFor("root")

    if not IsServer() then return end
    local tick_rate = self:GetAbility():GetSpecialValueFor("tick_rate")
    local duration = self:GetAbility():GetSpecialValueFor("reveal_duration")

    self.dmg_table = {
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = (self:GetAbility():GetSpecialValueFor("damage") * tick_rate) / duration,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    }

    self:OnIntervalThink()
    self:StartIntervalThink(tick_rate)
end

function modifier_item_trappers_gear_debuff:OnIntervalThink() ApplyDamage(self.dmg_table) end

function modifier_item_trappers_gear_debuff:DeclareFunctions() 
    return {MODIFIER_PROPERTY_PROVIDES_FOW_POSITION, MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE} 
end
function modifier_item_trappers_gear_debuff:GetModifierProvidesFOWVision() return 1 end
function modifier_item_trappers_gear_debuff:GetModifierMoveSpeedBonus_Percentage()
    if self:GetElapsedTime() <= self.root then 
        return -self.slow
    else 
        -- decay over time after root ends
        return -self.slow * ((self:GetRemainingTime() + self.root)/self:GetDuration())
    end
end