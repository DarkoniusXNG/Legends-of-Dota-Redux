--------------------------------------------------------------------------------------------------------
--      Hero: Monkey King
--      Perk: Monkey King has True Strike and while transformed he and his illusions do more damage with attacks, abilities and items. Monkey King illusions also have True Strike while Monkey King is alive.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_monkey_king_perk = modifier_npc_dota_hero_monkey_king_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_monkey_king_perk:IsPassive()
    return true
end

function modifier_npc_dota_hero_monkey_king_perk:IsHidden()
    return false
end

function modifier_npc_dota_hero_monkey_king_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_monkey_king_perk:RemoveOnDeath()
    return false
end

function modifier_npc_dota_hero_monkey_king_perk:GetTexture()
	return "custom/npc_dota_hero_monkey_king_perk"
end

function modifier_npc_dota_hero_monkey_king_perk:CheckState()
    return {
        [MODIFIER_STATE_CANNOT_MISS] = true,
    }
end

function modifier_npc_dota_hero_monkey_king_perk:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
    }
end

function modifier_npc_dota_hero_monkey_king_perk:GetModifierTotalDamageOutgoing_Percentage()
    local parent = self:GetParent()
    if parent:IsTransformedCustom() then
        return 25
    end
    return 0
end

function modifier_npc_dota_hero_monkey_king_perk:IsAura()
    return true
end

function modifier_npc_dota_hero_monkey_king_perk:GetModifierAura()
    return "modifier_monkey_king_perk_illusion"
end

function modifier_npc_dota_hero_monkey_king_perk:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_npc_dota_hero_monkey_king_perk:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO
end

function modifier_npc_dota_hero_monkey_king_perk:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD
end

function modifier_npc_dota_hero_monkey_king_perk:GetAuraRadius()
    return FIND_UNITS_EVERYWHERE
end

function modifier_npc_dota_hero_monkey_king_perk:GetAuraEntityReject(hEntity)
    local caster = self:GetParent()
    if hEntity.GetPlayerOwnerID then
        -- Dont provide the aura effect to allies that you can't control
        if hEntity:GetPlayerOwnerID() ~= caster:GetPlayerOwnerID() then
            return true
        end
        -- Aura affects Monkey King illusions and Monkey King soldiers only
        if not hEntity:IsIllusion() and not hEntity:IsMonkeyKingCloneCustom() then
            return true
        end
    end

    return false
end

--------------------------------------------------------------------------------------------------------
LinkLuaModifier("modifier_monkey_king_perk_illusion", "abilities/hero_perks/npc_dota_hero_monkey_king_perk.lua", LUA_MODIFIER_MOTION_NONE)

modifier_monkey_king_perk_illusion = modifier_monkey_king_perk_illusion or class({})

function modifier_monkey_king_perk_illusion:IsHidden()
    return true
end

function modifier_monkey_king_perk_illusion:IsDebuff()
    return false
end

function modifier_monkey_king_perk_illusion:IsPurgable()
    return false
end

function modifier_monkey_king_perk_illusion:RemoveOnDeath()
    return true
end

function modifier_monkey_king_perk_illusion:CheckState()
    return {
        [MODIFIER_STATE_CANNOT_MISS] = true,
    }
end

function modifier_monkey_king_perk_illusion:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		--MODIFIER_PROPERTY_STRONG_ILLUSION, -- too strong
    }
end

function modifier_monkey_king_perk_illusion:GetModifierTotalDamageOutgoing_Percentage()
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if parent:IsTransformedCustom() or caster:IsTransformedCustom() then
        return 25
    end
    return 0
end

-- function modifier_monkey_king_perk_illusion:GetModifierStrongIllusion()
--     return 1
-- end
