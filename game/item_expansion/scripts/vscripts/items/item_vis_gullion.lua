item_vis_gullion = class({})
LinkLuaModifier("modifier_item_vis_gullion", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vis_gullion_debuff", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_vis_gullion:GetIntrinsicModifierName() return "modifier_item_vis_gullion" end

function item_vis_gullion:ProcMagemOnhitEffect(keys)
    keys.target:AddNewModifier(
        self:GetCaster(), 
        self, 
        "modifier_item_vis_gullion_debuff", 
        {duration = self:GetSpecialValueFor("duration")}
    )
end

--====================================================================================================================

modifier_item_vis_gullion = class({})
function modifier_item_vis_gullion:IsHidden() return true end
function modifier_item_vis_gullion:IsPermanent() return true end

function modifier_item_vis_gullion:OnCreated()
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.int = ability:GetSpecialValueFor("int")
    self.mana = ability:GetSpecialValueFor("mana")
   
    if not IsServer() then return end
        self.crits = {}
    end
end

function modifier_item_vis_gullion:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE, 
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
    }
end

function modifier_item_vis_gullion:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_vis_gullion:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_vis_gullion:GetModifierManaBonus() return self.mana end

function modifier_item_vis_gullion:GetModifierPreAttack_CriticalStrike(keys)
    --if keys.target:IsBuilding() then return end

    local chance = self:GetAbility():GetSpecialValueFor("chance")
    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_ITEM_LESSERCRIT, self:GetParent()) then
        table.insert(self.crits, keys.record)
        return damage
    end
end

function modifier_item_vis_gullion:GetModifierProcAttack_Feedback(keys)
    for i,record in ipairs(self.crits) do
        if record == keys.record then
            table.remove(self.crits, i)
            EmitSoundOn( "Hero_Juggernaut.BladeDance", keys.target )
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, keys.target, keys.damage, nil)
            break
        end
    end
end

--====================================================================================================================

modifier_item_vis_gullion_debuff = class({})
function modifier_item_vis_gullion_debuff:IsHidden() return false end
function modifier_item_vis_gullion_debuff:IsPurgable() return true end
function modifier_item_vis_gullion_debuff:IsDebuff() return true end
function modifier_item_vis_gullion_debuff:GetTexture() return "item_vis_gullion" end
function modifier_item_vis_gullion_debuff:OnCreated() self.mult = self:GetAbility():GetSpecialValueFor("regen_mult") end
function modifier_item_vis_gullion_debuff:DeclareFunctions() return {MODIFIER_PROPERTY_HEALTH_DRAIN_CONSTANT} end
function modifier_item_vis_gullion_debuff:GetModifierHealthDrainConstant() return self:GetParent():GetManaRegen() * self.mult end