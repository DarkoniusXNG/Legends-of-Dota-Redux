modifier_bot_lod_redux = modifier_bot_lod_redux or class({})

function modifier_bot_lod_redux:IsHidden()
	return not IsInToolsMode()
end

function modifier_bot_lod_redux:RemoveOnDeath()
	return false
end

function modifier_bot_lod_redux:IsPermanent()
	return true
end

function modifier_bot_lod_redux:IsPurgable()
	return false
end

function modifier_bot_lod_redux:OnCreated()
	if IsServer() then
		local parent = self:GetParent()
		local team = parent:GetTeam()
		self.difficulty = 1
		if team == DOTA_TEAM_GOODGUYS then
			self.difficulty = OptionManager:GetOption('radiantBotDiff')
		elseif team == DOTA_TEAM_BADGUYS then
			self.difficulty = OptionManager:GetOption('direBotDiff')
		end
		self.goldModifier = OptionManager:GetOption('goldModifier') or 100
		self.expModifier = OptionManager:GetOption('expModifier') or 100
		self:OnIntervalThink()
		self:StartIntervalThink(30)
	end
end

-- order of items matters!
local item_builds = {
	npc_dota_hero_axe = {
		"item_bracer",
		"item_phase_boots",
		"item_vanguard",
		"item_blade_mail",
		"item_blink",
		"item_black_king_bar",
		"item_lotus_orb",
		"item_ultimate_scepter",
	},
	npc_dota_hero_bane = { -- support
		"item_arcane_boots",
		"item_glimmer_cape",
		"item_aether_lens",
		"item_phylactery",
		"item_ultimate_scepter",
		"item_platemail",
		"item_soul_booster",
		"item_mystic_staff",
	},
	npc_dota_hero_bloodseeker = { -- rightclick carry
		"item_wraith_band",
		"item_phase_boots",
		"item_maelstrom",
		"item_sange",
		"item_black_king_bar",
		"item_lesser_crit",
		"item_demon_edge",
		"item_ultimate_scepter",
	},
	npc_dota_hero_bounty_hunter = {
		"item_arcane_boots",
		"item_urn_of_shadows",
		"item_force_staff",
		"item_pavise",
		"item_orchid",
		"item_lotus_orb",
		"item_ultimate_scepter",
		"item_phylactery",
	},
	npc_dota_hero_bristleback = {
		"item_bracer",
		"item_soul_ring",
		"item_power_treads",
		"item_vanguard",
		"item_blade_mail",
		"item_reaver",
		"item_hyperstone",
		"item_black_king_bar",
		"item_ultimate_scepter",
	},
	npc_dota_hero_chaos_knight = { -- rightclick carry
		"item_bracer",
		"item_power_treads",
		"item_helm_of_iron_will",
		"item_yasha",
		"item_orchid",
		"item_blink",
		"item_reaver",
		--"item_ultimate_scepter", -- lags the game
	},
	npc_dota_hero_crystal_maiden = { -- support
		"item_tranquil_boots",
		"item_glimmer_cape",
		"item_ghost",
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_platemail",
		"item_sphere",
		"item_mystic_staff",
	},
	npc_dota_hero_dazzle = { -- support
		"item_magic_wand",
		"item_arcane_boots",
		"item_glimmer_cape",
		"item_aether_lens",
		"item_force_staff",
		"item_soul_booster",
		"item_ultimate_scepter",
		"item_mystic_staff",
	},
	npc_dota_hero_death_prophet = { -- caster carry
		"item_power_treads",
		"item_cyclone",
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_veil_of_discord",
		--"item_hyperstone",
		"item_pipe",
	},
	npc_dota_hero_dragon_knight = {
		"item_bracer",
		"item_soul_ring",
		"item_power_treads",
		"item_maelstrom",
		"item_mage_slayer",
		"item_blink",
		"item_black_king_bar",
		"item_orchid",
		"item_ultimate_scepter",
	},
	npc_dota_hero_drow_ranger = { -- rightclick carry
		"item_wraith_band",
		"item_power_treads",
		"item_dragon_lance",
		"item_yasha",
		"item_eagle",
		"item_lesser_crit",
		"item_black_king_bar",
		"item_ultimate_scepter",
	},
	npc_dota_hero_earthshaker = {
		"item_bracer",
		"item_arcane_boots",
		"item_blink",
		"item_ultimate_scepter", -- changes ability behaviour
		"item_cyclone",
		"item_kaya",
		"item_black_king_bar",
		"item_platemail",
		"item_soul_booster",
	},
	npc_dota_hero_jakiro = { -- support
		"item_arcane_boots",
		"item_glimmer_cape",
		--"item_aether_lens",
		"item_cyclone",
		"item_ultimate_scepter",
		"item_rod_of_atos",
		"item_mystic_staff",
		"item_soul_booster",
	},
	npc_dota_hero_juggernaut = { -- rightclick carry
		"item_wraith_band",
		"item_phase_boots",
		"item_bfury",
		"item_yasha",
		"item_nullifier",
		"item_demon_edge",
		"item_abyssal_blade",
		--"item_eagle",
		"item_ultimate_scepter",
	},
	npc_dota_hero_kunkka = {
		"item_bracer",
		"item_phase_boots",
		"item_blade_mail",
		"item_ultimate_scepter",
		"item_orchid",
		"item_black_king_bar",
		"item_reaver",
		"item_lesser_crit",
	},
	npc_dota_hero_lich = { -- support
		"item_tranquil_boots",
		"item_glimmer_cape",
		"item_ghost",
		"item_force_staff",
		"item_blink",
		"item_platemail",
		"item_mystic_staff",
		"item_ultimate_scepter", -- changes ability behaviour
	},
	npc_dota_hero_lina = {
		"item_null_talisman",
		"item_travel_boots",
		"item_maelstrom",
		"item_dragon_lance",
		"item_black_king_bar",
		"item_lesser_crit",
		"item_satanic",
		"item_ultimate_scepter", -- adds new ability
	},
	npc_dota_hero_lion = { -- support
		"item_tranquil_boots",
		"item_blink",
		"item_aether_lens",
		--"item_glimmer_cape",
		"item_force_staff",
		"item_ultimate_scepter",
		"item_lotus_orb",
		"item_mystic_staff",
	},
	npc_dota_hero_luna = { -- rightclick carry
		"item_wraith_band",
		"item_power_treads",
		"item_mask_of_madness",
		"item_yasha",
		"item_black_king_bar",
		"item_lesser_crit",
		"item_ultimate_scepter", -- changes ability behaviour
		"item_eagle",
	},
	npc_dota_hero_necrolyte = { -- caster carry
		"item_null_talisman",
		"item_arcane_boots",
		"item_reaver",
		"item_relic",
		"item_ultimate_scepter",
		"item_pipe",
		"item_sange",
		--"item_black_king_bar",
		"item_platemail",
		"item_mystic_staff",
	},
	npc_dota_hero_nevermore = {
		"item_wraith_band",
		"item_power_treads",
		"item_dragon_lance",
		"item_yasha",
		"item_black_king_bar",
		"item_lesser_crit",
		"item_mask_of_madness",
		"item_ultimate_scepter",
	},
	npc_dota_hero_omniknight = {
		"item_magic_wand",
		"item_soul_ring",
		"item_phase_boots",
		"item_aether_lens",
		"item_sange",
		"item_echo_sabre",
		"item_ultimate_scepter",
		"item_mystic_staff",
	},
	npc_dota_hero_oracle = { -- support
		"item_magic_wand",
		"item_arcane_boots",
		--"item_glimmer_cape",
		"item_aether_lens",
		"item_aeon_disk",
		"item_mystic_staff",
		"item_ultimate_scepter", -- adds new ability
		"item_soul_booster",
	},
	npc_dota_hero_phantom_assassin = { -- rightclick carry
		"item_wraith_band",
		"item_orb_of_corrosion",
		"item_power_treads",
		"item_bfury",
		"item_black_king_bar",
		"item_desolator",
		"item_nullifier",
		"item_satanic",
		"item_ultimate_scepter", -- adds new ability
	},
	npc_dota_hero_pudge = { -- caster carry
		"item_bracer",
		"item_phase_boots",
		"item_vanguard",
		"item_blade_mail",
		"item_ultimate_scepter",
		"item_kaya",
		"item_black_king_bar",
		"item_veil_of_discord",
	},
	npc_dota_hero_razor = {
		"item_power_treads",
		"item_maelstrom",
		"item_yasha",
		"item_black_king_bar",
		"item_satanic",
		"item_refresher",
		"item_ultimate_scepter",
	},
	npc_dota_hero_sand_king = {
		"item_bracer",
		"item_phase_boots",
		"item_ultimate_scepter",
		"item_blade_mail",
		"item_blink",
		"item_yasha_and_kaya",
		"item_platemail",
	},
	npc_dota_hero_skeleton_king = { -- rightclick carry
		"item_bracer",
		"item_power_treads",
		"item_armlet",
		--"item_radiance",
		"item_sange",
		"item_assault",
		--"item_ultimate_scepter", -- lags the game
		"item_blade_mail",
	},
	npc_dota_hero_skywrath_mage = { -- support
		"item_null_talisman",
		"item_arcane_boots",
		"item_rod_of_atos",
		"item_aether_lens",
		"item_kaya",
		"item_ultimate_scepter",
		"item_mystic_staff",
		"item_wind_waker",
	},
	npc_dota_hero_sniper = { -- rightclick carry
		"item_wraith_band",
		"item_power_treads",
		"item_maelstrom",
		"item_dragon_lance",
		"item_lesser_crit",
		"item_demon_edge",
		"item_mask_of_madness",
		"item_ultimate_scepter",
	},
	npc_dota_hero_sven = { -- rightclick carry
		"item_bracer",
		"item_power_treads",
		"item_echo_sabre",
		"item_black_king_bar",
		"item_lesser_crit",
		"item_mask_of_madness",
		"item_abyssal_blade",
		--"item_ultimate_scepter", -- changes ability behaviour
	},
	npc_dota_hero_tidehunter = {
		"item_bracer",
		"item_phase_boots",
		"item_mage_slayer",
		"item_blink",
		"item_vladmir",
		"item_platemail",
		"item_reaver",
		"item_ultimate_scepter", -- changes ability behaviour
	},
	npc_dota_hero_tiny = {
		"item_bracer",
		"item_phase_boots",
		"item_echo_sabre",
		"item_blink",
		"item_black_king_bar",
		"item_hyperstone",
		"item_lesser_crit",
		"item_ultimate_scepter", -- adds new ability
	},
	npc_dota_hero_vengefulspirit = {
		"item_power_treads",
		--"item_ultimate_scepter", -- crashes the game?
		"item_dragon_lance",
		"item_vladmir",
		"item_yasha",
		"item_eagle",
		"item_disperser",
	},
	npc_dota_hero_viper = {
		"item_wraith_band",
		"item_null_talisman",
		"item_power_treads",
		"item_dragon_lance",
		"item_yasha_and_kaya",
		"item_skadi",
		"item_veil_of_discord",
		"item_witch_blade",
		"item_ultimate_scepter", -- adds new ability
	},
	npc_dota_hero_warlock = { -- support
		"item_magic_wand",
		"item_arcane_boots",
		"item_glimmer_cape",
		"item_aether_lens",
		"item_ultimate_scepter",
		"item_refresher",
		"item_wind_waker",
		"item_mystic_staff",
	},
	npc_dota_hero_windrunner = { -- rightclick carry
		"item_null_talisman",
		"item_power_treads",
		"item_maelstrom",
		"item_black_king_bar",
		"item_demon_edge",
		"item_lesser_crit",
		"item_satanic",
		"item_ultimate_scepter",
	},
	npc_dota_hero_witch_doctor = { -- support
		"item_magic_wand",
		"item_arcane_boots",
		"item_glimmer_cape",
		"item_ultimate_scepter",
		"item_black_king_bar",
		"item_platemail",
		"item_aeon_disk",
		"item_ghost",
	},
	npc_dota_hero_zuus = { -- support
		"item_null_talisman",
		"item_arcane_boots",
		"item_kaya",
		"item_phylactery",
		"item_aether_lens",
		"item_soul_booster",
		"item_refresher",
		"item_ultimate_scepter", -- adds new ability
	},
}

