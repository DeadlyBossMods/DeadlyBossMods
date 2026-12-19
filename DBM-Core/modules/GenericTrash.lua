---@class DBMCoreNamespace
local private = select(2, ...)

---@class DBM
local DBM = private:GetPrototype("DBM")
if not (private.isRetail or private.isForever) or not DBM:IsPostMidnight() then return end

---@class GenericTrash: DBMModule
local module = private:NewModule("GenericTrash")
local difficulties = private:GetPrototype("Difficulties")
---@class DBMMod
local bossModPrototype = private:GetPrototype("DBMMod")
local inCombat = private.combatDetectionState.inCombat
local GetTime, GetInstanceInfo = GetTime, GetInstanceInfo
local UnitLevel, UnitClassification, UnitIsEnemy = UnitLevel, UnitClassification, UnitIsEnemy
local UnitAffectingCombat, UnitIsUnit = UnitAffectingCombat, UnitIsUnit
local UnitExists = UnitExists
local IsEncounterInProgress = private.IsEncounterInProgress

local registered, completed = false, false
local difficulty, instanceId, instanceType = 0, 0, 0
local optionPrefix
local optionPrefixes = {[2] = "GenericTrashDungeon", [3] = "GenericTrashRaid", [4] = "GenericTrashDelve"}
local zoneChecks, retries, previous = {}, {}, {}
local lastTargetTime, lastTargetKind, lastTargetUnit
-- Forever: per-token START/CHANNEL state (true while casting, GetTime() when it stopped) and SUCCEEDED times.
local castStates, succeededTimes

--[[
local function debugCast(unit, reason)
	DBM:Debug("GenericTrash " .. unit .. ": " .. reason, 3, nil, nil, true, true)
end

local function debugUnit(unit)
	return private.isForever and DBM.Options.DebugMode and (unit == "target" or unit == "softenemy")
end

local function debugBarID(castBarID)
	return DBM:issecretvalue(castBarID) and "secret" or tostring(castBarID)
end
]]

local function cancelTimers(timers)
	for timer in pairs(timers) do
		timer:Cancel()
	end
	table.wipe(timers)
end

-- nil means ordinary trash; true/false means an enrolled/unenrolled boss encounter.
local function bossPermission()
	local enrolled = false
	for _, mod in ipairs(inCombat) do
		if not mod.isTrashMod and mod.combatInfo and mod.combatInfo.type ~= "scenario" then
			if not mod.enableGenericTrash or not mod.Options.Enabled then
				return false
			end
			enrolled = true
		end
	end
	if enrolled then return true end
	if private.isRetail and difficulty == 8 then
		-- Blizzard treats the whole key as an encounter, not just its bosses.
		for i = 1, 10 do
			if UnitExists("boss" .. i) then return false end
		end
	elseif IsEncounterInProgress() then
		return false
	end
end

---Per-instance state on Forever. GenericTrashForeverInstances holds the user's explicit choices (true/false);
---nil means the instance follows the default from its addon's X-DBM-GenericTrash .toc field.
---@param mapId number
---@return boolean enabled
---@return boolean isDefault
function DBM:GetGenericTrashInstanceState(mapId)
	local instances = self.Options.GenericTrashForeverInstances
	local choice = instances and instances[mapId]
	if choice ~= nil then
		return choice, false
	end
	for _, addon in ipairs(self.AddOns) do
		if addon.genericTrashDefaults and addon.genericTrashDefaults[mapId] then
			return true, true
		end
	end
	return false, true
end

local function eligible(permission)
	if not optionPrefix then return false end
	if private.isForever then
		-- "Enabled" covers every instance of the type, including future ones.
		return DBM.Options[optionPrefix .. "Enabled"] or (DBM:GetGenericTrashInstanceState(instanceId))
	end
	if not DBM.Options[optionPrefix .. "Enabled"] then return false end
	if difficulty == 8 then
		-- A completed key can retain difficulty 8, including across a UI reload.
		return instanceType == 2 and not completed and C_ChallengeMode.IsChallengeModeActive() and (permission == true or difficulties:IsSeasonalDungeon(instanceId) or DBM.Options.GenericTrashDungeonAllDungeons)
	end
	return permission == true or instanceType ~= 2 or DBM.Options.GenericTrashDungeonAllDungeons
