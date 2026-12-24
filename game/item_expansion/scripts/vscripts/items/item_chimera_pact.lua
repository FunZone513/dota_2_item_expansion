item_chimera_pact = class({})
LinkLuaModifier("modifier_item_chimera_pact", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_pet", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)

-- DOTA IS SUPER FUCKING CRINGE, NOT LETTING ME DO LOGIC IN THE MODIFIER FUNCTION DECLARATION
LinkLuaModifier("modifier_item_chimera_pact_health_regen", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_mana_regen", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_str", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_agi", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_int", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_movespeed", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_damage", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_armour", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_magic_res", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_reflect", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_lifesteal", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_spellamp", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_chimera_pact_gold", "items/item_chimera_pact", LUA_MODIFIER_MOTION_NONE)

function item_chimera_pact:GetIntrinsicModifierName() return "modifier_item_chimera_pact" end

function item_chimera_pact:Spawn()
    self.pet_list = {
        --{ model, scale, buff }
        {
            model = "models/props_gameplay/frog.vmdl",
            scale = 1.4,
            buff = "health_regen",
            zDelta = 0,
            sound = "soundboard.frog"
        },
        {
            model = "models/props_gameplay/cold_frog.vmdl",
            scale = 1.3,
            buff = "mana_regen",
            zDelta = 0,
            sound = "soundboard.frog"
        },
        {
            model = "models/items/tuskarr/sigil/lobodon_tusk_sigil/lobodon_tusk_sigil.vmdl",
            scale = 1.5,
            buff = "damage",
            zDelta = 50,
            sound = "Hero_Tusk.FrozenSigil.Cast"
        },
        {
            model = "models/items/broodmother/spiderling/ti9_cache_brood_mother_of_thousands_spiderling/ti9_cache_brood_mother_of_thousands_spiderling.vmdl",
            scale = 0.6,
            buff = "armour",
            zDelta = 0,
            sound = "Hero_Broodmother.SpawnSpiderlingsCast"
        },
        {
            model = "models/items/pugna/ward/draining_wight/draining_wight.vmdl",
            scale = 0.8,
            buff = "magic_res",
            zDelta = 10,
            sound = "Hero_Juggernaut.HealingWard.Cast"
        },
    }
end

--[[

        {
            model = "models/items/furion/treant/the_ancient_guardian_the_ancient_treants/the_ancient_guardian_the_ancient_treants.vmdl",
            scale = 1.1,
            buff = "str",
            zDelta = 0,
            sound = "Hero_Furion.TreantSpawn"
        },
        {
            model = "models/items/beastmaster/hawk/ti9_cache_beast_master_dinosaurs_telepathy_hawk/ti9_cache_beast_master_dinosaurs_telepathy_hawk.vmdl",
            scale = 1.1,
            buff = "agi",
            zDelta = 40,
            sound = "Hero_Beastmaster.Hawk.Reveal"
        },
        {
            model = "models/items/furion/treant/allfather_of_nature_treant/allfather_of_nature_treant.vmdl",
            scale = 0.8,
            buff = "int",
            zDelta = 0,
            sound = "Hero_Furion.TreantSpawn"
        },
        {
            model = "models/items/juggernaut/ward/frostivus2018_jugg_northern_wanderer_ward/frostivus2018_jugg_northern_wanderer_ward.vmdl",
            scale = 1.3,
            buff = "movespeed",
            zDelta = 20,
            sound = "Hero_Juggernaut.HealingWard.Cast"
        },
        {
            model = "models/items/juggernaut/ward/ti8_jugg_obsidian_avenger_ward/ti8_jugg_obsidian_avenger_ward.vmdl",
            scale = 1.2,
            buff = "reflect",
            zDelta = 0,
            sound = "Hero_Juggernaut.HealingWard.Cast"
        },
        {
            model = "models/items/venomancer/ward/venomancer_millipede_ward/venomancer_millipede_ward.vmdl",
            scale = 0.9,
            buff = "lifesteal",
            zDelta = 40,
            sound = "Hero_Venomancer.Plague_Ward"
        },
        {
            model = "models/items/wards/eyeofforesight/eyeofforesight.vmdl",
            scale = 0.9,
            buff = "spellamp",
            zDelta = 20,
            sound = "Hero_Juggernaut.HealingWard.Cast"
        },
        {
            model = "models/items/witchdoctor/wd_ward/teller_of_the_auspice_ability/teller_of_the_auspice_ability.vmdl",
            scale = 0.8,
            buff = "gold",
            zDelta = 10,
            sound = "Hero_Juggernaut.HealingWard.Cast"
        },

]]

function item_chimera_pact:GetAOERadius() return self:GetSpecialValueFor("aura_radius") end

function item_chimera_pact:OnSpellStart()
    if self.pet_type ~= nil then
        local old_pet = self.pet_type
        local get_new_pet = function() return self.pet_list[RandomInt(1, #self.pet_list)] end
        while self.pet_type == old_pet do
            self.pet_type = get_new_pet()
        end
    else self.pet_type = self.pet_list[RandomInt(1, #self.pet_list)] end

    if not IsServer() then return end
    if self.current_pet ~= nil then 
        self.current_pet:FindModifierByName("modifier_item_chimera_pact_pet"):Destroy() 
    end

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

    self.current_pet:AddNewModifier(
        caster,
        self,
        "modifier_item_chimera_pact_pet",
        {}
    )
    
end

--====================================================================================================================

modifier_item_chimera_pact = class({})
function modifier_item_chimera_pact:IsHidden() return true end
function modifier_item_chimera_pact:IsPermanent() return true end
function modifier_item_chimera_pact:OnCreated() 
    self.stats = self:GetAbility():GetSpecialValueFor("all_stats") 
end
function modifier_item_chimera_pact:DeclareFunctions()
	return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS
	}
end
function modifier_item_chimera_pact:GetModifierBonusStats_Intellect() return self.stats end
function modifier_item_chimera_pact:GetModifierBonusStats_Agility() return self.stats end
function modifier_item_chimera_pact:GetModifierBonusStats_Strength() return self.stats end

--====================================================================================================================

modifier_item_chimera_pact_pet = class({})
function modifier_item_chimera_pact_pet:IsPurgable() return false end

function modifier_item_chimera_pact_pet:IsAura() return true end
function modifier_item_chimera_pact_pet:GetModifierAura() 
    if IsServer() then 
        return "modifier_item_chimera_pact_" .. self.penis 
    else return "" end
end
function modifier_item_chimera_pact_pet:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("aura_radius") end
function modifier_item_chimera_pact_pet:GetAuraDuration() return 0.2 end
function modifier_item_chimera_pact_pet:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_chimera_pact_pet:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end -- + DOTA_UNIT_TARGET_CREEP
function modifier_item_chimera_pact_pet:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS end
function modifier_item_chimera_pact_pet:GetAuraEntityReject(unit)
    if unit:HasModifier("modifier_monkey_king_fur_army_soldier_hidden") then 
        return true
    else return false end
end

if IsServer() then 
    function modifier_item_chimera_pact_pet:OnCreated()
        self.penis = self:GetAbility().pet_type.buff
        self:SetStackCount( self:GetAbility().pet_type.zDelta )

        self.parent = self:GetParent()
        self.parent:SetModelScale(self:GetAbility().pet_type.scale)

        self.c_state = "follow"
        self.desired_range = 300
        self.follow_range = 650
        self.teleport_range = 1300
        self.face_to_difference = 400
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

    function modifier_item_chimera_pact_pet:OnIntervalThink()
        if not self.master:IsAlive() or not self.master:HasModifier("modifier_item_chimera_pact") then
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
                local wander_pos = self.c_pos + (RandomVector(1) * RandomInt(20, 150))
                self.parent:MoveToPosition(wander_pos)
                
            elseif (m_pos - self.old_master_pos):Length2D() >= self.face_to_difference then
                self.parent:FaceTowards(m_pos) 
                self.old_master_pos = m_pos

            elseif RandomInt(1, 15) == 1 then
                self.parent:FaceTowards( self.c_pos + RandomVector(1) ) 
            end 
        end 

    end
    
    function modifier_item_chimera_pact_pet:OnDestroy()
        EmitSoundOnLocationForAllies(self.c_pos, "SeasonalConsumable.TI9.Balloon.Pop", self.master)

        local smoke_fx = ParticleManager:CreateParticle("particles/scarecrow_die_smoke.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(smoke_fx, 0, self.c_pos)
        ParticleManager:ReleaseParticleIndex(smoke_fx)

        if IsServer() then 
            self:GetAbility().current_pet = nil
            UTIL_Remove( self.parent )
        end
    end
end

function modifier_item_chimera_pact_pet:CheckState()
    return {
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_item_chimera_pact_pet:DeclareFunctions()
    return { MODIFIER_PROPERTY_MODEL_CHANGE, MODIFIER_PROPERTY_VISUAL_Z_DELTA } 
end
function modifier_item_chimera_pact_pet:GetModifierModelChange() return self:GetAbility().pet_type.model end
function modifier_item_chimera_pact_pet:GetVisualZDelta() return self:GetStackCount() end

--====================================================================================================================
modifier_item_chimera_pact_health_regen = class({})
function modifier_item_chimera_pact_health_regen:IsPurgable() return false end
function modifier_item_chimera_pact_health_regen:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_health_regen:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_health_regen:OnCreated() self.health_regen = self:GetAbility():GetSpecialValueFor("pet_health_regen") end
function modifier_item_chimera_pact_health_regen:DeclareFunctions() return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT} end
function modifier_item_chimera_pact_health_regen:GetModifierConstantHealthRegen() return self.health_regen end
--====================================================================================================================
modifier_item_chimera_pact_mana_regen = class({})
function modifier_item_chimera_pact_mana_regen:IsPurgable() return false end
function modifier_item_chimera_pact_mana_regen:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_mana_regen:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_mana_regen:OnCreated() self.mana_regen = self:GetAbility():GetSpecialValueFor("pet_mana_regen") end
function modifier_item_chimera_pact_mana_regen:DeclareFunctions() return {MODIFIER_PROPERTY_MANA_REGEN_CONSTANT} end
function modifier_item_chimera_pact_mana_regen:GetModifierConstantManaRegen() return self.mana_regen end
--====================================================================================================================
modifier_item_chimera_pact_str = class({})
function modifier_item_chimera_pact_str:IsPurgable() return false end
function modifier_item_chimera_pact_str:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_str:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_str:OnCreated() self.stats = self:GetAbility():GetSpecialValueFor("pet_stats") end
function modifier_item_chimera_pact_str:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_STRENGTH_BONUS} end
function modifier_item_chimera_pact_str:GetModifierBonusStats_Strength() return self.stats end
--====================================================================================================================
modifier_item_chimera_pact_agi = class({})
function modifier_item_chimera_pact_agi:IsPurgable() return false end
function modifier_item_chimera_pact_agi:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_agi:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_agi:OnCreated() self.stats = self:GetAbility():GetSpecialValueFor("pet_stats") end
function modifier_item_chimera_pact_agi:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_AGILITY_BONUS} end
function modifier_item_chimera_pact_agi:GetModifierBonusStats_Agility() return self.stats end
--====================================================================================================================
modifier_item_chimera_pact_int = class({})
function modifier_item_chimera_pact_int:IsPurgable() return false end
function modifier_item_chimera_pact_int:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_int:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_int:OnCreated() self.stats = self:GetAbility():GetSpecialValueFor("pet_stats") end
function modifier_item_chimera_pact_int:DeclareFunctions() return {MODIFIER_PROPERTY_STATS_INTELLECT_BONUS} end
function modifier_item_chimera_pact_int:GetModifierBonusStats_Intellect() return self.stats end
--====================================================================================================================
modifier_item_chimera_pact_armour = class({})
function modifier_item_chimera_pact_armour:IsPurgable() return false end
function modifier_item_chimera_pact_armour:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_armour:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_armour:OnCreated() self.armour = self:GetAbility():GetSpecialValueFor("pet_armour") end
function modifier_item_chimera_pact_armour:DeclareFunctions() return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS} end
function modifier_item_chimera_pact_armour:GetModifierPhysicalArmorBonus() return self.armour end
--====================================================================================================================
modifier_item_chimera_pact_magic_res = class({})
function modifier_item_chimera_pact_magic_res:IsPurgable() return false end
function modifier_item_chimera_pact_magic_res:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_magic_res:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_magic_res:OnCreated() self.magic_res = self:GetAbility():GetSpecialValueFor("pet_magic_res") end
function modifier_item_chimera_pact_magic_res:DeclareFunctions() return {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS} end
function modifier_item_chimera_pact_magic_res:GetModifierMagicalResistanceBonus() return self.magic_res end
--====================================================================================================================
modifier_item_chimera_pact_movespeed = class({})
function modifier_item_chimera_pact_movespeed:IsPurgable() return false end
function modifier_item_chimera_pact_movespeed:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_movespeed:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_movespeed:OnCreated() self.movespeed = self:GetAbility():GetSpecialValueFor("pet_movespeed") end
function modifier_item_chimera_pact_movespeed:DeclareFunctions() return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE} end
function modifier_item_chimera_pact_movespeed:GetModifierMoveSpeedBonus_Percentage() return self.movespeed end
--====================================================================================================================
modifier_item_chimera_pact_damage = class({})
function modifier_item_chimera_pact_damage:IsPurgable() return false end
function modifier_item_chimera_pact_damage:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_damage:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_damage:OnCreated() self.damage = self:GetAbility():GetSpecialValueFor("pet_damage") end
function modifier_item_chimera_pact_damage:DeclareFunctions() return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE} end
function modifier_item_chimera_pact_damage:GetModifierPreAttack_BonusDamage() return self.damage end
--====================================================================================================================
modifier_item_chimera_pact_reflect = class({})
function modifier_item_chimera_pact_reflect:IsPurgable() return false end
function modifier_item_chimera_pact_reflect:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_reflect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_reflect:OnCreated() self.reflect = self:GetAbility():GetSpecialValueFor("pet_reflect") end
function modifier_item_chimera_pact_reflect:DeclareFunctions() return {MODIFIER_EVENT_ON_TAKEDAMAGE,MODIFIER_PROPERTY_TOOLTIP} end
function modifier_item_chimera_pact_reflect:OnTakeDamage(keys) 
    if not IsServer() then return end
    if keys.unit ~= self:GetParent() then return end
    if keys.attacker:IsBuilding() or keys.attacker:IsInvulnerable() then return end
    if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then return end
    ApplyDamage({
        victim = keys.attacker,
        attacker = self:GetParent(),
        damage = keys.damage * self.reflect/100,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_HPLOSS
    })
