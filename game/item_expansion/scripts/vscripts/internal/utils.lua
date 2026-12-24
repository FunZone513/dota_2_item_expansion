function CDOTA_BaseNPC:ResetAttackCooldown()
	local target = self:GetAttackTarget()
	if self:IsAttacking() and target then
		self:AttackNoEarlierThan(0,0)
		self:Stop()
		self:SetForceAttackTarget(target)
		Timers:CreateTimer(FrameTime(), function() 
			self:SetAttacking(target)
			self:SetForceAttackTarget(nil)
		end)
	end
end

function FindUnitsInCone(teamNumber, vDirection, vPosition, startRadius, endRadius, flLength, hCacheUnit, targetTeam, targetUnit, targetFlags, findOrder, bCache)
	local vDirectionCone = Vector( vDirection.y, -vDirection.x, 0.0 )
	local enemies = FindUnitsInRadius(
        teamNumber, 
        vPosition, 
        hCacheUnit, 
        flLength + endRadius, 
        targetTeam, 
        targetUnit, 
        targetFlags, 
        findOrder, 
        bCache 
    )
	local unitTable = {}

	if #enemies > 0 then
		for _,enemy in pairs(enemies) do
			if enemy ~= nil then
				local vToPotentialTarget = enemy:GetOrigin() - vPosition
				local flSideAmount = math.abs( vToPotentialTarget.x * vDirectionCone.x + vToPotentialTarget.y * vDirectionCone.y + vToPotentialTarget.z * vDirectionCone.z )
				local enemy_distance_from_caster = ( vToPotentialTarget.x * vDirection.x + vToPotentialTarget.y * vDirection.y + vToPotentialTarget.z * vDirection.z )
				
				-- Author of this "increase over distance": Fudge, pretty proud of this :D 
				
				-- Calculate how much the width of the check can be higher than the starting point
				local max_increased_radius_from_distance = endRadius - startRadius
				
				-- Calculate how close the enemy is to the caster, in comparison to the total distance
				local pct_distance = enemy_distance_from_caster / flLength
				
				-- Calculate how much the width should be higher due to the distance of the enemy to the caster.
				local radius_increase_from_distance = max_increased_radius_from_distance * pct_distance
				
				if ( flSideAmount < startRadius + radius_increase_from_distance ) and ( enemy_distance_from_caster > 0.0 ) and ( enemy_distance_from_caster < flLength ) then
					table.insert(unitTable, enemy)
				end
			end
		end
	end

	return unitTable
end

-- thanks car
function FindUnitsInRectangle(team, from, to, width, teamfilter, typefilter, flagfilter)
    local units = FindUnitsInLine(team, from, to, nil, width, teamfilter, typefilter, flagfilter)
    local vd = Direction2D(to, from)
    for i = #units, 1, -1 do
        local unit = units[i]
        local cr = unit:GetPaddedCollisionRadius()
        local origin = unit:GetAbsOrigin()
        local vf = from + cr * vd
        local vt = to - cr * vd
        local vuf = Direction2D(vf, origin)
        local vut = Direction2D(vt, origin)
        if vd:Dot(vuf) > 0 or vd:Dot(vut) < 0 then
            table.remove(units, i)
        end
    end
    return units
end

function Direction2D(v1, v2)
    local dir = v2 - v1
    dir.z = 0
    return dir:Normalized()
end

--[[
==  Creates a telegraph box particle with the desired info
==	Box is saved to the unit's `__particles` table for removal on death

*	 Necessary
?	 Optional

*	info = {
*		duration = float,
*		callback = class.function, --> class:function( units ) -> units within the area on completion

?		length = int, 		( unit:GetBaseAttackRange() ),
?		width = int, 		( unit:GetAcquisitionRange() ),
?		position = Vector, 	( unit:GetOrigin() ),
?		mode = "forward", 	[ "forward": in front of the position, "centre": centered on the position ]
*	}
]]
LinkLuaModifier("__telegraph_box_modifier", "internal/telegraph_modifiers", LUA_MODIFIER_MOTION_NONE)
function CDOTA_BaseNPC:CreateTelegraphBoxAttack(info)
	-- how long the box is drawn for
	if not info.duration then return print("No duration given for Telegraph Box") end
	if not info.callback then return print("No callback given for Telegraph Box") end

	-- how long the box is (parallel to the forward direction)
	if not info.length then 
		info.length = self:GetAcquisitionRange()
		if not info.length then return print("Unit: "..self:GetUnitName().." has invalid Attack Range") end
	end

	-- how wide the box is (perpendicular to the forward direction)
	if not info.width then
		info.width = self:GetBaseAttackRange()
		if not info.width then return print("Unit: "..self:GetUnitName().." has invalid Acquisition Range") end
	end

	-- where to put the box
	if not info.position then info.position = self:GetOrigin() end

	-- what type of box to draw (forward generally for melee, centre for range)
	local modes = {forward = 1, centre = 1}
	if not info.mode or not modes[info.mode] then info.mode = "forward" end
	print("Mode: "..info.mode)

	-- create a modifier to handle the lifespan of the box
	local mod = self:AddNewModifier(self, nil, "__telegraph_box_modifier", {
		duration = info.duration,
		l = info.length,
		w = info.width,
		posX = info.position.x,
		posY = info.position.y,
		posZ = info.position.z,
		mode = info.mode
	})
	mod.__callback = info.callback

end