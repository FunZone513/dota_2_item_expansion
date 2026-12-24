item_shine_blade = class({})
LinkLuaModifier("modifier_item_shine_blade", "items/item_shine_blade", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shine_blade_glow", "items/item_shine_blade", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_item_shine_blade_debuff", "items/item_shine_blade", LUA_MODIFIER_MOTION_HORIZONTAL)
function item_shine_blade:GetIntrinsicModifierName() return "modifier_item_shine_blade" end

function item_shine_blade:GetCastRange() return self:GetSpecialValueFor("radius") end

function item_shine_blade:OnSpellStart()
    self:GetCaster():AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_shine_blade_glow", 
        {duration = self:GetSpecialValueFor("duration")}
    )
end

--====================================================================================================================

modifier_item_shine_blade = class({})
function modifier_item_shine_blade:IsHidden() return true end
function modifier_item_shine_blade:IsPermanent() return true end
function modifier_item_shine_blade:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_shine_blade:OnCreated()
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.atk_speed = self:GetAbility():GetSpecialValueFor("atk_speed")
end

function modifier_item_shine_blade:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_item_shine_blade:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_shine_blade:GetModifierAttackSpeedBonus_Constant() return self.atk_speed end

--====================================================================================================================

modifier_item_shine_blade_glow = class({})
function modifier_item_shine_blade_glow:IsHidden() return false end
function modifier_item_shine_blade_glow:IsPurgable() return true end
function modifier_item_shine_blade_glow:GetTexture() return "item_shine_blade" end
function modifier_item_shine_blade_glow:GetEffectName() return "particles/shine_blade_glow.vpcf" end
function modifier_item_shine_blade_glow:GetEffectAttachType() return PATTACH_CENTER_FOLLOW end

function modifier_item_shine_blade_glow:IsAura() return true end
function modifier_item_shine_blade_glow:GetModifierAura() return "modifier_truesight" end
function modifier_item_shine_blade_glow:GetAuraRadius() return self.radius end
function modifier_item_shine_blade_glow:GetAuraDuration() return 0.1 end
function modifier_item_shine_blade_glow:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_shine_blade_glow:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_shine_blade_glow:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end

function modifier_item_shine_blade_glow:OnCreated(kv)
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
    self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.duration = self:GetAbility():GetSpecialValueFor("debuff_duration")

    local ring = ParticleManager:CreateParticle( 
        "particles/shine_blade_glow_ring.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent()
    )
    ParticleManager:SetParticleControl(ring, 2, Vector(self.radius, 0, 0))
    self:AddParticle(ring, true, false, 1, false, false)
end

function modifier_item_shine_blade_glow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PURE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_item_shine_blade_glow:GetModifierMoveSpeedBonus_Percentage() return self.movespeed end

function modifier_item_shine_blade_glow:GetModifierProcAttack_BonusDamage_Pure(keys)
    if not IsServer() then return end

    if keys.target:IsInvisible() then
        SendOverheadEventMessage(
            nil,
            OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, 
            keys.target, 
            self.bonus_damage,
            nil
        )
        return self.bonus_damage

    else return 0 end
end

function modifier_item_shine_blade_glow:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker == self:GetParent() then 
        keys.target:AddNewModifier(
            self:GetParent(), 
            self:GetAbility(), 
            "modifier_item_shine_blade_debuff", 
            {duration = self.duration}
        )
    end
end

--====================================================================================================================

modifier_item_shine_blade_debuff = class({})
function modifier_item_shine_blade_debuff:IsHidden() return false end
function modifier_item_shine_blade_debuff:IsPurgable() return true end
function modifier_item_shine_blade_debuff:IsDebuff() return true end
function modifier_item_shine_blade_debuff:GetTexture() return "item_shine_blade" end
function modifier_item_shine_blade_debuff:OnCreated()
    if IsServer() then
        self.truesight = self:GetParent():AddNewModifier(
            self:GetCaster(), 
            self:GetAbility(), 
            "modifier_truesight", 
            {}
        )
    end
end
function modifier_item_shine_blade_debuff:OnDestroy() if IsServer() then if self.truesight then self.truesight:Destroy() end end end
function modifier_item_shine_blade_debuff:DeclareFunctions() return {MODIFIER_PROPERTY_PROVIDES_FOW_POSITION} end
function modifier_item_shine_blade_debuff:GetModifierProvidesFOWVision()
    if self:GetParent():IsInvisible() then return 1 else return 0 end
end