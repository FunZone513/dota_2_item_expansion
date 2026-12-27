item_thunderfist = class({})
LinkLuaModifier("modifier_item_thunderfist", "items/item_thunderfist", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_thunderfist_onhit", "items/item_thunderfist", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_thunderfist_chain", "items/item_thunderfist", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_thunderfist_stun", "items/item_thunderfist", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_thunderfist_knockup", "items/item_thunderfist", LUA_MODIFIER_MOTION_VERTICAL)
function item_thunderfist:GetIntrinsicModifierName() return "modifier_item_thunderfist" end

function item_thunderfist:GetAOERadius() return self:GetSpecialValueFor("active_radius") end

function item_thunderfist:OnSpellStart()
    if not IsServer() then return end

    self:ParticlesImpact()

    local nearby = FindUnitsInRadius(
        self:GetCaster():GetTeam(), 
        self:GetCaster():GetAbsOrigin(), 
        nil, 
        self:GetSpecialValueFor("active_radius"), 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, 
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 
        FIND_CLOSEST, 
        false
    )
    if #nearby < 1 then return end
    for i,enemy in ipairs(nearby) do
        if i > self:GetSpecialValueFor("active_targets") then break end

        enemy:AddNewModifier(
            self:GetCaster(), 
            self, 
            "modifier_item_thunderfist_knockup", 
            {duration = self:GetSpecialValueFor("knockup_duration")}
        ) 
        self:SetupChainEffect(enemy)
    end
end

function item_thunderfist:SetupChainEffect( unit )
    self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_item_thunderfist_chain",
        {unit = unit:entindex()}
    )
end

function item_thunderfist:ParticlesImpact()
    EmitSoundOn("DOTA_Item.Mjollnir.Activate", self:GetCaster())
    
    local lightning_ground = ParticleManager:CreateParticle(
        "particles/thunderfist_lightning.vpcf", 
        PATTACH_WORLDORIGIN, 
        self:GetCaster()
    )
    ParticleManager:SetParticleControl(lightning_ground, 0, self:GetCaster():GetOrigin())
    ParticleManager:ReleaseParticleIndex(lightning_ground)

    local shockwave = ParticleManager:CreateParticle(
        "particles/thunderfist_stuff.vpcf",
        PATTACH_WORLDORIGIN, 
        self:GetCaster()
    )
    ParticleManager:SetParticleControl(shockwave, 0, self:GetCaster():GetOrigin())
    ParticleManager:SetParticleControl(shockwave, 1, Vector(self:GetSpecialValueFor("active_radius"),0,0))
    ParticleManager:ReleaseParticleIndex(shockwave)

    local ring_fx = ParticleManager:CreateParticle(
        "particles/thunderfist_ring.vpcf",
        PATTACH_WORLDORIGIN,
        self:GetCaster()
    )
    ParticleManager:SetParticleControl(ring_fx, 0, self:GetCaster():GetOrigin()+Vector(0,50,0))
    ParticleManager:SetParticleControl(ring_fx, 1, Vector(self:GetSpecialValueFor("active_radius")/2,0,0))
    Timers:CreateTimer(self:GetSpecialValueFor("knockup_duration"), function()
        ParticleManager:DestroyParticle(ring_fx, true)
        ParticleManager:ReleaseParticleIndex(ring_fx)
    end)
end

--====================================================================================================================

modifier_item_thunderfist = class({})
function modifier_item_thunderfist:IsHidden() return true end
function modifier_item_thunderfist:IsPermanent() return true end
function modifier_item_thunderfist:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_thunderfist:OnCreated()
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.str = self:GetAbility():GetSpecialValueFor("str")
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed")

    if IsServer() then
        self.onhit_mod = self:GetParent():AddNewModifier(
            self:GetParent(),
            self:GetAbility(),
            "modifier_item_thunderfist_onhit",
            {}
        )
    end
end

function modifier_item_thunderfist:OnDestroy()
    if IsServer() then if self.onhit_mod then self.onhit_mod:Destroy() end end
end

function modifier_item_thunderfist:DeclareFunctions() 
    return { 
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE, 
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT 
    }
end
function modifier_item_thunderfist:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_thunderfist:GetModifierBonusStats_Strength() return self.str end
function modifier_item_thunderfist:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end

--====================================================================================================================

modifier_item_thunderfist_onhit = class({})
function modifier_item_thunderfist_onhit:IsHidden() return true end
function modifier_item_thunderfist_onhit:IsPermanent() return true end

function modifier_item_thunderfist_onhit:OnCreated()
    if not IsServer() then return end
    self.bash_cooldown = self:GetAbility():GetSpecialValueFor("bash_cooldown")
    print(self.bash_cooldown)
    self.on_cooldown = false
end

function modifier_item_thunderfist_onhit:OnIntervalThink()
    self.on_cooldown = false
    self:StartIntervalThink(-1)
end

