item_malignan = class({})
LinkLuaModifier("modifier_item_malignan", "items/item_malignan", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_malignan_bleed", "items/item_malignan", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_malignan_active", "items/item_malignan", LUA_MODIFIER_MOTION_NONE)
function item_malignan:GetIntrinsicModifierName() return "modifier_item_malignan" end

function item_malignan:OnSpellStart()
    self:GetCaster():AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_malignan_active", 
        {duration = self:GetSpecialValueFor("active_duration")}
    )
    EmitSoundOn("DOTA_Item.MaskOfMadness.Activate", self:GetCaster())
end

--====================================================================================================================

modifier_item_malignan = class({})
function modifier_item_malignan:IsHidden() return true end
function modifier_item_malignan:IsPermanent() return true end
--function modifier_item_malignan:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_malignan:OnCreated() 
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")

    if not IsServer() then return end
    self.proc_damage = ability:GetSpecialValueFor("proc_damage")
    self.vamp = ability:GetSpecialValueFor("vamp")/100
    self.vamp_creep = ability:GetSpecialValueFor("vamp_creep")/100
    self.duration = ability:GetSpecialValueFor("duration")
    self.bleed = ability:GetSpecialValueFor("bleed")/100
    self.active_chance = ability:GetSpecialValueFor("active_chance")
end

function modifier_item_malignan:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_item_malignan:GetModifierPreAttack_BonusDamage() return self.damage end

function modifier_item_malignan:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.damage_type ~= DAMAGE_TYPE_PHYSICAL then return end
    if keys.unit:GetTeam() == self:GetParent():GetTeam() then return end
    if keys.unit:IsBuilding() then return end

    local heal = keys.damage
    if keys.unit:IsRealHero() then
        heal = heal * self.vamp
    else heal = heal * self.vamp_creep end

    self:GetParent():HealWithParams(
        heal, 
        self:GetAbility(), 
        true, 
        true, 
        self:GetCaster(), 
        keys.inflictor ~= nil
    )

    local lifesteal = ParticleManager:CreateParticle(
        "particles/generic_gameplay/generic_lifesteal.vpcf", 
        PATTACH_ROOTBONE_FOLLOW, 
        self:GetParent()
    )
    ParticleManager:ReleaseParticleIndex(lifesteal)
end

function modifier_item_malignan:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() then return end
    if keys.target:GetTeam() == self:GetParent():GetTeam() then return end
    --if keys.attacker:IsIllusion() then return end

    local chance = self:GetAbility():GetSpecialValueFor("chance")
    if self:GetParent():HasModifier("modifier_item_malignan_active") then chance = self.active_chance end
    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GAME_1, keys.attacker) then
        EmitSoundOn("DOTA_Item.Maim", keys.target)
        local bleed = self.proc_damage

        -- check for existing bleed
        local mod = keys.target:FindModifierByName("modifier_item_malignan_bleed")
        if not mod then
            mod = keys.target:AddNewModifier(
                self:GetParent(),
                self:GetAbility(),
                "modifier_item_malignan_bleed",
                {duration = self.duration}
            )
        else
            bleed = bleed + (keys.damage * self.bleed)
        end

        -- absorb ruthless dagger bleed
        local check = keys.target:FindModifierByName("modifier_item_ruthless_dagger_bleed")
        if check ~= nil then
            bleed = bleed + check:GetStackCount()
            check:Destroy()
        end
        
        if mod then mod:AddToBleed( bleed ) end
    end
end

--====================================================================================================================

modifier_item_malignan_bleed = class({})
function modifier_item_malignan_bleed:IsDebuff() return true end
function modifier_item_malignan_bleed:IsPurgable() return true end
function modifier_item_malignan_bleed:GetTexture() return "item_malignan" end
function modifier_item_malignan_bleed:GetEffectName()
    return "particles/units/heroes/hero_bloodseeker/bloodseeker_rupture_constant.vpcf"
end
function modifier_item_malignan_bleed:GetEffectAttachType() return PATTACH_CENTER_FOLLOW end

function modifier_item_malignan_bleed:OnCreated()
    if not IsServer() then return end

    self.duration = self:GetRemainingTime()
    self.tick_rate = self:GetAbility():GetSpecialValueFor("tick_rate")

    self.dmg_table = {
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = self:GetAbility()
    }
end

function modifier_item_malignan_bleed:OnIntervalThink()
    self:SetStackCount(self:GetStackCount() - self.dmg_table.damage)
    ApplyDamage(self.dmg_table) 

    if self:GetStackCount() <= 0 then return self:Destroy() end
end

function modifier_item_malignan_bleed:AddToBleed( bonus )
    self:SetStackCount( self:GetStackCount() + bonus )
    self:SetDuration(self.duration, true)

    local bleed_tick = self:GetStackCount() / (self.duration / self.tick_rate)
    self.dmg_table.damage = bleed_tick

    self:OnIntervalThink()
    self:StartIntervalThink(self.tick_rate)
end

--====================================================================================================================

modifier_item_malignan_active = class({})
function modifier_item_malignan_active:IsHidden() return false end
function modifier_item_malignan_active:IsPurgable() return true end
function modifier_item_malignan_active:GetTexture() return "item_malignan" end
function modifier_item_malignan_active:CheckState() return {[MODIFIER_STATE_SILENCED] = true} end

function modifier_item_malignan_active:OnCreated()
    local ability = self:GetAbility()
    self.attack_speed = ability:GetSpecialValueFor("active_attack_speed")
    self.movespeed = ability:GetSpecialValueFor("movespeed")
    self.movespeed_r = ability:GetSpecialValueFor("movespeed_r")
    self.slow_resist = ability:GetSpecialValueFor("slow_resist")
    self.slow_resist_r = ability:GetSpecialValueFor("slow_resist_r")
    self.armour = ability:GetSpecialValueFor("minus_armour")

    if not IsServer() then return end
    self.vfx = ParticleManager:CreateParticle(
        "particles/items2_fx/mask_of_madness.vpcf", 
        PATTACH_ROOTBONE_FOLLOW, 
        self:GetParent()
    )
end

function modifier_item_malignan_active:OnRemoved()
    if self.vfx then 
        ParticleManager:DestroyParticle(self.vfx, true)
        ParticleManager:ReleaseParticleIndex(self.vfx)
    end
end

function modifier_item_malignan_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_SLOW_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_malignan_active:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_item_malignan_active:GetModifierMoveSpeedBonus_Percentage() 
    if self:GetParent():IsOnlyRangedAttacker() then return self.movespeed_r else return self.movespeed end 
end
function modifier_item_malignan_active:GetModifierSlowResistance_Stacking() 
    if self:GetParent():IsOnlyRangedAttacker() then return self.slow_resist_r else return self.slow_resist end 
end
function modifier_item_malignan_active:GetModifierPhysicalArmorBonus() return -self.armour end