
if CDOTA_BaseNPC then
	function CDOTA_BaseNPC:IsSpiritBearCustom()
		return string.find(self:GetUnitName(), "npc_dota_lone_druid_bear")
	end

	function CDOTA_BaseNPC:IsMonkeyKingCloneCustom()
		local monkey_king_soldier_modifiers = {
			"modifier_monkey_king_fur_army_soldier_hidden",
			"modifier_monkey_king_fur_army_soldier",
			"modifier_monkey_king_fur_army_thinker",
			"modifier_monkey_king_fur_army_soldier_inactive",
			"modifier_monkey_king_fur_army_soldier_in_position",
		}

		for _, v in pairs(monkey_king_soldier_modifiers) do
			if self:HasModifier(v) then
				return true
			end
		end

		return false
	end

	function CDOTA_BaseNPC:HasShardCustom()
		return self:HasModifier("modifier_item_aghanims_shard")
	end

	function CDOTA_BaseNPC:IsLeashedCustom()
		local normal_leashes = {
			--"modifier_furion_sprout_tether",                            -- not in the game anymore
			--"modifier_enigma_black_hole_pull",                          -- primarily a stun
			--"modifier_faceless_void_chronosphere_freeze",               -- primarily a stun
			"modifier_grimstroke_soul_chain",
			--"modifier_legion_commander_duel",                           -- primarily a taunt
			"modifier_puck_coiled",
			"modifier_slark_pounce_leash",
			"modifier_tidehunter_dead_in_the_water",
			-- custom:
			"modifier_bubble_witch_cavitation_debuff",
		}

		-- Check for Leash immunities first
		-- if self:HasModifier("") then
			-- return false
		-- end

		-- Debuff Immunity interactions
		if self:IsDebuffImmune() then
			-- Grimstroke ult always pierces debuff immunity
			if self:HasModifier("modifier_grimstroke_soul_chain") then
				return true
			end

			-- Puck Dream Coil pierce debuff immunity with the talent
			local dream_coil_mod = self:FindModifierByName("modifier_puck_coiled")
			if dream_coil_mod then
				local dream_coil_ab = dream_coil_mod:GetAbility()
				if dream_coil_ab then
					local pierce = dream_coil_ab:GetSpecialValueFor("pierces_debuff_immunity") == 1
					if pierce then
						return true
					end
				end
			end

			return false
		else
			-- Cold Feet Leashes
			local cold_feet_mod = self:FindModifierByName("modifier_cold_feet")
			if cold_feet_mod then
				local cold_feet_ab = cold_feet_mod:GetAbility()
				if cold_feet_ab then
					local leash_true = cold_feet_ab:GetSpecialValueFor("leash") == 1
					if leash_true then
						return true
					end
				end
			end
		end

		for _, v in pairs(normal_leashes) do
			if self:HasModifier(v) then
				return true
			end
		end

		return false
	end

	function CDOTA_BaseNPC:DispelUndispellableDebuffs()
		local undispellable_item_debuffs = {
			--"modifier_heavens_halberd_debuff",               -- Heaven's Halberd debuff
			"modifier_item_nullifier_mute",                  -- Nullifier debuff
			"modifier_item_skadi_slow",
			"modifier_silver_edge_debuff",                   -- Silver Edge debuff
			"modifier_item_angels_demise_break",             -- Khanda Break
			-- custom:
		}

		local undispellable_ability_debuffs = {
			"modifier_antimage_empowered_mana_break_debuff",              -- Anti-Mage scepter debuff
			"modifier_axe_berserkers_call",
			"modifier_bex_eldritch_grasp_latch",                          -- Eldritch Grasp tentacles on enemies (slow, damage, pull)
			"modifier_bex_howling_mass_victim",                           -- Engorge: out of world and invulnerable inside Bex
			"modifier_bex_madness_debuff",                                -- Madness: forced attacks on allies (taunt)
			"modifier_bex_madness_tracker",                               -- Madness stacks
			"modifier_bloodseeker_rupture",
			"modifier_dazzle_innate_weave_armor_counter",                 -- same modifier used as a buff and debuff
			"modifier_dazzle_poison_touch",                               -- Poison Touch becomes undispellable with the talent
			"modifier_doom_bringer_doom",
			"modifier_doom_bringer_doom_aura_enemy",
			"modifier_doom_bringer_doom_break",
			--"modifier_earth_spirit_magnetize",                          -- Magnetize becomes undispellable with the talent
			"modifier_earthspirit_petrify",                               -- Earth Spirit Enchant Remnant debuff
			"modifier_enchantress_little_friends_aura",                   -- Enchantress scepter aura that affects neutral creeps
			"modifier_enchantress_little_friends_kill_credit",            -- Enchantress scepter debuff that allows her to take credit for the kill made with neutrals
			"modifier_forged_spirit_melting_strike_debuff",
			"modifier_grimstroke_soul_chain",
			"modifier_huskar_burning_spear_debuff",                       -- Burning Spear stacks
			"modifier_huskar_life_break_taunt",                           -- Huskar Life Break scepter taunt
			"modifier_ice_blast",
			--"modifier_invoker_deafening_blast_disarm",                  -- 7.42
			"modifier_maledict",
			"modifier_monkey_king_quadruple_tap_counter",                 -- Jingu Mastery stacks on enemies
			"modifier_obsidian_destroyer_astral_imprisonment_prison",
			"modifier_obsidian_destroyer_equilibrium_debuff_counter",     -- Astral Imprisonment stolen mana counter
			"modifier_queenofpain_sonic_wave_damage",
			"modifier_queenofpain_sonic_wave_knockback",
			"modifier_razor_eye_of_the_storm_armor",                      -- Eye of the Storm stacks
			"modifier_razor_static_link_debuff",
			"modifier_rooted_undispellable",                              -- generic undispellable root - Enchantress scepter uses this
			"modifier_sand_king_caustic_finale_orb",                      -- Caustic Finale initial debuff
			"modifier_shadow_demon_disruption",
			"modifier_shadow_demon_purge_slow",                           -- same modifier used as a buff and debuff
			"modifier_shadow_demon_shadow_poison",                        -- Shadow Poison stacks
			--"modifier_silencer_curse_of_the_silent",                    -- Arcane Curse becomes undispellable with the talent
			"modifier_slardar_amplify_damage",                            -- Corrosive Haze becomes undispellable with the talent
			"modifier_slark_pounce_leash",
			--"modifier_treant_overgrowth",                               -- Overgrowth becomes undispellable with the talent
			"modifier_tusk_walrus_kick_slow",
			"modifier_tusk_walrus_punch_slow",
			"modifier_ursa_fury_swipes_damage_increase",
			"modifier_venomancer_poison_nova",
			"modifier_venomancer_noxious_plague_primary",
			"modifier_venomancer_noxious_plague_secondary",
			"modifier_venomancer_snakebite",                              -- Snakebite becomes undispellable with the talent
			"modifier_viper_viper_strike_slow",
			"modifier_windrunner_windrun_slow",
			"modifier_winter_wyvern_winters_curse",                       -- Winter's Curse taunt
			"modifier_winter_wyvern_winters_curse_aura",                  -- Winter's Curse Target
			-- debuffs_with_multiple_instances:
			"modifier_bristleback_quill_spray",                           -- Quill Spray stacks
			"modifier_dazzle_innate_weave_armor",                         -- same modifier used as a buff and debuff
			"modifier_huskar_burning_spear_counter",                      -- these stacks do not do dmg without modifier_huskar_burning_spear_debuff
			"modifier_lina_slow_burn",
			"modifier_obsidian_destroyer_equilibrium_debuff",             -- Astral Imprisonment stolen mana
		}

		local function RemoveTableOfModifiersFromUnit(unit, t)
			for i = 1, #t do
				unit:RemoveAllModifiersOfName(t[i])
			end
		end

		RemoveTableOfModifiersFromUnit(self, undispellable_item_debuffs)
		RemoveTableOfModifiersFromUnit(self, undispellable_ability_debuffs)
	end

	function CDOTA_BaseNPC:DispelDeathPreventingBuffs()
		-- It doesnt need to contain all of them, just those that don't crash
		local undispellable_ability_buffs = {
			"modifier_abaddon_borrowed_time",
			"modifier_dazzle_shallow_grave",
			"modifier_oracle_false_promise_timer",
			"modifier_phoenix_supernova_hiding",
			"modifier_skeleton_king_reincarnation_scepter_active", -- Wraith King Wraith Form
			"modifier_templar_assassin_refraction_absorb",
			"modifier_troll_warlord_battle_trance",
			-- custom:
			"modifier_imba_battle_trance_720",
			"modifier_imba_dazzle_nothl_protection",
			"modifier_imba_dazzle_nothl_protection_aura_talent",
			"modifier_imba_phoenix_supernova_scepter_passive",
			"modifier_imba_reincarnation_wraith_form_buff",
			"modifier_imba_shallow_grave",
			"modifier_imba_spiked_carapace",
			"modifier_oracle_will_to_live",
			"spell_lab_symbiotic_modifier",
		}

		local function RemoveTableOfModifiersFromUnit(unit, t)
			for i = 1, #t do
				unit:RemoveModifierByName(t[i])
			end
		end

		RemoveTableOfModifiersFromUnit(self, undispellable_ability_buffs)

		self:Purge(true, false, false, false, true)
	end

	function CDOTA_BaseNPC:GetUnsafeAbilitiesCount()
		local count = 0
		local randomKv = self.randomKv
		for i = 0, self:GetAbilityCount() - 1 do
			if self:GetAbilityByIndex(i) then
				local ability = self:GetAbilityByIndex(i)
				local name = ability:GetName()
				if not randomKv["Safe"][name] and not self.ownedSkill[name] then
					count = count + 1
				end
			end
		end
		return count
	end

	function CDOTA_BaseNPC:GetSafeAbilitiesCount()
		local count = 0
		for i = 0, self:GetAbilityCount() - 1 do
			local ability = self:GetAbilityByIndex(i)
			if ability then
				local name = ability:GetName()
				if not DONOTREMOVE[name] then
					count = count + 1
				end
			end
		end
		return count
	end

	-- modifierEventTable = {
	--     caster = caster,
	--     parent = parent,
	--     ability = ability,
	--     original_duration = duration,
	--     modifier_name = modifier_name,
	-- }

	function CDOTA_BaseNPC:GetSummonersBoost(modifierEventTable)
		local boost = 1
		for _, parent_modifier in pairs(self:FindAllModifiers()) do
			if parent_modifier.GetSummonersBoost then
				boost = boost * (1+ (parent_modifier:GetSummonersBoost(modifierEventTable)/100))
			end
		end
		return boost
	end

	function CDOTA_BaseNPC:GetBATReduction()
		local reduction = 0
		for _, parent_modifier in pairs(self:FindAllModifiers()) do
			if parent_modifier.GetBATReductionConstant then
				reduction = reduction - parent_modifier:GetBATReductionConstant()
			end
		end
		return reduction
	end

	function CDOTA_BaseNPC:GetBaseBAT()
		local reduction = 0
		local pct = 1
		local unit_data = GetUnitKeyValuesByName(self:GetUnitName())
		self.BAT = self.BAT or unit_data.AttackRate
		local time = self.BAT or 1.7
		for _, parent_modifier in pairs(self:FindAllModifiers()) do
			if parent_modifier.GetModifierBaseAttackTimeConstant then
				if parent_modifier:GetName() ~= "modifier_bat_manager" then
					time = parent_modifier:GetModifierBaseAttackTimeConstant()
				end
			end
			if parent_modifier.GetBATReductionConstant then
				reduction = reduction - parent_modifier:GetBATReductionConstant()
			end
			if parent_modifier.GetBATReductionPercentage then
				pct = pct - (parent_modifier:GetBATReductionPercentage() /100)
			end
		end
		time = time * pct
		return time-reduction
	end

	function CDOTA_BaseNPC:FixIllusion(source)
		-- Stats fixes
		if self.GetBaseStrength and source.GetBaseStrength then
			self:ModifyStrength(source:GetBaseStrength() - self:GetBaseStrength())
			self:ModifyIntellect(source:GetBaseIntellect() - self:GetBaseIntellect())
			self:ModifyAgility(source:GetBaseAgility() - self:GetBaseAgility())

			-- copy over all the Tome stat modifiers from the original hero
			if not self:HasModifier("modifier_stats_tome") then
				for _, v in pairs(source:FindAllModifiersByName("modifier_stats_tome")) do
					local instance = self:AddNewModifier(self, v:GetAbility(), "modifier_stats_tome", {stat = v.stat})
					instance:SetStackCount(v:GetStackCount())
				end
			end
		end

		-- Primary attribute fix - doesnt change the UI
		if self.GetPrimaryAttribute and source.GetPrimaryAttribute then
			if self:GetPrimaryAttribute() ~= source:GetPrimaryAttribute() then
				self:SetPrimaryAttribute(source:GetPrimaryAttribute())
			end
		end

		-- Illusion perks fixes
		local perk_mod_name = "modifier_"..source:GetUnitName().."_perk"
		local perk_mod = source:FindModifierByName(perk_mod_name)
		if perk_mod then
			if perk_mod.apply_to_illusions then
				self:AddNewModifier(self, nil, perk_mod_name, {})
			end
		end

		-- TODO: Consumable items buffs
		-- TODO: wanted modifiers - maybe not needed

		local forbidden_on_illusions = {
			abyssal_underling_warrior_last_will = true, -- balance reason
			arc_warden_tempest_double = true, -- to prevent bugs
			meepo_divided_we_stand = true, -- doesnt seem to change the lvl for this ability, must be some hardcoded bullshit
			monkey_king_wukongs_command = true, -- to prevent bugs
			necronomicon_warrior_last_will_lod = true, -- balance reason
			roshan_bash = true, -- balance reason
		}

		-- Check if illusion has the hero abilities in the same slots
		local hasHeroAbilities = true
		for abilitySlot = 0, source:GetAbilityCount() - 1 do
			local illusionAbility = self:GetAbilityByIndex(abilitySlot)
			local heroAbility = source:GetAbilityByIndex(abilitySlot)
			if heroAbility then
				local heroAbilityName = heroAbility:GetAbilityName()
				if illusionAbility then
					local illusionAbilityName = illusionAbility:GetAbilityName()
					if illusionAbilityName ~= heroAbilityName then
						hasHeroAbilities = false
						break
					end
				else
					hasHeroAbilities = false
					break
				end
			elseif illusionAbility then
				hasHeroAbilities = false
				break
			end
		end

		if not hasHeroAbilities then
			-- Created illusion does not have the same abilities as the original hero. Fixing...
			-- Remove all abilities first
			for abilitySlot = 0, self:GetAbilityCount() - 1 do
				local ab = self:GetAbilityByIndex(abilitySlot)
				if ab then
					self:RemoveAbility(ab:GetAbilityName())
					self:RemoveAbilityFromIndex(abilitySlot)
				end
			end
			-- Add all hero abilities to the illusion and fix their lvl and toggle state
			for abilitySlot = 0, source:GetAbilityCount() - 1 do
				local heroAbility = source:GetAbilityByIndex(abilitySlot)
				if heroAbility then
					local abilityName = heroAbility:GetAbilityName()
					local addedAbility = self:AddAbility(abilityName)
					local abilityLevel = heroAbility:GetLevel()
					if abilityLevel > 0 then
						if addedAbility then
							if not forbidden_on_illusions[abilityName] then
								addedAbility:SetLevel(abilityLevel)
								-- Make sure that they are in a same toggled state
								if heroAbility:GetToggleState() ~= addedAbility:GetToggleState() and addedAbility:IsValidToggleAbilityForIllusions() then
									addedAbility:ToggleAbility()
								end
							else
								addedAbility:SetLevel(0)
							end
						end
					end
				end
			end
		else
			-- Created Illusion has the same abilities as the hero. Fixing their lvls and toggle states
			for abilitySlot = 0, source:GetAbilityCount() - 1 do
				local heroAbility = source:GetAbilityByIndex(abilitySlot)
				local illusionAbility = self:GetAbilityByIndex(abilitySlot)
				if heroAbility and illusionAbility then
					-- Make sure they are the same lvl
					if not forbidden_on_illusions[heroAbility:GetAbilityName()] then
						illusionAbility:SetLevel(heroAbility:GetLevel())
					else
						illusionAbility:SetLevel(0)
					end
					-- Make sure that they are in a same toggled state
					if illusionAbility:GetLevel() ~= 0 then
						if heroAbility:GetToggleState() ~= illusionAbility:GetToggleState() and illusionAbility:IsValidToggleAbilityForIllusions() then
							illusionAbility:ToggleAbility()
						end
					end
				end
			end
		end
	end

	function CDOTA_BaseNPC:FixClone(source)
		-- Stats fixes
		if self.GetBaseStrength and source.GetBaseStrength then
			self:ModifyStrength(source:GetBaseStrength() - self:GetBaseStrength())
			self:ModifyIntellect(source:GetBaseIntellect() - self:GetBaseIntellect())
			self:ModifyAgility(source:GetBaseAgility() - self:GetBaseAgility())

			-- copy over all the Tome stat modifiers from the original hero
			if not self:HasModifier("modifier_stats_tome") then
				for _, v in pairs(source:FindAllModifiersByName("modifier_stats_tome")) do
					local instance = self:AddNewModifier(self, v:GetAbility(), "modifier_stats_tome", {stat = v.stat})
					instance:SetStackCount(v:GetStackCount())
				end
			end
		end

		-- Primary attribute fix - doesnt change the UI
		if self.GetPrimaryAttribute and source.GetPrimaryAttribute then
			if self:GetPrimaryAttribute() ~= source:GetPrimaryAttribute() then
				self:SetPrimaryAttribute(source:GetPrimaryAttribute())
			end
		end

		if self:IsClone() then
			-- Level Up the clone to the same level as the source
			if self:GetLevel() ~= source:GetLevel() and source:GetLevel() > self:GetLevel() then
				for i = 1, source:GetLevel() - self:GetLevel() do
					self:HeroLevelUp(false) -- false because we don't want to see level up effects
				end
			end

			local forbidden_items = {
				item_aegis = true,
				item_bottle = true,
				-- TODO: add consumables and other items that work
			}
			--cloned_item:SetItemState(1)
			--cloned_item:SetLevel(0)
			--cloned_item:SetActivated(false)

			-- Recreate the items of the source to be the same on clone
			for item_slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
				local item = source:GetItemInSlot(item_slot)
				if item then
					local item_name = item:GetName()
					if not self:HasItemInInventory(item_name) then
						-- Clone the item
						if not forbidden_items[item_name] then
							local cloned_item = self:AddItemByName(item_name)
							cloned_item:SetStacksWithOtherOwners(true)
							cloned_item:SetPurchaser(nil)
							if cloned_item:RequiresCharges() then
								cloned_item:SetCurrentCharges(item:GetCurrentCharges())
							end
							-- Check the slot of the cloned item and change it if needed
							if cloned_item and self:HasItemInInventory(item_name) and cloned_item:GetItemSlot() ~= item_slot then
								self:SwapItems(cloned_item:GetItemSlot(), item_slot) -- cloned item is now in item_slot
							end
						end
					else
						-- Clone has the item
						local item_on_clone = self:FindItemByName(item_name)
						-- Change the slot if needed
						if item_on_clone and item_on_clone:GetItemSlot() ~= item_slot then
							self:SwapItems(item_on_clone:GetItemSlot(), item_slot) -- item_on_clone is now in item_slot
						end
					end
				else
					-- Remove the item if it exists
					local item_on_clone = self:GetItemInSlot(item_slot)
					if item_on_clone then
						--item_on_clone:RemoveSelf()
						self:RemoveItem(item_on_clone)
					end
				end
			end

			-- TODO: tp scroll slot and neutral item slot
		end

		-- TODO: wanted modifiers
		-- TODO: Consumable items buffs

		local forbidden_on_clones = {
			aabs_thunder_musket = true, -- TODO: fix this in code
			abyssal_underling_warrior_last_will = true, -- balance reason
			arc_warden_tempest_double = true, -- This is to stop tempest doubles from getting the ability and using cooldown reduction to cast again
			lone_druid_spirit_bear = true, -- to prevent bugs
			meepo_divided_we_stand = true, -- Meepo clones create more Meepo clones, needs to be true
			mirana_starfall_lod = true, -- This is buggy with tempest doubles for some reason; TODO: fix this in code
			monkey_king_wukongs_command = true, -- to prevent bugs
			necronomicon_warrior_last_will_lod = true, -- balance reason
			roshan_bash = true, -- balance reason
			skeleton_king_reincarnation = true, -- to prevent bugs
            warlock_rain_of_chaos = true, -- This is buggy with tempest doubles for some reason
		}

		-- Check if we already fixed ability layout for this clone, no need to do it every time
		if not self.already_fixed_ability_layout then
			-- Created clone does not have the same abilities as the original hero. Fixing...
			-- Remove all abilities first
			for abilitySlot = 0, self:GetAbilityCount() - 1 do
				local ab = self:GetAbilityByIndex(abilitySlot)
				if ab then
					self:RemoveAbility(ab:GetAbilityName())
					self:RemoveAbilityFromIndex(abilitySlot)
				end
			end
			-- Add all hero abilities to the clone except forbidden ones, fix their lvls and toggle states
			for abilitySlot = 0, source:GetAbilityCount() - 1 do
				local heroAbility = source:GetAbilityByIndex(abilitySlot)
				if heroAbility then
					local abilityName = heroAbility:GetAbilityName()
					if not forbidden_on_clones[abilityName] then
						local addedAbility = self:AddAbility(abilityName)
						local abilityLevel = heroAbility:GetLevel()
						if abilityLevel > 0 then
							if addedAbility then
								addedAbility:SetLevel(abilityLevel)
								-- Make sure that they are in a same toggled state
								if heroAbility:GetToggleState() ~= addedAbility:GetToggleState() and addedAbility:IsValidToggleAbilityForIllusions() then
									addedAbility:ToggleAbility()
								end
							end
						end
					end
				end
			end
			self.already_fixed_ability_layout = true
		else
			-- Fix ability lvls and toggle states frequently (every 0.1s)
			for abilitySlot = 0, self:GetAbilityCount() - 1 do
				local cloneAbility = self:GetAbilityByIndex(abilitySlot)
				if cloneAbility then
					local abilityName = cloneAbility:GetAbilityName()
					local abilityLevel = cloneAbility:GetLevel()
					local sourceAbility = source:FindAbilityByName(abilityName)
					if sourceAbility then
						local sourceAbilityLevel = sourceAbility:GetLevel()
						if sourceAbilityLevel ~= abilityLevel then
							cloneAbility:SetLevel(sourceAbilityLevel)
						end
						-- Make sure that they are in a same toggled state
						if sourceAbility:GetToggleState() ~= cloneAbility:GetToggleState() and cloneAbility:IsValidToggleAbilityForIllusions() then
							cloneAbility:ToggleAbility()
						end
					end
				end
			end
		end

		-- Set the skill points to 0
		self:SetAbilityPoints(0)
		-- Preventing dropping and selling items in inventory
		self:SetHasInventory(false)
		self:SetCanSellItems(false)
	end

	function CDOTA_BaseNPC:HasAbilityWithFlag(flag)
		for i = 0, self:GetAbilityCount() - 1 do
			local ability = self:GetAbilityByIndex(i)
			if ability then
				if ability:HasAbilityFlag(flag) then
					return true
				end
			end
		end
		return false
	end

	function CDOTA_BaseNPC:HasUnitFlag(flag)
		if flag == "male" then
			if self:HasAbilityFlag("Bearded") or self:HasAbilityFlag("NicePecs") or self:HasAbilityFlag("Potbelly") or (self:HasAbilityFlag("Parent") and not self:HasAbilityFlag("Female")) then
				return true
			end
		end
		if flag == "female" then
			if self:HasUnitFlag("Female") then
				return true
			end
		end
		local name = self:GetUnitName()
		local unit_data = GetUnitKeyValuesByName(name)
		if unit_data then
			if unit_data.Adjectives then
				if unit_data.Adjectives[flag] then
					return tonumber(unit_data.Adjectives[flag]) ~= 0
				end
			end
		end
		if self:IsHero() then
			local base_hero_data = GetUnitKeyValuesByName("npc_dota_hero_base")
			if base_hero_data then
				if base_hero_data.Adjectives then
					if base_hero_data.Adjectives[flag] then
						if tonumber(base_hero_data.Adjectives[flag]) ~= 0 then
							return true
						end
					end
				end
			end
		end
		return GameRules.perks[flag][name] ~= nil
	end

	function CDOTA_BaseNPC:IsSleeping()
		return self:HasModifier("modifier_bane_nightmare") or self:HasModifier("modifier_elder_titan_echo_stomp") or self:HasModifier("modifier_sleep_cloud_effect") or self:HasModifier("modifier_naga_siren_song_of_the_siren")
	end

	function CDOTA_BaseNPC:FindItemByName(item_name)
		for i = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
			local item = self:GetItemInSlot(i)
			if item and item:GetAbilityName() == item_name then
				return item
			end
		end
		return nil
	end

	function CDOTA_BaseNPC:RemoveItemByName(item_name)
		for i = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
			local item = self:GetItemInSlot(i)
			if item and item:GetAbilityName() == item_name then
				self:RemoveItem(item)
				return
			end
		end
    end

	function CDOTA_BaseNPC:FindItemByNameEverywhere(item_name)
		for i = DOTA_ITEM_SLOT_1, DOTA_STASH_SLOT_6 do
			local item = self:GetItemInSlot(i)
			if item and item:GetAbilityName() == item_name then
				return i, item
			end
		end
		local tp_scroll = self:GetItemInSlot(DOTA_ITEM_TP_SCROLL)
		if tp_scroll then
			if tp_scroll:GetAbilityName() == item_name then
				return DOTA_ITEM_TP_SCROLL, tp_scroll
			end
		end
		local neutral_item_1 = self:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
		if neutral_item_1 then
			if neutral_item_1:GetAbilityName() == item_name then
				return DOTA_ITEM_NEUTRAL_ACTIVE_SLOT, neutral_item_1
			end
		end
		local neutral_item_2 = self:GetItemInSlot(DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)
		if neutral_item_2 then
			if neutral_item_2:GetAbilityName() == item_name then
				return DOTA_ITEM_NEUTRAL_PASSIVE_SLOT, neutral_item_2
			end
		end
		return nil, nil
	end

	function CDOTA_BaseNPC:PopupNumbers(target, pfx, color, lifetime, number, presymbol, postsymbol)
		local armor = target:GetPhysicalArmorValue(false)
		local damageReduction = ((0.02 * armor) / (1 + 0.02 * armor))
		number = number - (number * damageReduction)
		number = number * self:GetSpellAmplification(false)

		number = math.floor(number)
		local pfxPath = string.format("particles/msg_fx/msg_%s.vpcf", pfx)
		local pidx
		if pfx == "gold" or pfx == "lumber" then
			pidx = ParticleManager:CreateParticleForTeam(pfxPath, PATTACH_CUSTOMORIGIN, target, target:GetTeamNumber())
		else
			pidx = ParticleManager:CreateParticle(pfxPath, PATTACH_CUSTOMORIGIN, target)
		end

		local digits = 0
		if number ~= nil then
			digits = #tostring(number)
		end
		if presymbol ~= nil then
			digits = digits + 1
		end
		if postsymbol ~= nil then
			digits = digits + 1
		end

		ParticleManager:SetParticleControl(pidx, 0, target:GetAbsOrigin())
		ParticleManager:SetParticleControl(pidx, 1, Vector(tonumber(presymbol), tonumber(number), tonumber(postsymbol)))
		ParticleManager:SetParticleControl(pidx, 2, Vector(lifetime, digits, 0))
		ParticleManager:SetParticleControl(pidx, 3, color)
	end

	function CDOTA_BaseNPC:HasTalent(name)
		local talent_ability = self:FindAbilityByName(name)
		if not talent_ability then
			return false
		end
		return talent_ability:GetLevel() > 0
	end

	function CDOTA_BaseNPC:FindTalentValue(talentName, key)
		if self:HasTalent(talentName) then
			local value_name = key or "value"
			return self:FindAbilityByName(talentName):GetSpecialValueFor(value_name)
		end
		return 0
	end

	function CDOTA_BaseNPC:IsTransformedCustom()
		local transformations = {
			"modifier_abaddon_borrowed_time",                 -- transformation modifier and an ultimate
			"modifier_alchemist_chemical_rage",               -- transformation modifier and an ultimate
			"modifier_brewmaster_primal_split_duration",
			"modifier_bex_howling_mass",
			"modifier_dark_willow_shadow_realm_buff",
			"modifier_dragon_knight_dragon_form",             -- transformation modifier and an ultimate,
			"modifier_earthspirit_petrify",
			"modifier_keeper_of_the_light_spirit_form",       -- transformation modifier and an ultimate
			"modifier_lone_druid_true_form",                  -- transformation modifier and an ultimate
			"modifier_lycan_shapeshift",                      -- transformation modifier and an ultimate
			"modifier_lycan_shapeshift_speed",                -- transformation modifier and an ultimate
			"modifier_lycan_wolf_bite_attack_range",
			"modifier_monkey_king_transform",
			"modifier_monkey_king_transfiguration_hidden",
			"modifier_morphling_replicate_manager",
			"modifier_morphling_replicate_timer",
			"modifier_muerta_pierce_the_veil_buff",
			"modifier_night_stalker_darkness",                -- Nightstalker Dark Ascension (transformation modifier and an ultimate)
			"modifier_nyx_assassin_burrow",
			"modifier_pangolier_gyroshell",                   -- transformation modifier and an ultimate
			"modifier_pangolier_rollup",
			"modifier_phoenix_sun",
			"modifier_shadow_shaman_fowl_play_damage_reduction",
			"modifier_skeleton_king_reincarnation_scepter_active", -- Wraith King Wraith Form
			"modifier_sven_gods_strength",                    -- transformation modifier and an ultimate
			"modifier_terrorblade_metamorphosis",             -- transformation modifier
			"modifier_terrorblade_metamorphosis_transform_aura_applier",  -- transformation modifier
			"modifier_treant_super_bloom",
			"modifier_troll_warlord_battle_trance",           -- transformation modifier and an ultimate
			"modifier_undying_bite_zombie",
			"modifier_undying_flesh_golem",                   -- transformation modifier and an ultimate
			"modifier_undying_flesh_golem_plague_aura",       -- transformation modifier and an ultimate
			"modifier_ursa_enrage",                           -- transformation modifier and an ultimate
			"modifier_vengefulspirit_hybrid_special",
			"modifier_metamorphic_mandible_active",           -- neutral item
			--"modifier_batrider_firefly",
			--"modifier_death_prophet_exorcism",
			--"modifier_sand_king_epicenter",
			--"modifier_winter_wyvern_arctic_burn_flight",
			-- custom:
			"metamorphosis_mod",
			"modifier_demonic",
			"modifier_giant_form_oaa",
			"modifier_siege_mode",
			"modifier_swain_demonic_ascension_buff",
			"night_wolf_mod",
			"spectral_form_mod",
		}

		for _, v in pairs(transformations) do
			if self:HasModifier(v) then
				return true
			end
		end

		if self:IsHexed() then
			return true
		end

		return false
	end

	function CDOTA_BaseNPC:IsStrongIllusionCustom()
		local strong_illus = {
			"modifier_vengefulspirit_hybrid_special",
			"modifier_chaos_knight_phantasmagoria",
			"modifier_grimstroke_scepter_buff",
			"modifier_item_riftshadow_prism_illusion",
		}
		for _, v in pairs(strong_illus) do
			if self:HasModifier(v) then
				return true
			end
		end
		return self:IsStrongIllusion()
	end

	function CDOTA_BaseNPC:IsRoshanCustom()
		return self:GetUnitName() == "npc_imba_roshan" or self:GetUnitName() == "npc_dota_roshan" or self:GetUnitLabel() == "npc_diretide_roshan"
	end

	function CDOTA_BaseNPC:GetNetworthCustom()
		if not self:IsHero() then
			return 0
		end

		local playerID = self:GetPlayerOwnerID()
		local networth = 0

		-- Gold on the hero itself
		networth = PlayerResource:GetGold(playerID)

		-- Iterate over item slots adding up its gold cost
		-- Normal slots and backpack slots
		for i = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
			local item = self:GetItemInSlot(i)
			if item then
				local purchaser = item:GetPurchaser()
				-- Don't do it for items that don't belong to the hero
				-- items without purchaser are counted as hero's items
				if not purchaser or purchaser == self then
					networth = networth + item:GetCost()
				end
			end
		end
		-- Stash slots
		for i = DOTA_STASH_SLOT_1, DOTA_STASH_SLOT_6 do
			local item = self:GetItemInSlot(i)
			if item then
				local purchaser = item:GetPurchaser()
				-- Don't do it for items that don't belong to the hero
				-- items without purchaser are counted as hero's items
				if not purchaser or purchaser == self then
					networth = networth + item:GetCost()
				end
			end
		end

		if OptionManager:GetOption('neutralItems') ~= 0 then
			local neutral_item = self:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
			if neutral_item then
				networth = networth + neutral_item:GetCost()
			end
		end

		if OptionManager:GetOption('consumeItems') == 1 then
			local consumed_items = {
				"modifier_item_assault_lod_consumed",
				"modifier_item_butterfly_lod_consumed",
				"modifier_item_desolator_lod_consumed",
				"modifier_item_greater_crit_lod_consumed",
				"modifier_item_heart_lod_consumed",
				"modifier_item_octarine_core_lod_consumed",
				"modifier_item_skadi_lod_consumed",
			}

			for _, v in pairs(consumed_items) do
				if self:HasModifier(v) then
					local item_name = string.sub(v, 10, -14)
					networth = networth + GetItemCost(item_name)
				end
			end
		end

		if GameRules:NumDroppedItems() ~= 0 then
			local invalid_items = {
				item_aegis = 1,
				item_cheese = 1,
				item_gem = 1,
				item_horn_of_battle = 1,
				item_horn_of_battle_greater = 1,
				item_madstone_bundle = 1,
				item_rapier = 1,
				item_refresher_shard = 1,
				item_roshans_banner = 1,
				item_royale_with_cheese = 1,
			}
			for i = 0, GameRules:NumDroppedItems() - 1 do
				local item_on_the_ground = GameRules:GetDroppedItem(i)
				if item_on_the_ground then
					local item = item_on_the_ground:GetContainedItem()
					if item then
						local name = item:GetName()
						if not invalid_items[name] then
							local purchaser = item:GetPurchaser()
							if purchaser and purchaser == self then
								networth = networth + item:GetCost()
							end
						end
					end
				end
			end
		end

		-- TODO: Items on Spirit Bear and Couriers

		return math.max(networth, PlayerResource:GetNetWorth(playerID))
	end
