LinkLuaModifier( "modifier_redux_silver_break", "abilities/item_redux_silver.lua" ,LUA_MODIFIER_MOTION_NONE )

modifier_redux_silver_break = class({})

function modifier_redux_silver_break:IsPassive()
  return false
end

function modifier_redux_silver_break:IsHidden()
  return true
end

function modifier_redux_silver_break:IsPurgable()
	return true
end

function modifier_redux_silver_break:IsDebuff()
  return true
end

function modifier_redux_silver_break:OnCreated()
  local ability = self:GetAbility()
  self.dmg_reduction = 0
  if ability and not ability:IsNull() then
    self.dmg_reduction = ability:GetSpecialValueFor("damage_reduction")
  end
end

function modifier_redux_silver_break:OnRefresh()
  local ability = self:GetAbility()
  if ability and not ability:IsNull() then
    self.dmg_reduction = math.max(self.dmg_reduction, ability:GetSpecialValueFor("damage_reduction"))
  end
end

function modifier_redux_silver_break:DeclareFunctions()
  return {
    MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
  }
end

function modifier_redux_silver_break:GetModifierTotalDamageOutgoing_Percentage()
  return 0 - math.abs(self.dmg_reduction)
end

function modifier_redux_silver_break:CheckState()
  return {
    [MODIFIER_STATE_PASSIVES_DISABLED] = true,
  }
end

function modifier_redux_silver_break:GetEffectName()
  return "particles/items3_fx/silver_edge.vpcf" -- particles/items3_fx/silver_edge_slow.vpcf
end

function modifier_redux_silver_break:GetEffectAttachType()
  return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_redux_silver_break:GetTexture()
  return "custom/redux_silver"
end

function ReduxSilverApplyModifier(keys)
  local caster = keys.caster
  local ability = keys.ability
  local target = keys.target

  target:AddNewModifier(caster, ability, "modifier_redux_silver_break", {duration = ability:GetSpecialValueFor("break_duration")})
end

function ReduxSilverConsumeAndApply(keys)
  ReduxSilverApplyModifier(keys)
  local caster = keys.caster
  local consumeable = caster:FindItemByName("item_redux_silver_consume")
  if consumeable then
    consumeable:SpendCharge(0.1)
  end
end

