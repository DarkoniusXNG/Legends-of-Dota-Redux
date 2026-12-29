--------------------------------------------------------------------------------------------------------
--		Hero: Invoker
--		Perk: STR for each level put in an Ice ability + AGI for each level put in a Lightning ability + INT for each level put in a Fire ability.
--            Spell Amp, CDR and Spell Lifesteal for each level put in an Elemental ability.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_invoker_perk = modifier_npc_dota_hero_invoker_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_invoker_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_invoker_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_invoker_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_invoker_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_invoker_perk:GetTexture()
	return "custom/npc_dota_hero_invoker_perk"
end

function modifier_npc_dota_hero_invoker_perk:OnCreated()
	self.str_per_lvl = 3
	self.agi_per_lvl = 3
	self.int_per_lvl = 3
	self.spell_amp_per_lvl = 1
	self.cdr_per_lvl = 1
	self.spell_lifesteal_per_lvl = 1
	self.total_str = 0
	self.total_agi = 0
	self.total_int = 0
	self.total_spell_amp = 0
	self.total_cdr = 0
	self.total_spell_lifesteal = 0
	self.spell_lifesteal_penalty_against_creeps = 80
	if IsServer() then
		self:StartIntervalThink(0.1)
		-- Needs transmitters
		self:SetHasCustomTransmitterData(true)
	end
end

function modifier_npc_dota_hero_invoker_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local total_str = 0
		local total_agi = 0
		local total_int = 0
		local total_spell_amp = 0
		local total_cdr = 0
		local total_spell_lifesteal = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill then
				local lvl = skill:GetLevel()
				if skill:HasAbilityFlag("air") or skill:HasAbilityFlag("earth") or skill:HasAbilityFlag("fire") or skill:HasAbilityFlag("ice") or skill:HasAbilityFlag("lightning") or skill:HasAbilityFlag("water") then
					total_spell_amp = total_spell_amp + lvl * self.spell_amp_per_lvl
					total_cdr = total_cdr + lvl * self.cdr_per_lvl
					total_spell_lifesteal = total_spell_lifesteal + lvl * self.spell_lifesteal_per_lvl
				end
				if skill:HasAbilityFlag("fire") then
					total_int = total_int + lvl * self.int_per_lvl
				end
				if skill:HasAbilityFlag("ice") then
					total_str = total_str + lvl * self.str_per_lvl
				end
				if skill:HasAbilityFlag("lightning") then
					total_agi = total_agi + lvl * self.agi_per_lvl
				end
			end
		end
		self.total_str = total_str
		self.total_agi = total_agi
		self.total_int = total_int
		self.total_spell_amp = total_spell_amp
		self.total_cdr = total_cdr
		self.total_spell_lifesteal = total_spell_lifesteal
		-- Needs transmitters
		self:SendBuffRefreshToClients()
	end
end

-- server-only function that is called whenever SetHasCustomTransmitterData(true) or SendBuffRefreshToClients() is called
function modifier_npc_dota_hero_invoker_perk:AddCustomTransmitterData()
	return {
		total_str = self.total_str,
		total_agi = self.total_agi,
		total_int = self.total_int,
		total_spell_amp = self.total_spell_amp,
		total_cdr = self.total_cdr,
	}
end

-- client-only function that is called with the table returned by AddCustomTransmitterData()
function modifier_npc_dota_hero_invoker_perk:HandleCustomTransmitterData(data)
	self.total_str = data.total_str
	self.total_agi = data.total_agi
	self.total_int = data.total_int
	self.total_spell_amp = data.total_spell_amp
	self.total_cdr = data.total_cdr
end

function modifier_npc_dota_hero_invoker_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
	}
end

function modifier_npc_dota_hero_invoker_perk:GetModifierBonusStats_Strength()
	return self.total_str
end

function modifier_npc_dota_hero_invoker_perk:GetModifierBonusStats_Agility()
	return self.total_agi
end

function modifier_npc_dota_hero_invoker_perk:GetModifierBonusStats_Intellect()
	return self.total_int
end

function modifier_npc_dota_hero_invoker_perk:GetModifierSpellAmplify_Percentage()
	return self.total_spell_amp
end

function modifier_npc_dota_hero_invoker_perk:GetModifierPercentageCooldown()
	return self.total_cdr
end

if IsServer() then
	function modifier_npc_dota_hero_invoker_perk:OnTakeDamage(event)
		local parent = self:GetParent()
		local attacker = event.attacker
		local damaged_unit = event.unit
		local damage = event.damage
		local inflictor = event.inflictor
		local dmg_category = event.damage_category

		-- Check if attacker exists
		if not attacker or attacker:IsNull() then
			return
		end

		-- Check if attacker has this modifier
		if attacker ~= parent then
			return
		end

		-- Check if damaged entity exists
		if not damaged_unit or damaged_unit:IsNull() then
			return
		end

		-- Ignore self damage
		if damaged_unit == attacker then
			return
		end

		-- Check if entity is an item, rune or something weird
		if damaged_unit.GetUnitName == nil then
			return
		end

		-- Buildings and wards can't spell lifesteal -> they cant get this modifier anyway
		--if attacker:IsTower() or attacker:IsBarracks() or attacker:IsBuilding() or attacker:IsOther() then
			--return
		--end

		-- Spell lifesteal should not work against buildings, wards and invulnerable units.
		if damaged_unit:IsTower() or damaged_unit:IsBarracks() or damaged_unit:IsBuilding() or damaged_unit:IsOther() or damaged_unit:IsInvulnerable() then
			return
		end

		-- Spell lifesteal should not work while dead
		if not attacker:IsAlive() then
			return
		end

		-- Check damage if 0 or negative
		if damage <= 0 then
			return
		end

		local spell_lifesteal_bool = false
		if dmg_category == DOTA_DAMAGE_CATEGORY_ATTACK then
			if event.damage_type ~= DAMAGE_TYPE_PHYSICAL and inflictor and not inflictor:IsNull() then
				-- Magical attacks with inflictor; TODO: Magical attacks without inflictor
				spell_lifesteal_bool = true
			end
		elseif dmg_category == DOTA_DAMAGE_CATEGORY_SPELL then
			-- Spell damage
			spell_lifesteal_bool = true
		end

		if not spell_lifesteal_bool then
			return
		end

		SpellLifestealCustom(event, inflictor, self.total_spell_lifesteal, self.spell_lifesteal_penalty_against_creeps, false, false)
	end
end
