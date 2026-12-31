
modifier_divided_we_stand_redux_fix = modifier_divided_we_stand_redux_fix or class({})

function modifier_divided_we_stand_redux_fix:IsHidden()
	return true
end

function modifier_divided_we_stand_redux_fix:IsDebuff()
	return false
end

function modifier_divided_we_stand_redux_fix:RemoveOnDeath()
	return false
end

function modifier_divided_we_stand_redux_fix:IsPermanent()
	return true
end

function modifier_divided_we_stand_redux_fix:IsPurgable()
	return false
end

function modifier_divided_we_stand_redux_fix:OnCreated()
	if not IsServer() then
		return
	end
	self:StartIntervalThink(0.1)
end

function modifier_divided_we_stand_redux_fix:OnIntervalThink()
	if not IsServer() then
		return
	end
	local caster = self:GetCaster()
	local parent = self:GetParent()
	-- Fix clone stats, abilities and items not updating
	parent:FixClone(caster)
end

function modifier_divided_we_stand_redux_fix:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_RESPAWN,
	}
end

-- When main hero respawns respawn clones and set their location near him.
if IsServer() then
	function modifier_divided_we_stand_redux_fix:OnRespawn(event)
		local parent = self:GetParent()
		local caster = self:GetCaster()

		-- Check if main hero respawned (through reincarnation or buyback)
		if event.unit ~= caster then
			return
		end

		-- If clone isnt alive, respawn it
		if not parent:IsAlive() then
			parent:RespawnHero(false, false)
		end

		-- Move the clone to main hero location
		FindClearSpaceForUnit(parent, caster:GetAbsOrigin(), true)
		-- Unstuck the clone
		parent:AddNewModifier(caster, nil, "modifier_phased", {duration = 0.1})
	end
end
