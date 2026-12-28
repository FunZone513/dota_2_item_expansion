item_plight_bringer = class({})
LinkLuaModifier("modifier_item_plight_bringer", "items/item_plight_bringer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_plight_bringer_debuff", "items/item_plight_bringer", LUA_MODIFIER_MOTION_NONE)
function item_plight_bringer:GetIntrinsicModifierName() return "modifier_item_plight_bringer" end

function item_plight_bringer:GetMagemDamage()
    local base = self:GetSpecialValueFor("magem_damage")
    local bonus = self:GetSpecialValueFor("magem_bonus_damage")
    return base + (self:GetCaster():GetIntellect(false) * bonus)
end

function item_plight_bringer:ProcMagemOnhitEffect(keys)
    keys.target:AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_plight_bringer_debuff", 
        {duration = self:GetSpecialValueFor("debuff_duration")}
    )
end

--====================================================================================================================

modifier_item_plight_bringer = class({})
function modifier_item_plight_bringer:IsHidden() return true end
function modifier_item_plight_bringer:IsPermanent() return true end
function modifier_item_plight_bringer:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_plight_bringer:OnCreated() self.int = self:GetAbility():GetSpecialValueFor("int") end

function modifier_item_plight_bringer:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    } 
end

function modifier_item_plight_bringer:GetModifierBonusStats_Intellect() return self.int end

function modifier_item_plight_bringer:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.inflictor == nil then return end
    if keys.inflictor:IsItem() then return end
    if keys.unit:GetTeamNumber() == self:GetParent():GetTeamNumber() then return end
    if keys.attacker:IsIllusion() then return end

    keys.unit:AddNewModifier(
        self:GetParent(), 
        self:GetAbility(), 
        "modifier_item_plight_bringer_debuff", 
        {duration = self:GetAbility():GetSpecialValueFor("debuff_duration")}
    )
end

--====================================================================================================================

modifier_item_plight_bringer_debuff = class({})
function modifier_item_plight_bringer_debuff:IsHidden() return false end
function modifier_item_plight_bringer_debuff:IsPurgable() return true end
function modifier_item_plight_bringer_debuff:IsDebuff() return true end
function modifier_item_plight_bringer_debuff:GetTexture() return "item_plight_bringer" end

function modifier_item_plight_bringer_debuff:OnCreated() 
    self.cost = self:GetAbility():GetSpecialValueFor("manacost") 
    if not IsServer() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.mana_damage = self:GetAbility():GetSpecialValueFor("mana_damage")
    self.burst_duration = self:GetAbility():GetSpecialValueFor("burst_duration")
end

function modifier_item_plight_bringer_debuff:DeclareFunctions() 
    return {MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING, MODIFIER_EVENT_ON_ABILITY_FULLY_CAST} 
end

function modifier_item_plight_bringer_debuff:GetModifierPercentageManacostStacking() return -self.cost end

function modifier_item_plight_bringer_debuff:OnAbilityFullyCast(keys)
    if not IsServer() then return end
    if keys.unit ~= self:GetParent() then return end
    if keys.ability:IsItem() then return end

    local damage = keys.cost * self.mana_damage 
    if damage < 1 then return end

    self:GetParent():EmitSound("Hero_Pugna.NetherWard.Attack.Wight")

    local burst = ParticleManager:CreateParticle(
        "particles/plight_bringer_mark.vpcf", 
        PATTACH_ABSORIGIN, 
        self:GetParent()
    )
    ParticleManager:SetParticleControl(burst, 1, Vector(self.radius, 1, 1))
    ParticleManager:ReleaseParticleIndex(burst)

    local nearby = FindUnitsInRadius(
        self:GetCaster():GetTeamNumber(), 
        self:GetParent():GetAbsOrigin(), 
        nil, 
        self.radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
        DOTA_UNIT_TARGET_FLAG_MANA_ONLY, 
        FIND_CLOSEST, 
        false
    )
    for _,enemy in ipairs(nearby) do
        ApplyDamage({
            victim = enemy,
            attacker = self:GetCaster(),
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self:GetAbility(),
        })

        -- update existing duration, not overwrite it
        local mod = enemy:FindModifierByName("modifier_item_plight_bringer_debuff")
        if not mod then
            enemy:AddNewModifier(
                self:GetCaster(), 
                self:GetAbility(), 
                "modifier_item_plight_bringer_debuff", 
                {duration = self.burst_duration}
            )
        else
            if mod:GetRemainingTime() < self.burst_duration then
                mod:SetDuration(self.burst_duration, true)
            end
        end
    end
end