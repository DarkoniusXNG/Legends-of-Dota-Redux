-- modifier on the target (scepter permanent stacks)

if spell_lab_symbiotic_bonus == nil then
	spell_lab_symbiotic_bonus = class({})
end

function spell_lab_symbiotic_bonus:IsHidden()
	return false
end

function spell_lab_symbiotic_bonus:IsDebuff()
	return false
end

function spell_lab_symbiotic_bonus:IsPurgable()
	return false
end

function spell_lab_symbiotic_bonus:RemoveOnDeath()
	return false
end

function spell_lab_symbiotic_bonus:OnCreated( kv )
	if IsServer() then
		if kv.stacks ~= nil then
			self:SetStackCount(kv.stacks)
		else
			self:SetStackCount(1)
		end
	end
end

function spell_lab_symbiotic_bonus:OnRefresh( kv )
	if IsServer() then
		if kv.stacks ~= nil then
			local stacks = self:GetStackCount() + kv.stacks
			self:SetStackCount(stacks)
		end
	end
end

function spell_lab_symbiotic_bonus:GetAttributes()
	return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT
end

function spell_lab_symbiotic_bonus:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
	}
end

function spell_lab_symbiotic_bonus:GetModifierBonusStats_Strength()
	return self:GetStackCount()
end

function spell_lab_symbiotic_bonus:GetModifierBonusStats_Agility()
	return self:GetStackCount()
end

function spell_lab_symbiotic_bonus:GetModifierBonusStats_Intellect()
	return self:GetStackCount()
end
