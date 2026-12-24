item_goliath_trinket = class({})
LinkLuaModifier("modifier_item_goliath_trinket", "items/item_goliath_trinket", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_potency", "internal/modifiers", LUA_MODIFIER_MOTION_NONE)
function item_goliath_trinket:GetIntrinsicModifierName() return "modifier_item_goliath_trinket" end
function item_goliath_trinket:GetAOERadius() return self:GetSpecialValueFor("range") end

function item_goliath_trinket:OnSpellStart()
    ProjectileManager:CreateTrackingProjectile({
        Ability = self,
        Source = self:GetCaster(),
        EffectName = "particles/neutral_fx/mud_golem_hurl_boulder.vpcf",
        Target = self:GetCursorTarget(),
        iMoveSpeed = self:GetSpecialValueFor("proj_ms"),
        bDodgeable = true,
    })

    self:GetCaster():EmitSound("GolemTower.Dire.Attack")
end

function item_goliath_trinket:OnProjectileHit(target, pos)
    if not IsServer() then return end
    EmitSoundOn("Hero_Tiny.Attack", target)

    if not target or target:TriggerSpellAbsorb(self) or target:TriggerSpellReflect( self ) then return true end

    local potency = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_generic_potency", {})
    if not potency then return end
    self:GetCaster():PerformAttack(target, true, true, true, false, false, false, true)
    potency:Destroy()

    local dmg = ApplyDamage({
        victim = target,
        attacker = self:GetCaster(),
        damage = self:GetSpecialValueFor("damage"),
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = self
    })

    return true
end

--====================================================================================================================

modifier_item_goliath_trinket = class({})
function modifier_item_goliath_trinket:IsHidden() return self:GetAbility():GetCurrentCharges() == 0 end
function modifier_item_goliath_trinket:IsPermanent() return true end
function modifier_item_goliath_trinket:GetTexture() return "item_goliath_trinket" end
function modifier_item_goliath_trinket:OnCreated()
    self.size = self:GetAbility():GetSpecialValueFor("size_stack")

    if not IsServer() then return end
    self.range = self:GetAbility():GetSpecialValueFor("range")
    self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
end


function modifier_item_goliath_trinket:DeclareFunctions()
    return { 
        MODIFIER_PROPERTY_HEALTH_BONUS, 
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_EVENT_ON_DEATH, 
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
        MODIFIER_PROPERTY_TOOLTIP,
        MODIFIER_PROPERTY_TOOLTIP2
    }
end

function modifier_item_goliath_trinket:GetModifierHealthBonus() return self:GetAbility():GetSpecialValueFor("health") end
function modifier_item_goliath_trinket:GetModifierManaBonus() return self:GetAbility():GetSpecialValueFor("mana") end

function modifier_item_goliath_trinket:OnDeath(keys)
    if not IsServer() then return end
    if keys.unit:IsRealHero() and keys.unit:GetTeam() ~= self:GetParent():GetTeam() then
        if not self:GetParent():IsAlive() and not self:GetParent():IsReincarnating() then return end
        if keys.unit:IsClone() or keys.unit:IsTempestDouble() then return end

        local distance = (keys.unit:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D()
        if distance <= self.range then
            self:GetAbility():SetCurrentCharges( math.min(self:GetAbility():GetCurrentCharges() + 1, self.max_stacks) )
            self:GetParent():CalculateStatBonus(true)
        end
    end
end

function modifier_item_goliath_trinket:GetModifierModelScale()
    return self.size * self:GetAbility():GetCurrentCharges()
end

function modifier_item_goliath_trinket:GetModifierOverrideAbilitySpecial(keys)
    if keys.ability == self:GetAbility() then 
        if keys.ability_special_value == "health"
        or keys.ability_special_value == "mana"
        or keys.ability_special_value == "attack_potency" then
            return 1
        end
    end
        
    return 0    
end

function modifier_item_goliath_trinket:GetModifierOverrideAbilitySpecialValue(keys)
    local ability = self:GetAbility()
    local stacks = ability:GetCurrentCharges()

    if keys.ability_special_value == "health" then 
        return ability:GetLevelSpecialValueNoOverride("health", 1) + (ability:GetSpecialValueFor("health_stack") * stacks)
    elseif keys.ability_special_value == "mana" then
        return ability:GetLevelSpecialValueNoOverride("mana", 1) + (ability:GetSpecialValueFor("mana_stack") * stacks)
    elseif keys.ability_special_value == "attack_potency" then
        return ability:GetLevelSpecialValueNoOverride("attack_potency", 1) + (ability:GetSpecialValueFor("potency_stack") * stacks)
    end
end

function modifier_item_goliath_trinket:OnTooltip()
    return self:GetAbility():GetSpecialValueFor("health_stack") * self:GetAbility():GetCurrentCharges()
end

function modifier_item_goliath_trinket:OnTooltip2()
    return self:GetAbility():GetSpecialValueFor("mana_stack") * self:GetAbility():GetCurrentCharges()
end