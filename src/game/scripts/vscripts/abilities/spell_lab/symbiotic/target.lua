-- modifier on the target (host)

if spell_lab_symbiotic_target == nil then
	spell_lab_symbiotic_target = class({})
end

function spell_lab_symbiotic_target:IsHidden()
	return false
end

function spell_lab_symbiotic_target:IsDebuff()
	return false
end

function spell_lab_symbiotic_target:IsPurgable()
	return false
end

function spell_lab_symbiotic_target:RemoveOnDeath()
	return true
end

function spell_lab_symbiotic_target:OnCreated( kv )
	if IsServer() then
		self.nFXIndex = ParticleManager:CreateParticle("particles/spell_lab/symbiotic_overhead.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent() )
		self:AddParticle( self.nFXIndex, false, false, -1, false, true )
	end
end

function spell_lab_symbiotic_target:InitSymbiot (hModifier)
	if IsServer() then
		self.symbiot = hModifier
		self.maxdistance = hModifier:GetAbility():GetSpecialValueFor("range_scepter")
	end
end

function spell_lab_symbiotic_target:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

if IsServer() then
	function spell_lab_symbiotic_target:OnDeath (kv)
		local dead = kv.unit
		local killer = kv.attacker
		local parent = self:GetParent()
		local caster = self:GetCaster()
		if dead == parent then
			if self.symbiot then
				self.symbiot:Terminate(killer)
			end
			return
		else
			if not parent:IsRealHero() then return end
			if not caster:HasScepter() then return end
			if dead:GetTeam() == parent:GetTeam() then return end
			if dead:IsRealHero() then
				local dist = (parent:GetAbsOrigin() - dead:GetAbsOrigin()):Length2D() --CalcDistanceBetweenEntityOBB(dead, parent)
				if dist <= self.maxdistance or parent == killer or caster == killer then
					local amount = self:GetAbility():GetSpecialValueFor("stat_scepter")
					SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, parent, amount, nil)
					parent:AddNewModifier(caster, self:GetAbility(), "spell_lab_symbiotic_bonus", {stacks=amount}) -- Arcane Feast
				end
			end
		end
	end
end

function spell_lab_symbiotic_target:GetAttributes()
	return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_PERMANENT
end
function spell_lab_symbiotic_target:Show (time)
	if self:GetParent():IsInvisible() then
		self:GetParent():AddNewModifier(self:GetCaster(),self:GetAbility(),"modifier_item_dustofappearance",{duration = time})
	end
end

function spell_lab_symbiotic_target:AllowIllusionDuplicate()
	return false
end

function spell_lab_symbiotic_target:GetModifierMPRegenAmplify_Percentage()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("mana_regen")
	end
end

function spell_lab_symbiotic_target:GetModifierPhysicalArmorBonus()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("physical_armor")
	end
end
function spell_lab_symbiotic_target:GetModifierMagicalResistanceBonus()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("magic_armor")
	end
end
