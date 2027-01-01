--------------------------------------------------------------------------------------------------------
--		Hero: Dark Seer
--		Perk: Abilities cast on allies by Dark Seer will be recast on Dark Seer himself and self-casted abilities will be recast on the nearest ally.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_dark_seer_perk = modifier_npc_dota_hero_dark_seer_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_dark_seer_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_dark_seer_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_dark_seer_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_dark_seer_perk:RemoveOnDeath()
    return false
end

function modifier_npc_dota_hero_dark_seer_perk:GetTexture()
	return "custom/npc_dota_hero_dark_seer_perk"
end

function modifier_npc_dota_hero_dark_seer_perk:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
	}
end

if IsServer() then
	function modifier_npc_dota_hero_dark_seer_perk:OnAbilityFullyCast(event)
		local parent = self:GetParent()
		local ability = event.ability
		local caster = event.unit
		local target = event.target

		-- Check if ability exists
		if not ability or ability:IsNull() then
			return
		end

		-- Check if cast ability has a target
		if not target or target:IsNull() then
			return
		end

		-- Check if cast ability has a caster
		if not caster or caster:IsNull() then
			return
		end

		-- Check if caster has this modifier
		if caster ~= parent then
			return
		end

		-- Check if cast ability affects allies
		if target:GetTeamNumber() ~= caster:GetTeamNumber() then
			return
		end

		local ability_black_list = {
			centaur_mount = 1,
			centaur_work_horse = 1,
			clinkz_death_pact = 1,
			imba_tiny_tree_grab = 1,                            -- DOTA_UNIT_TARGET_TREE, DOTA_UNIT_TARGET_CUSTOM
			imba_ursa_territorial_hunter = 1,                   -- DOTA_UNIT_TARGET_TREE
			keeper_of_the_light_recall = 1,						-- DOTA_UNIT_TARGET_CUSTOM
			lich_death_charge = 1,
			life_stealer_infest = 1,							-- DOTA_UNIT_TARGET_CUSTOM
			lina_banana = 1,                                    -- DOTA_UNIT_TARGET_TREE
			lina_banana_redux = 1,                              -- DOTA_UNIT_TARGET_TREE
			lina_coconut = 1,                                   -- DOTA_UNIT_TARGET_TREE
			lina_coconut_redux = 1,                             -- DOTA_UNIT_TARGET_TREE
			lina_grapefruit = 1,                                -- DOTA_UNIT_TARGET_TREE
			lina_grapefruit_redux = 1,                          -- DOTA_UNIT_TARGET_TREE
			marci_companion_run = 1,                            -- doesnt work
			snapfire_gobble_up = 1,								-- DOTA_UNIT_TARGET_CUSTOM
			spell_lab_symbiotic = 1,                            -- self grief
			tiny_tree_grab = 1,									-- DOTA_UNIT_TARGET_TREE
			treant_eyes_in_the_forest = 1,						-- DOTA_UNIT_TARGET_TREE
		}

		if ability_black_list[ability:GetAbilityName()] then
			return
		end

		if target == caster then
			local allies = FindUnitsInRadius(
				caster:GetTeamNumber(),
				caster:GetAbsOrigin(),
				nil,
				ability:GetCastRange(target:GetAbsOrigin(), target) + caster:GetCastRangeBonus(),
				DOTA_UNIT_TARGET_TEAM_FRIENDLY,
				DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
				DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD,
				FIND_ANY_ORDER,
				false
			)
			-- Find random ally
			for _, ally in pairs(allies) do
				if ally and not ally:IsNull() then
					if ally ~= caster and UnitFilter(ally, ability:GetAbilityTargetTeam(), ability:GetAbilityTargetType(), ability:GetAbilityTargetFlags(), caster:GetTeamNumber()) == UF_SUCCESS then
						-- Recast the ability on the target
						caster:SetCursorCastTarget(ally)
						ability:OnSpellStart()
						break
					end
				end
			end
		else
			-- Recast the ability on the caster
			caster:SetCursorCastTarget(caster)
			ability:OnSpellStart()
		end
	end
end