end

function module:Deactivate()
	if registered then
		--if private.isForever and DBM.Options.DebugMode then
		--	DBM:Debug("GenericTrash: unregistering cast events", 3, nil, nil, true, true)
		--end
		self:UnregisterShortTermEvents()
		registered = false
	end
	cancelTimers(retries)
	table.wipe(previous)
	lastTargetTime = nil
	castStates, succeededTimes = nil, nil
end

function module:CheckZone()
	local _, nativeType, difficultyId, _, _, _, _, mapId = GetInstanceInfo()
	local contentType = difficulties:InstanceType(mapId)
	--Try to fill it in if it's still missing from data (InstanceType returns 0, not nil, when missing)
	if contentType == 0 then
		contentType = nativeType == "party" and 2 or nativeType == "raid" and 3 or 0
	end
	if mapId ~= instanceId or difficultyId ~= difficulty or contentType ~= instanceType then
		self:Deactivate()
	end
	difficulty, instanceId, instanceType = difficultyId, mapId, contentType
	optionPrefix = optionPrefixes[instanceType]
	if private.isForever and optionPrefix then
		optionPrefix = instanceType == 2 and "GenericTrashForeverDungeon" or "GenericTrashForeverRaid"
	end
	local extraCategory = private.isForever and "Elite" or instanceType ~= 3 and "Lieutenant"
	if not eligible(bossPermission()) or not (DBM.Options[optionPrefix .. "Cast"] or DBM.Options[optionPrefix .. "Channel"] or (extraCategory and DBM.Options[optionPrefix .. extraCategory])) then
		self:Deactivate()
	elseif not registered then
		self:RegisterShortTermEvents(
			"UNIT_SPELLCAST_START_UNFILTERED",
			"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
			"UNIT_SPELLCAST_CHANNEL_START_UNFILTERED",
			"PLAYER_TARGET_CHANGED",
			"NAME_PLATE_UNIT_ADDED",
			"NAME_PLATE_UNIT_REMOVED"
		)
		if private.isForever then
			self:RegisterShortTermEvents(
				"UNIT_SPELLCAST_STOP_UNFILTERED",
				"UNIT_SPELLCAST_INTERRUPTED_UNFILTERED",
				"UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED",
				"PLAYER_SOFT_ENEMY_CHANGED"
			)
		end
		registered = true
		--if private.isForever and DBM.Options.DebugMode then
		--	DBM:Debug("GenericTrash: registering cast events (" .. optionPrefix .. ")", 3, nil, nil, true, true)
		--end
	end
end

---@param resetEncounter boolean? Clear pending casts and throttles after encounter/module state changes.
function DBM:UpdateGenericTrashOptions(resetEncounter)
	if resetEncounter then
		cancelTimers(retries)
		table.wipe(previous)
		lastTargetTime = nil
		castStates, succeededTimes = nil, nil
	end
	module:CheckZone()
end

function module:QueueZoneChecks()
	cancelTimers(zoneChecks)
	self:Deactivate()
	-- Core refreshes its zone/difficulty at 1/5 seconds; follow it at 2/6.
	for _, delay in ipairs({0, 2, 6}) do
		local timer
		timer = C_Timer.NewTimer(delay, function()
			zoneChecks[timer] = nil
			self:CheckZone()
		end)
		zoneChecks[timer] = true
	end
end

function module:OnModuleLoad()
	self:RegisterEvents("LOADING_SCREEN_DISABLED", "ZONE_CHANGED_NEW_AREA")
	if not private.isForever then
		self:RegisterEvents("CHALLENGE_MODE_START", "CHALLENGE_MODE_RESET", "CHALLENGE_MODE_COMPLETED")
	end
	self:QueueZoneChecks()
