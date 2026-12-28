DONOTREMOVE = {
	ability_capture = true,
	ability_lamp_use = true,
	twin_gate_portal_warp = true,
	--special_bonus_attributes = true,
}

ALREADYPRECACHING = {}
for i = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
	ALREADYPRECACHING[i] = {}
end

function DebugPrint(...)
  if IsInToolsMode() then
    print(...)
  end
end

if not util then
    util = class({})
end

-- A store of player names
local storedNames = {}

-- Grab steamid data
util.contributors = util.contributors or LoadKeyValues('scripts/kv/contributors.kv')
util.patrons = util.patrons or LoadKeyValues('scripts/kv/patrons.kv')
util.patreon_features = util.patreon_features or LoadKeyValues('scripts/kv/patreon_features.kv')

-- This function RELIABLY gets a player's name
-- Note: PlayerResource needs to be loaded (aka, after Activated has been called)
--       This method is safe for all of our internal uses
function util:GetPlayerNameReliable(playerID)
    -- Ensure player resource is ready
    if not PlayerResource then
        print("PlayerResource not loaded!")
        return 'Unknown'
    end

    -- Grab their steamID
    local steamID = tostring(PlayerResource:GetSteamAccountID(playerID) or -1)

    -- Return the name we have set, or call the normal function (GetPlayerName doesn't work)
    return storedNames[steamID] or PlayerResource:GetPlayerName(playerID)
end

-- Store player names
ListenToGameEvent('player_connect', function(keys)
    -- Grab their steamID
    local steamID64 = tostring(keys.xuid)
    local steamIDPart = tonumber(steamID64:sub(4))
    if not steamIDPart then return end
    local steamID = tostring(steamIDPart - 61197960265728)

    -- Store their name
    storedNames[steamID] = keys.name
end, nil)

-- Encodes a byte to send over the network
-- This function expects a number from 0 - 254
-- This function returns a character, values 1 - 255
function util:EncodeByte(v)
    -- Check for negative
    if v < 0 then
        print("Warning: Tried to encode a number less than 0! Clamping to 255")
        return string.char(255)
    end

    -- Add one to the value
    v = math.floor(v) + 1

    -- Ensure a valid value
    if v > 255 then
        print("Warning: Tried to encode a number larger than 254! Clamped to 255")
        return string.char(255)
    end
    -- Return the correct character

    return string.char(v)
end

-- Merges the contents of t2 into t1
function util:MergeTables(t1, t2)
    for k,v in pairs(t2) do
        if type(v) == "table" then
            if type(t1[k] or false) == "table" then
                util:MergeTables(t1[k] or {}, t2[k] or {})
            else
                t1[k] = v
            end
        else
            t1[k] = v
        end
    end
    return t1
end

function util:DeepCopy(orig)
    local orig_type = type(orig)
    local copy
    if orig_type == 'table' then
        copy = {}
        for orig_key, orig_value in next, orig, nil do
            copy[self:DeepCopy(orig_key)] = self:DeepCopy(orig_value)
        end
        setmetatable(copy, self:DeepCopy(getmetatable(orig)))
    else -- number, string, boolean, etc
        copy = orig
    end
    return copy
end

function util:sortTable(input)
    local array = {}
    for heroName in pairs(input) do
        array[heroName] = {}
        while #array[heroName] ~= self:getTableLength(input[heroName]) do
            for abilityName, position in pairs(input[heroName]) do
                if self:getTableLength(array[heroName])+1 == tonumber(position) then
                    table.insert(array[heroName], abilityName)
                end
            end
        end
    end
    return array
end

function util:swapTable(input)
    local array = {}
    for k,v in pairs(input) do
        if type(v) == 'table' then
            array[k] = self:swapTable(v)
        else
            table.insert(array, k)
        end
    end
    return array
end

-- Returns true if a player is premium
function util:playerIsPremium(playerID)
    -- Check our premium rank
    return self:getPremiumRank(playerID) > 0
end

-- Returns true if a player is bot
function util:isPlayerBot(playerID)
    return PlayerResource:GetSteamAccountID(playerID) == 0 or PlayerResource:IsFakeClient(playerID)
end

-- Returns a player's premium rank
function util:getPremiumRank(playerID)
    local steamID = tostring(PlayerResource:GetSteamAccountID(playerID))
    local conData

    for k,v in pairs(util.contributors) do
        if tostring(v.steamID3) == steamID then
            conData = v
            break
        end
    end

    -- Default is no premium
    local totalPremium = 0

    -- Check their contributor status
    if conData then
        -- Do they have premium?
        if conData.premium then
            -- Add this to their total premium
            totalPremium = totalPremium + conData.premium
        end
    end

    -- They are not
    return totalPremium
end

function isPlayerHost(player)
    if type(player) == 'number' then
        player = PlayerResource:GetPlayer(player)
    end
    return player.isHost
end

function setPlayerHost(oldHost, newHost)
    if isPlayerHost(oldHost) then
        oldHost.isHost = nil
        newHost.isHost = true
    end
end

function getPlayerHost()
    for i = 0, DOTA_MAX_PLAYERS - 1 do
        if PlayerResource:IsValidPlayer(i) then
            local player = PlayerResource:GetPlayer(i)
            if player and player.isHost then
                return player
            end
        end
    end
end

function util:GetActivePlayerCountForTeam(team)
    local number = 0
    for x=0,DOTA_MAX_TEAM do
        local pID = PlayerResource:GetNthPlayerIDOnTeam(team,x)
        if PlayerResource:IsValidPlayerID(pID) and (PlayerResource:GetConnectionState(pID) == DOTA_CONNECTION_STATE_NOT_YET_CONNECTED or PlayerResource:GetConnectionState(pID) == DOTA_CONNECTION_STATE_CONNECTED) then
            number = number + 1
        end
    end
    return number
end

function util:GetActiveHumanPlayerCountForTeam(team)
    local number = 0
    for x=0,DOTA_MAX_TEAM do
        local pID = PlayerResource:GetNthPlayerIDOnTeam(team,x)
        if PlayerResource:IsValidPlayerID(pID) and not self:isPlayerBot(pID) and (PlayerResource:GetConnectionState(pID) == DOTA_CONNECTION_STATE_NOT_YET_CONNECTED or PlayerResource:GetConnectionState(pID) == DOTA_CONNECTION_STATE_CONNECTED) then
            number = number + 1
        end
    end
    return number
end

function util:secondsToClock(seconds)
  local seconds = math.abs(tonumber(seconds))

  if seconds <= 0 then
    return "00:00";
  else
    local mins = string.format("%02.f", math.floor(seconds/60));
    local secs = string.format("%02.f", math.floor(seconds - mins *60));
    return mins..":"..secs
  end
end

-- Returns a player's voting power
function util:getVotingPower(playerID)
    return self:getPremiumRank(playerID) + 1
end

-- Attempts to fetch gameinfo of players
function util:fetchPlayerData()
    local this = self

    -- Protected call
    local status, err = pcall(function()
        -- Only fetch player data once
        if this.fetchedPlayerData then return end

        local fullPlayerArray = {}

        for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
            local steamID = PlayerResource:GetSteamAccountID(playerID)
            if steamID ~= 0 then
                table.insert(fullPlayerArray, steamID)
            end
        end

        -- Did we fail to find anyone?
        if #fullPlayerArray <= 0 then return end

        this.fetchedPlayerData = true
    end)

    -- Failure?
    if not status then
        this.fetchedPlayerData = nil
    end
end

-- There are 2 splits
function util:split(pString, pPattern)
    local Table = {}  -- NOTE: use {n = 0} in Lua-5.0
    local fpat = '(.-)' .. pPattern
    local last_end = 1
    local s, e, cap = pString:find(fpat, 1)
    while s do
        if s ~= 1 or cap ~= '' then
            table.insert(Table,cap)
        end
        last_end = e+1
        s, e, cap = pString:find(fpat, last_end)
    end
    if last_end <= #pString then
        cap = pString:sub(last_end)
        table.insert(Table, cap)
    end

    return Table
end

-- Works out the time difference between two LoD times
function util:timeDifference(lodCurrentTime, lodPreviousTime)
    return self:countSeconds(lodCurrentTime) - self:countSeconds(lodPreviousTime)
end

-- Calculates how many seconds in the given LoD timestamp
function util:countSeconds(lodTime)
    local seconds = lodTime.second
    local minuteSeconds = lodTime.minute * 60
    local hourSeconds = lodTime.hour * 60 * 60

    local daySeconds = lodTime.day * 60 * 60 * 24
    local monthSeconds = self:getDaysInPreviousMonths(lodTime.month) * 60 * 60 * 24
    local yearSeconds = lodTime.year * 60 * 60 * 24 * 365

    -- Add all the seconds together
    return seconds + minuteSeconds + hourSeconds + daySeconds + monthSeconds + yearSeconds
end

-- Works out how many days have passed in order to get to the given month
function util:getDaysInPreviousMonths(currentMonth)
    local daysInMonth = {
        [1] = 31,
        [2] = 28,
        [3] = 31,
        [4] = 30,
        [5] = 31,
        [6] = 30,
        [7] = 31,
        [8] = 31,
        [9] = 30,
        [10] = 31,
        [11] = 30,
        [12] = 31
    }

    local total = 0

    for i=1,(currentMonth-1) do
        total = total + daysInMonth[i]
    end

    return total
end

-- Parses a time
function util:parseTime(timeString)
    timeString = timeString or ''

    local year = 0
    local month = 0
    local day = 0

    local hour = 0
    local minute = 0
    local second = 0

    local parts = self:split(timeString, '%s')

    if #parts == 2 then
        local dateParts = self:split(parts[1], '-')
        local timeParts = self:split(parts[2], ':')

        year = tonumber(dateParts[1])
        month = tonumber(dateParts[2])
        day = tonumber(dateParts[3])

        hour = tonumber(timeParts[1])
        minute = tonumber(timeParts[2])
        second = tonumber(timeParts[3])
    end

    return {
        year = year,
        month = month,
        day = day,

        hour = hour,
        minute = minute,
        second = second
    }
end

function util:getTableLength(t)
  if not t then return nil end
  local length = 0

  for k,v in pairs(t) do
    length = length + 1
  end

  return length
end

function ShuffleArray(input)
  local rand = math.random
    local iterations = #input
    local j

    for i = iterations, 2, -1 do
        j = rand(i)
        input[i], input[j] = input[j], input[i]
    end
end

function util:MoveArray(input, index)
    index = index or 1
    local temp = table.remove(input, index)
    table.insert(input, temp)
end

function util:RandomChoice(input)
    local temp = {}
    for k in pairs(input) do
        table.insert(temp, k)
    end
    return input[temp[math.random(#temp)]]
end

-- There are 2 splits
function util:split(s, delimiter)
    local result = {}
    for match in (s..delimiter):gmatch("(.-)"..delimiter) do
        table.insert(result, match)
    end
    return result
end

function util:anyBots()
    local toggle = false
    for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        --print(playerID, self:isPlayerBot(playerID), PlayerResource:IsFakeClient(playerID), PlayerResource:GetPlayer(playerID))
        if PlayerResource:GetPlayer(playerID) and (PlayerResource:IsFakeClient(playerID) or PlayerResource:GetSteamAccountID(playerID) == 0) then
            toggle = true
            break
        end
    end
    return toggle
end

function util:isSinglePlayerMode()
    local count = 0
    for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if not self:isPlayerBot(playerID) then
            count = count + 1
            if count > 1 then return false end
        end
    end

    return true
end

function util:checkPickedHeroes( builds )
    local players = {}

    for i = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        local ply = PlayerResource:GetPlayer(i)
        if ply then
            if not builds[i] then
                table.insert(players, i)
            end
        end
    end

    if #players == 0 then
        return nil
    else
        return players
    end
end

function util:isCoop()
    local RadiantHumanPlayers = self:GetActivePlayerCountForTeam(DOTA_TEAM_GOODGUYS)
    local DireHumanPlayers = self:GetActiveHumanPlayerCountForTeam(DOTA_TEAM_BADGUYS)
    if RadiantHumanPlayers == 0 or DireHumanPlayers == 0 then
        return true
    else
        return false
    end
end

function GetRandomAbilityFromListForPerk(flag)
    local numberOfValues = 0
    local localTable = {}

    -- Getting the number of abilities and recreating the table
     for k,v in pairs(GameRules.perks[flag]) do
        if not k then
            break
        else

            numberOfValues = numberOfValues + 1
            localTable[numberOfValues] = v
        end
    end

    local random = RandomInt(1,numberOfValues)
    return localTable[random]
end

local voteCooldown = 150
util.votesBlocked = {}
util.votesRejected = {}
function util:CreateVoting(votingName, initiator, duration, percent, onaccept, onvote, ondecline, voteForInitiator)
    percent = percent or 100
    if util.activeVoting then
        if util.activeVoting.name == votingName and Time() >= util.activeVoting.recieveStartTime then
            util.activeVoting.onvote(initiator, true)
        else
            --TODO: Display error message - Can't start a new voting while there is another ongoing voting
        end
        return
    end

    if util.votesRejected[initiator] and util.votesRejected[initiator] >= 2 then
        util:DisplayError(initiator, "#votingPlayerBanned")
        return
    end

    -- If a vote fails, players cannot call another vote for 5 minutes, to prevent abuse.
    if util.votesBlocked[initiator] then
        util:DisplayError(initiator, "#votingCooldown")
        return
    end

    -- If a vote has been called of this type recently, block
    if util.votesBlocked[votingName] then
        util:DisplayError(initiator, "#voteCooldown")
        return
    end

    -- Temporarily block future votes if the vote is not succesful
    util.votesBlocked[votingName] = true
    util.votesBlocked[initiator] = true

    Timers:CreateTimer({
        useGameTime = false,
        endTime = voteCooldown,
        callback = function()
            util.votesBlocked[votingName] = false
            util.votesBlocked[initiator] = false
        end
    })

    local CheckForEnd = function(force)
        local votesAccepted = 0
        local totalPlayers = 0
        local votesDeclined = 0
        for PlayerID = 0, 23 do
            if PlayerResource:IsValidPlayerID(PlayerID) and not util:isPlayerBot(PlayerID) then
                local state = PlayerResource:GetConnectionState(PlayerID)
                if state == 1 or state == 2 then
                    if util.activeVoting.votes[PlayerID] ~= nil then
                        if util.activeVoting.votes[PlayerID] then
                            votesAccepted = votesAccepted + 1
                        else
                            votesDeclined = votesDeclined + 1
                        end
                    end
                    totalPlayers = totalPlayers + 1
                end
            end
        end
        local accept
        --If voting was declined x players, so percent can't be reached
        if votesDeclined > 0 and votesDeclined / totalPlayers >= 1 - (percent * 0.01) then
            accept = false
        end
        --If voting was accepted by % players
        if votesAccepted / totalPlayers >= percent * 0.01 then
            accept = true
        end

        if accept ~= nil or force then
            if accept == nil then accept = false end

            if accept then
                util.votesBlocked[initiator] = false
                if onaccept then
                    onaccept()
                end
            else
                if ondecline then
                    ondecline()
                end
                util.votesRejected[initiator] = (util.votesRejected[initiator] or 0) + 1
            end

            Timers:RemoveTimer(util.activeVoting.pauseChecker)
            Timers:RemoveTimer(util.activeVoting.vote_counter)
            CustomGameEventManager:Send_ServerToAllClients("universalVotingsUpdate", {votingName = votingName, accept = accept})
            util.activeVoting = nil
            PauseGame(false)
        end
    end

    local pauseChecker = Timers:CreateTimer({
        useGameTime = false,
        callback = function()
            if not GameRules:IsGamePaused() then
                PauseGame(true)
            end
            return 1/30
        end
    })
    local vote_counter = Timers:CreateTimer({
        useGameTime = false,
        endTime = duration,
        callback = function()
            CheckForEnd(true)
        end
    })
    local _onvote = function(pid, accepted)
        util.activeVoting.votes[pid] = accepted
        if onvote then
            onvote(pid, accepted)
        end
        CheckForEnd()
    end
    util.activeVoting = {
        name = votingName,
        votes = {},
        recieveStartTime = Time() + 3,
        onvote = _onvote,
        pauseChecker = pauseChecker,
        vote_counter = vote_counter
    }
    CustomGameEventManager:Send_ServerToAllClients("lodCreateUniversalVoting", {
        title = votingName,
        initiator = initiator,
        duration = duration
    })
    if voteForInitiator ~= false then
        _onvote(initiator, true)
    end
end

DisableHelpStates = DisableHelpStates or {}
function CDOTA_PlayerResource:SetDisableHelpForPlayerID(nPlayerID, nOtherPlayerID, disabled)
    if nPlayerID ~= nOtherPlayerID then
        DisableHelpStates[nPlayerID] = DisableHelpStates[nPlayerID] or {}
        DisableHelpStates[nPlayerID][nOtherPlayerID] = disabled
        CustomNetTables:SetTableValue("phase_ingame", "disable_help_data", DisableHelpStates)
    end
end

function CDOTA_PlayerResource:IsDisableHelpSetForPlayerID(nPlayerID, nOtherPlayerID)
    return DisableHelpStates[nPlayerID] ~= nil and DisableHelpStates[nPlayerID][nOtherPlayerID] and PlayerResource:GetTeam(nPlayerID) == PlayerResource:GetTeam(nOtherPlayerID)
end

function util:DisplayError(pid, message)
    if PlayerResource:IsFakeClient(pid) then
        return
    end
    local player = PlayerResource:GetPlayer(pid)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "lodCreateIngameErrorMessage", {message=message})
    end
end

function util:EmitSoundOnClient(pid, sound)
    if PlayerResource:IsFakeClient(pid) then
        return
    end
    local player = PlayerResource:GetPlayer(pid)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "lodEmitClientSound", {sound=sound})
    end
end

function util:getAbilityKV(ability, key)
    if key then
        if self.abilityKVs[ability] then
            return self.abilityKVs[ability][key]
        end
    elseif ability then
        return self.abilityKVs[ability]
    else
        return self.abilityKVs
    end
end

function util:contains(table, element)
    if table then
        for _, value in pairs(table) do
            if value == element then
                return true
            end
        end
    end
    return false
end

function util:removeByValue(t, value)
    for i,v in pairs(t) do
        if v == value then
            table.remove(t, i)
            break
        end
    end
end

function util:tableCount(t)
    local counter = 0
    for _ in pairs(t) do
        counter = counter + 1
    end
    return counter
end

function StringToArray(inputString, seperator)
  if not seperator then seperator = " " end
  local array={}
  local i=1

  for str in string.gmatch(inputString, "([^"..seperator.."]+)") do
    array[i] = str
    i = i + 1
  end
  return array
end

-- Checks if a unit is near units of a certain class on the same team
function IsNearFriendlyClass(unit, radius, class)
	local class_units = Entities:FindAllByClassnameWithin(class, unit:GetAbsOrigin(), radius)

	for _,found_unit in pairs(class_units) do
		if found_unit:GetTeam() == unit:GetTeam() then
			return true
		end
	end

	return false
end

-- caster is needed for debuff amplification
function GetValueChangedByStatusResistance(value, victim, caster, ability)
	if victim and value then
		local status_resist = victim:GetStatusResistance() -- if this stops working, bring back GetTenacity
		local other_debuff_duration_decrease = 0
		local debuff_amplifications = 0
		if caster and not caster:IsNull() then
			local ursa_debuff_amp = caster:FindAbilityByName("ursa_bear_down")
			local lion_debuff_amp = caster:HasModifier("modifier_lion_to_hell_and_back_buff")
			local bristle_debuff_amp = caster:FindAbilityByName("bristleback_prickly")
			local rubick_debuff_amp = caster:FindAbilityByName("rubick_curiosity")
			local timeless_debuff_amp = caster:HasModifier("modifier_item_enhancement_timeless")
			local willpower_debuff_amp = true
			if ursa_debuff_amp and not ursa_debuff_amp:IsNull() then
				if ursa_debuff_amp:GetLevel() > 0 then
					local bear_down_debuff_amp = ursa_debuff_amp:GetSpecialValueFor("debuff_amp")
					debuff_amplifications = (1 + debuff_amplifications) * (1 + bear_down_debuff_amp / 100) - 1
				end
			end
			if lion_debuff_amp then
				local to_hell_and_back_mod = caster:FindModifierByNameAndCaster("modifier_lion_to_hell_and_back_buff", caster)
				if to_hell_and_back_mod then
					local to_hell_and_back_ability = to_hell_and_back_mod:GetAbility()
					if to_hell_and_back_ability and not to_hell_and_back_ability:IsNull() then
						if to_hell_and_back_ability:GetLevel() > 0 then
							local to_hell_and_back_debuff_amp = to_hell_and_back_ability:GetSpecialValueFor("debuff_amp")
							debuff_amplifications = (1 + debuff_amplifications) * (1 + to_hell_and_back_debuff_amp / 100) - 1
						end
					end
				end
			end
			if bristle_debuff_amp and not bristle_debuff_amp:IsNull() then
				if bristle_debuff_amp:GetLevel() > 0 then
					local prickly_debuff_amp = bristle_debuff_amp:GetSpecialValueFor("amp_pct")
					local angle = bristle_debuff_amp:GetSpecialValueFor("angle")
					-- The y value of the angles vector contains the angle we actually want: where units are directionally facing in the world.
					local bristle_angle = caster:GetAnglesAsVector().y
					local origin_difference = caster:GetAbsOrigin() - victim:GetAbsOrigin()
					-- Get the radian of the origin difference between the victim and Bristleback. We use this to figure out at what angle the victim is at relative to Bristleback.
					local origin_difference_radian = math.atan2(origin_difference.y, origin_difference.x)
					-- Convert the radian to degrees.
					origin_difference_radian = origin_difference_radian * 180
					local victim_angle = origin_difference_radian / math.pi
					victim_angle = victim_angle + 180.0
					-- Finally, get the angle at which Bristleback is facing the attacker.
					local result_angle = victim_angle - bristle_angle
					result_angle = math.abs(result_angle)
					if result_angle >= (180 - (angle / 2)) and result_angle <= (180 + (angle / 2)) then
						debuff_amplifications = (1 + debuff_amplifications) * (1 + prickly_debuff_amp / 100) - 1
					end
				end
			end
			if rubick_debuff_amp and not rubick_debuff_amp:IsNull() then
				if rubick_debuff_amp:GetLevel() > 0 then
					local base_curiosity_debuff_amp = rubick_debuff_amp:GetSpecialValueFor("curiosity_modifier_amp")
					local curiosity_factor = rubick_debuff_amp:GetSpecialValueFor("curiosity_factor")
					local hero_lvl = caster:GetLevel()
					local curiosity_from_spell_casts = caster:FindModifierByName("modifier_rubick_curiosity")
					local curiosity_from_kills = caster:FindModifierByName("modifier_rubick_curiosity_from_heroes_tracker")
					local total_curiosity = hero_lvl
					if curiosity_from_spell_casts then
						total_curiosity = total_curiosity + curiosity_from_spell_casts:GetStackCount()
					end
					if curiosity_from_kills then
						total_curiosity = total_curiosity + curiosity_from_kills:GetStackCount()
					end
					-- Calculating total curiosity debuff amp
					local curiosity_debuff_amp
					if curiosity_factor ~= 0 then
						curiosity_debuff_amp = total_curiosity * base_curiosity_debuff_amp * curiosity_factor
					else
						curiosity_debuff_amp = total_curiosity * base_curiosity_debuff_amp
					end
					debuff_amplifications = (1 + debuff_amplifications) * (1 + curiosity_debuff_amp / 100) - 1
				end
			end
			if timeless_debuff_amp then
				local timeless_mod = caster:FindModifierByNameAndCaster("modifier_item_enhancement_timeless", caster)
				if timeless_mod then
					local timeless_item = timeless_mod:GetAbility()
					if timeless_item and not timeless_item:IsNull() then
						local timeless_amp = timeless_item:GetSpecialValueFor("debuff_amp")
						debuff_amplifications = (1 + debuff_amplifications) * (1 + timeless_amp / 100) - 1
					end
				end
			end
			if willpower_debuff_amp then
				for _, parent_modifier in pairs(caster:FindAllModifiers()) do
					if parent_modifier.GetWillPower then
						debuff_amplifications = (1 + debuff_amplifications) * (1 + parent_modifier:GetWillPower() / 100) - 1
					end
				end
			end
		end

		-- Capping max status resistance
		local new_value = value * (1 - status_resist) * (1 - other_debuff_duration_decrease) * (1 + debuff_amplifications)
		if new_value <= 0.01 or status_resist >= 1 or other_debuff_duration_decrease >= 1 or debuff_amplifications < 0 then
			return value*0.01
		end

		return new_value
	end
end

function GetValueChangedByBuffAmplification(value, victim, caster, ability)
	if victim and value then
		local buff_amplifications = 0
		if caster and not caster:IsNull() then
			local largo_buff_amp = caster:FindAbilityByName("largo_encore")
			local rubick_buff_amp = caster:FindAbilityByName("rubick_curiosity")
			local willpower_buff_amp = true
			if largo_buff_amp and not largo_buff_amp:IsNull() and IsCompletelyCustomAbility(ability) then
				if largo_buff_amp:GetLevel() > 0 then
					local largo_encore_buff_amp = largo_buff_amp:GetSpecialValueFor("buff_amplification")
					buff_amplifications = (1 + buff_amplifications) * (1 + largo_encore_buff_amp / 100) - 1
				end
			end
			if rubick_buff_amp and not rubick_buff_amp:IsNull() and IsCompletelyCustomAbility(ability) then
				if rubick_buff_amp:GetLevel() > 0 then
					local base_curiosity_buff_amp = rubick_buff_amp:GetSpecialValueFor("curiosity_modifier_amp")
					local curiosity_factor = rubick_buff_amp:GetSpecialValueFor("curiosity_factor")
					local hero_lvl = caster:GetLevel()
					local curiosity_from_spell_casts = caster:FindModifierByName("modifier_rubick_curiosity")
					local curiosity_from_kills = caster:FindModifierByName("modifier_rubick_curiosity_from_heroes_tracker")
					local total_curiosity = hero_lvl
					if curiosity_from_spell_casts then
						total_curiosity = total_curiosity + curiosity_from_spell_casts:GetStackCount()
					end
					if curiosity_from_kills then
						total_curiosity = total_curiosity + curiosity_from_kills:GetStackCount()
					end
					-- Calculating total curiosity buff amp
					local curiosity_buff_amp
					if curiosity_factor ~= 0 then
						curiosity_buff_amp = total_curiosity * base_curiosity_buff_amp * curiosity_factor
					else
						curiosity_buff_amp = total_curiosity * base_curiosity_buff_amp
					end
					buff_amplifications = (1 + buff_amplifications) * (1 + curiosity_buff_amp / 100) - 1
				end
			end
			if willpower_buff_amp then
				for _, parent_modifier in pairs(caster:FindAllModifiers()) do
					if parent_modifier.GetWillPower then
                        local should_it_be_affected = false
                        if not parent_modifier.WillPowerDebuffAmpOnly then
						    should_it_be_affected = true
                        else
                            should_it_be_affected = not parent_modifier:WillPowerDebuffAmpOnly()
                        end
                        if should_it_be_affected then
                            buff_amplifications = (1 + buff_amplifications) * (1 + parent_modifier:GetWillPower() / 100) - 1
                        end
					end
				end
			end
		end

		local new_value = value * (1 + buff_amplifications)
		if buff_amplifications <= -1 then
			return value
		end

		return new_value
	end
end

-- Lifesteal for physical attacks, doesn't work for non-physical dmg
function NormalLifestealCustom(event, ability, lifesteal_percent, creep_penalty, works_on_reflected_dmg)
	local attacker = event.attacker
	local dmg_type = event.damage_type
	local dmg_flags = event.damage_flags
	local victim = event.unit
	local damage = event.damage

	-- Ignore magical and pure dmg
	if dmg_type ~= DAMAGE_TYPE_PHYSICAL then
		return
	end

	-- Ignore damage that has the no-reflect flag
	if bit.band(dmg_flags, DOTA_DAMAGE_FLAG_REFLECTION) > 0 then
		if not works_on_reflected_dmg then
			return
		end
	end

	-- Ignore damage with HP removal flag
	if bit.band(dmg_flags, DOTA_DAMAGE_FLAG_HPLOSS) > 0 then
		return
	end

	if event.inflictor then
		--print("NormalLifestealCustom: inflictor is "..event.inflictor:GetAbilityName().." for attacker "..attacker:GetUnitName())
		local forbidden_inflictors = {
			gyrocopter_flak_cannon = true,
			luna_moon_glaive = true,
		}
		if forbidden_inflictors[event.inflictor:GetAbilityName()] then
			return
		end
	end

	-- Change lifesteal locally only
	local lifesteal = lifesteal_percent

	-- Reduce lifesteal percent when calculating lifesteal against illusions because they receive more dmg
	if victim:IsIllusion() and not victim:IsStrongIllusionCustom() then
		lifesteal = lifesteal / 2
	end

	-- Reduce lifesteal against creeps by creep_penalty
	if creep_penalty and victim:IsCreep() and not victim:IsRoshanCustom() and not victim:IsCreepHero() then
		lifesteal = lifesteal * (100 - creep_penalty) * 0.01
	end

	local health_restore = damage * lifesteal * 0.01

	if health_restore > 0 then
		-- Apply lifesteal
		attacker:HealWithParams(health_restore, ability, true, true, attacker, false)

		-- Lifesteal particle
		local particle = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, attacker)
		ParticleManager:ReleaseParticleIndex(particle)

		return health_restore
	else
		print("NormalLifestealCustom called with 0% lifesteal or 100%+ creep penalty.")
		return false
	end
end

-- Spell lifesteal and lifesteal for magical attacks, doesn't work for pure dmg unless specified
function SpellLifestealCustom(event, ability, spell_lifesteal_percent, creep_penalty, works_for_all_dmg_types, works_on_reflected_dmg)
	local attacker = event.attacker
	local dmg_type = event.damage_type
	local dmg_flags = event.damage_flags
	local victim = event.unit
	local damage = event.damage

	-- Ignore damage with HP removal flag
	if bit.band(dmg_flags, DOTA_DAMAGE_FLAG_HPLOSS) > 0 then
		return
	end

	local succubus = attacker:FindAbilityByName("queenofpain_succubus")
	local isSuccubus = succubus and succubus:GetLevel() > 0
	local spellLifestealReflected = works_on_reflected_dmg
	if isSuccubus then
		spellLifestealReflected = succubus:GetSpecialValueFor("lifesteal_reflected") == 1
	end

	-- Ignore pure damage
	if not works_for_all_dmg_types then
		if dmg_type == DAMAGE_TYPE_PURE then
			if not isSuccubus then
				return
			end
		end
	end

	-- Ignore damage that has the no-reflect flag
	if bit.band(dmg_flags, DOTA_DAMAGE_FLAG_REFLECTION) > 0 then
		-- Bondage spell lifesteal for reflected dmg only works if dmg is magical or pure
		if dmg_type ~= DAMAGE_TYPE_MAGICAL and dmg_type ~= DAMAGE_TYPE_PURE then
			return
		end
		if not spellLifestealReflected then
			return
		end
	end

	-- Ignore damage that has the no-spell-lifesteal flag
	if bit.band(dmg_flags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL) > 0 then
		-- Bondage spell lifesteal for reflected dmg only works if dmg is magical or pure
		if dmg_type ~= DAMAGE_TYPE_MAGICAL and dmg_type ~= DAMAGE_TYPE_PURE then
			return
		end
		if not spellLifestealReflected then
			return
		end
	end

	-- Ignore damage with no-spell-amplification flag
	-- if bit.band(dmg_flags, DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION) > 0 then
		-- return
	-- end

	-- Change spell lifesteal locally only
	local spell_lifesteal = spell_lifesteal_percent

	-- Reduce spell lifesteal against creeps and illusions by creep_penalty
	if victim and not victim:IsNull() then -- safeguard for errors
		if creep_penalty and ((victim:IsIllusion() and not victim:IsStrongIllusionCustom()) or (victim:IsCreep() and not victim:IsRoshanCustom() and not victim:IsCreepHero())) then
			spell_lifesteal = spell_lifesteal * (100 - creep_penalty) * 0.01
		end
	end

	local health_restore = damage * spell_lifesteal * 0.01

	if health_restore > 0 then
		-- Apply spell lifesteal
		attacker:HealWithParams(health_restore, ability, false, true, attacker, true)

		-- Spell lifesteal particle
		local particle = ParticleManager:CreateParticle("particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, attacker)
		ParticleManager:SetParticleControl(particle, 0, attacker:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(particle)

		return health_restore
	else
		print("SpellLifestealCustom called with 0% spell lifesteal or 100%+ creep penalty.")
		return false
	end
end

(function()
    util.abilityKVs = LoadKeyValues('scripts/npc/npc_abilities.txt')
    util.absOverride = LoadKeyValues('scripts/npc/npc_abilities_override.txt')
    util.absCustom = LoadKeyValues('scripts/npc/npc_abilities_custom.txt')

    util:MergeTables(util.abilityKVs, util.absOverride)
    util:MergeTables(util.abilityKVs, util.absCustom)

    for abilityName, data in pairs(util.abilityKVs) do
        if type(data) ~= 'table' then
            util.abilityKVs[abilityName] = nil
        end
    end
end)()
