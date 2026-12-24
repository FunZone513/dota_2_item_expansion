item_afterburner = class({})
LinkLuaModifier("modifier_item_afterburner", "items/item_afterburner", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_afterburner_burn", "items/item_afterburner", LUA_MODIFIER_MOTION_NONE)
function item_afterburner:GetIntrinsicModifierName() return "modifier_item_afterburner" end

--====================================================================================================================

modifier_item_afterburner = class({})
function modifier_item_afterburner:IsHidden() return true end
function modifier_item_afterburner:IsPermanent() return true end
function modifier_item_afterburner:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_afterburner:OnCreated()
    local ability = self:GetAbility()
    self.health = ability:GetSpecialValueFor("health")
    self.mana = ability:GetSpecialValueFor("mana")
    self.int = ability:GetSpecialValueFor("int")
    --self.cdr = self:GetAbility():GetSpecialValueFor("cooldown_reduction")
    
    if not IsServer() then return end
    self.tick_rate = ability:GetSpecialValueFor("tick_rate")
    self.max_stacks = ability:GetSpecialValueFor("max_stacks")
end

function modifier_item_afterburner:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        --MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE 
    } 
end

-- OnTakeDamage doesn't trigger off hp loss, so veno passive didn't work
function modifier_item_afterburner:GetModifierTotalDamageOutgoing_Percentage(keys)
    if not IsServer() then return 1 end

    -- check if its a unit owned by this hero's player (eg; pugna ward)
    if not (keys.attacker == self:GetParent() or keys.attacker:GetPlayerOwner() == self:GetParent():GetPlayerOwner()) then return 1 end

    if keys.target:IsBuilding() then return 1 end
    if keys.target:IsMagicImmune() then return 1 end
    if not keys.inflictor then return 1 end
    if keys.target:GetTeam() == self:GetParent():GetTeam() then return 1 end
    if keys.attacker:IsIllusion() then return 1 end

    if not self:FilterAbility(keys) then return 1 end

    local mod = keys.target:FindModifierByName("modifier_item_afterburner_burn")
    if not mod then
        mod = keys.target:AddNewModifier(
            self:GetParent(), 
            self:GetAbility(), 
            "modifier_item_afterburner_burn", 
            {duration = self:GetAbility():GetSpecialValueFor("burn_duration")}
        )
        mod.sources = {}
    end

    -- check if we have already tracked this source on the burn modifier
    if mod.sources[keys.inflictor:GetAbilityName()] == nil then 
        mod.sources[keys.inflictor:GetAbilityName()] = true
        mod:SetStackCount( math.min( mod:GetStackCount()+1, self.max_stacks ))
    end

    mod:ForceRefresh()
    return 1
end

function modifier_item_afterburner:FilterAbility(keys)
    local ability = keys.inflictor
    if ability:IsItem() then return false end
    
    -- specifically allow these abilities to trigger
    local allow = {
        venomancer_poison_sting = true,
        
    }
    if allow[ability:GetAbilityName()] then return true end

    -- specifically disallow these abilities to trigger
    local disallow = {
        --viper_predator = true,
        muerta_gunslinger = true,
        luna_moon_glaive = true,
        legion_commander_moment_of_courage = true,
        medusa_split_shot = true,
        jakiro_double_trouble = true,

    }
    if disallow[ability:GetAbilityName()] then return false end 

    -- don't allow hp loss abilities
    if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then return false end
    
    return true
end

function modifier_item_afterburner:GetModifierHealthBonus() return self.health end
function modifier_item_afterburner:GetModifierManaBonus() return self.mana end
function modifier_item_afterburner:GetModifierBonusStats_Intellect() return self.int end
--function modifier_item_afterburner:GetModifierPercentageCooldown() return self.cdr end

--====================================================================================================================

modifier_item_afterburner_burn = class({})
function modifier_item_afterburner_burn:IsDebuff() return true end
function modifier_item_afterburner_burn:IsPurgable() return true end
function modifier_item_afterburner_burn:GetTexture() return "item_afterburner" end
function modifier_item_afterburner_burn:GetEffectName()
    return "particles/econ/items/huskar/huskar_2021_immortal/huskar_2021_immortal_burning_spear_debuff_flame_circulate.vpcf"
end
function modifier_item_afterburner_burn:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_item_afterburner_burn:OnCreated()
    if not IsServer() then return end

    local ability = self:GetAbility()
    self.tick_rate = ability:GetSpecialValueFor("tick_rate")
    self.base_burn = ability:GetSpecialValueFor("burn_damage")
    self.bonus_burn = ability:GetSpecialValueFor("bonus_burn")/100
    
    if self:GetParent():IsIllusion() then 
        self.illu_burn = ability:GetSpecialValueFor("illusion_damage")/100
    else self.illu_burn = 1 end
    
    self:DoBurn()
    self:StartIntervalThink(self.tick_rate)
end

function modifier_item_afterburner_burn:OnRefresh() self:OnCreated() end
function modifier_item_afterburner_burn:OnDestroy() StopSoundOn("Hero_Shredder.Flamethrower.Target", self:GetParent()) end
function modifier_item_afterburner_burn:OnIntervalThink() self:DoBurn() end

function modifier_item_afterburner_burn:DoBurn()
    local burn = (self.base_burn + (self.bonus_burn * self:GetParent():GetMaxHealth())) -- burn amount
    burn = burn * self:GetStackCount() * self.illu_burn * self.tick_rate -- modifiers

    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = burn,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    })

    EmitSoundOn("Hero_Shredder.Flamethrower.Target", self:GetParent())
end