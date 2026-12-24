item_vicarious_soul = class({})
LinkLuaModifier("modifier_item_vicarious_soul", "items/item_vicarious_soul", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vicarious_soul_bind", "items/item_vicarious_soul", LUA_MODIFIER_MOTION_NONE)
function item_vicarious_soul:GetIntrinsicModifierName() return "modifier_item_vicarious_soul" end

function item_vicarious_soul:OnSpellStart()
    if not IsServer() then return end
    local target = self:GetCursorTarget()
    if not target then return end
    local caster = self:GetCaster()

    target:AddNewModifier( 
        caster, 
        self, 
        "modifier_item_vicarious_soul_bind", 
        {duration = self:GetSpecialValueFor("duration")}
    )

	target:EmitSound("Item.Pavise.Target")
end

--====================================================================================================================

modifier_item_vicarious_soul = class({})
function modifier_item_vicarious_soul:IsHidden() return true end
function modifier_item_vicarious_soul:IsPermanent() return true end
function modifier_item_vicarious_soul:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_vicarious_soul:OnCreated()
    local ability = self:GetAbility() 
    self.armour = ability:GetSpecialValueFor("armour")
    self.mana = ability:GetSpecialValueFor("mana")
    self.health = ability:GetSpecialValueFor("health")
end

function modifier_item_vicarious_soul:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS 
    }
end

function modifier_item_vicarious_soul:GetModifierPhysicalArmorBonus() return self.armour end
function modifier_item_vicarious_soul:GetModifierManaBonus() return self.mana end
function modifier_item_vicarious_soul:GetModifierHealthBonus() return self.health end

--====================================================================================================================

modifier_item_vicarious_soul_bind = class({})
function modifier_item_vicarious_soul_bind:IsPurgable() return true end
function modifier_item_vicarious_soul_bind:GetTexture() return "item_vicarious_soul" end

function modifier_item_vicarious_soul_bind:GetBarrierType() return DAMAGE_TYPE_PHYSICAL end
function modifier_item_vicarious_soul_bind:GetInitialBarrierHealth() return self:GetAbility():GetSpecialValueFor("shield_base") end
function modifier_item_vicarious_soul_bind:GetBarrierMaxHealth() return self:GetAbility():GetSpecialValueFor("shield_base") end