end

if C_DOTA_BaseNPC then
	function C_DOTA_BaseNPC:IsSpiritBearCustom()
		return string.find(self:GetUnitName(), "npc_dota_lone_druid_bear")
	end

	function C_DOTA_BaseNPC:HasShardCustom()
		return self:HasModifier("modifier_item_aghanims_shard")
	end

	function C_DOTA_BaseNPC:IsLeashedCustom()
		local normal_leashes = {
			--"modifier_furion_sprout_tether",                            -- not in the game anymore
			--"modifier_enigma_black_hole_pull",                          -- primarily a stun
			--"modifier_faceless_void_chronosphere_freeze",               -- primarily a stun
			"modifier_grimstroke_soul_chain",
			--"modifier_legion_commander_duel",                           -- primarily a taunt
			"modifier_puck_coiled",
			"modifier_slark_pounce_leash",
			"modifier_tidehunter_dead_in_the_water",
			-- custom:
			"modifier_bubble_witch_cavitation_debuff",
		}

		-- Check for Leash immunities first
		-- if self:HasModifier("") then
			-- return false
		-- end

		-- Debuff Immunity interactions
		if self:IsDebuffImmune() then
			-- Grimstroke Soulbind always pierces debuff immunity
			if self:HasModifier("modifier_grimstroke_soul_chain") then
				return true
			end

			-- FindModifierByName is not available on the client so can't check for other stuff

			return false
		end

		for _, v in pairs(normal_leashes) do
			if self:HasModifier(v) then
				return true
			end
		end

		return false
	end

	function C_DOTA_BaseNPC:HasTalent(name)
		local talent_ability = self:FindAbilityByName(name)
		if not talent_ability then
			return false
		end
		return talent_ability:GetLevel() > 0
	end

	function C_DOTA_BaseNPC:FindTalentValue(talentName, key)
		if self:HasTalent(talentName) then
			local value_name = key or "value"
			return self:FindAbilityByName(talentName):GetSpecialValueFor(value_name)
		end
		return 0
	end

	function C_DOTA_BaseNPC:IsTransformedCustom()
		local transformations = {
			"modifier_abaddon_borrowed_time",                 -- transformation modifier and an ultimate
			"modifier_alchemist_chemical_rage",               -- transformation modifier and an ultimate
			"modifier_brewmaster_primal_split_duration",
			"modifier_bex_howling_mass",
			"modifier_dark_willow_shadow_realm_buff",
			"modifier_dragon_knight_dragon_form",             -- transformation modifier and an ultimate,
			"modifier_earthspirit_petrify",
			"modifier_keeper_of_the_light_spirit_form",       -- transformation modifier and an ultimate
			"modifier_lone_druid_true_form",                  -- transformation modifier and an ultimate
			"modifier_lycan_shapeshift",                      -- transformation modifier and an ultimate
			"modifier_lycan_shapeshift_speed",                -- transformation modifier and an ultimate
			"modifier_lycan_wolf_bite_attack_range",
			"modifier_monkey_king_transform",
			"modifier_monkey_king_transfiguration_hidden",
			"modifier_morphling_replicate_manager",
			"modifier_morphling_replicate_timer",
			"modifier_muerta_pierce_the_veil_buff",
			"modifier_night_stalker_darkness",                -- Nightstalker Dark Ascension (transformation modifier and an ultimate)
			"modifier_nyx_assassin_burrow",
			"modifier_pangolier_gyroshell",                   -- transformation modifier and an ultimate
			"modifier_pangolier_rollup",
			"modifier_phoenix_sun",
			"modifier_shadow_shaman_fowl_play_damage_reduction",
			"modifier_skeleton_king_reincarnation_scepter_active", -- Wraith King Wraith Form
			"modifier_sven_gods_strength",                    -- transformation modifier and an ultimate
			"modifier_terrorblade_metamorphosis",             -- transformation modifier
			"modifier_terrorblade_metamorphosis_transform_aura_applier",  -- transformation modifier
			"modifier_treant_super_bloom",
			"modifier_troll_warlord_battle_trance",           -- transformation modifier and an ultimate
			"modifier_undying_bite_zombie",
			"modifier_undying_flesh_golem",                   -- transformation modifier and an ultimate
			"modifier_undying_flesh_golem_plague_aura",       -- transformation modifier and an ultimate
			"modifier_ursa_enrage",                           -- transformation modifier and an ultimate
			"modifier_vengefulspirit_hybrid_special",
			"modifier_metamorphic_mandible_active",           -- neutral item
			--"modifier_batrider_firefly",
			--"modifier_death_prophet_exorcism",
			--"modifier_sand_king_epicenter",
			--"modifier_winter_wyvern_arctic_burn_flight",
			-- custom:
			"metamorphosis_mod",
			"modifier_demonic",
			"modifier_giant_form_oaa",
			"modifier_siege_mode",
			"modifier_swain_demonic_ascension_buff",
			"night_wolf_mod",
			"spectral_form_mod",
		}

		for _, v in pairs(transformations) do
			if self:HasModifier(v) then
				return true
			end
		end

		if self:IsHexed() then
			return true
		end

		return false
	end

	function C_DOTA_BaseNPC:IsStrongIllusionCustom()
		local strong_illus = {
			"modifier_vengefulspirit_hybrid_special",
			"modifier_chaos_knight_phantasmagoria",
			"modifier_grimstroke_scepter_buff",
			"modifier_item_riftshadow_prism_illusion",
		}
		for _, v in pairs(strong_illus) do
			if self:HasModifier(v) then
				return true
			end
		end
		return self:IsStrongIllusion()
	end

	function C_DOTA_BaseNPC:IsRoshanCustom()
		return self:GetUnitName() == "npc_imba_roshan" or self:GetUnitName() == "npc_dota_roshan" or self:GetUnitLabel() == "npc_diretide_roshan"
	end
end