end
function modifier_item_chimera_pact_reflect:OnTooltip() return self.reflect end
--====================================================================================================================
modifier_item_chimera_pact_lifesteal = class({})
function modifier_item_chimera_pact_lifesteal:IsPurgable() return false end
function modifier_item_chimera_pact_lifesteal:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_lifesteal:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_lifesteal:OnCreated() self.lifesteal = self:GetAbility():GetSpecialValueFor("pet_lifesteal") end
function modifier_item_chimera_pact_lifesteal:DeclareFunctions() return {MODIFIER_EVENT_ON_ATTACK_LANDED, MODIFIER_PROPERTY_TOOLTIP} end
function modifier_item_chimera_pact_lifesteal:OnAttackLanded(keys) 
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() or keys.target:IsInvulnerable() then return end
    if keys.target:GetTeam() == self:GetParent():GetTeam() then return end

    local heal = keys.damage * self.lifesteal/100
    self:GetParent():Heal( heal, self:GetParent() )
    SendOverheadEventMessage(
        self:GetParent():GetPlayerOwner(),
        OVERHEAD_ALERT_HEAL, 
        self:GetParent(), 
        heal,
        self:GetParent():GetPlayerOwner()
    )
    local heal_fx =  ParticleManager:CreateParticle( 
        "particles/generic_gameplay/generic_lifesteal.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent() 
    )
    ParticleManager:ReleaseParticleIndex(heal_fx)
