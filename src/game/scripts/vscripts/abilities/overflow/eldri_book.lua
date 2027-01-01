if book_eldri_modifier == nil then
	book_eldri_modifier = class({})
end

function book_eldri_modifier:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_SPENT_MANA,
		--MODIFIER_PROPERTY_OVERRIDE_ATTACK_MAGICAL,
	}
end

function book_eldri_modifier:GetAttributes()
	return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT
end

function book_eldri_modifier:OnCreated( kv )
	if IsServer() then
		self:SetStackCount(kv.stacks)
	end
end

function book_eldri_modifier:OnRefresh( kv )
	if IsServer() then
		local stacks = self:GetStackCount() + kv.stacks
		self:SetStackCount(stacks)
	end
end

if IsServer() then
	function book_eldri_modifier:OnSpentMana(event)
		local cast_ability = event.ability
		local caster = event.unit
		local spent_mana = event.cost
		local parent = self:GetParent()
		if caster == parent then
			-- 5% x stacks x spent mana
			local dmg_and_mana_refund = spent_mana*self:GetStackCount()*0.05
			-- Grant mana before the damage
			parent:GiveMana(dmg_and_mana_refund)
			--Apply damage
			local damage = {
				attacker = parent,
				damage = dmg_and_mana_refund,
				damage_type = DAMAGE_TYPE_MAGICAL,
				ability = cast_ability,
				victim = parent,
			}
			ApplyDamage( damage )
		end
	end
end

--function book_eldri_modifier:GetOverrideAttackMagical()
	--return 1
--end

function book_eldri_modifier:GetTexture()
	return "elder_god"
end
function book_eldri_modifier:IsHidden()
	return false
end
