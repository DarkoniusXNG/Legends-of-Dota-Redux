--------------------------------------------------------------------------------------------------------
--		Hero: Brewmaster
--		Perk: 1% magic resist for for each level put in Earth ability + 1% Attack Speed for each level put in a Fire ability + 2% evasion for each level put in a Lightning ability.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_brewmaster_perk = modifier_npc_dota_hero_brewmaster_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_brewmaster_perk:IsPassive()
	return true
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_brewmaster_perk:IsHidden()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_brewmaster_perk:IsPurgable()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_brewmaster_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_brewmaster_perk:GetTexture()
	return "custom/npc_dota_hero_brewmaster_perk"
end

function modifier_npc_dota_hero_brewmaster_perk:OnCreated()
	self.magic_resist_per_lvl = 1
	self.attack_speed_per_lvl = 1
	self.evasion_per_lvl = 2
	self.total_magic_resist = 0
	self.total_attack_speed = 0
	self.total_evasion = 0
	if IsServer() then
		self:StartIntervalThink(0.1)
		-- Needs transmitters
		self:SetHasCustomTransmitterData(true)
	end
end

function modifier_npc_dota_hero_brewmaster_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local total_magic_resist = 0
		local total_attack_speed = 0
		local total_evasion = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill then
				local lvl = skill:GetLevel()
				if skill:HasAbilityFlag("earth") then
					total_magic_resist = total_magic_resist + lvl * self.magic_resist_per_lvl
				end
				if skill:HasAbilityFlag("fire") then
					total_attack_speed = total_attack_speed + lvl * self.attack_speed_per_lvl
				end
				if skill:HasAbilityFlag("lightning") then
					total_evasion = total_evasion + lvl * self.evasion_per_lvl
				end
			end
		end
		self.total_magic_resist = total_magic_resist
		self.total_attack_speed = total_attack_speed
		self.total_evasion = total_evasion
		-- Needs transmitters
		self:SendBuffRefreshToClients()
	end
end

-- server-only function that is called whenever SetHasCustomTransmitterData(true) or SendBuffRefreshToClients() is called
function modifier_npc_dota_hero_brewmaster_perk:AddCustomTransmitterData()
	return {
		total_magic_resist = self.total_magic_resist,
		total_attack_speed = self.total_attack_speed,
		total_evasion = self.total_evasion,
	}
end

-- client-only function that is called with the table returned by AddCustomTransmitterData()
function modifier_npc_dota_hero_brewmaster_perk:HandleCustomTransmitterData(data)
	self.total_magic_resist = data.total_magic_resist
	self.total_attack_speed = data.total_attack_speed
	self.total_evasion = data.total_evasion
end

function modifier_npc_dota_hero_brewmaster_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
	}
end

function modifier_npc_dota_hero_brewmaster_perk:GetModifierMagicalResistanceBonus()
	return self.total_magic_resist
end

function modifier_npc_dota_hero_brewmaster_perk:GetModifierAttackSpeedPercentage()
	return self.total_attack_speed
end

function modifier_npc_dota_hero_brewmaster_perk:GetModifierEvasion_Constant()
	return self.total_evasion
end