end

module.LOADING_SCREEN_DISABLED = module.QueueZoneChecks
module.ZONE_CHANGED_NEW_AREA = module.QueueZoneChecks

function module:CHALLENGE_MODE_START()
	completed = false
	self:QueueZoneChecks()
end

function module:CHALLENGE_MODE_COMPLETED()
	completed = true
	cancelTimers(zoneChecks)
	self:Deactivate()
end

module.CHALLENGE_MODE_RESET = module.CHALLENGE_MODE_COMPLETED

function module:NAME_PLATE_UNIT_REMOVED(unit)
	for timer, token in pairs(retries) do
		if token == unit then
			timer:Cancel()
			retries[timer] = nil
		end
	end
	if castStates then castStates[unit] = nil end
	if succeededTimes then succeededTimes[unit] = nil end
end

module.NAME_PLATE_UNIT_ADDED = module.NAME_PLATE_UNIT_REMOVED

function module:PLAYER_TARGET_CHANGED()
	self:NAME_PLATE_UNIT_REMOVED("target")
end

function module:PLAYER_SOFT_ENEMY_CHANGED()
	self:NAME_PLATE_UNIT_REMOVED("softenemy")
end

local function resolveFilter(isLieutenant, isNonElite)
	local suffix
	if private.isForever then
		suffix = isLieutenant and "EliteFilter" or "StandardFilter"
	else
		suffix = isNonElite and "NonEliteFilter" or isLieutenant and "LieutenantFilter" or "StandardFilter"
	end
	local allowOff = private.isForever and not isLieutenant or not private.isForever and isNonElite
	local key = optionPrefix .. suffix
	local value = DBM.Options[key]
	if value ~= "target" and value ~= "all" and value ~= "messagesAllSoundsTarget" and not (allowOff and value == "off") then
		value = DBM.DefaultOptions[key]
	end
	return value
end

