item_warding_banner = class({})
LinkLuaModifier("modifier_item_warding_banner", "items/item_warding_banner", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_warding_banner_active", "items/item_warding_banner", LUA_MODIFIER_MOTION_NONE)
function item_warding_banner:GetIntrinsicModifierName() return "modifier_item_warding_banner" end

function item_warding_banner:GetAOERadius() return self:GetSpecialValueFor("aura_radius") end

function item_warding_banner:OnSpellStart()
    if not IsServer() then return end
    if self.banner ~= nil then UTIL_Remove(self.banner) end

    local caster = self:GetCaster()

    self.banner = CreateUnitByName(
        "npc_dota_warding_banner", 
        self:GetCursorPosition(), 
        true, 
        caster, 
        caster:GetPlayerOwner(), 
        caster:GetTeam()
    )

    self.banner:AddNewModifier(
        caster,
        self,
        "modifier_item_warding_banner_active",
        {duration = self:GetSpecialValueFor("aura_duration")}
    )

    local burst = ParticleManager:CreateParticle(
        "particles/dev/library/base_dust_hit_burst.vpcf", 
        PATTACH_WORLDORIGIN, 
        nil
    )
    ParticleManager:SetParticleControl(burst, 0, self:GetCursorPosition())
    ParticleManager:ReleaseParticleIndex(burst)

    local sound = "DOTA_Item.MinotaurHorn.Cast"
    if RandomInt(1, 15) == 1 then sound = "soundboard.2022.horn" end

    EmitSoundOnLocationWithCaster(self:GetCursorPosition(), sound, caster)
end

--====================================================================================================================

modifier_item_warding_banner = class({})
function modifier_item_warding_banner:IsHidden() return false end
function modifier_item_warding_banner:IsPermanent() return self.main end
function modifier_item_warding_banner:GetTexture() return "item_warding_banner" end

function modifier_item_warding_banner:IsAura() return self.main end
function modifier_item_warding_banner:GetModifierAura() return "modifier_item_warding_banner" end
function modifier_item_warding_banner:GetAuraRadius() return self.aura_radius end
function modifier_item_warding_banner:GetAuraDuration() return 0.1 end
function modifier_item_warding_banner:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_warding_banner:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_warding_banner:GetAuraSearchFlags() return 0 end

function modifier_item_warding_banner:OnCreated(kv)
    self.main = kv.isProvidedByAura ~= 1
    self.aura_radius = self:GetAbility():GetSpecialValueFor("passive_aura_radius")

    self.health_regen = self:GetAbility():GetSpecialValueFor("passive_health_regen")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("passive_mana_regen")
    self.armour = self:GetAbility():GetSpecialValueFor("passive_armour")
end

function modifier_item_warding_banner:OnDestroy()
    if IsServer() then
        if self:GetAbility().banner ~= nil then
            UTIL_Remove(self:GetAbility().banner)
        end
    end
end

function modifier_item_warding_banner:DeclareFunctions()
	return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

function modifier_item_warding_banner:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_warding_banner:GetModifierConstantManaRegen() return self.mana_regen end
function modifier_item_warding_banner:GetModifierPhysicalArmorBonus() return self.armour end

--====================================================================================================================

modifier_item_warding_banner_active = class({})
function modifier_item_warding_banner_active:IsPurgable() return false end
function modifier_item_warding_banner_active:GetTexture() return "item_warding_banner" end
function modifier_item_warding_banner_active:GetEffectName() return "particles/warding_banner_healing.vpcf" end
function modifier_item_warding_banner_active:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_warding_banner_active:IsAura() return self.main end
function modifier_item_warding_banner_active:GetModifierAura() return "modifier_item_warding_banner_active" end
function modifier_item_warding_banner_active:GetAuraRadius() return self.aura_radius end
function modifier_item_warding_banner_active:GetAuraDuration() return 0.5 end
function modifier_item_warding_banner_active:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_warding_banner_active:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_warding_banner_active:GetAuraSearchFlags() return 0 end

function modifier_item_warding_banner_active:OnCreated(kv)
	self.main = kv.isProvidedByAura ~= 1
    self.health_regen = self:GetAbility():GetSpecialValueFor("aura_health_regen")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("aura_mana_regen")
    self.armour = self:GetAbility():GetSpecialValueFor("aura_armour")

    if not IsServer() then return end
    if not self.main then return end 
        
    self:GetParent():FaceTowards(self:GetParent():GetAbsOrigin() + Vector(0,-1,0)) 
    self.aura_radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:CreateVisuals()
end

function modifier_item_warding_banner_active:OnDestroy()
	if self.main and IsServer() then 
        self:GetAbility().banner = nil
        UTIL_Remove( self:GetParent() )
    end
end

function modifier_item_warding_banner_active:CheckState()
    if self.main then 
        return {
		    [MODIFIER_STATE_UNSELECTABLE] = true,
		    [MODIFIER_STATE_NO_HEALTH_BAR] = true,
		    [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
            [MODIFIER_STATE_INVULNERABLE] = true,
            [MODIFIER_STATE_NO_UNIT_COLLISION] = true
        }
    else return {} end
end

function modifier_item_warding_banner_active:DeclareFunctions()
	return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

function modifier_item_warding_banner_active:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_warding_banner_active:GetModifierConstantManaRegen() return self.mana_regen end
function modifier_item_warding_banner_active:GetModifierPhysicalArmorBonus() return self.armour end

function modifier_item_warding_banner_active:CreateVisuals()
    local ring = ParticleManager:CreateParticle( 
        "particles/warding_banner_ring.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent() 
    )
	ParticleManager:SetParticleControl( ring, 1, Vector( self.aura_radius/3.5, 0, 0 ) )
	self:AddParticle(
		ring,
		false,
		false,
		-1,
		false,
		false
	)
    ParticleManager:ReleaseParticleIndex(ring)

    local dust = ParticleManager:CreateParticle( 
        "particles/warding_banner_dust.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent() 
    )
	self:AddParticle(
		dust,
		false,
		false,
		-1,
		false,
		false
	)
    ParticleManager:ReleaseParticleIndex(dust)
end