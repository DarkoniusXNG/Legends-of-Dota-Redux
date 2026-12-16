erra_morbid_blade = class({})

function erra_morbid_blade:OnSpellStart()
	local caster = self:GetCaster()
	local point = self:GetCursorPosition()

	local radius = self:GetSpecialValueFor("radius")
	local threshold = self:GetSpecialValueFor("pure_threshold")

	local damage = self:GetAbilityDamage()
	local lifesteal = self:GetSpecialValueFor("lifesteal")

	local sound = "Erra.MorbidBlade"
	local particle = "particles/units/heroes/hero_erra/morbid_blade.vpcf"

	local enemy_found = FindUnitsInRadius(
		caster:GetTeamNumber(),
		point,
		nil,
		radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO+DOTA_UNIT_TARGET_CREEP,
		DOTA_UNIT_TARGET_FLAG_NONE,
		FIND_ANY_ORDER,
		false
	)
	-- Check for Health amount
	local damage_type = DAMAGE_TYPE_PHYSICAL
	for k,v in pairs(enemy_found) do
		if v:GetHealthPercent() < threshold then
			damage_type = DAMAGE_TYPE_PURE
			self:EndCooldown()
			self:StartCooldown(self:GetCooldown(self:GetLevel())*0.5)
			sound = "Erra.MorbidBlade.Pure"
			particle = "particles/units/heroes/hero_erra/morbid_blade_below_threshold.vpcf"
			break
		end
	end

	local unit = FastDummy(point,caster:GetTeam(),2,radius)

	local p = ParticleManager:CreateParticle(particle, PATTACH_ABSORIGIN_FOLLOW, unit)
	ParticleManager:SetParticleControl(p, 1, Vector(radius,0,0))
	ParticleManager:ReleaseParticleIndex(p)

	unit:EmitSound(sound)

	local lifesteal_event = {
		attacker = caster,
		damage_type = DAMAGE_TYPE_PHYSICAL, -- we put physical to make lifesteal always work
		damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_PHYSICAL_BLOCK, -- we put this to make lifesteal always work
	}

	for _, v in pairs(enemy_found) do
		if v and not v:IsNull() then
			DealDamage(v,caster,damage,damage_type)
			if caster:IsAlive() then
				lifesteal_event.unit = v -- lifesteal is reduced against creeps, illusions etc.
				lifesteal_event.damage = v:GetHealthDeficit() -- lifesteal is not based on dmg done but on missing hp

				NormalLifestealCustom(lifesteal_event, self, lifesteal, 50, true)
			end
		end
	end
end

function erra_morbid_blade:GetAOERadius()
	self:GetSpecialValueFor("radius")
end

function DealDamage(target,attacker,damageAmount,damageType,ability,damageFlags)
  local target = target
  local attacker = attacker or target -- if nil we assume we're dealing self damage
  local dmg = damageAmount
  local dtype = damageType
  local flags = damageFlags or DOTA_DAMAGE_FLAG_NONE
  local ability = ability
  if not IsValidEntity(target) and type(target) == "table" then
    for kd,vd in pairs(target) do
      if IsValidEntity(vd) then
        ApplyDamage({
          victim = vd,
          attacker = attacker,
          damage = dmg,
          damage_type = dtype,
          damage_flags = flags,
          ability = ability
        })
      end
    end
    return
  end
  ApplyDamage({
    victim = target,
    attacker = attacker,
    damage = dmg,
    damage_type = dtype,
    damage_flags = flags,
    ability = ability
  })
end

function FastDummy(target, team, duration, vision)
	local dur = duration or 0.03
	local vis = vision or 250
	local dummy = CreateUnitByName("npc_dummy_unit", target, false, nil, nil, team)
	if dummy ~= nil then
		dummy:SetAbsOrigin(target)
		dummy:SetDayTimeVisionRange(vis)
		dummy:SetNightTimeVisionRange(vis)
		dummy:AddNewModifier(dummy, nil, "modifier_phased", {})
		dummy:AddNewModifier(dummy, nil, "modifier_invulnerable", {})
		dummy:AddNewModifier(dummy, nil, "modifier_kill", {duration = dur})
		Timers:CreateTimer(dur+0.03, function()
			if dummy and not dummy:IsNull() then
				dummy:ForceKill(false)
				UTIL_Remove(dummy)
			end
		end)
	end
	return dummy
end
