item_fae_cage = class({})
LinkLuaModifier("modifier_item_fae_cage", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_pet", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)

-- DOTA IS SUPER FUCKING CRINGE, NOT LETTING ME DO LOGIC IN THE MODIFIER FUNCTION DECLARATION
LinkLuaModifier("modifier_item_fae_cage_health_regen", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_mana_regen", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_str", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_agi", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_int", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_movespeed", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_damage", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_armour", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_fae_cage_magic_res", "items/item_fae_cage", LUA_MODIFIER_MOTION_NONE)

function item_fae_cage:GetIntrinsicModifierName() return "modifier_item_fae_cage" end

function item_fae_cage:Spawn()
    self.pet_list = {
        --{ model, scale, buff }
        {
            model = "models/props_gameplay/frog.vmdl",
            scale = 0.6,
            buff = "health_regen",
            zDelta = 0,
            sound = "soundboard.frog"
        },
        {
            model = "models/props_gameplay/cold_frog.vmdl",
            scale = 0.7,
            buff = "mana_regen",
            zDelta = 0,
            sound = "soundboard.frog"
        },
        {
            model = "models/props_gameplay/rat_balloon.vmdl",
            scale = 0.8,
            buff = "damage",
            zDelta = 80,
            sound = "SeasonalConsumable.Balloon.Spawn"
        },
        {
            model = "models/props_gameplay/dummy/dummy.vmdl",
            scale = 2.2,
            buff = "armour",
            zDelta = 0,
            sound = "BodyImpact_Common.Medium"
        }
    }
end

--[[ 
        {
            model = "models/props_gameplay/pig.vmdl",
            scale = 0.6,
            buff = "str",
            zDelta = 0,
            sound = "soundboard.new_year_pig"
        },
        {
            model = "models/props_gameplay/chicken.vmdl",
            scale = 0.7,
            buff = "agi",
            zDelta = 0,
            sound = "soundboard.chicken"
        },
        {
            model = "models/props_gameplay/roquelaire/roquelaire.vmdl",
            scale = 0.8,
            buff = "int",
            zDelta = 90,
            sound = "Hero_Beastmaster.Hawk.Reveal"
        },
        {
            model = "models/props_gameplay/soccer_ball.vmdl",
            scale = 1.5,
            buff = "movespeed",
            zDelta = 0,
            sound = "SeasonalConsumable.TI9.Balloon.Spawn"
        }, 
        {
            model = "maps/reef_assets/characters/darkreef_ambient_dire/darkreef_jelly_large.vmdl",
            scale = 0.8,
            buff = "magic_res",
            zDelta = 0,
            sound = "Hero_Puck.Waning_Rift"
        }
    ]]

function item_fae_cage:GetAOERadius() return self:GetSpecialValueFor("aura_radius") end

function item_fae_cage:OnSpellStart()
    if self.pet_type ~= nil then
        local old_pet = self.pet_type
        local get_new_pet = function() return self.pet_list[RandomInt(1, #self.pet_list)] end
        while self.pet_type == old_pet do
            self.pet_type = get_new_pet()
        end
    else self.pet_type = self.pet_list[RandomInt(1, #self.pet_list)] end

    if not IsServer() then return end
    if self.current_pet ~= nil then self.current_pet:FindModifierByName("modifier_item_fae_cage_pet"):Destroy() end

    local caster = self:GetCaster()
    local spawn_pos = caster:GetAbsOrigin() + (RandomVector(1) * RandomInt(300, 500))

    self.current_pet = CreateUnitByName(
        "npc_dota_fae_creature", 
        spawn_pos, 
        true, 
        caster, 
        caster:GetPlayerOwner(), 
        caster:GetTeam()
    )
    self.current_pet:SetBlockCreepSpawn(false)

    self.current_pet:AddNewModifier(
        caster,
        self,
        "modifier_item_fae_cage_pet",
        {duration = self:GetSpecialValueFor("duration")}
    )
end

--====================================================================================================================

modifier_item_fae_cage = class({})
function modifier_item_fae_cage:IsHidden() return true end
function modifier_item_fae_cage:IsPermanent() return true end
function modifier_item_fae_cage:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage:OnCreated() 
    self.stats = self:GetAbility():GetSpecialValueFor("all_stats") 
end
function modifier_item_fae_cage:DeclareFunctions()
	return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS
	}
end
function modifier_item_fae_cage:GetModifierBonusStats_Intellect() return self.stats end
function modifier_item_fae_cage:GetModifierBonusStats_Agility() return self.stats end
function modifier_item_fae_cage:GetModifierBonusStats_Strength() return self.stats end

--====================================================================================================================

modifier_item_fae_cage_pet = class({})
function modifier_item_fae_cage_pet:IsPurgable() return false end

function modifier_item_fae_cage_pet:IsAura() return true end
function modifier_item_fae_cage_pet:GetModifierAura() 
    if IsServer() then 
        return "modifier_item_fae_cage_" .. self.penis 
    else return "" end
end
function modifier_item_fae_cage_pet:GetAuraRadius() 
    if self:GetAbility() ~= nil then return self:GetAbility():GetSpecialValueFor("aura_radius") else return 0 end
end
function modifier_item_fae_cage_pet:GetAuraDuration() return 0.2 end
function modifier_item_fae_cage_pet:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_fae_cage_pet:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end -- + DOTA_UNIT_TARGET_CREEP
function modifier_item_fae_cage_pet:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS end
function modifier_item_fae_cage_pet:GetAuraEntityReject(unit)
    if unit:HasModifier("modifier_monkey_king_fur_army_soldier_hidden") then 
        return true
    else return false end
end

if IsServer() then 
    function modifier_item_fae_cage_pet:OnCreated()
        self.penis = self:GetAbility().pet_type.buff
        self:SetStackCount( self:GetAbility().pet_type.zDelta )

        self.parent = self:GetParent()
        self.parent:SetModelScale(self:GetAbility().pet_type.scale)

        self.c_state = "follow"
        self.desired_range = 250
        self.follow_range = 360
        self.teleport_range = 900
        self.face_to_difference = 150
        self.master = self:GetCaster()
        self.old_master_pos = self.master:GetAbsOrigin()

        self.c_pos = self.parent:GetAbsOrigin()
        self.follow_update = 0.1
        self.idle_update = 0.3

        self:StartIntervalThink(self.follow_update)

        EmitSoundOnLocationForAllies(self.c_pos, "SeasonalConsumable.TI9.Balloon.Pop", self.master)

        local smoke_fx = ParticleManager:CreateParticle("particles/scarecrow_die_smoke.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(smoke_fx, 0, self.c_pos)
        ParticleManager:ReleaseParticleIndex(smoke_fx)
        
        EmitSoundOnLocationForAllies(self.parent:GetAbsOrigin(), self:GetAbility().pet_type.sound, self.master)
    end

    function modifier_item_fae_cage_pet:OnIntervalThink()
        if not self.master:IsAlive() or not self.master:HasModifier("modifier_item_fae_cage") then
            self:Destroy()
            return
        end

        self.c_pos = self.parent:GetAbsOrigin()
        local m_pos = self.master:GetAbsOrigin()
        local distance = (m_pos - self.parent:GetAbsOrigin()):Length2D()

        if self.c_state == "follow" then
            if distance <= self.desired_range then
                self.c_state = "idle"
                self.parent:Stop()
                self:StartIntervalThink(self.idle_update)

            elseif distance > self.teleport_range then
                FindClearSpaceForUnit(
                    self.parent, 
                    m_pos + (RandomVector(1) * RandomInt(300, 500)), 
                    true 
                )
            end

        else
            if distance > self.follow_range then
                self.c_state = "follow"
                self:StartIntervalThink(self.follow_update)
            end
        end

        if self.c_state == "follow" then 
            self.parent:MoveToPosition(m_pos)

        elseif self.c_state == "idle" and not self.parent:IsMoving() then
            if RandomInt(1, 25) == 1 then
                local wander_pos = self.c_pos + (RandomVector(1) * RandomInt(20, 90))
                self.parent:MoveToPosition(wander_pos)
                
            elseif (m_pos - self.old_master_pos):Length2D() >= self.face_to_difference then
                self.parent:FaceTowards(m_pos) 
                self.old_master_pos = m_pos

            elseif RandomInt(1, 15) == 1 then
                self.parent:FaceTowards( self.c_pos + RandomVector(1) ) 
            end 
        end 

    end
    
    function modifier_item_fae_cage_pet:OnDestroy()
        EmitSoundOnLocationForAllies(self.c_pos, "SeasonalConsumable.TI9.Balloon.Pop", self.master)

        local smoke_fx = ParticleManager:CreateParticle("particles/scarecrow_die_smoke.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(smoke_fx, 0, self.c_pos)
        ParticleManager:ReleaseParticleIndex(smoke_fx)

        if IsServer() then 
            if self:GetAbility() ~= nil then self:GetAbility().current_pet = nil end
            UTIL_Remove( self.parent )
        end
    end
end

function modifier_item_fae_cage_pet:CheckState()
    return {
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_item_fae_cage_pet:DeclareFunctions()
    return { MODIFIER_PROPERTY_MODEL_CHANGE, MODIFIER_PROPERTY_VISUAL_Z_DELTA } 
end
function modifier_item_fae_cage_pet:GetModifierModelChange() return self:GetAbility().pet_type.model end
function modifier_item_fae_cage_pet:GetVisualZDelta() return self:GetStackCount() end

--====================================================================================================================
modifier_item_fae_cage_health_regen = class({})
function modifier_item_fae_cage_health_regen:IsPurgable() return false end
function modifier_item_fae_cage_health_regen:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_health_regen:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_health_regen:OnCreated() self.health_regen = self:GetAbility():GetSpecialValueFor("pet_health_regen") end
function modifier_item_fae_cage_health_regen:DeclareFunctions() return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT} end
function modifier_item_fae_cage_health_regen:GetModifierConstantHealthRegen() return self.health_regen end
--====================================================================================================================
modifier_item_fae_cage_mana_regen = class({})
function modifier_item_fae_cage_mana_regen:IsPurgable() return false end
function modifier_item_fae_cage_mana_regen:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_mana_regen:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_mana_regen:OnCreated() self.mana_regen = self:GetAbility():GetSpecialValueFor("pet_mana_regen") end
function modifier_item_fae_cage_mana_regen:DeclareFunctions() return {MODIFIER_PROPERTY_MANA_REGEN_CONSTANT} end
function modifier_item_fae_cage_mana_regen:GetModifierConstantManaRegen() return self.mana_regen end
--====================================================================================================================
modifier_item_fae_cage_str = class({})
function modifier_item_fae_cage_str:IsPurgable() return false end
function modifier_item_fae_cage_str:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_str:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_str:OnCreated() self.stats = self:GetAbility():GetSpecialValueFor("pet_stats") end
function modifier_item_fae_cage_str:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_STRENGTH_BONUS} end
function modifier_item_fae_cage_str:GetModifierBonusStats_Strength() return self.stats end
--====================================================================================================================
modifier_item_fae_cage_agi = class({})
function modifier_item_fae_cage_agi:IsPurgable() return false end
function modifier_item_fae_cage_agi:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_agi:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_agi:OnCreated() self.stats = self:GetAbility():GetSpecialValueFor("pet_stats") end
function modifier_item_fae_cage_agi:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_AGILITY_BONUS} end
function modifier_item_fae_cage_agi:GetModifierBonusStats_Agility() return self.stats end
--====================================================================================================================
modifier_item_fae_cage_int = class({})
function modifier_item_fae_cage_int:IsPurgable() return false end
function modifier_item_fae_cage_int:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_int:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_int:OnCreated() self.stats = self:GetAbility():GetSpecialValueFor("pet_stats") end
function modifier_item_fae_cage_int:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_INTELLECT_BONUS} end
function modifier_item_fae_cage_int:GetModifierBonusStats_Intellect() return self.stats end
--====================================================================================================================
modifier_item_fae_cage_armour = class({})
function modifier_item_fae_cage_armour:IsPurgable() return false end
function modifier_item_fae_cage_armour:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_armour:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_armour:OnCreated() self.armour = self:GetAbility():GetSpecialValueFor("pet_armour") end
function modifier_item_fae_cage_armour:DeclareFunctions() return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS} end
function modifier_item_fae_cage_armour:GetModifierPhysicalArmorBonus() return self.armour end
--====================================================================================================================
modifier_item_fae_cage_magic_res = class({})
function modifier_item_fae_cage_magic_res:IsPurgable() return false end
function modifier_item_fae_cage_magic_res:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_magic_res:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_magic_res:OnCreated() self.magic_res = self:GetAbility():GetSpecialValueFor("pet_magic_res") end
function modifier_item_fae_cage_magic_res:DeclareFunctions() return {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS} end
function modifier_item_fae_cage_magic_res:GetModifierMagicalResistanceBonus() return self.magic_res end
--====================================================================================================================
modifier_item_fae_cage_movespeed = class({})
function modifier_item_fae_cage_movespeed:IsPurgable() return false end
function modifier_item_fae_cage_movespeed:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_movespeed:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_movespeed:OnCreated() self.movespeed = self:GetAbility():GetSpecialValueFor("pet_movespeed") end
function modifier_item_fae_cage_movespeed:DeclareFunctions() return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE} end
function modifier_item_fae_cage_movespeed:GetModifierMoveSpeedBonus_Percentage() return self.movespeed end
--====================================================================================================================
modifier_item_fae_cage_damage = class({})
function modifier_item_fae_cage_damage:IsPurgable() return false end
function modifier_item_fae_cage_damage:GetTexture() return "item_fae_cage" end
function modifier_item_fae_cage_damage:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_fae_cage_damage:OnCreated() self.damage = self:GetAbility():GetSpecialValueFor("pet_damage") end
function modifier_item_fae_cage_damage:DeclareFunctions() return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE} end
function modifier_item_fae_cage_damage:GetModifierPreAttack_BonusDamage() return self.damage end