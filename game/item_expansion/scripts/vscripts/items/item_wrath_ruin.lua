item_wrath_ruin = class({})
LinkLuaModifier("modifier_item_wrath_ruin", "items/item_wrath_ruin",LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_wrath_ruin_echo", "items/item_wrath_ruin",LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_wrath_ruin_slow", "items/item_wrath_ruin",LUA_MODIFIER_MOTION_NONE)
function item_wrath_ruin:GetIntrinsicModifierName() return "modifier_item_wrath_ruin" end

--====================================================================================================================

modifier_item_wrath_ruin = class({})
function modifier_item_wrath_ruin:IsHidden() return true end
function modifier_item_wrath_ruin:IsPermanent() return true end

function modifier_item_wrath_ruin:OnCreated() 
    local ability = self:GetAbility()
    self.str = ability:GetSpecialValueFor("str")
    self.base_damage = ability:GetSpecialValueFor("base_damage")
    self.mana_regen = ability:GetSpecialValueFor("mana_regen")
    self.slow_res = ability:GetSpecialValueFor("slow_res")
    self.restoration = ability:GetSpecialValueFor("restoration") + 100
    
    if not IsServer() then return end
    self.proc_damage = ability:GetSpecialValueFor("proc_damage")
    self.bonus_damage = ability:GetSpecialValueFor("bonus_damage")/100
    self.slow_duration = ability:GetSpecialValueFor("slow_duration")
    self.cd_threshold = ability:GetSpecialValueFor("cd_threshold")
    self.cd_advance = ability:GetSpecialValueFor("cd_advance")
end

function modifier_item_wrath_ruin:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_SLOW_RESISTANCE_UNIQUE,
        MODIFIER_PROPERTY_RESTORATION_AMPLIFICATION_UNIQUE,
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    }
end

function modifier_item_wrath_ruin:GetModifierBonusStats_Strength() return self.str end
function modifier_item_wrath_ruin:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_wrath_ruin:GetModifierConstantManaRegen() return self.mana_regen end
function modifier_item_wrath_ruin:GetModifierSlowResistance_Unique() return self.slow_res end
function modifier_item_wrath_ruin:GetModifierPropertyRestorationAmplificationUnique() return self.restoration end

function modifier_item_wrath_ruin:OnAttack(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    if parent:IsIllusion() or parent:IsOnlyRangedAttacker() then return end

    -- remove echo attack speed
    if keys.attacker:HasModifier("modifier_item_wrath_ruin_echo") then
        keys.attacker:FindModifierByName("modifier_item_wrath_ruin_echo"):Destroy()
    end

    -- add echo attack speed if able
    local ability = self:GetAbility()
	if ability:IsCooldownReady() and not keys.no_attack_cooldown then
		ability:UseResources(false, false, false, true)
		parent:AddNewModifier(parent, ability, "modifier_item_wrath_ruin_echo", {})

		if not keys.target:IsBuilding() and not keys.target:IsOther() then
			keys.target:AddNewModifier(parent, ability, "modifier_item_wrath_ruin_slow", {duration = self.slow_duration})
		end
	end
end

function modifier_item_wrath_ruin:OnRemoved()
	if not IsServer() then return end
	if (self:GetParent():FindModifierByName("modifier_item_wrath_ruin_echo")) then
		self:GetParent():FindModifierByName("modifier_item_wrath_ruin_echo"):Destroy()
	end
end

function modifier_item_wrath_ruin:OnAbilityFullyCast(keys)
    if not IsServer() then return end
    if keys.unit ~= self:GetParent() then return end
    if keys.ability:IsToggle() or keys.ability:IsItem() then return end

    local current_cd = self:GetAbility():GetCooldownTimeRemaining()
    if current_cd and current_cd > 0 then

        if not self:FilterAbility( keys.ability ) then return end

        local new_cd = math.max(current_cd - self.cd_advance, 0)

        self:GetAbility():EndCooldown()
        if new_cd > 0 then 
            self:GetAbility():StartCooldown(new_cd) 
        else
            if not self:GetParent():AttackReady() then
                self:GetParent():AttackNoEarlierThan(0.1, 0.1)
            end
        end
    end
end

function modifier_item_wrath_ruin:FilterAbility(ability)
    
    -- specifically allow these abilities to trigger
    local skip_cd = {
        tiny_toss_tree = true,
        
    }

    -- specifically disallow these abilities to trigger
    local disallow = {
        kez_switch_weapons = true,
        earth_spirit_stone_caller = true,
        ember_spirit_fire_remnant = true,

    }

    if disallow[ability:GetAbilityName()] then return false end 

    -- check the ability cd, charges dont have a normal cooldown
    if not skip_cd[ability:GetAbilityName()] then
        if ability:GetCooldown(ability:GetLevel()) < self.cd_threshold then 
            local charge_cd = ability:GetAbilityChargeRestoreTime(ability:GetLevel())
            if not charge_cd then 
                return false
            elseif charge_cd < self.cd_threshold then 
                return false
            end
        end
    end

    return true
end

--====================================================================================================================

modifier_item_wrath_ruin_echo = class({})
function modifier_item_wrath_ruin_echo:IsHidden() return true end
function modifier_item_wrath_ruin_echo:IsPurgable() return true end
function modifier_item_wrath_ruin_echo:RemoveOnDeath() return true end
function modifier_item_wrath_ruin_echo:OnCreated() self.atk_speed = self:GetAbility():GetSpecialValueFor("echo_speed") end
function modifier_item_wrath_ruin_echo:DeclareFunctions() return {MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT} end
function modifier_item_wrath_ruin_echo:GetModifierAttackSpeedBonus_Constant() return self.atk_speed end

--====================================================================================================================

modifier_item_wrath_ruin_slow = class({})
function modifier_item_wrath_ruin_slow:IsHidden() return false end
function modifier_item_wrath_ruin_slow:IsPurgable() return true end
function modifier_item_wrath_ruin_slow:OnCreated() self.slow = self:GetAbility():GetSpecialValueFor("move_slow") end
function modifier_item_wrath_ruin_slow:DeclareFunctions() return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE} end
function modifier_item_wrath_ruin_slow:GetModifierMoveSpeedBonus_Percentage() return -self.slow end