-- order of items doesnt matter!
local lategame_item_builds = {
	npc_dota_hero_axe = {
		"item_blade_mail",
		"item_black_king_bar",
		"item_lotus_orb",
		"item_ultimate_scepter",
		"item_heart",
		"item_pipe",
	},
	npc_dota_hero_bane = { -- support
		"item_aether_lens",
		"item_ultimate_scepter",
		"item_octarine_core",
		"item_sheepstick",
	},
	npc_dota_hero_bloodseeker = { -- rightclick carry
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_mjollnir",
		"item_sange_and_yasha",
	},
	npc_dota_hero_bounty_hunter = {
		"item_lotus_orb",
		"item_bloodthorn",
		"item_ultimate_scepter",
		"item_sange_and_yasha",
		"item_octarine_core",
		"item_aether_lens",
	},
	npc_dota_hero_bristleback = {
		"item_blade_mail",
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_heart",
		"item_consecrated_wraps",
		"item_crimson_guard",
	},
	npc_dota_hero_chaos_knight = { -- rightclick carry
		"item_heart",
		"item_bloodthorn",
		"item_sange_and_yasha",
		"item_skadi",
		"item_assault",
		"item_satanic",
	},
	npc_dota_hero_crystal_maiden = { -- support
		"item_glimmer_cape",
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_shivas_guard",
		"item_sphere",
		"item_sheepstick",
	},
	npc_dota_hero_dazzle = { -- support
		"item_glimmer_cape",
		"item_octarine_core",
		"item_ultimate_scepter",
		"item_sheepstick",
		"item_aether_lens",
	},
	npc_dota_hero_death_prophet = { -- caster carry
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_shivas_guard",
		"item_bloodstone",
		"item_pipe",
		"item_crellas_crozier",
		"item_assault",
		"item_heart",
	},
	npc_dota_hero_dragon_knight = {
		"item_black_king_bar",
		"item_heart",
		"item_bloodthorn",
		"item_hydras_breath",
		"item_ultimate_scepter",
		"item_sange_and_yasha",
	},
	npc_dota_hero_drow_ranger = { -- rightclick carry
		"item_butterfly",
		"item_greater_crit",
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_disperser",
		"item_skadi",
		"item_sange_and_yasha",
		"item_hurricane_pike",
	},
	npc_dota_hero_earthshaker = {
		"item_black_king_bar",
		"item_heart",
		"item_octarine_core",
		"item_shivas_guard",
		"item_ultimate_scepter", -- changes ability behaviour
		"item_yasha_and_kaya",
	},
	npc_dota_hero_jakiro = { -- support
		"item_glimmer_cape",
		"item_aether_lens",
		"item_ultimate_scepter",
		"item_sheepstick",
		"item_octarine_core",
		"item_devastator",
	},
	npc_dota_hero_juggernaut = { -- rightclick carry
		"item_sange_and_yasha",
		"item_nullifier",
		"item_abyssal_blade",
		"item_butterfly",
		"item_monkey_king_bar",
		"item_ultimate_scepter",
		"item_skadi",
	},
	npc_dota_hero_kunkka = {
		"item_blade_mail",
		"item_black_king_bar",
		"item_ultimate_scepter",
		"item_heart",
		"item_shivas_guard",
		"item_octarine_core",
		"item_greater_crit",
		"item_refresher",
		"item_assault",
	},
	npc_dota_hero_lich = { -- support
		"item_glimmer_cape",
		"item_blink",
		"item_lotus_orb",
		"item_sheepstick",
		"item_ultimate_scepter", -- changes ability behaviour
		"item_aether_lens",
		"item_octarine_core",
	},
	npc_dota_hero_lina = {
		"item_black_king_bar",
		"item_hydras_breath",
		"item_greater_crit",
		"item_satanic",
		"item_devastator",
	},
	npc_dota_hero_lion = { -- support
		"item_glimmer_cape",
		"item_blink",
		"item_ultimate_scepter",
		"item_lotus_orb",
		"item_sheepstick",
	},
	npc_dota_hero_luna = { -- rightclick carry
		"item_sange_and_yasha",
		"item_black_king_bar",
		"item_greater_crit",
		"item_satanic",
		"item_ultimate_scepter", -- changes ability behaviour
		"item_butterfly",
		"item_skadi",
	},
	npc_dota_hero_necrolyte = { -- caster carry
		"item_heart",
		"item_radiance",
		"item_ultimate_scepter",
		"item_pipe",
		"item_sange_and_yasha",
		"item_lotus_orb",
		"item_shivas_guard",
		"item_consecrated_wraps",
		"item_sheepstick",
	},
	npc_dota_hero_nevermore = {
		"item_black_king_bar",
		"item_greater_crit",
		"item_satanic",
		"item_ultimate_scepter",
		"item_hydras_breath",
	},
	npc_dota_hero_omniknight = {
		"item_sange_and_yasha",
		"item_ultimate_scepter",
		"item_heart",
		"item_ristuls_devotion",
		"item_refresher",
		"item_sheepstick",
	},
	npc_dota_hero_oracle = { -- support
		"item_glimmer_cape",
		"item_aether_lens",
		"item_aeon_disk",
		"item_sheepstick",
		"item_crellas_crozier",
	},
	npc_dota_hero_phantom_assassin = { -- rightclick carry
		"item_black_king_bar",
		"item_desolator",
		"item_nullifier",
		"item_satanic",
		"item_monkey_king_bar",
		"item_sange_and_yasha",
	},
	npc_dota_hero_pudge = { -- caster carry
		"item_heart",
		"item_blade_mail",
		"item_ultimate_scepter",
		"item_kaya_and_sange",
		"item_black_king_bar",
		"item_bloodstone",
		"item_crellas_crozier",
	},
	npc_dota_hero_razor = {
		"item_sange_and_yasha",
		"item_black_king_bar",
		"item_satanic",
		"item_refresher",
		"item_ultimate_scepter",
		"item_greater_crit",
		"item_assault",
		"item_butterfly",
	},
	npc_dota_hero_sand_king = {
		"item_blade_mail",
		"item_ultimate_scepter",
		"item_heart",
		"item_shivas_guard",
		"item_octarine_core",
		"item_abyssal_blade",
		"item_greater_crit",
	},
	npc_dota_hero_skeleton_king = { -- rightclick carry
		"item_radiance",
		"item_abyssal_blade",
		"item_assault",
		"item_blade_mail",
		"item_desolator",
		"item_heart",
	},
	npc_dota_hero_skywrath_mage = { -- support
		"item_aether_lens",
		"item_ultimate_scepter",
		"item_sheepstick",
		"item_octarine_core",
		"item_wind_waker",
	},
	npc_dota_hero_sniper = { -- rightclick carry
		"item_mjollnir",
		"item_hydras_breath",
		"item_greater_crit",
		"item_monkey_king_bar",
		"item_ultimate_scepter",
		"item_silver_edge",
		"item_skadi",
		"item_sange_and_yasha",
	},
	npc_dota_hero_sven = { -- rightclick carry
		"item_harpoon",
		"item_black_king_bar",
		"item_greater_crit",
		"item_heart",
		"item_abyssal_blade",
		"item_satanic",
		"item_sange_and_yasha",
	},
	npc_dota_hero_tidehunter = {
		"item_mage_slayer",
		"item_shivas_guard",
		"item_heart",
		"item_ultimate_scepter", -- changes ability behaviour
		"item_refresher",
		"item_pipe",
	},
	npc_dota_hero_tiny = {
		"item_harpoon",
		"item_black_king_bar",
		"item_assault",
		"item_greater_crit",
		"item_heart",
	},
	npc_dota_hero_vengefulspirit = {
		"item_hydras_breath",
		"item_ristuls_devotion",
		"item_sange_and_yasha",
		"item_butterfly",
		"item_disperser",
		"item_greater_crit",
		"item_skadi",
	},
	npc_dota_hero_viper = {
		"item_hydras_breath",
		"item_skadi",
		"item_shivas_guard",
		"item_devastator",
		"item_butterfly",
		"item_sange_and_yasha",
	},
	npc_dota_hero_warlock = { -- support
		"item_glimmer_cape",
		"item_ultimate_scepter",
		"item_refresher",
		"item_wind_waker",
		"item_sheepstick",
		"item_octarine_core",
	},
	npc_dota_hero_windrunner = { -- rightclick carry
		"item_hydras_breath",
		"item_mjollnir",
		"item_black_king_bar",
		"item_monkey_king_bar",
		"item_greater_crit",
		"item_satanic",
		"item_skadi",
	},
	npc_dota_hero_witch_doctor = { -- support
		"item_glimmer_cape",
		"item_ultimate_scepter",
		"item_black_king_bar",
		"item_shivas_guard",
		"item_aeon_disk",
		"item_lotus_orb",
	},
	npc_dota_hero_zuus = { -- support
		"item_aether_lens",
		"item_octarine_core",
		"item_refresher",
		"item_wind_waker",
		"item_sheepstick",
		"item_bloodstone",
	},
}

