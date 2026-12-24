item_soul_siphon = class({})
LinkLuaModifier("modifier_item_soul_siphon", "items/item_soul_siphon", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_soul_siphon_passive", "items/item_soul_siphon", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_soul_siphon_active", "items/item_soul_siphon", LUA_MODIFIER_MOTION_NONE)
function item_soul_siphon:GetIntrinsicModifierName() return "modifier_item_soul_siphon" end
function item_soul_siphon:GetAOERadius() return self:GetSpecialValueFor("radius") end

function item_soul_siphon:OnSpellStart()
	if not IsServer() then return end
	if not self:GetCaster() then return end

	local mod = self:GetCaster():FindModifierByName("modifier_item_soul_siphon_passive")
	if not mod then return end

	self:GetCaster():AddNewModifier(
		self:GetCaster(), 
		self, 
		"modifier_item_soul_siphon_active", 
		{duration = self:GetSpecialValueFor("duration")}
	)

	EmitSoundOn("n_creep_SatyrTrickster.Cast", self:GetCaster())
end

--====================================================================================================================

modifier_item_soul_siphon = class({})
function modifier_item_soul_siphon:IsHidden() return true end
function modifier_item_soul_siphon:IsPermanent() return true end

function modifier_item_soul_siphon:OnCreated()
	self.armour = self:GetAbility():GetSpecialValueFor("armour")
	self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
	self.health = self:GetAbility():GetSpecialValueFor("health")
	self.mana = self:GetAbility():GetSpecialValueFor("mana")
	
	if IsServer() then
		local parent = self:GetParent()
		if parent:IsIllusion() or parent:IsClone() or parent:IsTempestDouble() or parent:IsMonkeyKingClone() then 
			return 
		end
        self.mod = parent:AddNewModifier(parent, self:GetAbility(), "modifier_item_soul_siphon_passive", {})
    end
end
function modifier_item_soul_siphon:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_soul_siphon:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_soul_siphon:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_soul_siphon:GetModifierHealthBonus() return self.health end
function modifier_item_soul_siphon:GetModifierManaBonus() return self.mana end
function modifier_item_soul_siphon:GetModifierPhysicalArmorBonus() return self.armour end

--====================================================================================================================

modifier_item_soul_siphon_passive = class({})
function modifier_item_soul_siphon_passive:IsHidden() return true end
function modifier_item_soul_siphon_passive:IsPermanent() return true end

function modifier_item_soul_siphon_passive:OnCreated()
	if IsServer() then
		self.radius = self:GetAbility():GetSpecialValueFor("radius")
		self.passive_redirect = self:GetAbility():GetSpecialValueFor("passive_redirect")/100
		self.active_redirect = self:GetAbility():GetSpecialValueFor("active_redirect")/100

		self.heal_id = GameMode:AddHealingFilter(function(event) return self:HealAdjust(event) end)
	end 
end
function modifier_item_soul_siphon_passive:OnDestroy() if IsServer() then GameMode:RemoveHealingFilter(self.heal_id) end end

function modifier_item_soul_siphon_passive:HealAdjust(event)
	local ability = event.entindex_inflictor_const and EntIndexToHScript(event.entindex_inflictor_const)
	if not ability or ability == self:GetAbility() then return true end

	local unit = event.entindex_target_const and EntIndexToHScript(event.entindex_target_const)
	local parent = self:GetParent()
	if unit:GetTeam() == parent:GetTeam() then return true end

	local distance = (unit:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D()
	if distance <= self.radius then

		local active = parent:HasModifier("modifier_item_soul_siphon_active")
		local self_heal
		if active then
			event.heal = event.heal * (1 - self.active_redirect) 
			self_heal = event.heal * self.active_redirect
			
			SendOverheadEventMessage(parent:GetPlayerOwner(), OVERHEAD_ALERT_HEAL, parent, self_heal, parent:GetPlayerOwner())
			local rope_fx = ParticleManager:CreateParticle("particles/soul_siphon_rope.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
			ParticleManager:SetParticleControl( rope_fx, 0, parent:GetAbsOrigin())
			ParticleManager:SetParticleControl( rope_fx, 1, unit:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(rope_fx)
		else
			event.heal = event.heal * (1 - self.passive_redirect) 
			self_heal = event.heal * self.passive_redirect
		end

		parent:Heal(self_heal, self:GetAbility())
		local heal_fx = ParticleManager:CreateParticle(
			"particles/items3_fx/octarine_core_lifesteal.vpcf", 
			PATTACH_ABSORIGIN_FOLLOW, 
			parent
		)
		ParticleManager:SetParticleControl(heal_fx, 0, parent:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(heal_fx)

		return true
	end

	return true
end

--====================================================================================================================

modifier_item_soul_siphon_active = class({})
function modifier_item_soul_siphon_active:IsHidden() return false end
function modifier_item_soul_siphon_active:IsPurgable() return false end
function modifier_item_soul_siphon_active:GetTexture() return "item_soul_siphon" end
--function modifier_item_soul_siphon_active:GetStatusEffectName() return "particles/units/heroes/hero_pugna/pugna_decrepify.vpcf" end
function modifier_item_soul_siphon_active:OnCreated()
	if not IsServer() then return end

	self.core = ParticleManager:CreateParticle(
		"particles/soul_siphon_overhead_core.vpcf",
		PATTACH_OVERHEAD_FOLLOW,
		self:GetParent()
	)
	ParticleManager:SetParticleControlEnt(self.core, 0, self:GetParent(), PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
	ParticleManager:SetParticleControlEnt(self.core, 4, self:GetParent(), PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
	ParticleManager:SetParticleControl(self.core, 1, Vector(250, 0, 0))

	self.rays = ParticleManager:CreateParticle(
		"particles/soul_siphon_overhead_rays.vpcf",
		PATTACH_OVERHEAD_FOLLOW,
		self:GetParent()
	)
	ParticleManager:SetParticleControlEnt(self.rays, 0, self:GetParent(), PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
	ParticleManager:SetParticleControlEnt(self.rays, 4, self:GetParent(), PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
end

function modifier_item_soul_siphon_active:OnDestroy()
	if IsServer() then
		ParticleManager:DestroyParticle(self.core, true)
		ParticleManager:ReleaseParticleIndex(self.core)
		ParticleManager:DestroyParticle(self.rays, false)
		ParticleManager:ReleaseParticleIndex(self.rays)
	end
end