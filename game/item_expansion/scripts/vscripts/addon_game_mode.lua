if ItemExpansion == nil then ItemExpansion = class({}) end

require("internal/timers")
require("internal/utils")

ItemExpansion.valid_bot_heroes = {
	--? Strength
	"axe",
	"bristleback",
	"dragon_knight",
	"omniknight",
	"pudge",
	"sven",
	"tidehunter",
	"tiny",
	"skeleton_king",

	--? Agility
	"bloodseeker",
	"drow_ranger",
	"juggernaut",
	"luna",
	"phantom_assassin",
	"razor",
	"sniper",
	"nevermore",
	"vengefulspirit",
	"viper",

	--? Intelligence
	"crystal_maiden",
	"jakiro",
	"lich",
	"lina",
	"lion",
	"necrolyte",
	"shadow_shaman",
	"skywrath_mage",
	"warlock",
	"witch_doctor",
	"zuus",

	--? Universal
	"bane",
	"dazzle",
	"death_prophet",
	"sand_king",
	"windrunner"
} 

function Precache( context )
	PrecacheResource("model", "models/creeps/roshan/aegis.vmdl", context)

	PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
	
    PrecacheResource("particle", "particles/econ/items/huskar/huskar_2021_immortal/huskar_2021_immortal_burning_spear_debuff_flame_circulate.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_shredder.vsndevts", context )
	
    PrecacheResource("particle", "particles/units/heroes/hero_primal_beast/primal_beast_rock_throw_impact_dust.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_primal_beast/primal_beast_rock_throw_impact_rock_debris.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_primal_beast/primal_beast_onslaught_charge_trails.vpcf", context)

    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_primal_beast.vsndevts", context )

	PrecacheResource("particle", "particles/units/heroes/hero_dark_willow/dark_willow_shadow_attack_explosion.vpcf", context)
	PrecacheResource("particle", "particles/plight_bringer_mark.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_pugna.vsndevts", context)

	PrecacheResource("model", "models/particle/legion_duel_banner.vmdl", context)
	PrecacheResource("particle", "particles/warding_banner_ring.vpcf", context)
	PrecacheResource("particle", "particles/warding_banner_healing.vpcf", context)
	PrecacheResource("particle", "particles/warding_banner_dust.vpcf", context)
	PrecacheResource("particle", "particles/dev/library/base_dust_hit_burst.vpcf", context)
	PrecacheResource("soundfile", "sounds/items/minotaur_horn.vsnd", context )
    PrecacheResource("soundfile", "sounds/misc/soundboard/horn.vsnd", context )

    PrecacheResource("soundfile", "sounds/items/butterfly.vsnd", context )
	PrecacheResource("particle", "particles/knave_render_butterflies.vpcf", context)
	PrecacheResource("particle", "particles/knave_render_butterflies_e.vpcf", context)
	PrecacheResource("particle", "particles/knave_render_ring.vpcf", context)
	--PrecacheResource("particle", "particles/knave_render_ring_e.vpcf", context)

    PrecacheResource("soundfile", "sounds/misc/creep_deaths/death_dragonspawn_overseer.vsnd", context )
	PrecacheResource("particle", "particles/status_fx/status_effect_doom.vpcf", context)

    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_venomancer.vsndevts", context )
	PrecacheResource("particle", "particles/magic_banana_fling.vpcf", context)
	PrecacheResource("particle", "particles/magic_banana_ring.vpcf", context)
	PrecacheResource("particle", "particles/magic_banana_regen.vpcf", context)
	PrecacheResource("model", "models/props_gameplay/banana_prop_closed.vmdl", context)

	-- Fae Cage / Chimera Pact
	PrecacheResource("particle", "particles/fae_cage_pet_ground.vpcf", context)
	PrecacheResource("particle", "particles/fae_cage_pet_ambient_a.vpcf", context)
	PrecacheResource("particle", "particles/fae_cage_pet_ambient_e.vpcf", context)
	PrecacheResource("particle", "particles/scarecrow_die_smoke.vpcf", context)
	PrecacheResource("model", "models/props_gameplay/frog.vmdl", context)
    PrecacheResource("model", "models/props_gameplay/cold_frog.vmdl", context)
    PrecacheResource("model", "models/props_gameplay/pig.vmdl", context)
    PrecacheResource("model", "models/props_gameplay/chicken.vmdl", context)
    PrecacheResource("model", "models/props_gameplay/roquelaire/roquelaire.vmdl", context)
    PrecacheResource("model", "models/props_gameplay/soccer_ball.vmdl", context)
    PrecacheResource("model", "models/props_gameplay/rat_balloon.vmdl", context)
    PrecacheResource("model", "models/props_gameplay/dummy/dummy.vmdl", context)
    PrecacheResource("model", "maps/reef_assets/characters/darkreef_ambient_dire/darkreef_jelly_large.vmdl", context)
    PrecacheResource("model", "models/items/furion/treant/the_ancient_guardian_the_ancient_treants/the_ancient_guardian_the_ancient_treants.vmdl", context)
    PrecacheResource("model", "models/items/beastmaster/hawk/ti9_cache_beast_master_dinosaurs_telepathy_hawk/ti9_cache_beast_master_dinosaurs_telepathy_hawk.vmdl", context)
    PrecacheResource("model", "models/items/furion/treant/allfather_of_nature_treant/allfather_of_nature_treant.vmdl", context)
    PrecacheResource("model", "models/items/juggernaut/ward/frostivus2018_jugg_northern_wanderer_ward/frostivus2018_jugg_northern_wanderer_ward.vmdl", context)
    PrecacheResource("model", "models/items/tuskarr/sigil/lobodon_tusk_sigil/lobodon_tusk_sigil.vmdl", context)
    PrecacheResource("model", "models/items/broodmother/spiderling/ti9_cache_brood_mother_of_thousands_spiderling/ti9_cache_brood_mother_of_thousands_spiderling.vmdl", context)
    PrecacheResource("model", "models/items/pugna/ward/draining_wight/draining_wight.vmdl", context)
    PrecacheResource("model", "models/items/juggernaut/ward/ti8_jugg_obsidian_avenger_ward/ti8_jugg_obsidian_avenger_ward.vmdl", context)
    PrecacheResource("model", "models/items/venomancer/ward/venomancer_millipede_ward/venomancer_millipede_ward.vmdl", context)
    PrecacheResource("model", "models/items/wards/eyeofforesight/eyeofforesight.vmdl", context)
    PrecacheResource("model", "models/items/witchdoctor/wd_ward/teller_of_the_auspice_ability/teller_of_the_auspice_ability.vmdl", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_beastmaster.vsndevts", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_puck.vsndevts", context )

	PrecacheResource("particle", "particles/units/heroes/hero_bloodseeker/bloodseeker_rupture_constant.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/fall_major_2016/radiant_fountain_regen_fm06_leaves_d.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_treant.vsndevts", context )

	PrecacheResource("particle", "particles/econ/items/ancient_apparition/aa_2021_immortal/aa_2021_immortal_chilling_projectile_head.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_visage.vsndevts", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_abaddon.vsndevts", context )

	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_broodmother.vsndevts", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tusk.vsndevts", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_juggernaut.vsndevts", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_furion.vsndevts", context )

	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_arc_warden.vsndevts", context )
	PrecacheResource("particle", "particles/econ/events/battlecup/battle_cup_fall_destroy_ring.vpcf", context)

	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_drow_ranger.vsndevts", context )

	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_dark_willow.vsndevts", context )

	PrecacheResource("particle", "particles/items5_fx/repair_kit.vpcf", context)
	PrecacheResource("particle", "particles/items5_fx/repair_kit_ancient.vpcf", context)
	PrecacheResource("particle", "particles/items5_fx/repair_kit_regen.vpcf", context)
	PrecacheResource("particle", "particles/items5_fx/repair_kit_ancient_regen.vpcf", context)

	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_hoodwink.vsndevts", context )
	PrecacheResource("particle", "particles/econ/events/fall_2021/phase_boots_fall_2021_streaks.vpcf", context)

	PrecacheResource("particle", "particles/econ/items/ember_spirit/ember_ti9/ember_ti9_flameguard_shield.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_ember_spirit.vsndevts", context )

	PrecacheResource("particle", "particles/econ/items/drow/drow_arcana/drow_arcana_lifesteal.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_gods_strength.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_life_stealer.vsndevts", context )

	PrecacheResource("particle", "particles/thunderfist_lightning.vpcf", context)
	PrecacheResource("particle", "particles/thunderfist_stuff.vpcf", context)
	PrecacheResource("particle", "particles/thunderfist_ring.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_razor/razor_storm_lightning_strike.vpcf", context)

	PrecacheResource("particle", "particles/mountain_carver_cleave.vpcf", context)
	PrecacheResource("particle", "particles/mountain_carver_active.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_phantom_assassin.vsndevts", context )

	--[[ PrecacheResource("particle", "particles/soul_siphon_rope.vpcf", context)
	PrecacheResource("particle", "particles/soul_siphon_overhead_core.vpcf", context)
	PrecacheResource("particle", "particles/soul_siphon_overhead_rays.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_pugna/pugna_decrepify.vpcf", context)

	PrecacheResource("particle", "particles/vis_gullion_shield.vpcf", context)
	PrecacheResource("particle", "particles/vis_gullion_brokenshield.vpcf", context) ]]

	PrecacheResource("particle", "particles/seraphim_globe_glow.vpcf", context)

	PrecacheResource("particle", "particles/stalkers_fang_backstab.vpcf", context)

	PrecacheResource("particle", "particles/magical_effuser.vpcf", context)

	PrecacheResource("particle", "particles/coven_mordiggian.vpcf", context)
	PrecacheResource("particle", "particles/coven_mordiggian_overhead.vpcf", context)

	PrecacheResource("particle", "particles/shine_blade_glow.vpcf", context)
	PrecacheResource("particle", "particles/shine_blade_glow_ring.vpcf", context)

	PrecacheResource("particle", "particles/tainted_visage.vpcf", context)

	PrecacheResource("particle", "particles/vicarious_soul.vpcf", context)

	PrecacheResource("particle", "particles/hazer.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_riki_smoke_screen_shard.vpcf", context)

	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_terrorblade.vsndevts", context)

	PrecacheResource("model", "models/heroes/treant_protector/treant_eyes.vmdl", context)
	PrecacheResource("particle", "particles/units/heroes/hero_hoodwink/hoodwink_bushwhack_target_tree.vpcf", context)

	PrecacheResource("particle", "particles/neutral_fx/mud_golem_hurl_boulder.vpcf", context)
	PrecacheResource("soundfile", "sounds/weapons/towers/attack_golem.vsnd", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tiny.vsndevts", context)

	PrecacheResource("particle", "particles/trappers_gear_trap.vpcf", context)
	PrecacheResource("model", "models/props_gameplay/antler_trap.vmdl", context)

	PrecacheResource("particle", "particles/manacopia.vpcf", context)


	ItemExpansion._BotsEnabled = GetMapName() == "dota_w_bots"
	if ItemExpansion._BotsEnabled then
		print("Loading bot models")
		for _,hero_name in ipairs(ItemExpansion.valid_bot_heroes) do
			PrecacheUnitByNameAsync("npc_dota_hero_"..hero_name, function() end, nil)
		end
	end
end

-- Create the game mode when we activate
function Activate()
	GameRules.AddonTemplate = ItemExpansion()
	GameRules.AddonTemplate:InitGameMode()
end

function ItemExpansion:InitGameMode()
	--print( "Template addon is loaded." )
	local gamemode = GameRules:GetGameModeEntity()
	gamemode:SetUseDefaultDOTARuneSpawnLogic(true)
	gamemode:SetFreeCourierModeEnabled(true)
	gamemode:SetTowerBackdoorProtectionEnabled(true)
	
	gamemode:SetThink( "OnThink", self, "GlobalThink", 2 )

	gamemode:SetDamageFilter(ItemExpansion.DamageFilter, {})

	--TODO: need to make a game event for the hud error on pano side
	gamemode:SetExecuteOrderFilter(ItemExpansion.OrderFilter, {})

	LinkLuaModifier("modifier_resonance_handler", "internal/modifiers", LUA_MODIFIER_MOTION_NONE)
	ListenToGameEvent("npc_spawned", function(event)
		local unit = event.entindex and EntIndexToHScript(event.entindex)
		if not unit then return end

		if unit:IsRealHero() and not unit:HasModifier("modifier_resonance_handler") then
            unit:AddNewModifier(unit, nil, "modifier_resonance_handler", {}) 
        end
	end, nil)

	-- item removed from inventory
	ListenToGameEvent("dota_hero_inventory_item_change", function(event)
		local playerid = event.player_id -- int
		local hero = event.hero_entindex and EntIndexToHScript(event.hero_entindex) -- handle
		local item = event.item_entindex and EntIndexToHScript(event.item_entindex) -- handle

		-- sanity check
		if not hero or not item then return end
		if hero:GetPlayerOwnerID() ~= playerid then return end
		if item:GetCaster() == nil then return end
		--if item:GetPurchaser() ~= hero then return end --* may break for lone druid

		-- only for heroes with resonance tracking (should be all real heroes prayge)
		local resonance = item:GetCaster():FindModifierByName("modifier_resonance_handler")
		if not resonance then return end

		-- only considering resonance items
		if not item:IsResonanceItem() then return end

		-- if the item is not in the inventory anymore
		if event.removed or event.dropped or event.sold then return resonance:RemoveSource(item) end

		-- check the item is being put into the actual inventory
		local slot = item:GetItemSlot()
		if item:GetItemSlot() == -1 or item:GetItemSlot() > DOTA_ITEM_SLOT_6 then return end

		-- if we got to here then presumably the item was just added to the inventory
		Timers:CreateTimer(function() resonance:AddSource(item) end)

	end, nil)

	ListenToGameEvent("dota_courier_transfer_item", function(event)
		local item = event.item_entindex and EntIndexToHScript(event.item_entindex)
		if not item then return end

		local hero = event.hero_entindex and EntIndexToHScript(event.hero_entindex)
		if not hero then return end
		
		local resonance = hero:FindModifierByName("modifier_resonance_handler")
		if not resonance then return end

		if not item:IsResonanceItem() then return end
		if item:GetItemSlot() == -1 or item:GetItemSlot() > DOTA_ITEM_SLOT_6 then return end		

		Timers:CreateTimer(function() resonance:AddSource(item) end)

	end, nil)

	ListenToGameEvent("dota_item_combined", function(event)
		local kv = GetAbilityKeyValuesByName(event.itemname)
		if kv["ResonanceItem"] ~= 1 then return end

		local hero = PlayerResource:GetPlayer(event.PlayerID):GetAssignedHero()
		local resonance = hero:FindModifierByName("modifier_resonance_handler")
		if not resonance then return end

		Timers:CreateTimer(function() resonance:RefreshSources() end)

	end, nil)
end

function ItemExpansion:DamageFilter(event)
	local attacker = event.entindex_attacker_const and EntIndexToHScript(event.entindex_attacker_const)
	local target = event.entindex_victim_const and EntIndexToHScript(event.entindex_victim_const)
	
	-- vis gullion spell crit
	if attacker:HasModifier("modifier_item_vis_gullion") then
		
		-- check if they have the item for sanity
		local item = attacker:FindItemInInventory("item_vis_gullion")
		if not item then return true end

		-- filter out non-ability damage
		local ability = event.entindex_inflictor_const and EntIndexToHScript(event.entindex_inflictor_const)
		if not ability then return true end

		-- general filters
		if attacker:IsIllusion() then return true end
		if ability:IsItem() then return true end
		if target:IsBuilding() then return true end

		-- should at least be an increase
		local amp = item:GetSpecialValueFor("spell_damage")/100
		if amp < 1 or event.damage == 0 then return true end

		-- try to actually crit the damage
		local chance = item:GetSpecialValueFor("chance")
		if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GAME_2, attacker) then
			--print("increased", event.damage, event.damage * amp)
			event.damage = event.damage*amp
			--EmitSoundOn( "Hero_Juggernaut.BladeDance", target )
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_DEADLY_BLOW, target, event.damage, nil)
		end
	end

	return true
