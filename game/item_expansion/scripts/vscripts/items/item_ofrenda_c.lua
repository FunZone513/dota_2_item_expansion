item_ofrenda_c = class({})
LinkLuaModifier("modifier_item_ofrenda_c", "items/item_ofrenda_c",LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_ofrenda_c_passive", "items/item_ofrenda_c", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_ofrenda_c_debuff", "items/item_ofrenda_c", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_ofrenda_c_onhit", "items/item_ofrenda_c", LUA_MODIFIER_MOTION_NONE)
function item_ofrenda_c:GetIntrinsicModifierName() return "modifier_item_ofrenda_c" end

--====================================================================================================================

modifier_item_ofrenda_c = class({})
function modifier_item_ofrenda_c:IsHidden() 
    return not self:GetParent():HasModifier("modifier_item_revenants_brooch_active") 
end
function modifier_item_ofrenda_c:IsPurgable() return false end
function modifier_item_ofrenda_c:IsPermanent() return true end
function modifier_item_ofrenda_c:GetTexture() return "item_ofrenda_c" end

function modifier_item_ofrenda_c:OnCreated()
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.atk_speed = ability:GetSpecialValueFor("atk_speed")
    self.spell_vamp = ability:GetSpecialValueFor("spell_vamp")
    self.agi = ability:GetSpecialValueFor("agi")
    self.movespeed = ability:GetSpecialValueFor("movespeed")

    if not IsServer() then return end
    self.chance = ability:GetSpecialValueFor("proc_chance")
    self.proc_damage = ability:GetSpecialValueFor("proc_damage")/100
    self.onhit_cd = ability:GetSpecialValueFor("onhit_cd")
    self.duration = ability:GetSpecialValueFor("proc_duration")
    self.procs = {}
    self.brooch_attack = 0

    if self:GetParent():IsRealHero() then
        self:StartIntervalThink(0.1)
    end
end

function modifier_item_ofrenda_c:OnRemoved()
	if not IsServer() then return end
	if (self:GetParent():FindModifierByName("modifier_item_revenants_brooch_active")) then
		self:GetParent():FindModifierByName("modifier_item_revenants_brooch_active"):Destroy()
	end
end

function modifier_item_ofrenda_c:OnIntervalThink()
    if self:GetAbility():IsCooldownReady() then
        self:GetParent():AddNewModifier(
            self:GetParent(), 
            ability, 
            "modifier_item_revenants_brooch_active", 
            {}
        )
        self:StartIntervalThink(-1)
    end
end

function modifier_item_ofrenda_c:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE_UNIQUE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MAGICAL_LIFESTEAL,
        MODIFIER_EVENT_ON_ATTACK_RECORD,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_OVERRIDE_ATTACK_MAGICAL
    }
end

function modifier_item_ofrenda_c:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_ofrenda_c:GetModifierAttackSpeedBonus_Constant() return self.atk_speed end
function modifier_item_ofrenda_c:GetModifierProperty_MagicalLifesteal() return self.spell_vamp end
function modifier_item_ofrenda_c:GetModifierBonusStats_Agility() return self.agi end
function modifier_item_ofrenda_c:GetModifierMoveSpeedBonus_Percentage_Unique() return self.movespeed end

function modifier_item_ofrenda_c:OnAttackRecord(keys)
    if not IsServer() then return end
    if keys.attacker == self:GetParent() then
        if keys.target:IsBuilding() or self:GetParent():IsIllusion() then return end

        -- handle the magic attack passive
        if self:GetAbility():IsCooldownReady() and self.brooch_attack == 0 then
            self.brooch_attack = keys.record
        end

        -- handle the crit passive
        if RollPseudoRandomPercentage(self.chance, DOTA_PSEUDO_RANDOM_ITEM_GREATERCRIT, self:GetParent()) then
            table.insert(self.procs, keys.record)
        end
    end
end

function modifier_item_ofrenda_c:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local ability = self:GetAbility()

    if keys.record == self.brooch_attack then
        self.brooch_attack = 0

        parent:AddNewModifier(parent, ability, "modifier_item_ofrenda_c_onhit", {duration = FrameTime()})
        ApplyDamage({
            attacker = parent, 
            victim = keys.target, 
            ability = ability, 
            damage = keys.original_damage, 
            damage_type = DAMAGE_TYPE_MAGICAL, 
            damage_flag = DOTA_DAMAGE_FLAG_MAGIC_AUTO_ATTACK
        })

        local passive = parent:FindModifierByName("modifier_item_revenants_brooch_active")
        if passive ~= nil then passive:Destroy() end

        ability:UseResources(false, false, false, true)
        self:StartIntervalThink(0.1)

    else
        if not ability:IsCooldownReady() then
            local new_cd = ability:GetCooldownTimeRemaining() - self.onhit_cd
            ability:EndCooldown()
            if new_cd > 0 then ability:StartCooldown(new_cd) end
        end
    end
end

function modifier_item_ofrenda_c:OnAttackRecordDestroy(keys)
    if not IsServer() then return end
    if keys.record == self.brooch_attack then self.brooch_attack = 0 end
end

function modifier_item_ofrenda_c:GetModifierProcAttack_BonusDamage_Magical(keys)
	for i, record in pairs(self.procs) do	
		if record == keys.record then
            table.remove(self.procs, i)

            keys.target:EmitSound("Item.Brooch.Target.Melee")

            local proc_damage = keys.damage * self.proc_damage
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, keys.target, proc_damage, nil)
                    
            keys.target:AddNewModifier(
                self:GetParent(), 
                self:GetAbility(), 
                "modifier_item_ofrenda_c_debuff", 
                {duration = self.duration}
            )

            return proc_damage
        end
    end
end

function modifier_item_ofrenda_c:GetOverrideAttackMagical()
    if self:GetParent():HasModifier("modifier_item_revenants_brooch_active") then return 1 else return 0 end
end

--====================================================================================================================

modifier_item_ofrenda_c_debuff = class({})
function modifier_item_ofrenda_c_debuff:IsHidden() return false end
function modifier_item_ofrenda_c_debuff:IsPurgable() return true end
function modifier_item_ofrenda_c_debuff:GetTexture() return "item_ofrenda_c" end
function modifier_item_ofrenda_c_debuff:OnCreated() self.reduction = self:GetAbility():GetSpecialValueFor("reduction") end
function modifier_item_ofrenda_c_debuff:DeclareFunctions() return {MODIFIER_PROPERTY_RESTORATION_AMPLIFICATION} end
function modifier_item_ofrenda_c_debuff:GetModifierPropertyRestorationAmplification() return -self.reduction end

--====================================================================================================================

modifier_item_ofrenda_c_onhit = class({})
function modifier_item_ofrenda_c_onhit:IsHidden() return true end
function modifier_item_ofrenda_c_onhit:IsPurgable() return false end
function modifier_item_ofrenda_c_onhit:DeclareFunctions() return {MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL} end
function modifier_item_ofrenda_c_onhit:GetAbsoluteNoDamagePhysical() return 1 end