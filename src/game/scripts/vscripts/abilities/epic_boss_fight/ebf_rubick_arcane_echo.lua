function SpellEcho(keys)
	local caster = keys.caster
	local ability = keys.ability
	if not ability:IsCooldownReady() then return end
	local echo = keys.event_ability
	if echo:IsItem() then return end
	if echo:IsUltimateCustom() and ability:GetName() == "ebf_rubick_arcane_echo" then return end -- echo Ultimates only for the OP version
	if echo:GetChannelTime() > 0 or echo:IsChannelledCustom() then return end -- ignore channeled abilities because they are obnoxious
	local cursor_pos = echo:GetCursorPosition()

	local delay = ability:GetLevelSpecialValueFor("delay",ability:GetLevel()-1)
	ability:StartCooldown(delay)
	-- Ban List for Spell Echo
	local noSpellEcho = {
		--abaddon_borrowed_time = 1,                         -- not an issue
		--antimage_mana_overload = 1,                        -- lag
		--beastmaster_summon_razorback = 1,                  -- lag
		--doom_bringer_doom = 1,                             -- powerful
		--earth_spirit_petrify = 1,                          -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM, DOTA_UNIT_TARGET_CUSTOM
		--electrician_electric_shield = 1,                   -- self grief in most cases
		--ember_spirit_sleight_of_fist = 1,                  -- bugs out?
		--enchantress_enchant = 1,                           -- not an issue
		--enraged_wildkin_tornado = 1,                       -- channeling spell so not an issue
		--eul_tornado_collector_oaa = 1,                     -- self grief
		--eul_typhoon_oaa = 1,                               -- lag
		--faceless_void_time_dilation = 1,                   -- powerful
		--furion_force_of_nature = 1,                        -- lag (but needs trees)
		--furion_wrath_of_nature = 1,                        -- powerful
		--invoker_chaos_meteor = 1,                          -- lag and maybe crash
		--invoker_sun_strike = 1,                            -- powerful
		--leshrac_diabolic_edict = 1,                        -- powerful
		--mirana_leap = 1,                                   -- self grief in most cases
		--monkey_king_boundless_strike = 1,                  -- powerful
		--nevermore_frenzy = 1,                              -- unknown
		--night_stalker_hunter_in_the_night = 1,             -- no longer an issue
		--oracle_false_promise = 1,                          -- powerful
		--phantom_assassin_phantom_strike = 1,               -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM
		--phantom_lancer_doppelwalk = 1,                     -- lag
		--phantom_lancer_juxtapose = 1,                      -- lag because of shard
		--phantom_lancer_spirit_lance = 1,                   -- lag
		--puck_phase_shift = 1,                              -- channeling spell so not an issue
		--pudge_meat_hook = 1,                               -- bugs out?
		--pugna_decrepify = 1,                               -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM
		--pugna_nether_ward = 1,                             -- lag, no longer an issue
		--rattletrap_power_cogs = 1,                         -- lag, annoying
		--razor_eye_of_the_storm = 1,                        -- powerful
		--riki_blink_strike = 1,                             -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM
		--riki_tricks_of_the_trade = 1,                      -- channeling spell so not an issue
		--shredder_timber_chain = 1,                         -- no longer an issue
		--silencer_global_silence = 1,                       -- powerful
		--terrorblade_conjure_image = 1,                     -- lag
		--terrorblade_reflection = 1,                        -- lag
		--tiny_toss = 1,                                     -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM
		--undying_soul_rip = 1,                              -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM
		--undying_soul_rip_op = 1,                           -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM
		--undying_tombstone_grab = 1,                        -- no longer an issue
		--ursa_enrage = 1,                                   -- increases duration?
		--vengefulspirit_nether_swap = 1,                    -- uncomment if there are issues, DOTA_UNIT_TARGET_TEAM_CUSTOM
		--warlock_rain_of_chaos = 1,                         -- lag
		--weaver_time_lapse = 1,                             -- no longer an issue
		--witch_doctor_death_ward = 1,                       -- channeling spell so not an issue
		--witch_doctor_paralyzing_cask = 1,                  -- powerful
		--zuus_cloud = 1,                                    -- powerful
		--zuus_heavenly_jump = 1,                            -- self grief in most cases
		--zuus_thundergods_wrath = 1,                        -- powerful
		ability_wards = 1,
		ability_wards_op = 1,
		abyssal_underlord_cancel_dark_rift = 1,              -- self grief
		abyssal_underlord_cancel_dark_rift_oaa = 1,          -- useless
		alchemist_unstable_concoction = 1,                   -- self grief
		alchemist_unstable_concoction_throw = 1,             -- powerful and probably bugged
		ancient_apparition_ice_blast_release = 1,            -- useless
		ancient_priestess_spirit_link = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		android_pocket_factory = 1,                          -- lag
		angel_arena_tome_agi = 1,                            -- powerful
		angel_arena_tome_agi_op = 1,                         -- powerful
		angel_arena_tome_gods = 1,                           -- powerful
		angel_arena_tome_gods_op = 1,                        -- powerful
		angel_arena_tome_int = 1,                            -- powerful
		angel_arena_tome_int_op = 1,                         -- powerful
		angel_arena_tome_lvlup = 1,                          -- powerful
		angel_arena_tome_lvlup_op = 1,                       -- powerful
		angel_arena_tome_med = 1,                            -- powerful
		angel_arena_tome_med_op = 1,                         -- powerful
		angel_arena_tome_str = 1,                            -- powerful
		angel_arena_tome_str_op = 1,                         -- powerful
		angel_arena_transmute = 1,                           -- useless, instant kill (not able to target heroes in code)
		antimage_blink = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		arc_warden_tempest_double = 1,                       -- multiple Tempest Doubles and lag
		arcane_mastery = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		bane_nightmare_end = 1,                              -- self grief and useless
		beastmaster_summon_raptor = 1,                       -- lag
		bex_shriek_stop = 1,                                 -- self grief and useless
		brewmaster_primal_split = 1,                         -- bugs out?
		broodmother_spin_web = 1,                            -- bugs out the screen
		centaur_mount = 1,                                   -- bugs out? and self grief
		centaur_work_horse = 1,                              -- bugs out?
		chaos_knight_armageddons_flank_end = 1,              -- self grief and useless
		chaos_knight_phantasm = 1,                           -- lag with scepter
		chen_holy_persuasion = 1,                            -- instant kill, dominating every creep or hero on attack or useless
		clinkz_burning_army = 1,                             -- lag
		clinkz_death_pact = 1,                               -- instant kill or useless
		crater = 1,                                          -- bugs out and self grief
		crystal_maiden_freezing_field_stop = 1,              -- self grief and useless
		dark_seer_wall_of_replica = 1,                       -- lag
		dark_willow_bramble_maze = 1,                        -- lag
		dark_willow_shadow_realm = 1,                        -- untargettable ranged hero, powerful
		dawnbreaker_converge = 1,                            -- useless
		dawnbreaker_fire_wreath = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		dawnbreaker_land = 1,                                -- useless
		dazzle_nothl_projection = 1,                         -- multiple projections?
		dazzle_nothl_projection_end = 1,                     -- self grief
		dazzle_nothl_projection_end = 1,                     -- useless
		dazzle_through_the_realm = 1,                        -- self grief
		dazzle_through_the_realm = 1,                        -- useless
		doom_bringer_devour = 1,                             -- instant kill, DOTA_UNIT_TARGET_TEAM_CUSTOM, DOTA_UNIT_TARGET_CUSTOM or useless; also not pickable in LOD
		doom_bringer_devour_lod = 1,                         -- useless, instant kill (not able to target heroes in code)
		earth_spirit_rolling_boulder = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		earth_spirit_stone_caller = 1,                       -- self grief
		eat_tree_eldri = 1,                                  -- useless, DOTA_UNIT_TARGET_TREE (not able to target heroes in code)
		elder_titan_move_spirit = 1,                         -- self grief and useless
		elder_titan_return_spirit = 1,                       -- self grief and useless
		eldri_anti_magic = 1,                                -- useless, DOTA_UNIT_TARGET_TREE (not able to target heroes in code)
		ember_spirit_activate_fire_remnant = 1,              -- self grief and useless
		enigma_demonic_conversion = 1,                       -- lag
		faceless_void_time_walk_reverse = 1,                 -- self grief and useless
		furion_teleportation = 1,                            -- self grief and useless
		hawkeye_ricochet = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		hoodwink_decoy = 1,                                  -- lag
		hoodwink_sharpshooter = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		hoodwink_sharpshooter_release = 1,                   -- self grief and useless
		imba_lich_dark_ritual = 1,                           -- useless, instant kill (not able to target heroes in code)
		imba_tiny_tree_grab = 1,                             -- DOTA_UNIT_TARGET_TREE, DOTA_UNIT_TARGET_CUSTOM
		imba_tiny_tree_throw = 1,                            -- self grief and useless
		imba_ursa_territorial_hunter = 1,                    -- DOTA_UNIT_TARGET_TREE
		invoker_exort = 1,                                   -- self grief in most cases; also not pickable in LOD
		invoker_invoke = 1,                                  -- self grief in most cases; also not pickable in LOD
		invoker_quas = 1,                                    -- self grief in most cases; also not pickable in LOD
		invoker_wex = 1,                                     -- self grief in most cases; also not pickable in LOD
		juggernaut_omni_slash = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		keen_commander_recon_systems = 1,                    -- useless, DOTA_UNIT_TARGET_TREE (not able to target heroes in code)
		keeper_of_the_light_illuminate_end = 1,              -- self grief and useless
		keeper_of_the_light_recall = 1,                      -- bugs out? DOTA_UNIT_TARGET_CUSTOM
		keeper_of_the_light_spirit_form_illuminate_end = 1,  -- self grief and useless; also not pickable in LOD
		kez_raptor_dance = 1,                                -- bugs out?
		kez_shodo_sai_parry_cancel = 1,                      -- useless
		kez_switch_weapons = 1,                              -- self grief in most cases
		kunkka_return = 1,                                   -- self grief and useless
		kunkka_torrent_storm = 1,                            -- lag
		kunkka_x_marks_the_spot = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		largo_amphibian_rhapsody = 1,                        -- self grief
		lich_death_charge = 1,                               -- useless, instant kill allies or self
		life_stealer_consume = 1,                            -- self grief and useless
		life_stealer_infest = 1,                             -- self grief and bugs out? DOTA_UNIT_TARGET_TEAM_CUSTOM, DOTA_UNIT_TARGET_CUSTOM
		lina_banana = 1,                                     -- DOTA_UNIT_TARGET_TREE
		lina_banana_redux = 1,                               -- DOTA_UNIT_TARGET_TREE
		lina_coconut = 1,                                    --	DOTA_UNIT_TARGET_TREE
		lina_coconut_redux = 1,                              -- DOTA_UNIT_TARGET_TREE
		lina_grapefruit = 1,                                 -- DOTA_UNIT_TARGET_TREE
		lina_grapefruit_redux = 1,                           -- DOTA_UNIT_TARGET_TREE
		lone_druid_spirit_bear = 1,                          -- multiple bears?
		master_magic = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		meepo_divided_we_stand = 1,                          -- bugs out and self grief
		meepo_fling_release = 1,                             -- bugs out when out of units? and self grief
		meepo_megameepo_fling = 1,                           -- bugs out when out of meepos? and self grief
		monkey_king_primal_spring = 1,                       -- breaks ability
		monkey_king_primal_spring_early = 1,                 -- useless
		monkey_king_tree_dance = 1,                          -- self grief in most cases, breaks Primal Spring
		monkey_king_untransform = 1,                         -- useless
		monkey_king_wukongs_command = 1,                     -- lag
		morphling_hybrid = 1,                                -- bugs out, DOTA_UNIT_TARGET_TEAM_CUSTOM
		morphling_morph_replicate = 1,                       -- self grief and useless
		morphling_replicate = 1,                             -- bugs out, DOTA_UNIT_TARGET_TEAM_CUSTOM, DOTA_UNIT_TARGET_CUSTOM
		muerta_parting_shot = 1,                             -- bugs out
		muerta_the_calling = 1,                              -- lag
		naga_siren_song_of_the_siren_cancel = 1,             -- self grief and useless
		night_stalker_midnight_feast = 1,                    -- useless, instant kill
		nyx_assassin_burrow = 1,                             -- bugs out
		nyx_assassin_burrow_redux = 1,                       -- bugs out
		nyx_assassin_unburrow = 1,                           -- self grief and useless
		pangolier_gyroshell_stop = 1,                        -- self grief and useless
		pangolier_rollup_stop = 1,                           -- self grief and useless
		phantom_lancer_doppelwalk = 1,                       -- lag
		phoenix_fire_spirits = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		phoenix_icarus_dive = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		phoenix_icarus_dive_stop = 1,                        -- self grief and useless
		phoenix_sun_ray = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		phoenix_sun_ray_stop = 1,                            -- self grief and useless
		phoenix_sun_ray_toggle_move = 1,                     -- self grief and useless
		phoenix_supernova = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		primal_beast_onslaught_release = 1,                  -- self grief and useless
		puck_ethereal_jaunt = 1,                             -- self grief and useless
		pudge_eject = 1,                                     -- self grief and useless
		queenofpain_blink = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		ringmaster_tame_the_beasts_crack = 1,                -- useless
		rubick_spell_steal = 1,                              -- useless; also not pickable in LOD
		rubick_telekinesis_land = 1,                         -- useless
		rubick_telekinesis_land_self = 1,                    -- self grief and useless
		shadow_demon_shadow_poison_release = 1,              -- self grief and useless
		shadow_shaman_mass_serpent_ward = 1,                 -- lag, powerful
		shredder_chakram = 1,                                -- multiplies Chakrams
		shredder_chakram_2 = 1,                              -- multiplies Chakrams
		shredder_return_chakram = 1,                         -- useless
		shredder_return_chakram_2 = 1,                       -- useless
		skeleton_king_bone_guard = 1,                        -- lag because of the talent that grants free skeletons
		skeleton_king_reincarnation = 1,                     -- self grief and lag because of the skeletons
		snapfire_gobble_up = 1,                              -- instant kill and other bugs, DOTA_UNIT_TARGET_TEAM_CUSTOM, DOTA_UNIT_TARGET_CUSTOM
		snapfire_spit_creep = 1,                             -- useless
		sniper_take_aim = 1,                                 -- useless
		sohei_flurry_of_blows = 1,                           -- self grief
		spectre_haunt = 1,                                   -- lag
		spectre_reality = 1,                                 -- self grief and useless
		spell_lab_symbiotic = 1,                             -- self grief
		storm_spirit_ball_lightning = 1,                     -- self grief (spends mana)
		techies_focused_detonate = 1,                        -- useless
		techies_reactive_tazer_stop = 1,                     -- self grief and useless
		templar_assassin_trap = 1,                           -- self grief
		terrorblade_sunder = 1,                              -- self grief, DOTA_UNIT_TARGET_CUSTOM
		tiny_toss_tree = 1,                                  -- self grief and useless
		tiny_tree_grab = 1,                                  -- bugged, DOTA_UNIT_TARGET_TEAM_CUSTOM, DOTA_UNIT_TARGET_CUSTOM, DOTA_UNIT_TARGET_TREE
		treant_eyes_in_the_forest = 1,                       -- bugged, DOTA_UNIT_TARGET_TREE
		tusk_launch_snowball = 1,                            -- useless
		tusk_snowball = 1,                                   -- bugs out
		undying_tombstone = 1,                               -- lag
		uther_Hurl_Hammer = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		visage_stone_form_self_cast = 1,                     -- self grief
		void_spirit_aether_remnant = 1,                      -- lag
		void_spirit_astral_step = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
		windrunner_focusfire_cancel = 1,                     -- self grief and useless
		wisp_spirits_in = 1,                                 -- useless
		wisp_spirits_out = 1,                                -- useless
		wisp_tether_break = 1,                               -- self grief and useless
		witch_doctor_voodoo_switcheroo = ability:GetName() == "ebf_rubick_arcane_echo", -- TODO: test if still an issue
	}
	if echo and caster:IsRealHero() and not noSpellEcho[ echo:GetName() ] then
		local cooldown = ability:GetTrueCooldown()
		Timers:CreateTimer(delay, function()
			local behavior_int = echo:GetBehaviorInt()
			local behavior = echo:GetBehavior()
			if type(behavior) == 'userdata' then
				behavior = tonumber(tostring(behavior))
			end
			if not behavior then
				behavior = DOTA_ABILITY_BEHAVIOR_NONE
			end
			if not behavior_int then
				behavior_int = DOTA_ABILITY_BEHAVIOR_NONE
			end

			local isNoTarget = bit.band(behavior, DOTA_ABILITY_BEHAVIOR_NO_TARGET) > 0 or bit.band(behavior_int, DOTA_ABILITY_BEHAVIOR_NO_TARGET) > 0
			local isUnitTargetting = bit.band(behavior, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) > 0 or bit.band(behavior_int, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) > 0
			local isPointTargetting = bit.band(behavior, DOTA_ABILITY_BEHAVIOR_POINT) > 0 or bit.band(behavior_int, DOTA_ABILITY_BEHAVIOR_POINT) > 0

			if isUnitTargetting and keys.target ~= nil then
				caster:SetCursorCastTarget(keys.target)
			elseif isPointTargetting then
				caster:SetCursorPosition(cursor_pos)
			elseif isNoTarget then
				caster:SetCursorTargetingNothing(true)
			end

			local fullManacost = echo:GetManaCost(echo:GetLevel() - 1) 

			if caster:GetMana() >= fullManacost then 
				local echo_effect = ParticleManager:CreateParticle("particles/rubick_spell_echo.vpcf", PATTACH_ABSORIGIN, caster)
				ParticleManager:SetParticleControl(echo_effect, 0, caster:GetAbsOrigin())
				ParticleManager:SetParticleControl(echo_effect, 1, Vector(1,0,0))
				ParticleManager:ReleaseParticleIndex(echo_effect)

				echo:OnSpellStart()

				ability:StartCooldown(cooldown)
				caster:SpendMana(fullManacost, ability)
			end
		end)
	end
end