end

function ItemExpansion:OrderFilter( event )
	-- idk if needed but only players should be sending orders so
	if not event.issuer_player_id_const then return true end

	-- check for orders we don't want to allow
	local order = event.order_type
	if order == DOTA_UNIT_ORDER_ATTACK_TARGET or
	   --order == DOTA_UNIT_ORDER_CAST_TARGET or
	   order == DOTA_UNIT_ORDER_MOVE_TO_TARGET then

		-- only if theres a valid target
		local target = event.entindex_target and EntIndexToHScript(event.entindex_target)
		if not target or not target.HasModifier then return true end

		-- check for haze interactions
		if target:HasModifier("modifier_item_hazer_cloud") then
			for i,unitindex in pairs(event.units) do
				local unit = unitindex and EntIndexToHScript(unitindex)
				if unit then

					-- don't cancel orders on allies
					if target:GetTeam() == unit:GetTeam() then return true end

					-- cancel if we don't have the cloud
					if not unit:HasModifier("modifier_item_hazer_cloud") then
						--! need to make a custom event to send to panorama to do the error popup message
						event.order_type = DOTA_UNIT_ORDER_NONE
						return true
					end
				end
			end
		end
	end	

	return true
end

--[[ --? bot stuff
function ItemExpansion:OrderFilter( event )
	if not self._BotsEnabled then return true end

	local eindex = event.units["0"]
	if not eindex then return end
	
	local unit = EntIndexToHScript(eindex)
	if self:IsHeroBotPlayer(unit) then
		if event.order_type == DOTA_UNIT_ORDER_CAST_POSITION then

			local ability = EntIndexToHScript(event.entindex_ability)
			if not ability then return true end
			if ability:GetAbilityName() == "item_tpscroll" then

				-- radiant and dire fountain are at about -/+ (6900, 6400) respectively
				local x_dist = math.abs(math.abs(event.position_x) - 6900)
				local y_dist = math.abs(math.abs(event.position_y) - 6400)

				-- stop fucking tping back to base randomly you idiots
				if x_dist <= 1000 and y_dist <= 1000 then
					if (unit:GetHealth()/unit:GetMaxHealth())*100 > 60 then 
						print(unit:GetName().." tried to tp to base >:(")
						
						--TODO: I need to find something to make the bots do so they stop tping on repeat
						--event.order_type = DOTA_UNIT_ORDER_MOVE_TO_POSITION
						--event.entindex_ability = nil

						return true 
					end
				end
			end
		end 
	end

	return true
end
]]