function module:HandleCast(unit, spellID, channel, castBarID, succeeded, retried)
	--local debug = debugUnit(unit)
	--if debug then
	--	debugCast(unit, (succeeded and "succeeded" or channel and "channel" or "cast") .. (retried and " retry received" or " received") .. " (cast bar ID: " .. debugBarID(castBarID) .. ")")
	--end
	if not registered then
		--if debug then debugCast(unit, "rejected: events inactive") end
		return
	end
	if not DBM:IsEnabled() then
		--if debug then debugCast(unit, "rejected: DBM disabled") end
		return
	end
	local permission = bossPermission()
	--if debug then debugCast(unit, "boss permission: " .. tostring(permission)) end
	if not eligible(permission) then
		--if debug then debugCast(unit, "rejected: zone/options ineligible") end
		self:Deactivate()
		return
	end
	if permission == false then
		--if debug then debugCast(unit, "rejected: boss permission denied") end
		return
	end
	-- Event unit tokens are public; spell/cast identities may be opaque.
	-- During enrolled Forever bosses, SUCCEEDED events reaching here with a cast bar had no START/CHANNEL on this token.
	if succeeded and (DBM:issecretvalue(castBarID) or (not (private.isForever and permission == true) and castBarID ~= nil and castBarID ~= false)) then
		--if debug then debugCast(unit, "rejected: succeeded event has a cast bar ID") end
		return
	end
	-- Unfiltered events may include compound tokens whose comparisons are secret.
	if unit ~= "target" and unit ~= "softenemy" and not unit:find("^nameplate%d+$") and not unit:find("^boss%d+$") then return end
	local classification = UnitClassification(unit)
	local isNonElite = classification == "normal" or classification == "rare" or classification == "minus"
	local level = UnitLevel(unit)
	local isBossLevel = level == -1
	local isLieutenant
	if private.isForever then
		--Filter alerts for mobs that are 15 or more levels less than player, to avoid spam when farming low level dungeons
		if not isBossLevel and level <= private.playerLevel - 15 then
			--if debug then debugCast(unit, "rejected: unit level too low") end
			return
		end
		if not isNonElite and classification ~= "elite" and classification ~= "rareelite" and classification ~= "worldboss" then
			--if debug then debugCast(unit, "rejected: unsupported classification") end
			return
		end
		isLieutenant = not isNonElite
	else
		local playerLevel = private.playerLevel
		isLieutenant = level == playerLevel + 1 or level == playerLevel + 2 or isBossLevel
		if (level < playerLevel - 3 or level > playerLevel) and not isLieutenant then
			--if debug then debugCast(unit, "rejected: unsupported unit level") end
			return
		end
		-- Raid trash uses standard settings regardless of supported mob level.
		isLieutenant = isLieutenant and instanceType ~= 3
		if not isNonElite and classification ~= "elite" and classification ~= "rareelite" then
			--if debug then debugCast(unit, "rejected: unsupported classification") end
			return
		end
	end
	local filter = resolveFilter(isLieutenant, isNonElite)
	if filter == "off" then
		--if debug then debugCast(unit, "rejected: unit filter off") end
		return
	end
	-- Unfiltered cast events report a soft-targeted unit as softenemy instead of target/nameplate.
	local softEnemy = unit == "softenemy"
	local bossPriority = private.isForever and isBossLevel
	if not bossPriority and not (permission == true and unit:find("^boss%d+$")) then
		if filter == "target" then
			if unit ~= "target" and not (softEnemy and UnitIsUnit("target", unit)) then
				--if debug then debugCast(unit, "rejected: target-only unit filter") end
				return
			end
		elseif not softEnemy and not unit:find("^nameplate") then
			--if debug then debugCast(unit, "rejected: nameplate-only unit filter") end
			return
		end
	end
	local category = optionPrefix .. (channel and "Channel" or isLieutenant and (private.isForever and "Elite" or "Lieutenant") or "Cast")
	if not DBM.Options[category] then
		--if debug then debugCast(unit, "rejected: category disabled (" .. category .. ")") end
		return
	end
	if DBM.Options.DontShowBossAnnounces or DBM.Options.HideDBMWarnings then
		--if debug then debugCast(unit, "rejected: global warnings disabled") end
		return
	end
	if not UnitIsEnemy("player", unit) then
		--if debug then debugCast(unit, "rejected: unit is not an enemy") end
		return
	end
	-- Private core modules do not inherit DBMMod helpers; use its restricted unit-token path.
	if not bossModPrototype:CheckBossDistance(unit, nil, nil, 48, false, true) then
		--if debug then debugCast(unit, "rejected: range check failed") end
		return
	end
	if not UnitAffectingCombat(unit) then
		--if debug then debugCast(unit, retried and "rejected: unit still not in combat after retry" or "deferred: unit not in combat; queuing retry") end
		if not retried then
			local timer
			timer = C_Timer.NewTimer(0.05, function()
				retries[timer] = nil
				self:HandleCast(unit, spellID, channel, castBarID, succeeded, true)
			end)
			retries[timer] = unit
		end
		return
	end

	local unitIsTarget = UnitIsUnit("target", unit)
	local durationKey = optionPrefix .. "ThrottleDuration"
	local duration = DBM.Options[durationKey]
	if type(duration) ~= "number" or duration < 1 or duration > 5 or duration % 0.5 ~= 0 then
		duration = DBM.DefaultOptions[durationKey]
	end
	local now = GetTime()
	local castKind = succeeded and "succeeded" or channel and "channel" or "cast"
	if unitIsTarget then
		-- The target may also arrive as softenemy; suppress the second token's report of the same cast.
		if lastTargetTime == now and lastTargetKind == castKind and lastTargetUnit ~= unit then
			--if debug then debugCast(unit, "rejected: duplicate target token") end
			return
		end
		lastTargetTime, lastTargetKind, lastTargetUnit = now, castKind, unit
	end
	local targetPriority = unitIsTarget or bossPriority
	local shouldAlert = targetPriority or now - (previous[category] or -math.huge) > duration
	if not shouldAlert and DBM.Options[optionPrefix .. "ThrottleType"] ~= "sounds" then
		--if debug then debugCast(unit, "rejected: message throttle") end
		return
	end
	if shouldAlert and not targetPriority then
		previous[category] = now
	end
	local useSound = shouldAlert and (targetPriority or filter ~= "messagesAllSoundsTarget")
	--if debug then debugCast(unit, useSound and "warning dispatch: with sound" or "warning dispatch: silent") end
	DBM:AddSecretGenericWarning(unit, spellID, channel and 3 or isLieutenant and 4 or 2, useSound, DBM.Options[optionPrefix .. "ShowTargets"])
	--if debug then debugCast(unit, "warning dispatch completed") end
