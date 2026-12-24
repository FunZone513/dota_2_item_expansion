item_command_staff = class({})
LinkLuaModifier("modifier_item_command_staff", "items/item_command_staff", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_command_staff_move", "items/item_command_staff", LUA_MODIFIER_MOTION_HORIZONTAL)
function item_command_staff:GetIntrinsicModifierName() return "modifier_item_command_staff" end
function item_command_staff:Spawn() if IsClient() then CustomIndicator:RegisterAbility(self) end end

function item_command_staff:CreateCustomIndicator( position, unit, behaviour )
	if behaviour ~= DOTA_CLICK_BEHAVIOR_VECTOR_CAST then return end

	if unit then self.target_unit = unit end
	self.init_pos = position

	self.indicator = ParticleManager:CreateParticle( 
		"particles/ui_mouseactions/range_finder_cone.vpcf", 
		PATTACH_ABSORIGIN_FOLLOW,
		self:GetCaster() 
	)
	ParticleManager:SetParticleControl( self.indicator, 3, Vector( 125, 125, 0 ) )
	ParticleManager:SetParticleControl( self.indicator, 4, Vector( 0, 255, 0 ) )
	ParticleManager:SetParticleControl( self.indicator, 6, Vector( 1, 0, 0 ) )

	self:UpdateCustomIndicator( position, unit, behaviour )
end

function item_command_staff:UpdateCustomIndicator( position, unit, behaviour )
	if behaviour ~= DOTA_CLICK_BEHAVIOR_VECTOR_CAST then return end

	local start_pos = self:GetCaster():GetAbsOrigin()
	if self.target_unit then start_pos = self.target_unit:GetAbsOrigin() end

	local direction = position - start_pos
	direction = Vector(direction.x, direction.y, 0):Normalized()

	local end_pos = start_pos + (direction * self:GetSpecialValueFor("distance"))

	ParticleManager:SetParticleControl( self.indicator, 1, start_pos )
	ParticleManager:SetParticleControl( self.indicator, 2, end_pos )
end

function item_command_staff:DestroyCustomIndicator( position, unit, behaviour )
	if behaviour ~= DOTA_CLICK_BEHAVIOR_VECTOR_CAST then return end

	self.target_unit  = nil

	ParticleManager:DestroyParticle(self.indicator, false)
	ParticleManager:ReleaseParticleIndex(self.indicator)
	self.indicator = nil
end

function item_command_staff:CastFilterResultTarget(target)
	if self:GetCaster() == target or target:HasModifier("modifier_gyrocopter_homing_missile") then
		return UF_SUCCESS
	else
		return UnitFilter(
            target, 
            DOTA_UNIT_TARGET_TEAM_BOTH, 
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_CUSTOM, 
            DOTA_UNIT_TARGET_FLAG_NONE, 
            self:GetCaster():GetTeamNumber()
        )
	end
end

function item_command_staff:GetCastRange(location, target)
	if not target or target:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
		
		if self.target_unit then 
			if self.target_unit:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
				return self:GetSpecialValueFor("enemy_cast_range")
			end
		end

		return self.BaseClass.GetCastRange(self, location, target)
	else
		return self:GetSpecialValueFor("enemy_cast_range")
	end
end

function item_command_staff:OnSpellStart()
	local caster = self:GetCaster()
    local target = self:GetCursorTarget()
	local point = self:GetCursorPosition()

    if not target then target = caster end

    if target:GetTeamNumber() ~= caster:GetTeamNumber() then
	    if target:TriggerSpellAbsorb(self) then return nil end
    end

	local direction = self.vector_position - point
	direction.z = 0
	direction = direction:Normalized()

	target:AddNewModifier(
		caster,
		self,
		"modifier_item_command_staff_move",
		{dir_x = direction.x, dir_y = direction.y }
	)
    
	EmitSoundOn("DOTA_Item.ForceStaff.Activate", target)
end

--====================================================================================================================

modifier_item_command_staff = class({})
function modifier_item_command_staff:IsHidden() return true end
function modifier_item_command_staff:IsPermanent() return true end
function modifier_item_command_staff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_command_staff:OnCreated()
    local ability = self:GetAbility()
    self.str = ability:GetSpecialValueFor("str")
    self.agi = ability:GetSpecialValueFor("agi")
    self.int = ability:GetSpecialValueFor("int")
    self.health = ability:GetSpecialValueFor("health")

    if not IsServer() then return end
    self.distance = ability:GetSpecialValueFor("distance")
    self.enemy_distance = ability:GetSpecialValueFor("enemy_distance")
    self.duration = ability:GetSpecialValueFor("duration")
end

function modifier_item_command_staff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_EVENT_ON_ORDER
    }
end

function modifier_item_command_staff:GetModifierBonusStats_Strength() return self.str end
function modifier_item_command_staff:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_command_staff:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_command_staff:GetModifierHealthBonus() return self.health end

function modifier_item_command_staff:OnOrder( keys )
    if not IsServer() then return end
	if keys.unit ~= self:GetParent() then return end

	if keys.order_type == DOTA_UNIT_ORDER_VECTOR_TARGET_POSITION then
		self:GetAbility().vector_position = keys.new_pos
	end
end

--====================================================================================================================

modifier_item_command_staff_move = class({})
function modifier_item_command_staff_move:IsHidden() return false end
function modifier_item_command_staff_move:IsDebuff() return false end
function modifier_item_command_staff_move:IsPurgable() return false end
function modifier_item_command_staff_move:RemoveOnDeath() return true end
function modifier_item_command_staff_move:GetTexture() return "item_force_staff" end
function modifier_item_command_staff_move:GetEffectName() return "particles/items_fx/force_staff.vpcf" end
function modifier_item_command_staff_move:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_command_staff_move:CheckState() return {[MODIFIER_STATE_COMMAND_RESTRICTED] = true} end

function modifier_item_command_staff_move:OnCreated( kv )
	if not IsServer() then return end
    if not self:GetAbility() then self:Destroy() end

	if not self:GetParent():CanBeForceMoved() then
        self.interrupted = true
		self:Destroy()
		return
	end

    self.direction = Vector(kv.dir_x, kv.dir_y, 0)
    self.distance = self:GetAbility():GetSpecialValueFor("distance")
    local adjust = self:GetParent():GetKnockbackAmplification( self:GetParent():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() )
	self.distance = self.distance * adjust
    self.push_time = self:GetAbility():GetSpecialValueFor("push_time")
    self.duration = 0
    self.tree_radius = self:GetParent():GetHullRadius()

    if self:ApplyHorizontalMotionController() == false then self:Destroy() end
end

function modifier_item_command_staff_move:OnDestroy( kv )
	if not IsServer() then return end

	if not self.interrupted then
		GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), self.tree_radius, true )
	end

	self:GetParent():InterruptMotionControllers( true )
end

function modifier_item_command_staff_move:UpdateHorizontalMotion( me, dt )
	local move = self.direction * self.distance * ( dt / self.push_time )
    local new_pos = me:GetOrigin() + move

	me:SetOrigin( new_pos )
    GridNav:DestroyTreesAroundPoint( new_pos, self.tree_radius, true )

    self.duration = self.duration + dt
    if self.duration >= self.push_time then self:Destroy() end
end

function modifier_item_command_staff_move:OnHorizontalMotionInterrupted()
	if not IsServer() then return end
	self.interrupted = true
	self:Destroy()
end

function modifier_item_command_staff_move:DeclareFunctions() return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION} end
function modifier_item_command_staff_move:GetOverrideAnimation() return ACT_DOTA_FLAIL end