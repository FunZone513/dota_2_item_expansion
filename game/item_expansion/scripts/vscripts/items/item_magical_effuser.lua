item_magical_effuser = class({})
LinkLuaModifier("modifier_item_magical_effuser", "items/item_magical_effuser", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magical_effuser_bonus", "items/item_magical_effuser", LUA_MODIFIER_MOTION_NONE)
function item_magical_effuser:GetIntrinsicModifierName() return "modifier_item_magical_effuser" end

function item_magical_effuser:GetAOERadius() return self:GetSpecialValueFor("radius") end

--====================================================================================================================

modifier_item_magical_effuser = class({})
function modifier_item_magical_effuser:IsHidden() return true end
function modifier_item_magical_effuser:IsPermanent() return true end
function modifier_item_magical_effuser:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_magical_effuser:OnCreated()
    self.int = self:GetAbility():GetSpecialValueFor("int")
    self.mana = self:GetAbility():GetSpecialValueFor("mana")
    self.armour = self:GetAbility():GetSpecialValueFor("armour")

    if not IsServer() then return end
    
    -- fuck off huskar
    if self:GetParent():GetMaxMana() > 0 then 
        self.bonus_mod = self:GetParent():AddNewModifier(
            self:GetParent(), 
            self:GetAbility(), 
            "modifier_item_magical_effuser_bonus", 
            {}
        )
    end
end

function modifier_item_magical_effuser:OnDestroy()
    if IsServer() then if self.bonus_mod then self.bonus_mod:Destroy() end end
end

function modifier_item_magical_effuser:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
       MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_magical_effuser:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_magical_effuser:GetModifierManaBonus() return self.mana end
function modifier_item_magical_effuser:GetModifierPhysicalArmorBonus() return self.armour end

--====================================================================================================================

modifier_item_magical_effuser_bonus = class({})
function modifier_item_magical_effuser_bonus:IsHidden() return true end
function modifier_item_magical_effuser_bonus:IsPermanent() return true end
function modifier_item_magical_effuser_bonus:OnCreated()
    local ability = self:GetAbility()
    self.max_mana = ability:GetSpecialValueFor("max_mana")
    self.manacost = ability:GetSpecialValueFor("manacost")

    if not IsServer() then return end

    self.min_cost = ability:GetSpecialValueFor("min_cost")
end

function modifier_item_magical_effuser_bonus:DeclareFunctions() 
    return {
        MODIFIER_PROPERTY_EXTRA_MANA_PERCENTAGE,
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    } 
end

function modifier_item_magical_effuser_bonus:GetModifierExtraManaPercentage() return self.max_mana end
function modifier_item_magical_effuser_bonus:GetModifierPercentageManacostStacking() return -self.manacost end

function modifier_item_magical_effuser_bonus:OnAbilityFullyCast(keys)
    if not IsServer() then return end
    if keys.unit ~= self:GetParent() then return end
    if not keys.ability then return end
    if keys.cost <= 0 then return end
    if keys.ability:IsItem() or keys.ability:IsToggle() then return end

    local ability = self:GetAbility()

    if not ability:IsCooldownReady() then return end
    ability:UseResources(false, false, false, true)

    -- so its always updated (aoe bonus, spell amp)
    local max_radius = ability:GetSpecialValueFor("radius")
    local min_radius = ability:GetSpecialValueFor("min_radius")
    local dmg_zone = max_radius - min_radius

    local max_damage = ability:GetSpecialValueFor("mana_damage_max")/100
    local min_damage = ability:GetSpecialValueFor("mana_damage_min")/100
    local damage_range = max_damage - min_damage
    

    local vfx = ParticleManager:CreateParticle("particles/magical_effuser.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(vfx, 1, Vector(max_radius, 0, 0))
    ParticleManager:ReleaseParticleIndex(vfx)

    local pos = self:GetParent():GetAbsOrigin()
    local enemies = FindUnitsInRadius(
        self:GetParent():GetTeam(), 
        pos, 
        nil, 
        max_radius, 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, 
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 
        FIND_ANY_ORDER, 
        false
    )

    for _,enemy in ipairs(enemies) do
        -- get a % of how far into the damage range they are (how close)
        local distance = (enemy:GetAbsOrigin() - pos):Length2D()
        local perc = math.min((max_radius - distance)/dmg_zone, 1) 
        
        -- its easier to scale from 0 to whatever and add the minimum instead of remapping the range fully
        local damage_scale = (damage_range * perc) + min_damage

        local dmg = ApplyDamage({
            victim = enemy,
            attacker = self:GetParent(),
            ability = self:GetAbility(),
            damage = keys.cost * damage_scale,
            damage_type = DAMAGE_TYPE_MAGICAL,
        })
        SendOverheadEventMessage( nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, enemy, dmg, nil )
    end
end