local upgrade_map = {
	--item_aether_lens = "",
	item_ancient_janggo = "item_boots_of_bearing",
	item_arcane_boots = "item_guardian_greaves",
	item_armlet = "item_berserkers_sabatons",
	--item_bfury = "item_rapier",
	item_blink = "item_overwhelming_blink",
	item_cyclone = "item_wind_waker",
	item_demon_edge = "item_monkey_king_bar",
	--item_dragon_lance = "item_hurricane_pike", -- it can upgrade into multiple things
	item_eagle = "item_butterfly",
	item_echo_sabre = "item_harpoon",
	item_force_staff = "item_caduceus",
	item_ghost = "item_ethereal_blade",
	item_helm_of_iron_will = "item_armlet",
	item_hyperstone = "item_assault",
	item_kaya = "item_kaya_and_sange",
	item_lesser_crit = "item_greater_crit",
	item_maelstrom = "item_mjollnir",
	item_magic_wand = "item_holy_locket",
	item_mask_of_madness = "item_satanic",
	item_mekansm = "item_guardian_greaves",
	item_mystic_staff = "item_sheepstick",
	item_orchid = "item_bloodthorn",
	item_pavise = "item_solar_crest",
	item_phase_boots = "item_berserkers_sabatons",
	item_phylactery = "item_caduceus",
	item_platemail = "item_shivas_guard",
	--item_power_treads = "item_travel_boots_2",
	item_reaver = "item_heart",
	--item_relic = "item_radiance",
	item_rod_of_atos = "item_gungir",
	item_sange = "item_sange_and_yasha",
	item_soul_booster = "item_octarine_core",
	item_tranquil_boots = "item_boots_of_bearing",
	item_urn_of_shadows = "item_spirit_vessel",
	item_vanguard = "item_crimson_guard",
	item_veil_of_discord = "item_bloodstone",
	item_witch_blade = "item_devastator",
	item_yasha = "item_sange_and_yasha", --"item_manta",
}

local sell_first = {
	item_bfury = 1,
	item_mask_of_madness = 1,
	--item_phase_boots = 1,
	--item_power_treads = 1,
}

local low_lvl_boots = {
	item_arcane_boots = 1,
	item_boots = 1,
	item_phase_boots = 1,
	item_power_treads = 1,
	item_tranquil_boots = 1,
	item_travel_boots = 1,
}

local upgraded_boots = {
	item_guardian_greaves = 1,
	item_berserkers_sabatons = 1,
	item_boots_of_bearing = 1,
	item_travel_boots_2 = 1,
}

-- 3rd priority items to sell if owner has no room
local early_game_items = {
	item_bottle = 1,
	item_bloodslinger = 1,
	item_bracer = 1,
	item_falcon_blade = 1,
	item_magic_wand = 1,
	item_mask_of_madness = 1,
	item_null_talisman = 1,
	item_orb_of_corrosion = 1,
	item_soul_ring = 1,
	item_wraith_band = 1,
}

-- Items that should be sold ALWAYS when there is no room (1st priority to sell items)
local items_to_sell = {
	item_dust = OptionManager and OptionManager:GetOption('banInvis') >= 2,
	item_gem = OptionManager and OptionManager:GetOption('banInvis') == 3,
	item_tango = 1,
	item_ward_sentry = OptionManager and OptionManager:GetOption('banInvis') == 3,
}