function ItemExpansion:IsHeroBotPlayer( unit )
	if not self._BotsEnabled then return false end
	if self.player_heroes[unit:GetUnitName()] then return false end
	return true
end

-- Evaluate the state of the game
function ItemExpansion:OnThink()
	if GameRules:State_Get() == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
		if not self._DaytimeFixed then 
			GameRules:SetTimeOfDay(0.25)
			self._DaytimeFixed = true

			-- C.A.R. magic to let units not block neutral camps, actual function is in addon_init
			local function OnStartTouch(event)
				local activator = event.activator
				local caller = event.caller
				if activator.__not_block_neutral_spawn then
					DoEntFireByInstanceHandle(caller, "EndTouch", "", 0, nil, activator)
				end
			end
			local triggers = Entities:FindAllByName("neutralcamp_*")
			for _, trigger in ipairs(triggers) do
				local scope = trigger:GetOrCreatePrivateScriptScope()
				scope["OnStartTouch"] = OnStartTouch
				trigger:RedirectOutput("OnStartTouch", "OnStartTouch", trigger)
			end

		end

		if self._BotsEnabled then
			-- lategame at 25 mins
			if (GameRules:GetGameTime() >= 60 * 25 + 90) and not self._lategame then
				GameRules:GetGameModeEntity():SetBotsInLateGame(true)
    			GameRules:GetGameModeEntity():SetBotsAlwaysPushWithHuman(true)
				self._lategame = true
			end
		end

		return 1
	--[[ elseif GameRules:State_Get() >= DOTA_GAMERULES_STATE_POST_GAME then
		return nil ]]

	elseif GameRules:State_Get() == DOTA_GAMERULES_STATE_STRATEGY_TIME and not self._AddedBots and self._BotsEnabled then
        local num = 0
		self.player_heroes = {}
		
		require("botnames")

		-- idk why but I've decided to make these local funcs
		local UpdateHeroList = function(name)
			for i,hero in ipairs(self.valid_bot_heroes) do
				if hero == name then
					return "npc_dota_hero_"..table.remove(self.valid_bot_heroes, i)
				end
			end
		end

		local PickHeroForBot = function()
			return "npc_dota_hero_"..table.remove( self.valid_bot_heroes, RandomInt(1, #self.valid_bot_heroes) )
		end

		local PickBotName = function()
			return table.remove( _G._BOTNAMES, RandomInt(1, #_G._BOTNAMES) )
		end

		-- count current players and disable the picked heroes for bot usage
        for i = 0, DOTA_MAX_TEAM_PLAYERS do
            if PlayerResource:IsValidPlayer(i) then
                local player = PlayerResource:GetPlayer(i)
                if PlayerResource:HasSelectedHero(i) == false then
                    player:MakeRandomHeroSelection()
                end
                num = num + 1

				local hero_name = PlayerResource:GetSelectedHeroName(i)
				if hero_name and hero_name ~= "" then
					self.player_heroes[hero_name] = true
                	UpdateHeroList(string.sub(hero_name, #"npc_dota_hero_"))
				end
            end
        end

		--! need to figure out how to get the entityscript bots to work properly
		--* - no ai if no tutorial bots added
		--* - don't buy items, but act normally if at least one tutorial bot is added

		-- fill empty spaces with bots
        if num < 10 then
			for i=1, 5 - PlayerResource:GetPlayerCountForTeam(DOTA_TEAM_GOODGUYS) do
				
				Tutorial:AddBot(PickHeroForBot(), nil, "unfair", true)

				--[[ if i == 1 and not self._AddedBots then
					Tutorial:AddBot(PickHeroForBot(), nil, "unfair", true)
					self._AddedBots = true
				else 

					Timers:CreateTimer( 0.1 * i, function()
						local hero = GameRules:AddBotPlayerWithEntityScript(
							PickHeroForBot(), 
							PickBotName(), 
							DOTA_TEAM_GOODGUYS, 
							'', 
							false
						)
						FindClearSpaceForUnit(hero, Vector(-6900, -6400, 0) + (RandomVector(1)*RandomInt(1, 300)), true)
						hero:SetBotDifficulty(3)
					end, nil)	
				end	 ]]		
			end

			for i=1, 5 - PlayerResource:GetPlayerCountForTeam(DOTA_TEAM_BADGUYS) do
				
				Tutorial:AddBot(PickHeroForBot(), nil, "unfair", false)

				--[[ if i == 1 and not self._AddedBots then
					Tutorial:AddBot(PickHeroForBot(), nil, "unfair", false)
					self._AddedBots = true
				else
				
					Timers:CreateTimer( 0.1 * i + 0.05, function()
						local hero = GameRules:AddBotPlayerWithEntityScript(
							PickHeroForBot(), 
							PickBotName(), 
							DOTA_TEAM_BADGUYS, 
							'', 
							false
						)
						FindClearSpaceForUnit(hero, Vector( 6900,  6400, 0) + (RandomVector(1)*RandomInt(1, 300)), true)
						hero:SetBotDifficulty(3)
					end, nil)	
				end ]]
			end
 
			--Tutorial:StartTutorialMode()
			GameRules:GetGameModeEntity():SetBotThinkingEnabled(true)
            SendToServerConsole("dota_bot_set_difficulty 3")
            SendToConsole("dota_bot_set_difficulty 3")
            --SendToServerConsole("dota_bot_populate")
            SendToServerConsole("dota_bot_mode 1")
			SendToConsole("dota_bot_mode 1")
            SendToServerConsole("dota_bot_takeover_disconnected 1")
            SendToServerConsole("dota_bot_match_difficulty 3")
            SendToServerConsole("dota_bot_use_machine_learned_weights 1")
			--Tutorial:FinishTutorial()
		end

		self._AddedBots = true
    
	--[[ elseif GameRules:State_Get() == DOTA_GAMERULES_STATE_PRE_GAME and self._BotsEnabled and not self._BotsThinking then
		GameRules:GetGameModeEntity():SetBotThinkingEnabled(true)
		self._BotsThinking = true ]]
	end

	return 1
end	