LinkLuaModifier( "modifier_jingtong", "abilities/jingtong_op.lua" ,LUA_MODIFIER_MOTION_NONE )

if jingtong_op ~= "" then jingtong_op = class({}) end

function jingtong_op:GetIntrinsicModifierName()
  return "modifier_jingtong"
end

if modifier_jingtong ~= "" then modifier_jingtong = class({}) end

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