function modifier_item_vicarious_soul_bind:OnCreated()
    if not IsServer() then return end
    self.heal = 0
    self.conversion = self:GetAbility():GetSpecialValueFor("conversion")/100

    local shield = ParticleManager:CreateParticle(
        "particles/vicarious_soul.vpcf",
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent()
    )
    ParticleManager:SetParticleControlEnt(shield, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
    ParticleManager:SetParticleControl(shield, 3, Vector(self:GetParent():GetCollisionPadding()+100, 1, 1))
    self:AddParticle(shield, true, false, 0, false, false)
end

function modifier_item_vicarious_soul_bind:OnRemoved()
    if not IsServer() then return end
    if self.heal then
        self.heal = math.floor(self.heal)
        if self.heal == 0 then return end

        self:GetParent():HealWithParams(self.heal, self:GetAbility(), false, true, self:GetCaster(), false)
        SendOverheadEventMessage(
            nil,
            OVERHEAD_ALERT_HEAL,
            self:GetParent(), 
            self.heal,
            nil
        )
    end
end

function modifier_item_vicarious_soul_bind:OnBarrierDamagedFilter( keys )
    self.heal = self.heal + ( keys.damage * self.conversion )
    return true
end

CustomBarriers:TurnModifierIntoBarrier( modifier_item_vicarious_soul_bind )






--[[ --? This is the old code for vicarious soul, keeping it in case I want to revert it, or I mega fuck up
function item_vicarious_soul:CastFilterResultTarget( hTarget )
    local filter_result = UnitFilter(
        hTarget, 
        DOTA_UNIT_TARGET_TEAM_FRIENDLY, 
        DOTA_UNIT_TARGET_HERO, 
        DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO, 
        self:GetCaster():GetTeamNumber()
    )
    if filter_result ~= UF_SUCCESS then return filter_result end
    
	if hTarget:HasModifier("modifier_item_vicarious_soul") or hTarget:HasModifier("modifier_item_vicarious_soul_bind") then 
        if hTarget ~= self:GetCaster() then return UF_FAIL_CUSTOM end
    end
	return UF_SUCCESS
end

function item_vicarious_soul:GetCustomCastErrorTarget( hTarget )
    if hTarget:HasModifier("modifier_item_vicarious_soul_bind") then
        if hTarget == self.bound_target then
            return "#dota_hud_error_vicarious_rebind" 
        else 
            return "dota_hud_error_vicarious_bind"
        end
    
    elseif hTarget:HasModifier("modifier_item_vicarious_soul") then 
        return "#dota_hud_error_vicarious_bind_item"
    end

	return ""
end


function item_vicarious_soul:OnSpellStart()
    local target = self:GetCursorTarget()
    local caster = self:GetCaster()

    if target == caster then 
        if self.bound_target then
            self.bound_target:FindModifierByName("modifier_item_vicarious_soul_bind"):Destroy()
            caster:FindModifierByName("modifier_item_vicarious_soul_bind"):Destroy()
            self.bound_target = nil

        elseif caster:HasModifier("modifier_item_vicarious_soul_bind") then
            caster:FindModifierByName("modifier_item_vicarious_soul_bind"):Destroy()
        end

        caster:FindModifierByName("modifier_item_vicarious_soul"):StartIntervalThink(-1)
        self:EndCooldown()
        self:StartCooldown( self:GetSpecialValueFor("clear_cooldown") )
        return
    end

    if self.bound_target then
        if self.bound_target == target then return end

        self.bound_target:FindModifierByName("modifier_item_vicarious_soul_bind"):Destroy()
    end

    caster:AddNewModifier( caster, self, "modifier_item_vicarious_soul_bind", {})
    target:AddNewModifier( caster, self, "modifier_item_vicarious_soul_bind", {})
    self.bound_target = target
    caster:FindModifierByName("modifier_item_vicarious_soul"):StartIntervalThink(0.2)
    
end

--====================================================================================================================

modifier_item_vicarious_soul = class({})
function modifier_item_vicarious_soul:IsHidden() return true end
function modifier_item_vicarious_soul:IsPermanent() return true end

if IsServer() then
    function modifier_item_vicarious_soul:OnCreated()
        if self:GetParent():HasModifier("modifier_item_vicarious_soul_bind") then
            local mod = self:GetParent():FindModifierByName("modifier_item_vicarious_soul_bind")
            mod:GetAbility():GetCaster():FindModifierByName("modifier_item_vicarious_soul_bind"):Destroy()
            mod:GetAbility():GetCaster():FindModifierByName("modifier_item_vicarious_soul"):StartIntervalThink(-1)
            mod:GetAbility().bound_target = nil
            mod:Destroy()

        end

        self.range = self:GetAbility():GetSpecialValueFor("range")
    end

    function modifier_item_vicarious_soul:OnIntervalThink()
        if (self:GetAbility().bound_target:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D() > self.range then
            self:SetStackCount(1)
        else self:SetStackCount(0) end
    end

    function modifier_item_vicarious_soul:OnRemoved()
        if self:GetAbility().bound_target ~= nil then
            self:GetAbility().bound_target:FindModifierByName("modifier_item_vicarious_soul_bind"):Destroy()
            self:GetParent():FindModifierByName("modifier_item_vicarious_soul_bind"):Destroy()
            self:GetAbility().bound_target = nil
        end
    end
end

function modifier_item_vicarious_soul:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_vicarious_soul:GetModifierBonusStats_Strength() return self:GetAbility():GetSpecialValueFor("str") end
function modifier_item_vicarious_soul:GetModifierConstantHealthRegen() return self:GetAbility():GetSpecialValueFor("health_regen") end
function modifier_item_vicarious_soul:GetModifierPhysicalArmorBonus() return self:GetAbility():GetSpecialValueFor("armour") end

--====================================================================================================================

modifier_item_vicarious_soul_bind = class({})
function modifier_item_vicarious_soul_bind:IsHidden()
    return self:GetCaster():GetModifierStackCount("modifier_item_vicarious_soul", self:GetCaster()) == 1
end
function modifier_item_vicarious_soul_bind:IsPermanent() return true end
function modifier_item_vicarious_soul_bind:GetTexture() return "item_vicarious_soul" end

function modifier_item_vicarious_soul_bind:DeclareFunctions()
    if self:GetParent() == self:GetCaster() then 
        return {}
    else return { 
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, 
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        }
    end
end

function modifier_item_vicarious_soul_bind:GetModifierIncomingDamage_Percentage(keys)
    if not IsServer() then return end

    if not self:GetCaster():HasModifier("modifier_item_vicarious_soul_bind") then
        self:Destroy()
        return
    end

    if self:IsHidden() then return 0 end
    if keys.attacker:IsBuilding() then return 0 end

    if keys.damage_type == DAMAGE_TYPE_PURE or bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then
        return 0 
    end

    local damage_reduc = self:GetAbility():GetSpecialValueFor("perc_damage")

    ApplyDamage({
        victim = self:GetCaster(),
        attacker = keys.attacker,
        damage = (keys.damage * (damage_reduc/100)) * self:GetAbility():GetSpecialValueFor("self_amp"),
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_HPLOSS
    })

    return -damage_reduc
end

function modifier_item_vicarious_soul_bind:GetModifierConstantHealthRegen() return self:GetAbility():GetSpecialValueFor("bound_health_regen") end
function modifier_item_vicarious_soul_bind:GetModifierPhysicalArmorBonus() return self:GetAbility():GetSpecialValueFor("bound_armour") end
]]