function modifier_item_thunderfist_onhit:DeclareFunctions() return {MODIFIER_EVENT_ON_ATTACK_LANDED, MODIFIER_EVENT_ON_ATTACK_FAIL} end
function modifier_item_thunderfist_onhit:OnAttackLanded(keys) self:CheckOnhit(keys) end
function modifier_item_thunderfist_onhit:OnAttackFail(keys) self:CheckOnhit(keys) end -- jankass evasion pierce

function modifier_item_thunderfist_onhit:CheckOnhit(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.attacker:IsIllusion() then return end
    if self.on_cooldown then return end
    if keys.target:IsBuilding() then return end
    if keys.target:GetTeam() == self:GetParent():GetTeam() then return end
    if keys.fail_type ~= DOTA_ATTACK_RECORD_FAIL_NO then
        -- allow these types of attack failures to proceed
        if not (
            keys.fail_type == DOTA_ATTACK_RECORD_FAIL_TARGET_EVADED or 
            keys.fail_type == DOTA_ATTACK_RECORD_FAIL_SOURCE_MISS
        ) then return end
    end
    
    -- not allowed to stack these items, fuck off desuwa
    if keys.attacker:HasModifier("modifier_item_maelstrom") or 
       keys.attacker:HasModifier("modifier_item_mjollnir") or
       keys.attacker:HasModifier("modifier_item_cranium_basher") or 
       keys.attacker:HasModifier("modifier_item_abyssal_blade") then
        return
    end

    local chance = self:GetAbility():GetSpecialValueFor("chance")
    if self:GetParent():IsOnlyRangedAttacker() then 
        chance = self:GetAbility():GetSpecialValueFor("ranged_chance") 
    end

    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_ITEM_MJOLLNIR, self:GetCaster()) then 
        self:GetAbility():SetupChainEffect(keys.target)

        self:StartIntervalThink(self.bash_cooldown)
        self.on_cooldown = true
    end
    
end

--====================================================================================================================

modifier_item_thunderfist_chain = class({})
function modifier_item_thunderfist_chain:IsHidden() return true end
function modifier_item_thunderfist_chain:IsPurgable() return false end
function modifier_item_thunderfist_chain:RemoveOnDeath() return false end
function modifier_item_thunderfist_chain:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

if IsServer() then 
    function modifier_item_thunderfist_chain:OnCreated(kv)
        self.current_unit = EntIndexToHScript(kv.unit)
        self.unit_list = {}
        self.initial_unit = self.current_unit
        table.insert(self.unit_list, self.current_unit)

        local ability = self:GetAbility()
        
        self.chain_damage = ability:GetSpecialValueFor("chain_damage")
        self.chain_targets = ability:GetSpecialValueFor("chain_targets")
        self.chain_range = ability:GetSpecialValueFor("chain_range")
        
        self.stun_duration = ability:GetSpecialValueFor("stun_duration")
        self.secondary_stun = ability:GetSpecialValueFor("secondary_stun")

        self:DoProc()
        
        self:StartIntervalThink(ability:GetSpecialValueFor("chain_delay"))

        local init_fx = ParticleManager:CreateParticle(
            "particles/items_fx/chain_lightning_c.vpcf", 
            PATTACH_CENTER_FOLLOW, 
            self.current_unit
        )
        --ParticleManager:SetParticleControl(init_fx, PATTACH_CENTER_FOLLOW, self.current_unit:GetAbsOrigin())
    end

    function modifier_item_thunderfist_chain:DoProc()
        if self.current_unit:IsAlive() then

            local p = self:GetParent()
            local validCheck = not (p:IsClone() or p:IsTempestDouble() or p:IsMonkeyKingClone() or p:IsIllusion())
            local hero_name = string.sub(p:GetUnitName(), 15)
            local heroCheck = not (
                hero_name == "spirit_breaker" or 
                hero_name == "faceless_void" or 
                hero_name == "slardar" or 
                hero_name == "kez"
            )
            
            if validCheck and heroCheck then
                local stun_mod = self.current_unit:AddNewModifier(
                    self:GetParent(),
                    self:GetAbility(),
                    "modifier_item_thunderfist_stun",
                    {duration = self.secondary_stun}
                )
                if self.current_unit == self.initial_unit then 
                    stun_mod:SetDuration(self.stun_duration, true)
                    EmitSoundOn("DOTA_Item.SkullBasher", self.current_unit) 
                else EmitSoundOn("DOTA_Item.MKB.Minibash", self.current_unit) end
            end

            if not self.current_unit:IsMagicImmune() then
                ApplyDamage({
                    victim = self.current_unit,
                    attacker = self:GetParent(),
                    damage = self.chain_damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = DOTA_DAMAGE_FLAG_NONE
                })
                EmitSoundOn("Item.Maelstrom.Chain_Lightning", self.current_unit)
            end
        end

        self.chain_targets = self.chain_targets -1
        if self.chain_targets <= 0 then self:Destroy() end
    end

    function modifier_item_thunderfist_chain:OnIntervalThink()
        local unit_search = FindUnitsInRadius(
            self:GetParent():GetTeamNumber(), 
            self.current_unit:GetAbsOrigin(), 
            nil, 
            self.chain_range, 
            DOTA_UNIT_TARGET_TEAM_ENEMY, 
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
            DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 
            FIND_CLOSEST, 
            false
        )

        local success = false
        for _,enemy in pairs(unit_search) do

            local already_struck = false
            for __,unit in ipairs(self.unit_list) do
                if unit == enemy then 
                    already_struck = true
                    break
                end
            end

            if not already_struck then

                local chain_fx = ParticleManager:CreateParticle(
                    "particles/items_fx/chain_lightning.vpcf", 
                    PATTACH_ABSORIGIN_FOLLOW, 
                    self:GetParent()
                )
                ParticleManager:SetParticleControlEnt(
                    chain_fx, 
                    1, 
                    self.current_unit, 
                    PATTACH_CENTER_FOLLOW, 
                    "attach_hitloc", 
                    Vector(0,0,0), 
                    true
                )
                ParticleManager:SetParticleControlEnt(
                    chain_fx, 
                    0, 
                    enemy, 
                    PATTACH_CENTER_FOLLOW, 
                    "attach_hitloc", 
                    Vector(0,0,0), 
                    false
                )
                ParticleManager:SetParticleControl(chain_fx, 3, Vector(RandomFloat(-3, 3), RandomFloat(-3, 3), 0))
                ParticleManager:ReleaseParticleIndex(chain_fx)

                EmitSoundOn("Item.Maelstrom.Chain_Lightning.Jump", self.current_unit)

                table.insert(self.unit_list, enemy)
                self.current_unit = enemy
                self:DoProc()

                success = true
                break
            end
        end

        if not success then self:Destroy() end
    end 