-- 2nd priority items to sell if owner has > 4000 gold and no room
local components_to_sell = {
	item_belt_of_strength = 1,
	item_blade_of_alacrity = 1,
	item_blades_of_attack = 1,
	item_blight_stone = 1,
	item_blitz_knuckles = 1,
	item_blood_grenade = 1, -- uncomment if vanilla bots
	item_boots = 1,
	item_boots_of_elves = 1,
	item_branches = 1, -- uncomment if vanilla bots
	item_broadsword = 1,
	item_buckler = 1,
	item_chainmail = 1,
	item_chasm_stone = 1, -- comment if issues with Pudge
	item_circlet = 1, -- uncomment if vanilla bots
	item_clarity = 1, -- uncomment if vanilla bots
	item_claymore = 1,
	item_crown = 1,
	item_diadem = 1,
	item_flask = 1, -- uncomment if vanilla bots
	item_gauntlets = 1, -- uncomment if vanilla bots
	item_gloves = 1,
	item_helm_of_iron_will = 1,
	item_javelin = 1,
	item_magic_stick = 1, -- uncomment if vanilla bots
	item_mantle = 1, -- uncomment if vanilla bots
	item_mithril_hammer = 1,
	item_ogre_axe = 1,
	item_platemail = 1, -- comment if issues with Pudge or custom item purchasing throughout the game
	item_quelling_blade = 1,
	item_recipe_arcane_boots = 1,
	item_recipe_armlet = 1,
	item_recipe_greater_crit = 1, -- uncomment if vanilla bots
	item_recipe_guardian_greaves = 1, -- uncomment if vanilla bots
	item_recipe_harpoon = 1, -- uncomment if vanilla bots
	item_recipe_holy_locket = 1, -- uncomment if vanilla bots
	item_recipe_magic_wand = 1, -- uncomment if vanilla bots
	item_recipe_shivas_guard = 1, -- comment if issues with Pudge
	item_recipe_travel_boots = 1, -- uncomment if vanilla bots
	item_ring_of_basilius = 1,
	item_ring_of_protection = 1, -- uncomment if vanilla bots
	item_ring_of_regen = 1, -- uncomment if vanilla bots
	item_robe = 1,
	item_slippers = 1, -- uncomment if vanilla bots
	item_splintmail = 1, -- comment if issues with Pudge
	item_staff_of_wizardry = 1,
	item_tiara_of_selemene = 1,
	item_wind_lace = 1, -- uncomment if vanilla bots
}

local duplicates = {
	item_abyssal_blade = 1,
	item_aeon_disk = 1,
	item_aether_lens = 1,
	item_arcane_blink = 1,
	item_arcane_boots = 1,
	item_armlet = 1,
	item_assault = 1,
	item_basher = 1,
	item_berserkers_sabatons = 1,
	item_black_king_bar = 1,
	item_blade_mail = 1,
	item_blink = 1,
	item_bloodslinger = 1,
	item_bloodstone = 1,
	item_bloodthorn = 1,
	item_boots_of_bearing = 1,
	item_caduceus = 1,
	item_consecrated_wraps = 1,
	item_crellas_crozier = 1,
	item_crimson_guard = 1,
	item_cyclone = 1,
	item_dagon = 1,
	item_desolator = 1,
	item_devastator = 1,
	item_diffusal_blade = 1,
	item_disperser = 1,
	item_dragon_lance = 1,
	item_echo_sabre = 1,
	item_ethereal_blade = 1,
	item_force_staff = 1,
	item_ghost = 1,
	item_glimmer_cape = 1,
	item_guardian_greaves = 1,
	item_gungir = 1,
	item_harpoon = 1,
	item_heavens_halberd = 1,
	item_holy_locket = 1,
	item_hurricane_pike = 1,
	item_hydras_breath = 1,
	item_invis_sword = 1,
	item_kaya = 1,
	item_kaya_and_sange = 1,
	item_lotus_orb = 1,
	item_maelstrom = 1,
	item_mage_slayer = 1,
	item_magic_wand = 1,
	--item_manta = 1,
	item_mask_of_madness = 1,
	item_mekansm = 1,
	item_meteor_hammer = 1, -- comment this if added to forbidden lists
	item_mjollnir = 1,
	item_monkey_king_bar = 1,
	item_nullifier = 1,
	item_octarine_core = 1,
	item_orchid = 1,
	item_overwhelming_blink = 1,
	item_pavise = 1,
	item_phase_boots = 1,
	item_phylactery = 1,
	item_pipe = 1,
	item_power_treads = 1,
	item_radiance = 1,
	item_refresher = 1,
	--item_revenants_brooch = 1,
	item_ristuls_devotion = 1,
	item_rod_of_atos = 1,
	item_sange = 1,
	item_sange_and_yasha = 1,
	item_satanic = 1,
	item_sheepstick = 1,
	item_shivas_guard = 1,
	item_silver_edge = 1, -- comment this if added to forbidden lists
	item_skadi = 1,
	item_skypiercer = 1,
	item_solar_crest = 1,
	item_sphere = 1,
	item_spirit_vessel = 1,
	item_starforge = 1, -- comment this if added to forbidden lists
	item_swift_blink = 1,
	item_tranquil_boots = 1,
	item_travel_boots = 1,
	item_travel_boots_2 = 1,
	item_ultimate_scepter = 1,
	item_urn_of_shadows = 1,
	item_vanguard = 1,
	item_veil_of_discord = 1,
	item_vladmir = 1,
	item_wind_waker = 1,
	item_witch_blade = 1,
	item_yasha = 1,
	item_yasha_and_kaya = 1,
}

local forbidden_melee = {
	--item_dragon_lance = 1,
	item_hurricane_pike = 1,
	item_hydras_breath = 1,
	item_manta = 1, -- lags
	--item_meteor_hammer = 1, -- bots never use this
	item_recipe_hurricane_pike = 1,
	--item_silver_edge = 1,
	item_specialists_array = 1,
}

local forbidden_ranged = {
	item_abyssal_blade = 1,
	item_basher = 1,
	item_bfury = 1,
	item_crimson_guard = 1,
	item_echo_sabre = 1,
	item_harpoon = 1,
	item_manta = 1, -- lags
	--item_meteor_hammer = 1, -- bots never use this
	item_radiance = 1,
	item_recipe_abyssal_blade = 1,
	item_recipe_crimson_guard = 1,
	item_recipe_harpoon = 1,
	--item_silver_edge = 1,
	item_vanguard = 1,
}

local forbidden_npc_dota_hero_death_prophet = {
	item_abyssal_blade = 1,
	item_armlet = 1,
	--item_assault = 1,
	item_basher = 1,
	item_berserkers_sabatons = 1,
	item_bfury = 1,
	--item_butterfly = 1,
	--item_crimson_guard = 1,
	--item_desolator = 1,
	--item_devastator = 1,
	item_diffusal_blade = 1,
	item_disperser = 1,
	--item_dragon_lance = 1,
	item_echo_sabre = 1,
	item_greater_crit = 1,
	item_harpoon = 1,
	--item_hydras_breath = 1,
	item_invis_sword = 1,
	item_lesser_crit = 1,
	item_maelstrom = 1,
	item_mage_slayer = 1,
	item_manta = 1, -- lags
	item_mask_of_madness = 1,
	--item_meteor_hammer = 1, -- bots never use this
	item_mjollnir = 1,
	item_monkey_king_bar = 1,
	item_radiance = 1,
	item_recipe_abyssal_blade = 1,
	--item_recipe_armlet = 1, -- let the bot finish Armlet even if forbidden
	item_recipe_berserkers_sabatons = 1,
	--item_recipe_crimson_guard = 1,
	item_recipe_harpoon = 1,
	item_satanic = 1,
	item_silver_edge = 1,
	--item_skadi = 1,
	--item_vanguard = 1,
	--item_witch_blade = 1,
}

local forbidden_npc_dota_hero_necrolyte = {
	item_abyssal_blade = 1,
	item_armlet = 1,
	item_assault = 1,
	item_basher = 1,
	item_berserkers_sabatons = 1,
	item_bfury = 1,
	item_butterfly = 1,
	--item_crimson_guard = 1,
	item_desolator = 1,
	item_devastator = 1,
	item_diffusal_blade = 1,
	item_disperser = 1,
	item_dragon_lance = 1,
	item_echo_sabre = 1,
	item_greater_crit = 1,
	item_harpoon = 1,
	item_hydras_breath = 1,
	item_invis_sword = 1,
	item_lesser_crit = 1,
	item_maelstrom = 1,
	item_mage_slayer = 1,
	item_manta = 1, -- lags
	item_mask_of_madness = 1,
	item_meteor_hammer = 1,
	item_mjollnir = 1,
	item_monkey_king_bar = 1,
	--item_radiance = 1,
	item_recipe_abyssal_blade = 1,
	--item_recipe_armlet = 1, -- let the bot finish Armlet even if forbidden
	item_recipe_berserkers_sabatons = 1,
	--item_recipe_crimson_guard = 1,
	item_recipe_harpoon = 1,
	item_satanic = 1,
	item_silver_edge = 1,
	item_skadi = 1,
	--item_vanguard = 1,
	item_witch_blade = 1,
}

