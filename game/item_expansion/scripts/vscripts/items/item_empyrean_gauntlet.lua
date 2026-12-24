item_empyrean_gauntlet = class({})
LinkLuaModifier("modifier_item_empyrean_gauntlet", "items/item_empyrean_gauntlet", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_empyrean_gauntlet_bonus", "items/item_empyrean_gauntlet", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_empyrean_gauntlet_active", "items/item_empyrean_gauntlet", LUA_MODIFIER_MOTION_NONE)
function item_empyrean_gauntlet:GetIntrinsicModifierName() return "modifier_item_empyrean_gauntlet" end

function item_empyrean_gauntlet:OnSpellStart()
    self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_item_empyrean_gauntlet_active",
        {duration = self:GetSpecialValueFor("duration")}
    )

    EmitSoundOn("Hero_EmberSpirit.FlameGuard.Cast", self:GetCaster())
end

--====================================================================================================================

modifier_item_empyrean_gauntlet = class({})
function modifier_item_empyrean_gauntlet:IsHidden() return true end
function modifier_item_empyrean_gauntlet:IsPermanent() return true end
function modifier_item_empyrean_gauntlet:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_empyrean_gauntlet:OnCreated()
    self.str = self:GetAbility():GetSpecialValueFor("str")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.armour = self:GetAbility():GetSpecialValueFor("armour")

    if IsServer() then 
        self.bonus_mod = self:GetParent():AddNewModifier(
            self:GetParent(),
            self:GetAbility(),
            "modifier_item_empyrean_gauntlet_bonus",
            {}
        )
    end
end

function modifier_item_empyrean_gauntlet:OnDestroy()
    if IsServer() then if self.bonus_mod then self.bonus_mod:Destroy() end end
end

function modifier_item_empyrean_gauntlet:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_empyrean_gauntlet:GetModifierBonusStats_Strength() return self.str end
function modifier_item_empyrean_gauntlet:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_empyrean_gauntlet:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_empyrean_gauntlet:GetModifierPhysicalArmorBonus() return self.armour end

--====================================================================================================================

modifier_item_empyrean_gauntlet_bonus = class({})
function modifier_item_empyrean_gauntlet_bonus:IsPurgable() return false end
function modifier_item_empyrean_gauntlet_bonus:GetTexture() return "item_empyrean_gauntlet" end
function modifier_item_empyrean_gauntlet_bonus:RemoveOnDeath() return false end
function modifier_item_empyrean_gauntlet_bonus:OnCreated() 
    self.hp_damage = self:GetAbility():GetSpecialValueFor("hp_damage")/100 
    self.illu = self:GetAbility():GetSpecialValueFor("illu_damage")/100 
end
function modifier_item_empyrean_gauntlet_bonus:DeclareFunctions() return {MODIFIER_PROPERTY_BASEATTACK_BONUSDAMAGE} end
function modifier_item_empyrean_gauntlet_bonus:GetModifierBaseAttack_BonusDamage()
    if self:GetParent():IsIllusion() then return self.illu * self:GetParent():GetMaxHealth() end
    return self.hp_damage * self:GetParent():GetMaxHealth()
end

--====================================================================================================================

modifier_item_empyrean_gauntlet_active = class({})
function modifier_item_empyrean_gauntlet_active:IsPurgable() return true end
function modifier_item_empyrean_gauntlet_active:GetTexture() return "item_empyrean_gauntlet" end

function modifier_item_empyrean_gauntlet_active:OnCreated()
    local str = self:GetCaster():GetStrength()
    local base = self:GetAbility():GetSpecialValueFor("base_shield")
    local bonus = self:GetAbility():GetSpecialValueFor("str_shield")

    if not IsServer() then return end

    self.shield = math.ceil(base + (str * bonus))
    self:SetHasCustomTransmitterData(true)

    local shield_fx = ParticleManager:CreateParticle( 
        "particles/econ/items/ember_spirit/ember_ti9/ember_ti9_flameguard_shield.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent()
    )
    ParticleManager:SetParticleControl(shield_fx, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControlEnt(shield_fx, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
    self:AddParticle( shield_fx, true, false, 0, false, false)
end
function modifier_item_empyrean_gauntlet_active:OnRefresh() self:OnCreated() end

function modifier_item_empyrean_gauntlet_active:AddCustomTransmitterData() return {shield = self.shield} end
function modifier_item_empyrean_gauntlet_active:HandleCustomTransmitterData(data) self.shield = data.shield end

function modifier_item_empyrean_gauntlet_active:OnIntervalThink() 
    if self.shield <= 0 then 
        self:Destroy()
    else self:SendBuffRefreshToClients() end
end
function modifier_item_empyrean_gauntlet_active:DeclareFunctions() return {MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT} end

function modifier_item_empyrean_gauntlet_active:GetModifierIncomingDamageConstant(keys)
    if not IsServer() then return self.shield end

    self.shield = math.floor(self.shield - keys.damage)
    self:StartIntervalThink(FrameTime())

    if self.shield <= 0 then return keys.damage + self.shield else return -keys.damage end
end