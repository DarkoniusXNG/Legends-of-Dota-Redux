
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

-- TODO: OnRespawn