local forbidden_npc_dota_hero_pudge = {
	--item_armlet = 1,
	item_assault = 1,
	--item_berserkers_sabatons = 1,
	item_butterfly = 1,
	item_desolator = 1,
	item_devastator = 1,
	item_diffusal_blade = 1,
	item_disperser = 1,
	--item_dragon_lance = 1,
	--item_echo_sabre = 1,
	item_greater_crit = 1,
	--item_harpoon = 1,
	item_hurricane_pike = 1,
	item_hydras_breath = 1,
	item_invis_sword = 1,
	item_lesser_crit = 1,
	item_maelstrom = 1,
	item_mage_slayer = 1,
	item_manta = 1, -- lags
	item_mask_of_madness = 1,
	item_meteor_hammer = 1,
	item_mjollnir = 1,
	item_monkey_king_bar = 1,
	--item_radiance = 1,
	--item_recipe_armlet = 1, -- let the bot finish Armlet even if forbidden
	item_recipe_hurricane_pike = 1,
	--item_satanic = 1,
	item_silver_edge = 1,
	item_skadi = 1,
	item_specialists_array = 1,
	item_witch_blade = 1,
}

local forbidden_strength = {
	item_butterfly = 1,
	item_diffusal_blade = 1,
	item_disperser = 1,
}

local forbidden_rightclick_carry = {
	item_aeon_disk = 1,
	item_aether_lens = 1,
	--item_blade_mail = 1,
	item_bloodslinger = 1,
	item_bloodstone = 1,
	item_caduceus = 1,
	item_consecrated_wraps = 1,
	item_crellas_crozier = 1,
	item_crimson_guard = 1,
	item_cyclone = 1,
	item_dagon_5 = 1,
	item_ethereal_blade = 1,
	item_ghost = 1,
	item_glimmer_cape = 1,
	item_gungir = 1,
	item_holy_locket = 1,
	item_kaya_and_sange = 1,
	item_lotus_orb = 1,
	item_mekansm = 1,
	item_octarine_core = 1,
	item_pavise = 1,
	item_pipe = 1,
	item_rod_of_atos = 1,
	item_solar_crest = 1,
	item_spirit_vessel = 1,
	item_tranquil_boots = 1,
	item_urn_of_shadows = 1,
	item_wind_waker = 1,
}

local rightclick_carries = {
	npc_dota_hero_bloodseeker = 1,
	npc_dota_hero_chaos_knight = 1,
	--npc_dota_hero_dragon_knight = 1,
	npc_dota_hero_drow_ranger = 1,
	npc_dota_hero_juggernaut = 1,
	--npc_dota_hero_lina = 1,
	npc_dota_hero_luna = 1,
	--npc_dota_hero_nevermore = 1,
	npc_dota_hero_phantom_assassin = 1,
	--npc_dota_hero_razor = 1,
	npc_dota_hero_skeleton_king = 1,
	npc_dota_hero_sniper = 1,
	npc_dota_hero_sven = 1,
	--npc_dota_hero_tiny = 1,
	npc_dota_hero_windrunner = 1,
}

local forbidden_support = {
	item_abyssal_blade = 1,
	item_armlet = 1,
	item_assault = 1,
	item_basher = 1,
	item_berserkers_sabatons = 1,
	item_butterfly = 1,
	item_crimson_guard = 1,
	item_desolator = 1,
	item_devastator = 1,
	item_diffusal_blade = 1,
	item_disperser = 1,
	item_dragon_lance = 1,
	item_echo_sabre = 1,
	item_greater_crit = 1,
	item_harpoon = 1,
	item_heart = 1,
	item_hurricane_pike = 1,
	item_hydras_breath = 1,
	item_invis_sword = 1,
	item_lesser_crit = 1,
	item_maelstrom = 1,
	item_mage_slayer = 1,
	item_mask_of_madness = 1,
	item_mjollnir = 1,
	item_monkey_king_bar = 1,
	item_phase_boots = 1,
	item_power_treads = 1,
	item_radiance = 1,
	--item_recipe_armlet = 1, -- let the bot finish Armlet even if forbidden
	item_recipe_berserkers_sabatons = 1,
	item_recipe_hurricane_pike = 1,
	item_recipe_travel_boots = 1,
	item_recipe_travel_boots_2 = 1,
	item_sange_and_yasha = 1,
	item_satanic = 1,
	item_skadi = 1,
	item_travel_boots = 1,
	item_travel_boots_2 = 1,
	item_vanguard = 1,
	item_witch_blade = 1,
}

local supports = {
	npc_dota_hero_bane = 1,
	--npc_dota_hero_bounty_hunter = 1,
	npc_dota_hero_crystal_maiden = 1,
	npc_dota_hero_dazzle = 1,
	--npc_dota_hero_earthshaker = 1,
	npc_dota_hero_jakiro = 1,
	npc_dota_hero_lich = 1,
	npc_dota_hero_lion = 1,
	npc_dota_hero_oracle = 1,
	npc_dota_hero_skywrath_mage = 1,
	npc_dota_hero_warlock = 1,
	npc_dota_hero_witch_doctor = 1,
	npc_dota_hero_zuus = 1,
}

