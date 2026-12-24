item_manacopia = class({})
LinkLuaModifier("modifier_item_manacopia", "items/item_manacopia", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_manacopia_bonus", "items/item_manacopia", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_manacopia_active", "items/item_manacopia", LUA_MODIFIER_MOTION_NONE)
function item_manacopia:GetIntrinsicModifierName() return "modifier_item_manacopia" end

function item_manacopia:OnSpellStart()
    self:GetCaster():AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_manacopia_active", 
        {duration = self:GetSpecialValueFor("duration")}
    )

    self:GetCaster():EmitSoundParams("DOTA_Item.Bloodstone.Cast", 1.2, 1, 0)
end

--====================================================================================================================

modifier_item_manacopia = class({})
function modifier_item_manacopia:IsHidden() return true end
function modifier_item_manacopia:IsPermanent() return true end
function modifier_item_manacopia:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_manacopia:OnCreated()
    local ability = self:GetAbility()
    self.mana_regen = ability:GetSpecialValueFor("mana_regen")
    self.int = ability:GetSpecialValueFor("int")

    if IsServer() then 
        self.mod = self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_item_manacopia_bonus", {})
    end
end
function modifier_item_manacopia:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end

function modifier_item_manacopia:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_manacopia:GetModifierConstantManaRegen() return self.mana_regen end
function modifier_item_manacopia:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_manacopia:GetModifierBonusStats_Strength() return self.str end
function modifier_item_manacopia:GetModifierPhysicalArmorBonus() return self.armour end

--====================================================================================================================

modifier_item_manacopia_bonus = class({})
function modifier_item_manacopia_bonus:IsHidden() return true end
function modifier_item_manacopia_bonus:IsPermanent() return true end
function modifier_item_manacopia_bonus:OnCreated()
    self.spell_amp = self:GetAbility():GetSpecialValueFor("spell_amp")
    self.mana_regen_amp = self:GetAbility():GetSpecialValueFor("mana_regen_amp")
    self.bonus = self:GetAbility():GetSpecialValueFor("spell_amp_bonus")
end

function modifier_item_manacopia_bonus:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE_UNIQUE,
        MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE_UNIQUE
    }
end

function modifier_item_manacopia_bonus:GetModifierSpellAmplify_PercentageUnique() 
    return self.spell_amp + (self.bonus * (self:GetParent():GetMana()/self:GetParent():GetMaxMana()))
end
function modifier_item_manacopia_bonus:GetModifierMPRegenAmplify_Percentage_Unique() return self.mana_regen_amp end

--====================================================================================================================

modifier_item_manacopia_active = class({})
function modifier_item_manacopia_active:IsPurgable() return false end
function modifier_item_manacopia_active:GetTexture() return "item_manacopia" end
function modifier_item_manacopia_active:GetEffectName() return "particles/manacopia.vpcf" end
function modifier_item_manacopia_active:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

function modifier_item_manacopia_active:OnCreated()
    if not IsServer() then return end 
    self.conversion = self:GetAbility():GetSpecialValueFor("perc_to_mana")/100
    self.creep_conversion = 1- self:GetAbility():GetSpecialValueFor("creep_conversion")/100 

    local vfx = ParticleManager:CreateParticle("particles/manacopia.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(vfx, 2, self:GetParent():GetAbsOrigin())
    self:AddParticle(vfx, true, false, 1, false, true)
    --ParticleManager:ReleaseParticleIndex(vfx)
end

function modifier_item_manacopia_active:DeclareFunctions() return {MODIFIER_EVENT_ON_TAKEDAMAGE} end
function modifier_item_manacopia_active:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if not keys.inflictor or keys.inflictor == nil then return end
    if keys.inflictor:IsItem() then return end
    
    local filter = {
        bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS,
        bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_MAGIC_AUTO_ATTACK) == DOTA_DAMAGE_FLAG_MAGIC_AUTO_ATTACK,
        bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK) == DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK,
        bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_ATTACK_MODIFIER) == DOTA_DAMAGE_FLAG_HPLOSS,
    }
    for _,flag in ipairs(filter) do if flag then return end end
    --if keys.damage_type ~= DAMAGE_TYPE_MAGICAL then return end

    local mana = keys.damage * self.conversion
    if not keys.unit:IsConsideredHero() then mana = mana * self.creep_conversion end
    mana = math.floor(mana)
    if mana < 1 then return end

    if self:GetCaster() and self:GetCaster():IsAlive() then 
        self:GetCaster():GiveMana(mana)

        SendOverheadEventMessage(
            nil,
            OVERHEAD_ALERT_MANA_ADD,
            self:GetCaster(), 
            mana, 
            self:GetCaster():GetPlayerOwner()
        )

        local mfx = ParticleManager:CreateParticle("particles/manacopia_c.vpcf", PATTACH_CENTER_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControl(mfx, 1, self:GetParent():GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex(mfx)
    end
end