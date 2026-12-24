item_ruthless_dagger = class({})
LinkLuaModifier("modifier_item_ruthless_dagger", "items/item_ruthless_dagger", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_ruthless_dagger_bleed", "items/item_ruthless_dagger", LUA_MODIFIER_MOTION_NONE)
function item_ruthless_dagger:GetIntrinsicModifierName() return "modifier_item_ruthless_dagger" end

--====================================================================================================================

modifier_item_ruthless_dagger = class({})
function modifier_item_ruthless_dagger:IsHidden() return true end
function modifier_item_ruthless_dagger:IsPermanent() return true end
function modifier_item_ruthless_dagger:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_ruthless_dagger:OnCreated() 
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.bleed = self:GetAbility():GetSpecialValueFor("bleed")/100
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
    self.proc_damage = self:GetAbility():GetSpecialValueFor("proc_damage")
end

function modifier_item_ruthless_dagger:DeclareFunctions() 
    return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE, MODIFIER_EVENT_ON_ATTACK_LANDED}
end

function modifier_item_ruthless_dagger:OnAttackLanded(keys)
    if not IsServer() then return 0 end
    if keys.attacker ~= self:GetParent() then return 0 end
    if keys.attacker:GetTeamNumber() == keys.target:GetTeamNumber() then return 0 end
    if keys.target:IsBuilding() then return 0 end

    local chance = self:GetAbility():GetSpecialValueFor("chance")
    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GAME_1, keys.attacker) then
        EmitSoundOn("DOTA_Item.Maim", keys.target)
        
        -- increase malignan bleed
        local mal_bleed = keys.target:FindModifierByName("modifier_item_malignan_bleed")
        if mal_bleed then
            mal_bleed:AddToBleed( self.proc_damage + (keys.damage * self.bleed) )
            return
        end

        -- apply / increase ruthless dagger bleed
        local mod = keys.target:FindModifierByName("modifier_item_ruthless_dagger_bleed")
        if not mod then
            mod = keys.target:AddNewModifier(
                self:GetParent(),
                self:GetAbility(),
                "modifier_item_ruthless_dagger_bleed",
                {duration = self.duration, bleed = self.proc_damage}
            )
        else
            mod:AddToBleed( self.proc_damage + (keys.damage * self.bleed) )
        end
    end

end

function modifier_item_ruthless_dagger:GetModifierPreAttack_BonusDamage() return self.damage end

--====================================================================================================================

modifier_item_ruthless_dagger_bleed = class({})
function modifier_item_ruthless_dagger_bleed:IsPurgable() return true end
function modifier_item_ruthless_dagger_bleed:GetTexture() return "item_ruthless_dagger" end
function modifier_item_ruthless_dagger_bleed:GetEffectName()
    return "particles/units/heroes/hero_bloodseeker/bloodseeker_rupture_constant.vpcf"
end
function modifier_item_ruthless_dagger_bleed:GetEffectAttachType() return PATTACH_CENTER_FOLLOW end

function modifier_item_ruthless_dagger_bleed:OnCreated(kv)
    if not IsServer() then return end

    self.duration = self:GetRemainingTime()
    self.tick_rate = self:GetAbility():GetSpecialValueFor("tick_rate")

    self.dmg_table = {
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = self:GetAbility()
    }

    self:AddToBleed(kv.bleed)    
end

function modifier_item_ruthless_dagger_bleed:OnIntervalThink() 
    -- don't stack the bleeds
    if self:GetParent():HasModifier("modifier_item_malignan_bleed") then return self:Destroy() end

    self:SetStackCount(self:GetStackCount() - self.dmg_table.damage)
    ApplyDamage(self.dmg_table) 

    if self:GetStackCount() <= 0 then return self:Destroy() end
end

function modifier_item_ruthless_dagger_bleed:AddToBleed( bonus )
    self:SetStackCount( self:GetStackCount() + bonus )
    self:SetDuration(self.duration, true)

    local bleed_tick = self:GetStackCount() / (self.duration / self.tick_rate)
    self.dmg_table.damage = bleed_tick

    self:OnIntervalThink()
    self:StartIntervalThink(self.tick_rate)
end