function modifier_bot_lod_redux:OnIntervalThink()
  local parent = self:GetParent()

  if (self.difficulty == 1 or (self.difficulty == 5 and parent:HasModifier("modifier_easybot"))) then
    self:StartIntervalThink(-1)
    self:Destroy()
    return
  end

  if (self.difficulty <= 3 or (self.difficulty == 5 and not parent:HasModifier("modifier_unfairbot"))) and not IsNearFriendlyClass(parent, 1800, "ent_dota_fountain") then
    return
  end

  local name = parent:GetUnitName()
  local removed_or_sold_an_item = false
  if GameRules:GetDOTATime(false, false) >= 4*60 and not self:HasRoomForItemCustom() and IsNearFriendlyClass(parent, 1200, "ent_dota_fountain") then
    for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
      local item = parent:GetItemInSlot(slot)
      if item then
        local item_name = item:GetAbilityName()
        if items_to_sell[item_name] then
          print("Removing to make room: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
          local gold_value = GetItemCost(item_name)
          parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
          item:RemoveSelf()
          removed_or_sold_an_item = true
          break
        end
      end
    end
  end

  --[[
  local purchased = false
  for _, item_name in ipairs(item_builds[name]) do
    local item = parent:FindItemByName(item_name)
    local item_cost = GetItemCost(item_name)
    if not item then
      -- Doesnt have the item -> purchase it if possible
      if (GameRules:GetDOTATime(false, false) >= 7*60 and early_game_items[item_name]) or (item_name == "item_ultimate_scepter" and parent:HasModifier("modifier_item_ultimate_scepter_consumed")) then
        -- Do not purchase early game items after the laning stage AND dont purchase aghs if they have the consumed aghs buff
      elseif upgrade_map[item_name] then
        -- Check if we have the upgraded item first
        local upgraded_item = parent:FindItemByName(upgrade_map[item_name])
        if not upgraded_item then
          -- We dont have the upgrade for this item, so purchase the item
          if parent:GetGold() >= item_cost and self:HasRoomForItemCustom() then
            parent:ModifyGold(-item_cost, true, DOTA_ModifyGold_PurchaseItem)
            parent:AddItemByName(item_name)
            purchased = true
          end
        end
      else
        -- We dont have the upgrade for this item and it's not an early game item -> purchase the item
        if parent:GetGold() >= item_cost and (self:HasRoomForItemCustom() or item_name == "item_ultimate_scepter") then
          parent:ModifyGold(-item_cost, true, DOTA_ModifyGold_PurchaseItem)
          parent:AddItemByName(item_name)
          purchased = true
        end
      end
    else
      -- Has the item
      if GameRules:GetDOTATime(false, false) >= 7*60 and early_game_items[item_name] and not self:HasRoomForItemCustom() and IsNearFriendlyClass(parent, 1200, "ent_dota_fountain") then
        print("Removing early game item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
        -- Has the early game item, it's 7 min or after then we can sell it if we dont have a free slot
        local gold_value = math.floor(item_cost / 2)
        parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
        parent:RemoveItemByName(item_name)
      end
      if item_name == "item_ultimate_scepter" and (GameRules:GetDOTATime(false, false) >= 20*60 or not self:HasRoomForItemCustom()) and IsNearFriendlyClass(parent, 1200, "ent_dota_fountain") then
        -- Consume aghs if possible after 20 min or if no room
        local recipe_name = "item_recipe_ultimate_scepter_2"
        local recipe_cost = GetItemCost(recipe_name)
        if parent:GetGold() >= recipe_cost and not parent:HasModifier("modifier_item_ultimate_scepter_consumed") then
          print("Consuming "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
          parent:ModifyGold(-recipe_cost, true, DOTA_ModifyGold_PurchaseItem)
          --parent:AddItemByName(recipe_name) -- giving them the recipe doesnt consume the aghs, so we grant them the modifier instead
          parent:RemoveItemByName(item_name)
          parent:AddNewModifier(parent, nil, "modifier_item_ultimate_scepter_consumed", {})
          purchased = true
        end
      end
      -- Has the item, check if item has an upgrade, upgrade if possible after 10 min
      if upgrade_map[item_name] and GameRules:GetDOTATime(false, false) >= 10*60 and not self:HasRoomForItemCustom() and IsNearFriendlyClass(parent, 1200, "ent_dota_fountain") then
        local upgraded_item = parent:FindItemByName(upgrade_map[item_name])
        if not upgraded_item then
          -- We dont have the upgraded item, so simulate the purchase of other components of the upgraded item
          local gold_cost_upgrade = GetItemCost(upgrade_map[item_name])
          local gold_cost_base = item_cost
          local diff = gold_cost_upgrade - gold_cost_base
          if sell_first[item_name] then
            local diff2 = gold_cost_upgrade - (gold_cost_base/2)
            if parent:GetGold() >= diff2 and GameRules:GetDOTATime(false, false) >= 20*60 then
              print("Removing mid game item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
              parent:ModifyGold(-diff2, true, DOTA_ModifyGold_PurchaseItem)
              parent:RemoveItemByName(item_name)
              parent:AddItemByName(upgrade_map[item_name])
              purchased = true
            end
          elseif parent:GetGold() >= diff then
            print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
            parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
            parent:RemoveItemByName(item_name)
            parent:AddItemByName(upgrade_map[item_name])
            purchased = true
          end
        else
          -- Has the item and the upgrade for that item -> remove the item
          print("Removing duplicate item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
          parent:ModifyGold(item_cost, true, DOTA_ModifyGold_SellItem)
          item:RemoveSelf()
        end
      end
    end
    if purchased then
      break
    end
  end
  ]]

  -- Remove duplicates
  for slot1 = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
    local item1 = parent:GetItemInSlot(slot1)
    if item1 then
      local item_name1 = item1:GetAbilityName()
      for slot2 = slot1, DOTA_ITEM_SLOT_9 do
        if slot2 ~= slot1 then
          local item2 = parent:GetItemInSlot(slot2)
          if item2 and item2 ~= item1 then
            local item_name2 = item2:GetAbilityName()
            if item_name1 == item_name2 and duplicates[item_name1] then
              print("Removing duplicate item: "..tostring(item_name1).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
              local gold_value = GetItemCost(item_name1)
              parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
              item2:RemoveSelf()
              removed_or_sold_an_item = true
            end
          end
        end
      end
    end
  end

  -- Remove bad items (bots have some freedom with their builds, we don't want to block them entirely because meta changes often)
  for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
    local item = parent:GetItemInSlot(slot)
    if item then
      local item_name = item:GetAbilityName()
      local gold_value = GetItemCost(item_name)
      local cond1 = forbidden_strength[item_name] and parent:GetPrimaryAttribute() == DOTA_ATTRIBUTE_STRENGTH -- prevent Strength heroes having stupid items
      local cond2 = forbidden_rightclick_carry[item_name] and rightclick_carries[name] -- prevent carries having tank and support items
      local cond3 = forbidden_support[item_name] and supports[name] -- prevent supports having tank and carry items
      local cond4 = parent:IsRangedAttacker() and forbidden_ranged[item_name] and name ~= "npc_dota_hero_death_prophet" and name ~= "npc_dota_hero_necrolyte" and name ~= "npc_dota_hero_vengefulspirit"  -- prevent ranged heroes having stupid items
      local cond5 = not parent:IsRangedAttacker() and forbidden_melee[item_name] and name ~= "npc_dota_hero_dragon_knight" -- prevent melee heroes having stupid items, Dragon Knight exception
      local cond6 = name == "npc_dota_hero_dragon_knight" and forbidden_ranged[item_name] -- prevent Dragon Knight from having stupid items
      local cond7 = name == "npc_dota_hero_death_prophet" and forbidden_npc_dota_hero_death_prophet[item_name] -- prevent Death Prophet from having stupid items
      local cond8 = name == "npc_dota_hero_necrolyte" and forbidden_npc_dota_hero_necrolyte[item_name] -- prevent Necrophos from having stupid items
      local cond9 = name == "npc_dota_hero_pudge" and forbidden_npc_dota_hero_pudge[item_name] -- prevent Pudge from having stupid items
      if cond1 or cond2 or cond3 or cond4 or cond5 or cond6 or cond7 or cond8 or cond9 then
        print("Removing bad item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
        parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
        item:RemoveSelf()
        removed_or_sold_an_item = true
      end
      -- Check if aghs scepter is actually a part of the build
      if item_name == "item_ultimate_scepter" then
        local has_it_in_build = false
        for _, item_name_in_build in ipairs(item_builds[name]) do
          if item_name_in_build == "item_ultimate_scepter" then
            has_it_in_build = true
            break
          end
        end
        if not has_it_in_build then
          print("Removing item: item_ultimate_scepter at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
          parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
          item:RemoveSelf()
          removed_or_sold_an_item = true
        end
      end
    end
  end

  -- Remove duplicate boots, do this rarely
  if GameRules:GetDOTATime(false, false) >= 10*60 and not self.alreadyfixedmultipleboots then
    local has_upgraded_boots = false
	for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
      local item = parent:GetItemInSlot(slot)
      if item then
        local item_name = item:GetAbilityName()
		-- Remove all boots
		if low_lvl_boots[item_name] then
          print("Removing boots: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
          local gold_value = GetItemCost(item_name)
          parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
          item:RemoveSelf()
          removed_or_sold_an_item = true
		end
		has_upgraded_boots = upgraded_boots[item_name]
        --[[
		if low_lvl_boots[item_name] then
          local has_it_in_build = false
          for _, item_name_in_build in ipairs(item_builds[name]) do
            if item_name_in_build == item_name then
              has_it_in_build = true
              break
            end
          end
          if not has_it_in_build then
            print("Removing duplicate boots: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
            local gold_value = GetItemCost(item_name)
            parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
            item:RemoveSelf()
          end
        end
		]]
      end
    end
	-- Add boots from the build
	for _, item_name_in_build in ipairs(item_builds[name]) do
      if low_lvl_boots[item_name_in_build] and not has_upgraded_boots then
	    parent:AddItemByName(item_name_in_build)
	  end
	end
    self.alreadyfixedmultipleboots = true
  end

	if removed_or_sold_an_item then
		return
	end

	local networth = parent:GetNetworthCustom()
	local buyback_cost = 200 + networth / 13
	local min_threshold = buyback_cost + 5000
	local max_threshold = buyback_cost + 10000
	if GameRules:GetDOTATime(false, false) >= 7*60 and (parent:GetLevel() >= 25 or parent:GetGold() >= min_threshold) then
		-- Remove all hanging components if the bot has a lot of gold
		if parent:GetGold() >= max_threshold then
			for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
				local item = parent:GetItemInSlot(slot)
				if item then
					local item_name = item:GetAbilityName()
					local gold_value = GetItemCost(item_name)
					if components_to_sell[item_name] then
						print("Removing hanging component because cluttering: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
						parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
						item:RemoveSelf()
					end
				end
			end
		end
		-- Remove all early game items if there is no room
		if (not self:HasRoomForItemCustom() and parent:GetLevel() >= 25) or (self.need_room and GameRules:GetDOTATime(false, false) >= 7*60) then
			for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
				local item = parent:GetItemInSlot(slot)
				if item then
					local item_name = item:GetAbilityName()
					local gold_value = GetItemCost(item_name)
					if early_game_items[item_name] then
						print("Removing early game item to make room: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
						parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
						item:RemoveSelf()
					end
				end
			end
		end

		local consumable_items_always = {
			item_ultimate_scepter = "modifier_item_ultimate_scepter_consumed",
			item_moon_shard = "modifier_item_moon_shard_consumed",
			item_aghanims_shard = "modifier_item_aghanims_shard",
		}

		if self:HasRoomForItemCustom() and parent:GetGold() >= max_threshold then
			for _, item_name in pairs(lategame_item_builds[name]) do -- using pairs to add randomness
				local item = parent:FindItemByName(item_name)
				local item_cost = GetItemCost(item_name)
				-- Check if it has the item
				if not item then
					-- Doesnt have the item -> check for consumed version
					if parent:HasModifier("modifier_"..item_name.."_consumed") or parent:HasModifier("modifier_"..item_name.."_lod_consumed") then
						-- Do not purchase if it has a consumed version
					else
						-- Doesnt have the consumed version -> Purchase the item if enough gold
						if parent:GetGold() >= item_cost then
							parent:ModifyGold(-item_cost, true, DOTA_ModifyGold_PurchaseItem)
							parent:AddItemByName(item_name)
						end
					end
				end
			end
		else
			-- Has no room in main inventory (not counting backpack)
			self.need_room = true
			-- Check if any item can be consumed
			for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
				local item = parent:GetItemInSlot(slot)
				if item then
					local item_name = item:GetAbilityName()
					local gold_value = GetItemCost(item_name)
					-- Consumable Aghs and Moon Shard
					for k, mod_name in pairs(consumable_items_always) do
						if item_name == tostring(k) then
							if parent:HasModifier(mod_name) then
								print("Removing duplicate consumable item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
								parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
								item:RemoveSelf()
							elseif item_name == "item_ultimate_scepter" then
								-- Consume aghs if possible
								local recipe_name = "item_recipe_ultimate_scepter_2"
								local recipe_cost = GetItemCost(recipe_name)
								if parent:GetGold() >= recipe_cost then
									print("Consuming "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									parent:ModifyGold(-recipe_cost, true, DOTA_ModifyGold_PurchaseItem)
									--parent:AddItemByName(recipe_name) -- giving them the recipe doesnt consume the aghs, so we grant them the modifier instead
									parent:RemoveItemByName(item_name)
									parent:AddNewModifier(parent, nil, mod_name, {})
								end
							elseif item_name == "item_moon_shard" then
								if not item:IsInBackpack() then
									print("Consuming "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									ExecuteOrderFromTable({
										UnitIndex = parent:GetEntityIndex(),
										OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
										TargetIndex = parent:GetEntityIndex(),
										AbilityIndex = item:GetEntityIndex(),
										Queue = false,
									})
								end
								--parent:AddNewModifier(parent, item, mod_name, {})
							end
						end
					end
					-- Consumable Items option
					if OptionManager and OptionManager:GetOption('consumeItems') == 1 and parent:GetGold() >= min_threshold and not self:HasRoomForItemCustom() then
						local consumable_items = {
							item_aether_lens = 1,
							item_assault = 1,
							item_butterfly = 1,
							item_desolator = 1,
							item_greater_crit = 1,
							item_heart = 1,
							item_octarine_core = 1,
							item_skadi = 1,
						}
						if parent:HasModifier("modifier_"..item_name.."_lod_consumed") then
							print("Removing duplicate consumable item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
							parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
							item:RemoveSelf()
						elseif parent:GetGold() >= gold_value then
							-- Consume the item if possible (ConsumableItems in consumable_items.kv)
							if consumable_items[item_name] then
								local slot0, consumable_item = parent:FindItemByNameEverywhere(item_name.."_consumable")
								if not consumable_item then
									parent:RemoveItemByName(item_name)
									local new_item = parent:AddItemByName(item_name.."_consumable")
									Timers:CreateTimer(function()
										if parent and new_item then
											if not new_item:IsInBackpack() then
												print("Consuming "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
												ExecuteOrderFromTable({
													UnitIndex = parent:GetEntityIndex(),
													OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
													TargetIndex = parent:GetEntityIndex(),
													AbilityIndex = new_item:GetEntityIndex(),
													Queue = false,
												})
											end
										end
									end)
								end
							end
						end
						if string.find(item_name, "_consumable") and consumable_items[string.sub(item_name, 1, -12)] then
							if parent:HasModifier("modifier_"..string.sub(item_name, 1, -12).."_lod_consumed") then
								print("Removing duplicate consumable item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") from "..name)
								parent:ModifyGold(gold_value, true, DOTA_ModifyGold_SellItem)
								item:RemoveSelf()
							else
								-- Try to consume it without checking for backpack
								print("Consuming "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								ExecuteOrderFromTable({
									UnitIndex = parent:GetEntityIndex(),
									OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
									TargetIndex = parent:GetEntityIndex(),
									AbilityIndex = item:GetEntityIndex(),
									Queue = false,
								})
							end
						end
					end
				end
			end
		end

		-- Upgrade some items bots are stuck with
		if GameRules:GetDOTATime(false, false) >= 20*60 and parent:GetGold() >= max_threshold then
			for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
				local item = parent:GetItemInSlot(slot)
				if item then
					local item_name = item:GetAbilityName()
					local gold_value = GetItemCost(item_name)
					if upgrade_map[item_name] then
						-- Simulate the purchase of other components of the upgraded item
						--local upgraded_item = parent:FindItemByName(upgrade_map[item_name])
						local gold_cost_upgrade = GetItemCost(upgrade_map[item_name])
						if item_name == "item_arcane_boots" then
							-- "item_guardian_greaves"
							local diff = gold_cost_upgrade - gold_value
							-- Check for Mekansm
							local mek_slot, mek = parent:FindItemByNameEverywhere("item_mekansm")
							if mek then
								diff = diff - GetItemCost("item_mekansm")
							end
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								if mek then
									mek:RemoveSelf()
								end
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_mekansm" then
							-- "item_guardian_greaves"
							local diff = gold_cost_upgrade - gold_value
							-- Check for Arcane Boots and other boots
							local slot0, arcane_boots = parent:FindItemByNameEverywhere("item_arcane_boots")
							local slot1, boots1 = parent:FindItemByNameEverywhere("item_phase_boots")
							local slot2, boots2 = parent:FindItemByNameEverywhere("item_power_treads")
							local slot3, boots3 = parent:FindItemByNameEverywhere("item_tranquil_boots")
							if arcane_boots then
								diff = diff - GetItemCost("item_arcane_boots")
							else
								if boots1 then
									diff = diff - GetItemCost("item_phase_boots")
								end
								if boots2 then
									diff = diff - GetItemCost("item_power_treads")
								end
								if boots3 then
									diff = diff - GetItemCost("item_tranquil_boots")
								end
							end
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								if arcane_boots then
									print("Upgraded item_arcane_boots at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									arcane_boots:RemoveSelf()
								else
									if boots1 then
										print("Removing item_phase_boots at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
										boots1:RemoveSelf()
									end
									if boots2 then
										print("Removing item_power_treads at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
										boots2:RemoveSelf()
									end
									if boots3 then
										print("Removing item_tranquil_boots at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
										boots3:RemoveSelf()
									end
								end
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_blink" then
							-- Check primary attribute
							local primary_attribute = parent:GetPrimaryAttribute()
							if primary_attribute == DOTA_ATTRIBUTE_STRENGTH then
								-- "item_overwhelming_blink"
								local diff = GetItemCost("item_overwhelming_blink") - gold_value
								if parent:GetGold() >= diff then
									print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
									parent:RemoveItemByName(item_name)
									parent:AddItemByName("item_overwhelming_blink")
								end
							elseif primary_attribute == DOTA_ATTRIBUTE_AGILITY or primary_attribute == DOTA_ATTRIBUTE_ALL then
								--"item_swift_blink"
								local diff = GetItemCost("item_swift_blink") - gold_value
								if parent:GetGold() >= diff then
									print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
									parent:RemoveItemByName(item_name)
									parent:AddItemByName("item_swift_blink")
								end
							elseif primary_attribute == DOTA_ATTRIBUTE_INTELLECT then
								--"item_arcane_blink"
								local diff = GetItemCost("item_arcane_blink") - gold_value
								if parent:GetGold() >= diff then
									print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
									parent:RemoveItemByName(item_name)
									parent:AddItemByName("item_arcane_blink")
								end
							end
						elseif item_name == "item_cyclone" then
							-- "item_wind_waker"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_echo_sabre" then
							-- "item_harpoon"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_kaya" then
							-- "item_kaya_and_sange"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_orchid" then
							-- "item_bloodthorn"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_pavise" then
							--"item_solar_crest"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_phase_boots" then
							--"item_berserkers_sabatons"
							local diff = gold_cost_upgrade - gold_value
							-- Check for Armlet
							local slot0, armlet = parent:FindItemByNameEverywhere("item_armlet")
							if armlet then
								diff = diff - GetItemCost("item_armlet")
							end
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								if armlet then
									print("Upgraded item_armlet at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									armlet:RemoveSelf()
								end
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_armlet" then
							--"item_berserkers_sabatons"
							local diff = gold_cost_upgrade - gold_value
							-- Check for Phase Boots and Power Treads
							local slot1, phase_boots = parent:FindItemByNameEverywhere("item_phase_boots")
							local slot2, boots2 = parent:FindItemByNameEverywhere("item_power_treads")
							if phase_boots then
								diff = diff - GetItemCost("item_phase_boots")
							end
							if boots2 then
								diff = diff - GetItemCost("item_power_treads")
							end
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								if phase_boots then
									print("Upgraded item_phase_boots at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									phase_boots:RemoveSelf()
								end
								if boots2 then
									print("Removing item_power_treads at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									boots2:RemoveSelf()
								end
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_phylactery" then
							-- "item_caduceus"
							local diff = gold_cost_upgrade - gold_value
							-- Check for Force Staff
							local slot0, force = parent:FindItemByNameEverywhere("item_force_staff")
							if force then
								diff = diff - GetItemCost("item_force_staff")
							end
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								if force then
									print("Upgraded item_force_staff at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									force:RemoveSelf()
								end
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_force_staff" then
							-- Check if ranged
							if parent:IsRangedAttacker() then
								-- Check if parent is a carry
								if not supports[name] then
									--"item_hurricane_pike"
									local diff = GetItemCost("item_hurricane_pike") - gold_value
									if parent:GetGold() >= diff then
										print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
										parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
										parent:RemoveItemByName(item_name)
										parent:AddItemByName("item_hurricane_pike")
									end
								else
									--"item_caduceus"
									local diff = GetItemCost("item_caduceus") - gold_value
									-- Check for Phylactery
									local slot0, phyl = parent:FindItemByNameEverywhere("item_phylactery")
									if phyl then
										diff = diff - GetItemCost("item_phylactery")
									end
									if parent:GetGold() >= diff then
										print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
										parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
										parent:RemoveItemByName(item_name)
										if phyl then
											print("Upgraded item_phylactery at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
											phyl:RemoveSelf()
										end
										parent:AddItemByName("item_caduceus")
									end
								end
							else
								--"item_caduceus"
								local diff = GetItemCost("item_caduceus") - gold_value
								-- Check for Phylactery
								local slot0, phyl = parent:FindItemByNameEverywhere("item_phylactery")
								if phyl then
									diff = diff - GetItemCost("item_phylactery")
								end
								if parent:GetGold() >= diff then
									print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
									parent:RemoveItemByName(item_name)
									if phyl then
										print("Upgraded item_phylactery at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
										phyl:RemoveSelf()
									end
									parent:AddItemByName("item_caduceus")
								end
							end
						elseif item_name == "item_rod_of_atos" then
							--"item_gungir"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_tranquil_boots" then
							--"item_boots_of_bearing"
							local diff = gold_cost_upgrade - gold_value
							-- Check for Drums
							local slot1, drums = parent:FindItemByNameEverywhere("item_ancient_janggo")
							if drums then
								diff = diff - GetItemCost("item_ancient_janggo")
							end
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								if drums then
									print("Upgraded item_ancient_janggo at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									drums:RemoveSelf()
								end
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_ancient_janggo" then
							--"item_boots_of_bearing"
							-- Check for Tranquil Boots
							local slot1, tranq = parent:FindItemByNameEverywhere("item_tranquil_boots")
							if tranq then
								local diff = gold_cost_upgrade - gold_value - GetItemCost("item_tranquil_boots")
								if parent:GetGold() >= diff then
									print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
									parent:RemoveItemByName(item_name)
									print("Upgraded item_tranquil_boots at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
									tranq:RemoveSelf()
									parent:AddItemByName(upgrade_map[item_name])
								end
							else
								-- Remove Drums if no Tranquil Boots
								print("Removing item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(gold_value, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
							end
						elseif item_name == "item_vanguard" then
							-- "item_crimson_guard"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_veil_of_discord" then
							-- "item_bloodstone"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						elseif item_name == "item_witch_blade" then
							-- "item_devastator"
							local diff = gold_cost_upgrade - gold_value
							if parent:GetGold() >= diff then
								print("Upgrading item: "..tostring(item_name).." at "..tostring(GetSystemTime()).." ("..tostring(GameRules:GetDOTATime(false, false))..") for "..name)
								parent:ModifyGold(-diff, true, DOTA_ModifyGold_PurchaseItem)
								parent:RemoveItemByName(item_name)
								parent:AddItemByName(upgrade_map[item_name])
							end
						end
					end
				end
			end
		end
	end
end

function modifier_bot_lod_redux:HasRoomForItemCustom()
  local parent = self:GetParent()
  -- Iterate over item slots
  local bHasRoom = false
  -- Normal slots
  for i = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_6 do
    local item = parent:GetItemInSlot(i)
    if not item then
      bHasRoom = true
      break
	else
      local name = item:GetAbilityName()
      -- Check if it's an item that can be used from backpack
      if name == "item_smoke_of_deceit" or name == "item_horn_of_battle_greater" or name == "item_horn_of_battle" or name == "item_roshans_banner" then
        bHasRoom = true
        break
      end
    end
  end

  return bHasRoom
end

function modifier_bot_lod_redux:DeclareFunctions()
  return {
    MODIFIER_EVENT_ON_RESPAWN,
	--MODIFIER_EVENT_ON_ORDER,
  }
end

if IsServer() then
	function modifier_bot_lod_redux:OnRespawn(event)
		local parent = self:GetParent()
		local unit = event.unit
		if unit ~= parent then
			return
		end
		-- Grant gold and xp to bots when they respawn (or on death)
		local gold = 0
		local xp = 0
		if self.difficulty == 5 then
			if parent:HasModifier("modifier_unfairbot") then
				gold = math.floor(600 * self.goldModifier / 100)
				xp = math.floor(600 * self.expModifier / 100)
			else
				gold = math.floor(RandomInt(150, 600) * self.goldModifier / 100)
				xp = math.floor(RandomInt(150, 600) * self.expModifier / 100)
			end
		elseif self.difficulty <= 4 then
			gold = math.floor(self.difficulty * 150 * self.goldModifier / 100)
			xp = math.floor(self.difficulty * 150 * self.expModifier / 100)
		end
		parent:ModifyGold(gold, true, DOTA_ModifyGold_Unspecified)
		parent:AddExperience(xp, DOTA_ModifyXP_Unspecified, false, false)
		self:OnIntervalThink()
	end

	function modifier_bot_lod_redux:OnOrder(event) -- does not work
		local parent = self:GetParent()
		local unit = event.unit
		if unit ~= parent then
			return
		end
		if event.order_type == DOTA_UNIT_ORDER_ATTACK_TARGET then
			local target = event.target
			if target then
				if target.GetUnitName then
					if target:GetUnitName() == "npc_dota_watch_tower" or target:GetUnitName() == "npc_dota_lantern" then
						ExecuteOrderFromTable({
							UnitIndex = parent:GetEntityIndex(),
							OrderType = DOTA_UNIT_ORDER_INTERACT_WITH_TARGET,
							TargetIndex = target:GetEntityIndex(),
							Queue = false,
						})
					end
				end
			end
		end
	end
end