end
function modifier_item_chimera_pact_lifesteal:OnTooltip() return self.lifesteal end
--====================================================================================================================
modifier_item_chimera_pact_spellamp = class({})
function modifier_item_chimera_pact_spellamp:IsPurgable() return false end
function modifier_item_chimera_pact_spellamp:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_spellamp:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_spellamp:OnCreated() self.spellamp = self:GetAbility():GetSpecialValueFor("pet_spellamp") end
function modifier_item_chimera_pact_spellamp:DeclareFunctions() return {MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE} end
function modifier_item_chimera_pact_spellamp:GetModifierSpellAmplify_Percentage() return self.spellamp end
--====================================================================================================================
modifier_item_chimera_pact_gold = class({})
function modifier_item_chimera_pact_gold:IsPurgable() return false end
function modifier_item_chimera_pact_gold:GetTexture() return "item_chimera_pact" end
function modifier_item_chimera_pact_gold:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_chimera_pact_gold:OnCreated()
    self.gold = self:GetAbility():GetSpecialValueFor("pet_gold")
end
function modifier_item_chimera_pact_gold:DeclareFunctions() return {MODIFIER_EVENT_ON_DEATH, MODIFIER_PROPERTY_TOOLTIP} end
function modifier_item_chimera_pact_gold:OnDeath(keys)
    if not IsServer() then return end
    if not keys.attacker:HasModifier(self:GetName()) then return end
    if not keys.attacker:GetPlayerOwnerID() then return end
    if keys.attacker:GetPlayerOwnerID() ~= self:GetParent():GetPlayerOwnerID() then return end
    if keys.unit:IsBuilding() then return end
    if keys.unit:GetTeam() == self:GetParent():GetTeam() then return end

    PlayerResource:ModifyGold( self:GetParent():GetPlayerOwnerID(), self.gold, false, DOTA_ModifyGold_Unspecified )
    SendOverheadEventMessage(
        self:GetParent():GetPlayerOwner(),
        OVERHEAD_ALERT_GOLD, 
        self:GetParent(), 
        self.gold,
        self:GetParent():GetPlayerOwner()
    )
end 
function modifier_item_chimera_pact_gold:OnTooltip() return self.gold end