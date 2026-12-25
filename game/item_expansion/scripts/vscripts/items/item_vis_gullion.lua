item_vis_gullion = class({})
LinkLuaModifier("modifier_item_vis_gullion", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vis_gullion_debuff", "items/item_vis_gullion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
function item_vis_gullion:GetIntrinsicModifierName() return "modifier_item_vis_gullion" end

--====================================================================================================================

modifier_item_vis_gullion = class({})
function modifier_item_vis_gullion:IsHidden() return true end
function modifier_item_vis_gullion:IsPermanent() return true end

function modifier_item_vis_gullion:OnCreated()
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.int = ability:GetSpecialValueFor("int")
    self.mana = ability:GetSpecialValueFor("mana")
   
    if IsServer() then 
        self.magem = self:GetParent():AddNewModifier(
            self:GetParent(), 
            ability, 
            "modifier_item_magem_onhit", 
            {}
        )

        self.magem.ProcMagemOnhitEffect = function(self, keys)
            keys.target:AddNewModifier(
                self:GetParent(), 
                ability, 
                "modifier_item_vis_gullion_debuff", 
                {duration = ability:GetSpecialValueFor("duration")}
            )
        end
    end
end

function modifier_item_vis_gullion:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS
    }
end
function modifier_item_vis_gullion:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_item_vis_gullion:GetModifierBonusStats_Intellect() return self.int end
function modifier_item_vis_gullion:GetModifierManaBonus() return self.mana end

--====================================================================================================================

modifier_item_vis_gullion_debuff = class({})
function modifier_item_vis_gullion_debuff:IsHidden() return false end
function modifier_item_vis_gullion_debuff:IsPurgable() return true end
function modifier_item_vis_gullion_debuff:IsDebuff() return true end
function modifier_item_vis_gullion_debuff:GetTexture() return "item_vis_gullion" end
function modifier_item_vis_gullion_debuff:OnCreated() self.mult = self:GetAbility():GetSpecialValueFor("regen_mult") end
function modifier_item_vis_gullion_debuff:DeclareFunctions() return {MODIFIER_PROPERTY_HEALTH_DRAIN_CONSTANT} end
function modifier_item_vis_gullion_debuff:GetModifierHealthDrainConstant() return self:GetParent():GetManaRegen() * self.mult end