end

-- Track events by token and receipt frame without comparing cast-bar IDs.
-- Returns true when a START/CHANNEL reports a cast whose SUCCEEDED already arrived this frame.
local function beginCast(unit, castBarID)
	local now = GetTime()
	castStates = castStates or {}
	castStates[unit] = true
	if succeededTimes and succeededTimes[unit] == now then
		--if debugUnit(unit) then debugCast(unit, "rejected: start follows same-frame succeeded (cast bar ID: " .. debugBarID(castBarID) .. ")") end
		return true
	end
end

local function endCast(unit)
	if castStates and castStates[unit] == true then
		castStates[unit] = GetTime()
	end
end

function module:UNIT_SPELLCAST_START_UNFILTERED(unit, _, spellID, castBarID)
	if private.isForever and beginCast(unit, castBarID) then return end
	self:HandleCast(unit, spellID, false, castBarID)
end

function module:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(unit, _, spellID, castBarID)
	-- Bosses rarely change tokens mid-cast; trash target swaps would split a cast across tokens.
	if private.isForever and not DBM:issecretvalue(castBarID) and castBarID ~= nil and castBarID ~= false and bossPermission() == true then
		local now = GetTime()
		local state = castStates and castStates[unit]
		-- STOP can precede SUCCEEDED in the same frame when a cast completes.
		if state == true or state == now then
			castStates[unit] = nil
			--if debugUnit(unit) then debugCast(unit, "rejected: succeeded completes a reported cast (cast bar ID: " .. debugBarID(castBarID) .. ")") end
			return
		end
		succeededTimes = succeededTimes or {}
		succeededTimes[unit] = now
	end
	self:HandleCast(unit, spellID, false, castBarID, true)
end

function module:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(unit, _, spellID, castBarID)
	if private.isForever and beginCast(unit, castBarID) then return end
	self:HandleCast(unit, spellID, true, castBarID)
end

function module:UNIT_SPELLCAST_STOP_UNFILTERED(unit, _, _, castBarID)
	--if debugUnit(unit) and castStates and castStates[unit] == true and bossPermission() == true then
	--	debugCast(unit, "stop received (cast bar ID: " .. debugBarID(castBarID) .. ")")
	--end
	endCast(unit)
end

function module:UNIT_SPELLCAST_INTERRUPTED_UNFILTERED(unit, _, _, _, castBarID)
	--if debugUnit(unit) and castStates and castStates[unit] == true and bossPermission() == true then
	--	debugCast(unit, "interrupted received (cast bar ID: " .. debugBarID(castBarID) .. ")")
	--end
	endCast(unit)
end

function module:UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED(unit, _, _, _, castBarID)
	--if debugUnit(unit) and castStates and castStates[unit] == true and bossPermission() == true then
	--	debugCast(unit, "channel stop received (cast bar ID: " .. debugBarID(castBarID) .. ")")
	--end
	endCast(unit)
end
