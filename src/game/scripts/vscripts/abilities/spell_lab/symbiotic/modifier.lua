-- modifier on the caster (symbiot)

if spell_lab_symbiotic_modifier == nil then
	spell_lab_symbiotic_modifier = class({})
end

function spell_lab_symbiotic_modifier:IsHidden()
	return false
end

function spell_lab_symbiotic_modifier:IsDebuff()
	return false
end

function spell_lab_symbiotic_modifier:IsPurgable()
	return false
end

function spell_lab_symbiotic_modifier:RemoveOnDeath()
	return false
end

function spell_lab_symbiotic_modifier:OnCreated( kv )
	if IsServer() then
		self:StartIntervalThink(self:GetAbility():GetSpecialValueFor("update_rate"))
		self.scale = self:GetParent():GetModelScale()
		self:GetParent():SetModelScale(0.001)
	end
end

function spell_lab_symbiotic_modifier:OnIntervalThink()
	if IsServer() then
		local hParent = self:GetParent()
		if not hParent:IsAlive() then self:Terminate(nil) end -- if symbiot somehow died, destroy the modifier
    	if self.hHost == nil then return end
    	local pos = self.hHost:GetAbsOrigin()
    	local up = Vector(0,0,300)
    	hParent:SetAbsOrigin(pos+up)
	end
end

function spell_lab_symbiotic_modifier:SetHost (hTarget,hMod)
	self.hHost = hTarget
	self.hMod = hMod
	--self:GetParent():SetParent(self.hHost,"overhead_follow")
end

function spell_lab_symbiotic_modifier:OnDestroy()
	if IsServer() then
		if self.hMod then
			self.hMod:Destroy()
		end
		self:GetParent():SetModelScale(self.scale)
		--self:GetParent():SetParent(nil,"symbiotic_attachment")
		EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Bane.Nightmare.End", self:GetParent() )
	end
end

function spell_lab_symbiotic_modifier:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MODEL_CHANGE,
		MODIFIER_EVENT_ON_SPENT_MANA,
		MODIFIER_EVENT_ON_SET_LOCATION,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_ABILITY_EXECUTED,
	}
end

function spell_lab_symbiotic_modifier:GetAttributes()
	return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_PERMANENT
end

function spell_lab_symbiotic_modifier:AllowIllusionDuplicate()
	return false
end

function spell_lab_symbiotic_modifier:CheckState()
	local state = {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_MAGIC_IMMUNE] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_FROZEN] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_TRUESIGHT_IMMUNE] = true,
		[MODIFIER_STATE_INVISIBLE] = true,
	}
	--if self.hHost then
	--	state[MODIFIER_STATE_STUNNED] = self.hHost:IsStunned()
	--	state[MODIFIER_STATE_SILENCED] = self.hHost:IsSilenced()
	--	state[MODIFIER_STATE_MUTED] = self.hHost:IsMuted()
	--	state[MODIFIER_STATE_COMMAND_RESTRICTED] = self.hHost:IsCommandRestricted()
	--end
	return state
end

function spell_lab_symbiotic_modifier:Terminate (attacker)
	if attacker then
		self:GetParent():Kill(self:GetAbility(), attacker)
	end
	self:Destroy()
end

if IsServer() then
	function spell_lab_symbiotic_modifier:OnDeath (kv)
		if kv.unit ~= self:GetParent() then return end
		self:Terminate(nil) -- if symbiot somehow died, destroy the modifier
	end

	function spell_lab_symbiotic_modifier:OnTakeDamage (kv)
		if kv.unit ~= self.hHost then return end
		if kv.attacker == self:GetParent() then return end -- ignore hp cost from the symbiot
		if self:GetAbility():GetCooldownTimeRemaining() < 3 then
			self:GetAbility():StartCooldown(3)
		end
	end

	function spell_lab_symbiotic_modifier:OnSetLocation (kv)
		if kv.unit ~= self:GetParent() then return end
		if self.hHost == nil then return end
		local nCasterID = self:GetParent():GetPlayerOwnerID()
		local nTargetID = self.hHost:GetPlayerOwnerID()
		if PlayerResource:IsDisableHelpSetForPlayerID(nTargetID,nCasterID) then
			self:Terminate(nil)
		else
	    	if self.hHost ~= nil and not self.hHost:HasModifier("modifier_life_stealer_infest") then
				ProjectileManager:ProjectileDodge(self.hHost)
	      		FindClearSpaceForUnit(self.hHost,self:GetParent():GetOrigin(),true)
			end
	    end
	end

	function spell_lab_symbiotic_modifier:OnSpentMana(event)
		local cast_ability = event.ability
		local caster = event.unit
		local spent_mana = event.cost
		local parent = self:GetParent()
		if caster ~= parent then return end
    	if self.hHost == nil then return end
		local nCasterID = parent:GetPlayerOwnerID()
		local nTargetID = self.hHost:GetPlayerOwnerID()
		if PlayerResource:IsDisableHelpSetForPlayerID(nTargetID,nCasterID) then
			self:Terminate(nil)
		else
			-- Host current mana and hp
			local current_mana = self.hHost:GetMana()
			local current_hp = self.hHost:GetHealth()
			if current_mana >= spent_mana then
				self.hHost:SpendMana(spent_mana, cast_ability)
				parent:SetMana(math.min(parent:GetMaxMana(), current_mana + current_hp)) -- this isnt really good because of Arcane Orb and similar
			else
				-- Spend current mana, remaining goes into hp
				self.hHost:SpendMana(current_mana, cast_ability)
				-- Using spells when the host has no mana burns the hosts health, either the cost of the spell or 20% of max health, whichever is higher
				local max_hp_cost = 20
				local max_hp = self.hHost:GetMaxHealth()
				local hpcost = math.max(spent_mana - current_mana, max_hp * max_hp_cost / 100)

				-- If hero is below 25% of health, you cannot use hosts health
				local health_threshold = 25
				if current_hp < max_hp * health_threshold / 100 then
					parent:SetMana(0)
				else
					parent:SetMana(math.min(parent:GetMaxMana(), current_hp)) -- this isnt really good because of Arcane Orb and similar
					local damage = {
						victim = self.hHost,
						attacker = parent,
						damage = hpcost,
						damage_type = DAMAGE_TYPE_PURE,
						damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS,
						ability = cast_ability,
					}
					ApplyDamage(damage)
				end

			end
		end
	end

	function spell_lab_symbiotic_modifier:OnAttackLanded (kv) -- parent is disarmed so only instant attack spells that dont care about disarm work
		if kv.attacker ~= self:GetParent() then return end
    	if self.hHost == nil then return end
		self.hMod:Show(self:GetAbility():GetSpecialValueFor("vis_duration"))
	end

	function spell_lab_symbiotic_modifier:OnAbilityExecuted (kv)
		if kv.unit ~= self:GetParent() then return end
    	if self.hHost == nil then return end
		self.hMod:Show(self:GetAbility():GetSpecialValueFor("vis_duration"))
	end
end

function spell_lab_symbiotic_modifier:GetModifierModelChange()
	return "models/items/bane/slumbering_terror/slumbering_terror_nightmare_model.vmdl"
end

function spell_lab_symbiotic_modifier:GetModifierInvisibilityLevel()
	return 1
end
