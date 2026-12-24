item_base_portent = class({})

local portents = {"warrior_portent", "rogue_portent", "arcanist_portent", "gale_portent"}
local b_mod = "modifier_item_"

for _,name in ipairs(portents) do 
    LinkLuaModifier(b_mod..name, "items/item_base_portent", LUA_MODIFIER_MOTION_NONE)
end

function item_base_portent:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    EmitSoundOn("Bottle.Drink", caster)

    for _,name in ipairs(portents) do
        if caster:HasModifier(b_mod..name) then
            caster:FindModifierByName(b_mod..name):Destroy()
        end
    end

    self:Dorink(caster, "modifier_"..self:GetName(), self:GetSpecialValueFor("duration") * 60)    
end

function item_base_portent:PostConsume( mod )
    local caster = self:GetCaster()
    caster:CalculateGenericBonuses()
    caster:CalculateStatBonus(true)
    mod:SendBuffRefreshToClients()

    caster:RemoveItem(self)
end

item_warrior_portent = item_base_portent
item_rogue_portent = item_base_portent
item_arcanist_portent = item_base_portent
item_gale_portent = item_base_portent

function item_warrior_portent:Dorink(me, s, dur) me:AddNewModifier(me, self, s, {duration=dur}) end
function item_rogue_portent:Dorink(me, s, dur) me:AddNewModifier(me, self, s, {duration=dur}) end
function item_arcanist_portent:Dorink(me, s, dur) me:AddNewModifier(me, self, s, {duration=dur}) end
function item_gale_portent:Dorink(me, s, dur) me:AddNewModifier(me, self, s, {duration=dur}) end

--====================================================================================================================

modifier_item_warrior_portent = class({})
function modifier_item_warrior_portent:IsPurgable() return false end
function modifier_item_warrior_portent:RemoveOnDeath() return false end
function modifier_item_warrior_portent:GetTexture() return "item_warrior_portent" end
function modifier_item_warrior_portent:OnCreated()
    local ability = self:GetAbility()
    self.str = ability:GetSpecialValueFor("str")
    self.damage = ability:GetSpecialValueFor("damage")
    self.lifesteal = ability:GetSpecialValueFor("lifesteal")
    if IsServer() then Timers:CreateTimer(FrameTime()*2, function() ability:PostConsume(self) end) end
end
function modifier_item_warrior_portent:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_TOOLTIP
    }
end
function modifier_item_warrior_portent:GetModifierBonusStats_Strength() return self.str end
function modifier_item_warrior_portent:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_warrior_portent:OnTooltip() return self.lifesteal end
function modifier_item_warrior_portent:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() or keys.target:IsInvulnerable() then return end
    if keys.target:GetTeam() == self:GetParent():GetTeam() then return end

    local heal = keys.damage * self.lifesteal/100
    self:GetParent():Heal( heal, self:GetParent() )
    SendOverheadEventMessage(
        self:GetParent():GetPlayerOwner(),
        OVERHEAD_ALERT_HEAL, 
        self:GetParent(), 
        heal,
        self:GetParent():GetPlayerOwner()
    )
    local heal_fx =  ParticleManager:CreateParticle( 
        "particles/generic_gameplay/generic_lifesteal.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent() 
    )
    ParticleManager:ReleaseParticleIndex(heal_fx)
end

--====================================================================================================================

modifier_item_rogue_portent = class({})
function modifier_item_rogue_portent:IsPurgable() return false end
function modifier_item_rogue_portent:RemoveOnDeath() return false end
function modifier_item_rogue_portent:GetTexture() return "item_rogue_portent" end
function modifier_item_rogue_portent:OnCreated()
    local ability = self:GetAbility()
    self.agi = ability:GetSpecialValueFor("agi")
    self.health_regen = ability:GetSpecialValueFor("health_regen")
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    if IsServer() then Timers:CreateTimer(FrameTime()*2, function() ability:PostConsume(self) end) end
end
function modifier_item_rogue_portent:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end
function modifier_item_rogue_portent:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_rogue_portent:GetModifierConstantHealthRegen() return self.health_regen end
function modifier_item_rogue_portent:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end

--====================================================================================================================

modifier_item_arcanist_portent = class({})
function modifier_item_arcanist_portent:IsPurgable() return false end
function modifier_item_arcanist_portent:RemoveOnDeath() return false end
function modifier_item_arcanist_portent:GetTexture() return "item_arcanist_portent" end
function modifier_item_arcanist_portent:OnCreated()
    local ability = self:GetAbility()
    self.int = ability:GetSpecialValueFor("int")
    self.mana_regen = ability:GetSpecialValueFor("mana_regen")
    self.spell_amp = ability:GetSpecialValueFor("spell_amp")
    if IsServer() then Timers:CreateTimer(FrameTime()*2, function() ability:PostConsume(self) end) end
end
function modifier_item_arcanist_portent:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
    }
end
function modifier_item_arcanist_portent:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_arcanist_portent:GetModifierConstantManaRegen() return self.mana_regen end
function modifier_item_arcanist_portent:GetModifierSpellAmplify_Percentage() return self.spell_amp end

--====================================================================================================================

modifier_item_gale_portent = class({})
function modifier_item_gale_portent:IsPurgable() return false end
function modifier_item_gale_portent:RemoveOnDeath() return false end
function modifier_item_gale_portent:GetTexture() return "item_gale_portent" end
function modifier_item_gale_portent:OnCreated()
    local ability = self:GetAbility()
    self.movespeed = ability:GetSpecialValueFor("movespeed")
    self.cdr = ability:GetSpecialValueFor("cdr")
    self.cast_point = ability:GetSpecialValueFor("cast_point_reduction")
    if IsServer() then Timers:CreateTimer(FrameTime()*2, function() ability:PostConsume(self) end) end
end
function modifier_item_gale_portent:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
    }
end
function modifier_item_gale_portent:GetModifierMoveSpeedBonus_Percentage() return self.movespeed end
function modifier_item_gale_portent:GetModifierPercentageCooldown() return self.cdr end
function modifier_item_gale_portent:GetModifierPercentageCasttime() return self.cast_point end