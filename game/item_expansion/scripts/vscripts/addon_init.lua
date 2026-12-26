require("internal/custom_indicator")
require("internal/custom_barriers")

if IsServer() then

    --== Custom Server functions

    -- adding an mk clone function
    function CDOTA_BaseNPC:IsMonkeyKingClone() 
        return self:HasModifier("modifier_monkey_king_fur_army_soldier_hidden") 
    end

    -- adding a ranged filter for venge
    function CDOTA_BaseNPC:IsOnlyRangedAttacker()
        if self:HasAbility("vengefulspirit_retribution") then
            return false
        else 
            return self:IsRangedAttacker() 
        end
    end

    -- returns a float with which to adjust the distance of forced movement effects
    function CDOTA_BaseNPC:GetKnockbackAmplification(enemy)
        enemy = enemy or false
        local total = 1.0

        -- some only trigger for enemy or ally movement modifiers
        if enemy then

            -- magnus innate
            local solid_core = self:FindAbilityByName("magnataur_solid_core")
            if solid_core and not solid_core:IsNull() then
                if solid_core:GetLevel() > 0 then
                    total = total * (1 - solid_core:GetSpecialValueFor("knockback_reduction")/100)
                end
            end   
        
        else

            -- nullifier
            local nulli = self:FindModifierByName("modifier_item_nullifier_mute")
            if nulli and not nulli:IsNull() then
                total = total * (1 - nulli:GetAbility():GetSpecialValueFor("knockback_reduction")/100)
            end
        
        end

        -- tough neutral enchantment
        local tough = self:FindModifierByNameAndCaster("modifier_item_enhancement_tough", self)
        if tough and not tough:IsNull() then
            total = total * (1 - tough:GetAbility():GetSpecialValueFor("knockback_resist")/100)    
        end

        --! stonefeather has no way of determining the item state, so I don't know whether to increase or decrease
        -- stonefeather satchel
        --[[ local stonefeather = self:FindModifierByNameAndCaster("modifier_item_stonefeather_satchel", self)
        if stonefeather and not stonefeather:IsNull() then
            local value = stonefeather:GetAbility():GetSpecialValueFor("knockback_resistance")
            --total = total * (1 + value/100)
        end ]]

        return total
    end

    -- specific abilities don't let you move heroes out of them
    function CDOTA_BaseNPC:CanBeForceMoved()
        return not (
            self:HasModifier("modifier_enigma_black_hole_pull") or
            self:HasModifier("modifier_faceless_void_chronosphere_freeze")
        )
    end

    -- C.A.R. magic to let units not block neutral camps
    function CDOTA_BaseNPC:SetBlockCreepSpawn(block)
        self.__not_block_neutral_spawn = not block
        DoEntFire("neutralcamp_*", "Disable", "", 0, nil, nil)
        DoEntFire("neutralcamp_*", "Enable", "", 0.01, nil, nil)
    end

    -- whether the item has a resonance KV declaration
    function CDOTA_Item:IsResonanceItem()
        return self:GetAbilityKeyValues()["ResonanceItem"] == 1
    end

else

    --== Custom Client functions

    -- adding an mk clone function
    function C_DOTA_BaseNPC:IsMonkeyKingClone() 
        return self:HasModifier("modifier_monkey_king_fur_army_soldier_hidden") 
    end

    -- adding a ranged filter for venge
    function C_DOTA_BaseNPC:IsOnlyRangedAttacker()
        if self:HasModifier("modifier_vengefulspirit_retribution") then
            return false
        else 
            return self:IsRangedAttacker() 
        end
    end

end