item_hazer = class({})
LinkLuaModifier("modifier_item_hazer", "items/item_hazer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_hazer_debuff", "items/item_hazer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_hazer_cloud", "items/item_hazer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_hazer:GetIntrinsicModifierName() return "modifier_item_hazer" end

function item_hazer:GetAOERadius() return self:GetSpecialValueFor("radius") end

function item_hazer:OnSpellStart()
    if self.cloud ~= nil and not self.cloud:IsNull() then UTIL_Remove(self.cloud) end
    
    self.cloud = CreateModifierThinker(
        self:GetCaster(), 
        self, 
        "modifier_item_hazer_cloud", 
        {duration = self:GetSpecialValueFor("duration")},
        self:GetCursorPosition(), 
        self:GetCaster():GetTeamNumber(), 
        false
    )
end

--====================================================================================================================

modifier_item_hazer = class({})
function modifier_item_hazer:IsHidden() return true end
function modifier_item_hazer:IsPermanent() return true end
function modifier_item_hazer:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_hazer:CheckState() return {[MODIFIER_STATE_NO_UNIT_COLLISION] = true} end

function modifier_item_hazer:OnCreated()
    local ability = self:GetAbility()
    self.agi = ability:GetSpecialValueFor("agi")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.damage = ability:GetSpecialValueFor("damage")
    self.movespeed = ability:GetSpecialValueFor("perc_movespeed")
end

function modifier_item_hazer:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE_UNIQUE 
    } 
end

function modifier_item_hazer:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_hazer:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_item_hazer:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_hazer:GetModifierMoveSpeedBonus_Percentage_Unique() return self.movespeed end

--====================================================================================================================

modifier_item_hazer_cloud = class({})
function modifier_item_hazer_cloud:IsHidden() return false end
function modifier_item_hazer_cloud:IsDebuff() return false end
function modifier_item_hazer_cloud:IsPurgable() return false end
function modifier_item_hazer_cloud:GetTexture() return "item_hazer" end

function modifier_item_hazer_cloud:GetStatusEffectName()
    if self:GetParent() == self:GetCaster() then 
        return "particles/status_fx/status_effect_riki_smoke_screen_shard.vpcf"
    else return "" end
end

function modifier_item_hazer_cloud:IsAura() return self.thinker end
function modifier_item_hazer_cloud:GetModifierAura() return "modifier_item_hazer_cloud" end
function modifier_item_hazer_cloud:GetAuraRadius() return self.radius end
function modifier_item_hazer_cloud:GetAuraDuration() return 0.1 end
function modifier_item_hazer_cloud:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_BOTH end
function modifier_item_hazer_cloud:GetAuraSearchType() return DOTA_UNIT_TARGET_HEROES_AND_CREEPS end
function modifier_item_hazer_cloud:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_item_hazer_cloud:GetAuraEntityReject(unit)
    if unit:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
        return unit ~= self:GetCaster() -- filter out allied units
    end
end

function modifier_item_hazer_cloud:OnCreated( kv )
	self.thinker = kv.isProvidedByAura ~= 1
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.atk_immune = false
    
    if not IsServer() then return end
    if self:GetParent() == self:GetCaster() then
        ProjectileManager:ProjectileDodge(self:GetParent())
    end

    if self.thinker then
        self.cloud_fx = ParticleManager:CreateParticle(
            "particles/hazer.vpcf", 
            PATTACH_ABSORIGIN_FOLLOW, 
            self:GetParent()
        )
        ParticleManager:SetParticleControl(self.cloud_fx, 1, Vector(self.radius, 0, self.radius))
    end
end

function modifier_item_hazer_cloud:OnDestroy()
	if IsServer() and self.thinker then
        ParticleManager:DestroyParticle(self.cloud_fx, false)
        ParticleManager:ReleaseParticleIndex(self.cloud_fx)
        UTIL_Remove( self:GetParent() ) 
    end
end

function modifier_item_hazer_cloud:DeclareFunctions() 
    return {MODIFIER_PROPERTY_UNTARGETABLE_FROM, MODIFIER_PROPERTY_EVASION_CONSTANT} 
end

function modifier_item_hazer_cloud:GetModifierOverrideUntargetableFrom(keys)
	if not IsServer() then return 0 end
    if keys.target ~= self:GetCaster() then return 0 end
    if not keys.target:HasModifier("modifier_item_hazer_cloud") then return 0 end
    if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return 0 end

    if not keys.attacker:HasModifier("modifier_item_hazer_cloud") then return 1 end
end

function modifier_item_hazer_cloud:GetModifierEvasion_Constant(keys)
    if not IsServer() then return 0 end
    if self:GetParent() ~= self:GetCaster() then return 0 end
    if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return 0 end
    if keys.attacker:HasModifier("modifier_item_hazer_cloud") then return 0 end

    return self:GetAbility():GetSpecialValueFor("evasion")
end