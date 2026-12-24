item_soul_mirror = class({})
LinkLuaModifier("modifier_item_soul_mirror", "items/item_soul_mirror", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_soul_mirror_illusion", "items/item_soul_mirror", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_item_soul_mirror_i_frame", "items/item_soul_mirror", LUA_MODIFIER_MOTION_NONE)
function item_soul_mirror:GetIntrinsicModifierName() return "modifier_item_soul_mirror" end

function item_soul_mirror:OnSpellStart()
    local target = self:GetCursorTarget()
    local caster = self:GetCaster()
    if not target then target = caster end

    if target:GetTeamNumber() ~= caster:GetTeamNumber() then
	    if target:TriggerSpellAbsorb(self) then return nil end
    
    else
        -- if cast on ally, imitate manta
        ProjectileManager:ProjectileDodge(target)
        target:AddNewModifier(caster, self, "modifier_item_soul_mirror_i_frame", {duration = self:GetSpecialValueFor("ally_i_frame")})
    end

    local illus = CreateIllusions(
        caster, 
        target, 
        {
            outgoing_damage = self:GetSpecialValueFor("illu_damage"),
            incoming_damage = self:GetSpecialValueFor("illu_taken"),
            bounty_base = self:GetSpecialValueFor("bounty"),
            outgoing_damage_structure = 0,
            outgoing_damage_rosh = 0,
            duration = self:GetSpecialValueFor("duration")
        }, 
        1, 
        10, 
        false, 
        true
    )

    illus[1]:AddNewModifier(caster, self, "modifier_item_soul_mirror_illusion", {})
    illus[1]:AddNewModifier(caster, self, "modifier_item_soul_mirror_i_frame", {duration = self:GetSpecialValueFor("i_frame")})
    
    EmitSoundOn("Hero_Terrorblade.Reflection", target)
end

--====================================================================================================================

modifier_item_soul_mirror = class({})
function modifier_item_soul_mirror:IsHidden() return true end
function modifier_item_soul_mirror:IsPermanent() return true end
function modifier_item_soul_mirror:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_soul_mirror:OnCreated() 
    self.stats = self:GetAbility():GetSpecialValueFor("all")
    self.health = self:GetAbility():GetSpecialValueFor("health")
    self.mana = self:GetAbility():GetSpecialValueFor("mana")
end
function modifier_item_soul_mirror:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS
    } 
end
function modifier_item_soul_mirror:GetModifierBonusStats_Strength() return self.stats end
function modifier_item_soul_mirror:GetModifierBonusStats_Agility() return self.stats end
function modifier_item_soul_mirror:GetModifierBonusStats_Intellect() return self.stats end
function modifier_item_soul_mirror:GetModifierHealthBonus() return self.health end
function modifier_item_soul_mirror:GetModifierManaBonus() return self.mana end

--====================================================================================================================

modifier_item_soul_mirror_illusion = class({})
function modifier_item_soul_mirror_illusion:IsHidden() return true end
function modifier_item_soul_mirror_illusion:IsPurgable() return false end
function modifier_item_soul_mirror_illusion:GetStatusEffectName() 
    return "particles/status_fx/status_effect_terrorblade_reflection.vpcf" 
end
function modifier_item_soul_mirror_illusion:StatusEffectPriority() return MODIFIER_PRIORITY_SUPER_ULTRA end
function modifier_item_soul_mirror_illusion:CheckState() return {[MODIFIER_STATE_NO_UNIT_COLLISION] = true} end

--====================================================================================================================

modifier_item_soul_mirror_i_frame = class({})
function modifier_item_soul_mirror_i_frame:IsHidden() return true end
function modifier_item_soul_mirror_i_frame:IsPurgable() return false end
function modifier_item_soul_mirror_i_frame:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = not self:GetParent():IsIllusion(),
    }
end