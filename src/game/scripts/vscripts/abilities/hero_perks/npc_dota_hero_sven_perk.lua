--------------------------------------------------------------------------------------------------------
--		Hero: Sven
--		Perk: Sven deals more damage to Stunned enemies.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_sven_perk = modifier_npc_dota_hero_sven_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_sven_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_sven_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_sven_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_sven_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_sven_perk:GetTexture()
	return "custom/npc_dota_hero_sven_perk"
end

function modifier_npc_dota_hero_sven_perk:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
    }
end

function modifier_npc_dota_hero_sven_perk:GetModifierTotalDamageOutgoing_Percentage(keys)
    local target = keys.target
	if not target or target:IsNull() then
		return 0
	end
	if not target:IsBaseNPC() then
		return 0
	end
	if target:HasModifier("modifier_stunned") or target:IsStunned() then
        return 20
    end
	return 0
end
