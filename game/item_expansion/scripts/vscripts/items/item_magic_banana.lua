item_magic_banana = class({})
LinkLuaModifier("modifier_item_magic_banana", "items/item_magic_banana", LUA_MODIFIER_MOTION_NONE)

function item_magic_banana:OnSpellStart()
    if IsServer() then
        if self:GetCaster():GetHealthPercent() > 99 and self:GetCaster():GetManaPercent() > 99 then
            EmitSoundOnClient("General.InvalidTarget_Invulnerable", self:GetCaster():GetPlayerOwner())
            return
        end
    end

    local mod = self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_item_magic_banana",
        {duration = self:GetSpecialValueFor("duration")}
    )

    local ring_fx = ParticleManager:CreateParticle( 
        "particles/magic_banana_ring.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetCaster()
    )
    ParticleManager:SetParticleControl(ring_fx, 0, self:GetParent():GetAbsOrigin())

    local fling_fx = ParticleManager:CreateParticle( 
        "particles/magic_banana_fling.vpcf", 
        PATTACH_CUSTOMORIGIN, 
        self:GetCaster()
    )
    ParticleManager:SetParticleControl(fling_fx, 0, self:GetParent():GetAbsOrigin() + Vector(0,0,100))

    EmitSoundOn("Hero_Venomancer.Taunt.Banana", self:GetCaster())

    if IsServer() then
        self:SetCurrentCharges( self:GetCurrentCharges() - 1)
        if self:GetCurrentCharges() <= 0 then 
            Timers:CreateTimer(function() self:GetCaster():RemoveItem(self) end)
        end
    end
end

--====================================================================================================================

modifier_item_magic_banana = class({})
function modifier_item_magic_banana:IsPurgable() return true end
function modifier_item_magic_banana:GetTexture() return "item_magic_banana" end

function modifier_item_magic_banana:OnCreated()
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("mana_regen")

    if not IsServer() then return end
    local regen_fx = ParticleManager:CreateParticle( 
        "particles/magic_banana_regen.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent() 
    )
	ParticleManager:SetParticleControl( regen_fx, 1, Vector( self:GetParent():GetHullRadius(), 0, 0 ) )
	self:AddParticle(
		regen_fx,
		false,
		false,
		-1,
		false,
        false
    )	
end

function modifier_item_magic_banana:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end
function modifier_item_magic_banana:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_magic_banana:GetModifierConstantManaRegen() return self.mana_regen end