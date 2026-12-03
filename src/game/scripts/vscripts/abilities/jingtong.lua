LinkLuaModifier( "modifier_jingtong", "abilities/jingtong.lua" ,LUA_MODIFIER_MOTION_NONE )

jingtong = class({})

function jingtong:GetIntrinsicModifierName()
  return "modifier_jingtong"
end

modifier_jingtong = class({})

function modifier_jingtong:IsPassive()
  return true
end

function modifier_jingtong:IsHidden()
  return true
end

function modifier_jingtong:IsPurgable()
	return false
end

function modifier_jingtong:DeclareFunctions()
  local funcs = {
    MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
  }
 
  return funcs
end

function modifier_jingtong:GetPriority()
  return MODIFIER_PRIORITY_ULTRA
end

function modifier_jingtong:GetModifierPercentageCooldown()
    return self:GetAbility():GetSpecialValueFor("reduce")
end