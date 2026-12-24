item_recurve_bow = class({})
LinkLuaModifier("modifier_item_recurve_bow", "items/item_recurve_bow", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_recurve_bow_bonus", "items/item_recurve_bow", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_recurve_bow_push", "items/item_recurve_bow", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_recurve_bow:GetIntrinsicModifierName() return "modifier_item_recurve_bow" end

--====================================================================================================================

modifier_item_recurve_bow = class({})
function modifier_item_recurve_bow:IsHidden() return true end
function modifier_item_recurve_bow:IsPermanent() return true end
function modifier_item_recurve_bow:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_recurve_bow:OnCreated()
    local ability = self:GetAbility()
    self.agi = ability:GetSpecialValueFor("agi")
    self.str = ability:GetSpecialValueFor("str")
    self.range = ability:GetSpecialValueFor("attack_range")
    self.melee = ability:GetSpecialValueFor("attack_range_melee")
    
    if IsServer() then
        self.magem = self:GetParent():AddNewModifier(
            self:GetParent(), 
            ability, 
            "modifier_item_magem_onhit", 
            {}
        )

        self.magem.GetMagemDamage = function(self) 
            local base = ability:GetSpecialValueFor("magem_damage")
            local bonus = ability:GetSpecialValueFor("magem_bonus_damage")
            return base + (self:GetParent():GetAverageTrueAttackDamage(nil) * bonus)
        end

        --* potency doesn't work yet
        --[[ self.magem.ProcMagemOnhitEffect = function(self, keys)
            self:GetParent():AddNewModifier(
                self:GetParent(), 
                ability, 
                "modifier_item_recurve_bow_bonus", 
                {duration = ability:GetSpecialValueFor("bonus_duration")}
            )
        end ]]
    end
end
function modifier_item_recurve_bow:OnDestroy() if IsServer() then self.magem:UpdateSource( self:GetAbility() ) end end

function modifier_item_recurve_bow:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS_UNIQUE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    } 
end

function modifier_item_recurve_bow:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_recurve_bow:GetModifierBonusStats_Strength() return self.str end
function modifier_item_recurve_bow:GetModifierAttackRangeBonusUnique() 
    if self:GetParent():IsRangedAttacker() then return self.range else return self.melee end
end

function modifier_item_recurve_bow:OnAttackLanded( keys )
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() then return end

    local distance = (keys.target:GetAbsOrigin() - keys.attacker:GetAbsOrigin()):Length2D()
    if distance < self:GetAbility():GetSpecialValueFor("knockback_range") then return end

    if RollPercentage(self:GetAbility():GetSpecialValueFor("knockback_chance")) then
        keys.target:AddNewModifier(
            self:GetParent(), 
            self:GetAbility(), 
            "modifier_item_recurve_bow_push", 
            {}
        )
    end
end

--====================================================================================================================

modifier_item_recurve_bow_bonus = class({})
function modifier_item_recurve_bow_bonus:IsPurgable() return true end
function modifier_item_recurve_bow_bonus:GetTexture() return "item_recurve_bow" end
function modifier_item_recurve_bow_bonus:OnCreated() self.potency = self:GetAbility():GetSpecialValueFor("item_potency") end
function modifier_item_recurve_bow_bonus:DeclareFunctions() return {MODIFIER_PROPERTY_ATTACK_POTENCY} end
function modifier_item_recurve_bow_bonus:GetModifierPropertyAttackPotency() return self.potency end

--====================================================================================================================

modifier_item_recurve_bow_push = class({})
function modifier_item_recurve_bow_push:IsHidden() return true end
function modifier_item_recurve_bow_push:IsPurgable() return false end
function modifier_item_recurve_bow_push:IsDebuff() return true end
function modifier_item_recurve_bow_push:RemoveOnDeath() return true end

function modifier_item_recurve_bow_push:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then self:Destroy() end

	if not self:GetParent():CanBeForceMoved() then
        self.interrupted = true
		self:Destroy()
		return
	end

    self.direction = (self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin() ):Normalized()
    self.direction.z = 0
    self.distance = self:GetAbility():GetSpecialValueFor("knockback_distance")
    local adjust = self:GetParent():GetKnockbackAmplification( self:GetParent():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() )
	self.distance = self.distance * adjust
    self.push_time = self.distance / self:GetAbility():GetSpecialValueFor("knockback_speed")
    self.duration = 0
    self.tree_radius = self:GetParent():GetHullRadius()

    if self:ApplyHorizontalMotionController() == false then self:Destroy() end
end

function modifier_item_recurve_bow_push:OnDestroy( kv )
	if not IsServer() then return end

	if not self.interrupted then
		GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), self.tree_radius, true )
	end

	self:GetParent():InterruptMotionControllers( true )
end

function modifier_item_recurve_bow_push:UpdateHorizontalMotion( me, dt )
	local move = self.direction * self.distance * ( dt / self.push_time )
    local new_pos = me:GetOrigin() + move

	me:SetOrigin( new_pos )
    GridNav:DestroyTreesAroundPoint( new_pos, self.tree_radius, true )

    self.duration = self.duration + dt
    if self.duration >= self.push_time then self:Destroy() end
end

function modifier_item_recurve_bow_push:OnHorizontalMotionInterrupted()
	if not IsServer() then return end
	self.interrupted = true
	self:Destroy()
end

function modifier_item_recurve_bow_push:DeclareFunctions() return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION} end
function modifier_item_recurve_bow_push:GetOverrideAnimation() return ACT_DOTA_FLAIL end