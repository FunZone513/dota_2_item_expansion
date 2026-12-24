item_stalkers_fangs = class({})
LinkLuaModifier("modifier_item_stalkers_fangs", "items/item_stalkers_fangs", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_stalkers_fangs_debuff", "items/item_stalkers_fangs", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_stalkers_fangs_passive", "items/item_stalkers_fangs", LUA_MODIFIER_MOTION_NONE)
function item_stalkers_fangs:GetIntrinsicModifierName() return "modifier_item_stalkers_fangs" end

--====================================================================================================================

modifier_item_stalkers_fangs = class({})
function modifier_item_stalkers_fangs:IsHidden() return true end
function modifier_item_stalkers_fangs:IsPermanent() return true end
function modifier_item_stalkers_fangs:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_stalkers_fangs:OnCreated()
    self.atk_speed = self:GetAbility():GetSpecialValueFor("str")

    if IsServer() then 
        self.mod = self:GetParent():AddNewModifier(
            self:GetParent(), 
            self:GetAbility(), 
            "modifier_item_stalkers_fangs_passive", 
            {}
        )
    end
end

function modifier_item_stalkers_fangs:OnDestroy() if IsServer() then if self.mod then self.mod:Destroy() end end end
function modifier_item_stalkers_fangs:DeclareFunctions() return {MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT} end
function modifier_item_stalkers_fangs:GetModifierAttackSpeedBonus_Constant() return self.atk_speed end

--====================================================================================================================

modifier_item_stalkers_fangs_passive = class({})
function modifier_item_stalkers_fangs_passive:IsHidden() return self:GetAbility():GetSecondaryCharges() == 0 end
function modifier_item_stalkers_fangs_passive:IsPermanent() return true end
function modifier_item_stalkers_fangs_passive:GetTexture() return "item_stalkers_fangs" end

function modifier_item_stalkers_fangs_passive:OnCreated()
    --self.angle_diff = self:GetAbility():GetSpecialValueFor("angle_diff")
    self.duration = self:GetAbility():GetSpecialValueFor("debuff_duration")
    
    if not IsServer() then return end
    self.delay = self:GetAbility():GetSpecialValueFor("delay")
    self.hidden_time = 0
    self:StartIntervalThink(0.1)
end

function modifier_item_stalkers_fangs_passive:OnIntervalThink()
    if self:GetParent():CanBeSeenByAnyOpposingTeam() then
        self.hidden_time = 0
    else 
        self.hidden_time = self.hidden_time + 0.1
    end

    if self.hidden_time >= self.delay then
        self.hidden_time = 0
        self:GetAbility():SetSecondaryCharges(1)
        self:StartIntervalThink(-1)
    end
end

function modifier_item_stalkers_fangs_passive:DeclareFunctions() 
    return {MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL} 
end

function modifier_item_stalkers_fangs_passive:GetModifierProcAttack_BonusDamage_Physical(keys)
    if keys.attacker ~= self:GetParent() then return end
    if keys.target:IsBuilding() then return end

    local damage = 0
    if self:GetAbility():GetSecondaryCharges() > 0 then
        damage = self:GetAbility():GetSpecialValueFor("proc_damage")

        if IsServer() then
            self:StartIntervalThink(0.1)
            self.hidden_time = 0
            self:GetAbility():SetSecondaryCharges(0)
        end

        keys.target:AddNewModifier(
            self:GetParent(),
            self:GetAbility(),
            "modifier_item_stalkers_fangs_debuff",
            {duration = self.duration}
        )

        ParticleManager:CreateParticle("particles/stalkers_fang_backstab.vpcf", PATTACH_ABSORIGIN_FOLLOW, keys.target) 
    end

    return damage
end

--[[ function modifier_item_stalkers_fangs_passive:IsFacingAway(unit)
    local facing_direction = unit:GetAnglesAsVector().y
	local attacker_vector = (self:GetParent():GetOrigin() - unit:GetOrigin()):Normalized()
	local attacker_direction = VectorToAngles( attacker_vector ).y
	local angle_diff = AngleDiff( facing_direction, attacker_direction )
	angle_diff = math.abs(angle_diff)

    return angle_diff > self.angle_diff
end ]]

--====================================================================================================================

modifier_item_stalkers_fangs_debuff = class({})
function modifier_item_stalkers_fangs_debuff:IsDebuff() return true end
function modifier_item_stalkers_fangs_debuff:GetTexture() return "item_stalkers_fangs" end
function modifier_item_stalkers_fangs_debuff:OnCreated() 
    self.armour_reduction = self:GetAbility():GetSpecialValueFor("armour_reduction") 
end
function modifier_item_stalkers_fangs_debuff:DeclareFunctions() return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS} end
function modifier_item_stalkers_fangs_debuff:GetModifierPhysicalArmorBonus() return -self.armour_reduction end