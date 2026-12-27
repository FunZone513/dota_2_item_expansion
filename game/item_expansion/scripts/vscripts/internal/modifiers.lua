--MARK: Resonance
LinkLuaModifier("modifier_item_magem_onhit", "items/item_magem", LUA_MODIFIER_MOTION_NONE)
modifier_resonance_handler = class({})
function modifier_resonance_handler:IsHidden() return true end
function modifier_resonance_handler:IsPermanent() return true end
function modifier_resonance_handler:RemoveOnDeath() return not (self:GetParent():IsRealHero()) end

function modifier_resonance_handler:OnCreated()
    if not IsServer() then return end
    self.__sources = {}
    self.__onhit = nil 
    self:StartIntervalThink(0.1)
end

function modifier_resonance_handler:OnIntervalThink() self:CheckSources() end

-- add an item handle to the tracker
function modifier_resonance_handler:AddSource(item)
    if not item or type(item) ~= "table" then 
        return print("ERROR: resonance AddSource(item) given invalid 'item' argument")
    end

    if item:GetCaster() ~= self:GetParent() then return end

    local exists = false
    for i,source in ipairs(self.__sources) do
        if source == item:entindex() then
            exists = true
            break
        end
    end

    if not exists then table.insert(self.__sources, item:entindex()) end
end

-- remove an item handle from being tracked
function modifier_resonance_handler:RemoveSource(item)
    for i,source in ipairs(self.__sources) do
        if source == item:entindex() then
            table.remove(self.__sources, i)
            update = true
            break
        end
    end
end

-- wipe and redo the source list
function modifier_resonance_handler:RefreshSources()
    self.__sources = {}
    for i = 0, DOTA_ITEM_SLOT_6 do
        local item = self:GetParent():GetItemInSlot(i)
        if item ~= nil then
            if item:GetCaster() == self:GetParent() then 
                if item:IsResonanceItem() then
                    table.insert(self.__sources, item:entindex())
                end
            end
        end
    end
    self:ResetOnhitMod()
end

-- remove and delete the reference to the onhit modifier
function modifier_resonance_handler:ResetOnhitMod()
    if self.__onhit and not self.__onhit:IsNull() then
        self.__onhit:Destroy()
        self.__onhit = nil
    end
end

-- general check if everything is kosher and create the onhit mod if so
function modifier_resonance_handler:CheckSources()
    
    -- no sources = no modifier
    if self.__sources[1] == nil then
        if not self.__onhit or self.__onhit:IsNull() then return end
        self.__onhit:Destroy()
        self.__onhit = nil
        return
    end
    
    -- if we have a source and no modifier
    if self.__onhit == nil then

        -- check for an available source (not in backpack)
        for i,entindex in ipairs(self.__sources) do
            local source = EntIndexToHScript(entindex)
            if source:GetItemState() ~= 0 then
                self.__onhit = self:GetParent():AddNewModifier(
                    self:GetParent(), 
                    source, 
                    "modifier_item_magem_onhit", 
                    {}
                )
                return
            end
        end
    
        -- theres only backpack sources available
        return
    end

    -- check if the tracked modifier is old / invalid
    if self.__onhit ~= nil then
        local reset = false

        -- invalid modifier
        if self.__onhit:IsNull() or not self.__onhit.GetAbility then 
            reset = true

        -- item checks
        elseif self.__onhit:GetAbility() then
            local item = self.__onhit:GetAbility()

            -- invalid item
            if item == nil or item:IsNull() then
                reset = true

            -- item not in inventory
            elseif item:GetItemSlot() == -1 or item:GetItemSlot() > DOTA_ITEM_SLOT_6 then
                reset = true

            -- item not ready (eg; swapped in from backpack)
            elseif item:GetItemState() == 0 then
                reset = true
            end
        end

        -- reset if needed
        if reset then return self:ResetOnhitMod() end
    end
    
    -- check if the onhit modifier's source is still being tracked
    local tracked = false
    for i,source in ipairs(self.__sources) do
        if source == self.__onhit:GetAbility():entindex() then
            tracked = true
            break
        end
    end

    -- add the onhit modifier for the first listed source
    if not tracked then self:ResetOnhitMod() end
end

--====================================================================================================================

--MARK: Potency
modifier_generic_potency = class({})
function modifier_generic_potency:IsHidden() return true end
function modifier_generic_potency:IsPurgable() return false end
function modifier_generic_potency:RemoveOnDeath() return true end
function modifier_generic_potency:DeclareFunctions() return {MODIFIER_PROPERTY_ATTACK_POTENCY} end
function modifier_generic_potency:GetModifierPropertyAttackPotency() 
    return self:GetAbility():GetSpecialValueFor("attack_potency") - 100
end

--====================================================================================================================

-- MARK: Revealed
modifier_generic_revealed = class({})
function modifier_generic_revealed:IsHidden() return true end
function modifier_generic_revealed:IsPurgable() return false end
function modifier_generic_revealed:RemoveOnDeath() return true end
function modifier_generic_revealed:DeclareFunctions() return {MODIFIER_PROPERTY_PROVIDES_FOW_POSITION} end
function modifier_generic_revealed:GetModifierProvidesFOWVision() return 1 end