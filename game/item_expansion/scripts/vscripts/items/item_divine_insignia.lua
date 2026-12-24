item_divine_insignia = class({})
LinkLuaModifier("modifier_item_divine_insignia", "items/item_divine_insignia", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_divine_insignia_bonus", "items/item_divine_insignia", LUA_MODIFIER_MOTION_NONE)
function item_divine_insignia:GetIntrinsicModifierName() return "modifier_item_divine_insignia" end

function item_divine_insignia:OnOwnerDied()
	local owner = self:GetOwner()

    if owner:IsCreepHero() then
        owner:DropItemAtPositionImmediate(self, owner:GetAbsOrigin())
        self:SetPurchaser(nil)
    end

	if not owner:IsRealHero() or owner:IsClone() then return end
	
	if not owner:IsReincarnating() then
		owner:DropItemAtPositionImmediate(self, owner:GetAbsOrigin())
        self:SetPurchaser(nil)
	end
end

function item_divine_insignia:OnSpellStart()
    if not IsServer() then return end
    self.bonus_mod:StartIntervalThink(self:GetSpecialValueFor("duration"))
    self.bonus_mod.active = true
    self.bonus_mod:SetDuration(self:GetSpecialValueFor("duration")+0.1, true)
    self:GetCaster():CalculateStatBonus(true)

    EmitSoundOn("Hero_ArcWarden.RuneForge.Cast", self:GetCaster())
    local ring_fx = ParticleManager:CreateParticle(
        "particles/econ/events/battlecup/battle_cup_fall_destroy_ring.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetCaster()
    )
    ParticleManager:SetParticleControl(ring_fx, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(ring_fx)
end

--====================================================================================================================

modifier_item_divine_insignia = class({})
function modifier_item_divine_insignia:IsHidden() return true end
function modifier_item_divine_insignia:IsPermanent() return true end
function modifier_item_divine_insignia:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_divine_insignia:OnCreated()
    self.stats = self:GetAbility():GetSpecialValueFor("all_stats")
    if not IsServer() then return end
    if self:GetParent():IsIllusion() or self:GetParent():IsCreepHero() or self:GetParent():IsMonkeyKingClone() then return end

    self.bonus = self:GetParent():AddNewModifier(
        self:GetParent(), 
        self:GetAbility(), 
        "modifier_item_divine_insignia_bonus", 
        {}
    )
    self:GetAbility().bonus_mod = self.bonus
end
function modifier_item_divine_insignia:OnDestroy() if self.bonus ~= nil then self.bonus:Destroy() end end
function modifier_item_divine_insignia:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_EVENT_ON_DEATH
    }
end

function modifier_item_divine_insignia:GetModifierBonusStats_Strength() return self.stats end
function modifier_item_divine_insignia:GetModifierBonusStats_Agility() return self.stats end
function modifier_item_divine_insignia:GetModifierBonusStats_Intellect() return self.stats end

--====================================================================================================================

modifier_item_divine_insignia_bonus = class({})
function modifier_item_divine_insignia_bonus:IsHidden()
    return self:GetRemainingTime() < 0.1
end
function modifier_item_divine_insignia_bonus:IsPurgable() return false end
function modifier_item_divine_insignia_bonus:GetTexture() return "item_divine_insignia" end
function modifier_item_divine_insignia_bonus:RemoveOnDeath() return false end

function modifier_item_divine_insignia_bonus:OnCreated()
    self.active = false
    self.bonus = self:GetAbility():GetSpecialValueFor("primary_bonus")/100
    self.universal = self:GetAbility():GetSpecialValueFor("universal_bonus")/100
    self.increase = self:GetAbility():GetSpecialValueFor("increase")
    self.model_scale = self:GetAbility():GetSpecialValueFor("model_scale")

    if IsServer() then 
        self.prime = self:GetParent():GetPrimaryAttribute()
        self:SetHasCustomTransmitterData(true)
    end
end

function modifier_item_divine_insignia_bonus:OnIntervalThink()
    self.active = false
    self:SetDuration(-1, true)
    self:GetParent():CalculateStatBonus(true)
    self:StartIntervalThink(-1)
end

function modifier_item_divine_insignia_bonus:AddCustomTransmitterData() return {prime = self.prime} end
function modifier_item_divine_insignia_bonus:HandleCustomTransmitterData( data ) 
	if data.prime ~= nil and self.prime ~= data.prime then self.prime = data.prime end
end

function modifier_item_divine_insignia_bonus:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_item_divine_insignia_bonus:GetModifierBonusStats_Strength()
    if self.prime == DOTA_ATTRIBUTE_STRENGTH or self.prime == DOTA_ATTRIBUTE_ALL then
        if self.skip then return 0 end
    
        self.skip = true
        local stat = self:GetParent():GetStrength()
        self.skip = false
    
        local bonus = self.bonus
        if self.prime == DOTA_ATTRIBUTE_ALL then bonus = self.universal end

        if self.active then 
            return stat * bonus * self.increase
        else return stat * bonus end
    else return 0 end
end

function modifier_item_divine_insignia_bonus:GetModifierBonusStats_Agility()
    if self.prime == DOTA_ATTRIBUTE_AGILITY or self.prime == DOTA_ATTRIBUTE_ALL then
        if self.skip then return 0 end
    
        self.skip = true
        local stat = self:GetParent():GetAgility()
        self.skip = false

        local bonus = self.bonus
        if self.prime == DOTA_ATTRIBUTE_ALL then bonus = self.universal end

        if self.active then 
            return stat * bonus * self.increase
        else return stat * bonus end
    else return 0 end
end

function modifier_item_divine_insignia_bonus:GetModifierBonusStats_Intellect()
    if self.prime == DOTA_ATTRIBUTE_INTELLECT or self.prime == DOTA_ATTRIBUTE_ALL then
        if self.skip then return 0 end
    
        self.skip = true
        local stat = self:GetParent():GetIntellect(true)
        self.skip = false

        local bonus = self.bonus
        if self.prime == DOTA_ATTRIBUTE_ALL then bonus = self.universal end

        if self.active then 
            return stat * bonus * self.increase
        else return stat * bonus end
    else return 0 end
end

function modifier_item_divine_insignia_bonus:GetModifierModelScale()
    if self.active then return self.model_scale else return 0 end
end