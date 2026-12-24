item_assassin_contract = class({})
LinkLuaModifier("modifier_item_assassin_contract", "items/item_assassin_contract", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assassin_contract_passive", "items/item_assassin_contract", LUA_MODIFIER_MOTION_NONE)
function item_assassin_contract:GetIntrinsicModifierName() return "modifier_item_assassin_contract" end
function item_assassin_contract:ItemEquipped()
    local parent = self:GetParent()

    if PlayerResource:GetSelectedHeroEntity(parent:GetPlayerOwnerID()) ~= parent then return end
    if parent:IsTempestDouble() or parent:IsMonkeyKingClone() then return end

    if parent:HasModifier("modifier_item_assassin_contract_passive") then return
    else self.passive = parent:AddNewModifier(parent, self, "modifier_item_assassin_contract_passive", {}) end
        
    if _G.CONTRACTED_PLAYERS == nil then _G.CONTRACTED_PLAYERS = {} end

    if _G.CONTRACTED_PLAYERS[parent:GetPlayerOwnerID()] ~= nil then
        self:SetCurrentCharges(_G.CONTRACTED_PLAYERS[parent:GetPlayerOwnerID()])
    else
        local charges = self:GetSpecialValueFor("init_charges")
        _G.CONTRACTED_PLAYERS[parent:GetPlayerOwnerID()] = charges
        self:SetCurrentCharges(charges)
    end
end

function item_assassin_contract:ItemUnequipped()
    self:SetCurrentCharges(0)
    if self.passive ~= nil then self.passive:Destroy() end
end

function item_assassin_contract:UpdateCharges(amount)
    local cCharges = self:GetCurrentCharges()
    if cCharges <= 0 then return end
    local nCharges = 0
    if amount > cCharges then amount = amount - cCharges else nCharges = cCharges - amount end
    
    local gold = self:GetSpecialValueFor("gold") * amount
    if nCharges == 0 then gold = gold + self:GetSpecialValueFor("gold_bonus") end

    self:SetCurrentCharges(nCharges)

    local player = self:GetCaster():GetPlayerOwner()
    _G.CONTRACTED_PLAYERS[player:GetPlayerID()] = nCharges

    PlayerResource:ModifyGold( player:GetPlayerID(), gold, true, DOTA_ModifyGold_AbilityGold)
    EmitSoundOnClient("General.Coins", player)
	SendOverheadEventMessage( player, OVERHEAD_ALERT_GOLD, self:GetCaster(), gold, player )
end

--====================================================================================================================

modifier_item_assassin_contract = class({})
function modifier_item_assassin_contract:IsHidden() return true end
function modifier_item_assassin_contract:IsPermanent() return true end
function modifier_item_assassin_contract:OnCreated() 
    if IsServer() then self:GetAbility():ItemEquipped() end
end
function modifier_item_assassin_contract:OnDestroy() if IsServer() then self:GetAbility():ItemUnequipped() end end

--====================================================================================================================

modifier_item_assassin_contract_passive = class({})
function modifier_item_assassin_contract_passive:IsHidden() return true end
function modifier_item_assassin_contract_passive:IsPermanent() return true end
function modifier_item_assassin_contract_passive:OnCreated()
    if not IsServer() then return end
    self.hero_kill = self:GetAbility():GetSpecialValueFor("hero_kill")
    self.building_kill = self:GetAbility():GetSpecialValueFor("building_kill")
    self.ward_kill = self:GetAbility():GetSpecialValueFor("ward_kill")
    self.roshan_kill = self:GetAbility():GetSpecialValueFor("roshan_kill")
    self.creep_kill = self:GetAbility():GetSpecialValueFor("creep_kill")
end
function modifier_item_assassin_contract_passive:DeclareFunctions() return {MODIFIER_EVENT_ON_DEATH} end
function modifier_item_assassin_contract_passive:OnDeath(keys)
    if not IsServer() then return end
    if keys.attacker:GetPlayerOwner() ~= self:GetParent():GetPlayerOwner() then return end

    local parent = self:GetParent()
    if parent:GetTeam() == keys.unit:GetTeam() then return end
    if not parent:IsRealHero() then return end
    if parent:IsIllusion() or parent:IsClone() or parent:IsTempestDouble() or parent:IsMonkeyKingClone() then return end
    
    local ability = self:GetAbility()
    if ability:GetCurrentCharges() <= 0 then return end

    if keys.unit:IsRealHero() then ability:UpdateCharges(self.hero_kill)
    elseif keys.unit:IsBuilding() then ability:UpdateCharges(self.building_kill)
    elseif string.find(keys.unit:GetUnitName(), "wards") then ability:UpdateCharges(self.ward_kill)
    elseif string.find(keys.unit:GetUnitName(), "roshan") then ability:UpdateCharges(self.roshan_kill)
    else ability:UpdateCharges(self.creep_kill) end
end