end

--====================================================================================================================

modifier_item_thunderfist_stun = class({})
function modifier_item_thunderfist_stun:IsPurgable() return false end
function modifier_item_thunderfist_stun:IsPurgeException() return true end
function modifier_item_thunderfist_stun:GetTexture() return "item_thunderfist" end
function modifier_item_thunderfist_stun:GetEffectName() return "particles/generic_gameplay/generic_stunned.vpcf" end
function modifier_item_thunderfist_stun:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end
function modifier_item_thunderfist_stun:CheckState() return {[MODIFIER_STATE_STUNNED] = true} end

--====================================================================================================================

modifier_item_thunderfist_knockup = class({})
function modifier_item_thunderfist_knockup:IsPurgable() return false end
function modifier_item_thunderfist_knockup:IsPurgeException() return true end
function modifier_item_thunderfist_knockup:GetTexture() return "item_thunderfist" end
function modifier_item_thunderfist_knockup:IsDebuff() return true end

function modifier_item_thunderfist_knockup:CheckState()
    return {[MODIFIER_STATE_COMMAND_RESTRICTED] = true, [MODIFIER_STATE_NO_UNIT_COLLISION] = true}
end

function modifier_item_thunderfist_knockup:OnCreated()
	if not IsServer() then return end

    self.height = self:GetAbility():GetSpecialValueFor("knockup_height")
    self.duration = self:GetAbility():GetSpecialValueFor("knockup_duration")
    
    local half_duration = self.duration/2
    self.gravity = 2*self.height/(half_duration*half_duration)
    self.vVelocity = self.gravity*half_duration
    
    if self:ApplyVerticalMotionController() == false then 
        self:Destroy()
        return
    end

    GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), self:GetParent():GetHullRadius(), true )
end

function modifier_item_thunderfist_knockup:OnDestroy()
	if IsServer() then return self:GetParent():InterruptMotionControllers( true ) end
end

function modifier_item_thunderfist_knockup:UpdateVerticalMotion( me, dt )
	self:GetParent():SetOrigin( self:GetParent():GetOrigin() + Vector( 0, 0, self.vVelocity*dt ) )
	self.vVelocity = self.vVelocity - self.gravity*dt

    --? I was planning on having a secondary zap from the caster to target, but knockup is too short for it to be good
    --[[ if self.vVelocity < 0 and not self.zapped then
        local zap_fx = ParticleManager:CreateParticle(
            "particles/units/heroes/hero_razor/razor_storm_lightning_strike.vpcf",
            PATTACH_CENTER_FOLLOW,
            self:GetParent()
        )
        ParticleManager:SetParticleControl(zap_fx, 0, self:GetCaster():GetOrigin())
        ParticleManager:SetParticleControl(zap_fx, 1, self:GetParent():GetOrigin())
        ParticleManager:ReleaseParticleIndex(zap_fx)

        self.zapped = true
    end ]]
end

function modifier_item_thunderfist_knockup:OnVerticalMotionInterrupted()
	if IsServer() then
		self.interrupted = true
		self:Destroy()
	end
end