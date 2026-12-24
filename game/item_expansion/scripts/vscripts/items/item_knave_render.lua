item_knave_render = class({})
LinkLuaModifier("modifier_item_knave_render", "items/item_knave_render", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_knave_render_buff", "items/item_knave_render", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_item_knave_render_active", "items/item_knave_render", LUA_MODIFIER_MOTION_NONE)
function item_knave_render:GetIntrinsicModifierName() return "modifier_item_knave_render" end

function item_knave_render:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not self:GetCursorTarget() then target = caster end

    local pre_purge = #target:FindAllModifiers()
    target:Purge(false, true, false, false, false)
    local num_purged = pre_purge - #target:FindAllModifiers()

    if num_purged > 0 or caster == target then
        local mod_info = {
            duration = self:GetSpecialValueFor("buff_duration"), 
            count = num_purged,
            on_self = 0
        }
        if caster == target then mod_info["on_self"] = 1 end
        --DeepPrintTable(mod_info)
        caster:AddNewModifier( caster, self, "modifier_item_knave_render_buff", mod_info )
    end

    local butt_fx = ParticleManager:CreateParticle( 
        "particles/knave_render_butterflies.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW,
        caster
    )
    --ParticleManager:SetParticleControlEnt(butt_fx, 0, target, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
    ParticleManager:ReleaseParticleIndex(butt_fx)
    
    local butt_fx2 = ParticleManager:CreateParticle( 
        "particles/knave_render_butterflies_e.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW,
        target
    )
    ParticleManager:ReleaseParticleIndex(butt_fx2)


    EmitSoundOn("DOTA_Item.Butterfly", target)
end

--[[ function item_knave_render:Spawn() if IsServer() then self:SetCurrentCharges(1) end end


if IsServer() then
    function item_knave_render:OnChargeCountChanged() 
        if self:GetCurrentCharges() < 2 then return end
        EmitSoundOnEntityForPlayer("n_creep_SatyrTrickster.Cast", self:GetCaster(), self:GetCaster():GetPlayerOwnerID())
    end
end ]]

--[[ function item_knave_render:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    local onEnemy = target:GetTeamNumber() ~= caster:GetTeamNumber()

    if onEnemy then
        if not target or target:TriggerSpellAbsorb(self) or target:TriggerSpellReflect( self ) then 
            return false 
        end
    end

    target:AddNewModifier(caster, self, "modifier_item_knave_render_active", {duration = self:GetSpecialValueFor("duration")})

    local effect = "particles/knave_render_butterflies.vpcf"
    if onEnemy then effect = "particles/knave_render_butterflies_e.vpcf" end

    local butt_fx = ParticleManager:CreateParticle( 
        effect, 
        PATTACH_ABSORIGIN_FOLLOW,
        target
    )
    ParticleManager:SetParticleControlEnt(butt_fx, 0, target, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), false)

    EmitSoundOn("DOTA_Item.Butterfly", target)
end ]]

--====================================================================================================================

modifier_item_knave_render = class({})
function modifier_item_knave_render:IsHidden() return true end
function modifier_item_knave_render:IsPermanent() return true end
function modifier_item_knave_render:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_knave_render:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_item_knave_render:GetModifierBonusStats_Agility()
    local bonus = self:GetAbility():GetSpecialValueFor("bonus_agi") * self:GetAbility():GetCurrentCharges()
    return self:GetAbility():GetSpecialValueFor("agi") + bonus
end
function modifier_item_knave_render:GetModifierPreAttack_BonusDamage() return self:GetAbility():GetSpecialValueFor("damage") end
function modifier_item_knave_render:GetModifierAttackSpeedBonus_Constant() return self:GetAbility():GetSpecialValueFor("attack_speed") end

--====================================================================================================================

modifier_item_knave_render_buff = class({})
function modifier_item_knave_render_buff:IsDebuff() return false end
function modifier_item_knave_render_buff:GetTexture() return "item_knave_render" end
function modifier_item_knave_render_buff:GetEffectName() return "particles/knave_render_ring.vpcf" end
function modifier_item_knave_render_buff:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_knave_render_buff:OnCreated(kv)
    self.agi_stack = self:GetAbility():GetSpecialValueFor("agi_stack")

    if IsServer() then 
        self.count = kv.count
        if kv.on_self == 1 then 
            self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed") 
        else self.movespeed = 0 end
        self:SetHasCustomTransmitterData(true)  
    end  
end

function modifier_item_knave_render_buff:AddCustomTransmitterData() 
    return {count = self.count, ms = self.movespeed} 
end
function modifier_item_knave_render_buff:HandleCustomTransmitterData(data) 
    self.count = data.count
    self.movespeed = data.ms
end

function modifier_item_knave_render_buff:DeclareFunctions() 
    return {MODIFIER_PROPERTY_STATS_AGILITY_BONUS, MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end
function modifier_item_knave_render_buff:GetModifierBonusStats_Agility() return self.agi_stack * self.count end
function modifier_item_knave_render_buff:GetModifierMoveSpeedBonus_Percentage() return self.movespeed end 

--====================================================================================================================

--[[ modifier_item_knave_render_active = class({})
function modifier_item_knave_render_active:IsHidden() return false end
function modifier_item_knave_render_active:IsPurgable() return false end
function modifier_item_knave_render_active:GetTexture() return "item_knave_render" end
function modifier_item_knave_render_active:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_knave_render_active:GetEffectName() 
    if self:GetCaster():GetTeamNumber() == self:GetParent():GetTeamNumber() then
        return "particles/knave_render_ring.vpcf"
    else return "particles/knave_render_ring_e.vpcf" end
end
function modifier_item_knave_render_active:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_knave_render_active:OnCreated() 
    self.flip = 1
    if self:GetParent():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then self.flip = -1 end
end
function modifier_item_knave_render_active:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_EVENT_ON_DEATH
    } 
end
function modifier_item_knave_render_active:GetModifierBonusStats_Agility()
    return self.flip * self:GetAbility():GetSpecialValueFor("bonus_agi") * self:GetAbility():GetCurrentCharges()
end
function modifier_item_knave_render_active:OnDeath(keys)
    if not IsServer() then return end
    if keys.unit == self:GetParent() and self:GetParent() ~= self:GetCaster() then
        if self:GetParent():GetTeam() ~= self:GetCaster():GetTeam() then 
            self:IncreaseItemCharges(self:GetAbility())
        end
        
        if keys.attacker:HasModifier("modifier_item_knave_render") and keys.attacker:GetTeam() == self:GetCaster():GetTeam() then
            local item = keys.attacker:FindModifierByName("modifier_item_knave_render"):GetAbility()
            self:IncreaseItemCharges(item)
        end

    elseif keys.attacker and keys.attacker == self:GetParent() and keys.unit:IsRealHero() then
        if keys.attacker:GetTeam() == self:GetCaster():GetTeam() and keys.attacker:HasModifier("modifier_item_knave_render") then
            local item = keys.attacker:FindModifierByName("modifier_item_knave_render"):GetAbility()
            self:IncreaseItemCharges(item)
        end

    end
end

function modifier_item_knave_render_active:IncreaseItemCharges( item )
    if item:GetCurrentCharges() > item:GetSpecialValueFor("max_stacks") then
        item:SetCurrentCharges( item:GetSpecialValueFor("max_stacks") )
        return 
    end
    item:SetCurrentCharges( item:GetCurrentCharges() + 1 )
end ]]