item_artisan_keepsake = class({})
LinkLuaModifier("modifier_item_artisan_keepsake", "items/item_artisan_keepsake", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_artisan_keepsake_active", "items/item_artisan_keepsake", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_artisan_keepsake_aura", "items/item_artisan_keepsake", LUA_MODIFIER_MOTION_NONE)
function item_artisan_keepsake:GetIntrinsicModifierName() return "modifier_item_artisan_keepsake" end

function item_artisan_keepsake:GetAOERadius()
	if IsServer() then return 0 else
		return self:GetSpecialValueFor("radius")
	end
end

function item_artisan_keepsake:OnSpellStart()
    if not IsServer() then return end
    if self:GetCursorTarget() == nil then return end
    
    self:GetCursorTarget():AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_artisan_keepsake_active", 
        {duration = self:GetSpecialValueFor("duration")}
    )

    EmitSoundOn("DOTA_Item.RepairKit.Target", self:GetCursorTarget())
end

--====================================================================================================================

modifier_item_artisan_keepsake = class({})
function modifier_item_artisan_keepsake:IsHidden() return true end
function modifier_item_artisan_keepsake:IsPermanent() return true end
function modifier_item_artisan_keepsake:GetTexture() return "item_artisan_keepsake" end
function modifier_item_artisan_keepsake:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_artisan_keepsake:IsAura() return not self:GetParent():IsIllusion() end
function modifier_item_artisan_keepsake:GetModifierAura() return "modifier_item_artisan_keepsake_aura" end
function modifier_item_artisan_keepsake:GetAuraRadius() return self.aura_radius end
function modifier_item_artisan_keepsake:GetAuraDuration() return 0.5 end
function modifier_item_artisan_keepsake:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_artisan_keepsake:GetAuraSearchType() return DOTA_UNIT_TARGET_BUILDING end
function modifier_item_artisan_keepsake:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NONE end

function modifier_item_artisan_keepsake:OnCreated()
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.armour = self:GetAbility():GetSpecialValueFor("armour")
    self.aura_radius = self:GetAbility():GetSpecialValueFor("radius") - 80 -- tower hitbox is fucked
    self.aura_regen = self:GetAbility():GetSpecialValueFor("aura_regen")
    if IsServer() then self:StartIntervalThink(0.5) end  
end

-- I used to use the aura to determine if a building was nearby, but then it was buggy with multiple people
function modifier_item_artisan_keepsake:OnIntervalThink()
    local parent = self:GetParent()
    local buildings = FindUnitsInRadius(
        parent:GetTeam(), 
        parent:GetAbsOrigin(), 
        nil, 
        self.aura_radius, 
        DOTA_UNIT_TARGET_TEAM_FRIENDLY, 
        DOTA_UNIT_TARGET_BUILDING, 
        DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 
        FIND_ANY_ORDER, 
        false
    )
    if #buildings > 0 then self:SetStackCount(1) else self:SetStackCount(0) end
end

function modifier_item_artisan_keepsake:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_artisan_keepsake:GetModifierConstantHealthRegen()
    if self:GetStackCount() >= 1 then return self.health_regen + self.aura_regen
    else return self.health_regen end
end
function modifier_item_artisan_keepsake:GetModifierConstantManaRegen()
    if self:GetStackCount() >= 1 then return self.aura_regen else return 0 end
end
function modifier_item_artisan_keepsake:GetModifierPhysicalArmorBonus() return self.armour end

--====================================================================================================================

modifier_item_artisan_keepsake_active = class({})
function modifier_item_artisan_keepsake_active:IsPurgable() return false end
function modifier_item_artisan_keepsake_active:GetTexture() return "item_repair_kit" end
function modifier_item_artisan_keepsake_active:OnCreated() 
    self.regen = self:GetAbility():GetSpecialValueFor("active_regen")

    local p_name = "particles/items5_fx/repair_kit.vpcf"
    if self:GetParent():IsFort() then 
        p_name = "particles/items5_fx/repair_kit_ancient.vpcf"
    end
    local fx = ParticleManager:CreateParticle( p_name, PATTACH_WORLDORIGIN, self:GetParent() )
    ParticleManager:SetParticleControl(fx, 1, self:GetParent():GetAbsOrigin())
    self:AddParticle( fx, true, false, 0, false, false )
end
function modifier_item_artisan_keepsake_active:DeclareFunctions() return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT} end
function modifier_item_artisan_keepsake_active:GetModifierConstantHealthRegen() return self.regen end

--====================================================================================================================

modifier_item_artisan_keepsake_aura = class({})
function modifier_item_artisan_keepsake_aura:IsPurgable() return false end
function modifier_item_artisan_keepsake_aura:GetTexture() return "item_artisan_keepsake" end

function modifier_item_artisan_keepsake_aura:OnCreated()
    self.caster = self:GetCaster()
    self.reduction = self:GetAbility():GetSpecialValueFor("reduction")

    local p_name = "particles/items5_fx/repair_kit_regen.vpcf"
    if self:GetParent():IsFort() then 
        p_name = "particles/items5_fx/repair_kit_ancient_regen.vpcf"
    end
    local fx = ParticleManager:CreateParticle( p_name, PATTACH_WORLDORIGIN, self:GetParent() )
    ParticleManager:SetParticleControl(fx, 1, self:GetParent():GetAbsOrigin())
    self:AddParticle( fx, true, false, 0, false, false )
end

function modifier_item_artisan_keepsake_aura:DeclareFunctions() return {MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE} end
function modifier_item_artisan_keepsake_aura:GetModifierIncomingDamage_Percentage(keys)
    if not IsServer() then return 0 end

    if not self:GetCaster():HasModifier("modifier_item_artisan_keepsake") then
        self:Destroy()
        return 0
    end

    if keys.damage_type == DAMAGE_TYPE_PURE or bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then
        return 0 
    end

    return -self.reduction
end