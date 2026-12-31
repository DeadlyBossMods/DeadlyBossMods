---@class DBMCoreNamespace
local private = select(2, ...)

---@class DBM
local DBM = private:GetPrototype("DBM")

---@class DBMMod
local bossModPrototype = private:GetPrototype("DBMMod")

local scheduler = private:GetModule("DBMScheduler")
local tableUtils = private:GetPrototype("TableUtils")

---@type table<string, DBMMod>
local modsById = setmetatable({}, {__mode = "v"})
local mt = {__index = bossModPrototype}

-- The definition of DBM mods is unfortunately spread out across multiple files and functions.
-- This class definition defines some fields that are either expected to be set by a mod implementation directly
-- or are set by helper functions in DBM.

---@class DBMMod
---@field OnCombatStart fun(self: DBMMod, delay: number, startedByCastOrRegenDisabledOrMessage: boolean, startedByEncounter: boolean)
---@field OnLimitedCombatStart fun(self: DBMMod, delay: number, startedByCastOrRegenDisabledOrMessage: boolean, startedByEncounter: boolean)
---@field OnCombatEnd fun(self: DBMMod, wipe: boolean, delayedSecondCall: boolean?)
---@field StartEngageTimers fun(self: DBMMod, guid: string, cid: number, delay: number, uID: string)
---@field OnLeavingCombat fun()
---@field EnteringZoneCombat fun(self: DBMMod)
---@field LeavingZoneCombat fun(self: DBMMod)
---@field OnSync fun(self: DBMMod, event: string, ...: string)
---@field OnBWSync fun(self: DBMMod, msg: string, extra: string, sender: string) Used to Snoop Bigwigs comms when maintaining compat between DBM and BW on boss fights
---@field OnTranscriptorSync fun(self: DBMMod, msg: string, sender: string) Used to snoop RAID_BOSS_WHISPER event syncs sent by both DBM and BigWigs
---@field OnInitialize fun(self: DBMMod, mod: DBMMod)
---@field OnTimerRecovery fun(self: DBMMod)
---@field CustomHealthUpdate fun(self: DBMMod): string
---@field Options table<string, any>
---@field DefaultOptions table<string, any>
---@field warnings? DBMWarning[]
---@field stats ModStats
---@field registeredUnitEvents table<string, integer>?
---@field bossHealthUpdateTime number?
---@field isTrashModBossFightAllowed boolean? Used to flag a trash mod that is continue firing events during a boss fight (should be true in all M+ mods)
---@field respawnTime number? Time until the boss respawns after ENCOUNTER_END event
---@field noStatistics boolean? Used in modules that should not have stats panels such as trash mods
---@field logsNeeded boolean? Show a contribution link when combat ends.
---@field statTypes string?
---@field upgradedMPlus boolean? Used to flag a dungeon that used to be a challenge mode in MoP or WoD but has since upgraded to M+
---@field onlyHighest boolean?
---@field soloChallenge boolean?
---@field enableGenericTrash boolean? Permits generic warnings only while this enabled boss mod is in combat.
---@field disableHealthCombat boolean?
---@field isCustomMod boolean?
---@field lastKillTime number? Timestamp of the most recent completed combat.
---@field lastWipeTime number? Timestamp of the most recent wiped combat.
---@field sendMainBossGUID boolean? Used to force enable nameplate timers for main boss
---@field paSounds table<number|string, number[]>?
---@field pendingPASoundsByZone table<number, table<integer, table>>?
---@field tlCountValue number? Cached encounter timeline countdown highlight duration (5000 or 10000 ms).

---@param name string|number Name of mod is usually journalID for auto translation or a unique string
---@param modId string? Must match parent module name (ie DBM-Party-Classic) or it won't appear in GUI
---@param modSubTab number? Defines sub tab for mod in GUI
---@param instanceId number? Encounter Journal Instance ID
---@param nameModifier number|function?
function DBM:NewMod(name, modId, modSubTab, instanceId, nameModifier)
	name = tostring(name) -- the name should never be a number of something as it confuses sync handlers that just receive some string and try to get the mod from it
	if name == "DBM-ProfilesDummy" then return {} end
	if modsById[name] then error("DBM:NewMod(): Mod names are used as IDs and must therefore be unique.", 2) end
	---@type table?
	local addon = nil
	for _, v in ipairs(self.AddOns) do
		if v.modId == modId then
			addon = v
			break
		end
	end
	---@class DBMMod
	local obj = setmetatable(
		{
			---@type table<string, any>
			Options = {
				Enabled = true,
			},
			---@type table<string, any>
			DefaultOptions = {
				Enabled = true,
			},
			subTab = modSubTab,
			optionCategories = {
			},
			categorySort = {"announce", "announceother", "announcepersonal", "announcerole", "specialannounce", "timer", "sound", "yell", "nameplate", "paura", "icon", "misc"},
			id = name,
			announces = {},
			specwarns = {},
			timers = {},
			yells = {},
			vb = {},
			iconRestore = {},
			modId = modId,
			instanceId = instanceId,
			revision = 0,
			SyncThreshold = 8,
			localization = self:GetModLocalization(name),
			groupSpells = {},
			groupOptions = tableUtils.orderedTable(),
			addon = addon,
			inCombat = false,
			isTrashMod = false,
			isDummyMod = false,
		},
		mt
	)
	if addon and (addon.type == "RAID" or addon.type == "LAIR") and C_InstanceEncounter and C_InstanceEncounter.IsEncounterSuppressingRelease then
		obj.Options.AutoRelease = false
		obj.DefaultOptions.AutoRelease = false
	end

	local encounterId = tonumber(name)
	if encounterId and EJ_GetEncounterInfo and EJ_GetEncounterInfo(encounterId) then
		local t = EJ_GetEncounterInfo(encounterId)
		if type(nameModifier) == "number" then--Get name form EJ_GetCreatureInfo
			t = select(2, EJ_GetCreatureInfo(nameModifier, tonumber(name)))
		elseif type(nameModifier) == "function" then--custom name modify function
			t = nameModifier(t or name)
		else--default name modify
			t = tostring(t)
			t = string.split(",", t or name)
		end
		obj.localization.general.name = t or name
		obj.modelId = select(4, EJ_GetCreatureInfo(1, tonumber(name)))
	elseif name:match("z%d+") then
		local t = GetRealZoneText(tonumber(string.sub(name, 2)))
		if type(nameModifier) == "number" then--do nothing
		elseif type(nameModifier) == "function" then--custom name modify function
			t = nameModifier(t or name)
		else--default name modify
			t = string.split(",", t or name)
		end
		obj.localization.general.name = t or name
	elseif name:match("m%d+") then
		local t = C_Map.GetMapInfo(tonumber(name:sub(2)) or 0)
		local nameStr = t and t.name
		if type(nameModifier) == "number" then--do nothing
		elseif type(nameModifier) == "function" then--custom name modify function
			nameStr = nameModifier(nameStr or name)
		else--default name modify
			nameStr = string.split(",", nameStr or name)
		end
		obj.localization.general.name = nameStr or name
	elseif name:match("d%d+") then
		local t = self:GetDungeonInfo(string.sub(name, 2))
		if type(nameModifier) == "number" then--do nothing
		elseif type(nameModifier) == "function" then--custom name modify function
			t = nameModifier(t or name)
		else--default name modify
			t = string.split(",", t or obj.localization.general.name or name)
		end
		obj.localization.general.name = t or name
	elseif not rawget(obj.localization.general, "name") then
		obj.localization.general.name = name
	end
	tinsert(self.Mods, obj)
	if modId then
		self.ModLists[modId] = self.ModLists[modId] or {}
		tinsert(self.ModLists[modId], name)
	end
	modsById[name] = obj
	obj:SetZone()
	return obj
end

---@param name string|number
---@return DBMMod
function DBM:GetModByName(name)
	return modsById[tostring(name)]
end


bossModPrototype.RegisterEvents = DBM.RegisterEvents
bossModPrototype.RegisterSafeEvents = DBM.RegisterSafeEvents
bossModPrototype.UnregisterInCombatEvents = DBM.UnregisterInCombatEvents
bossModPrototype.AddMsg = DBM.AddMsg
bossModPrototype.RegisterShortTermEvents = DBM.RegisterShortTermEvents
bossModPrototype.UnregisterShortTermEvents = DBM.UnregisterShortTermEvents

---Opt this boss mod into generic cast warnings while its encounter is active and enabled.
---May be called at module load or combat start; does not change user options.
---Enrolled boss unit tokens bypass target/nameplate selection, not category or safety filters.
---Permission automatically stops when the mod leaves the active combat list or is disabled.
function bossModPrototype:EnableGenericTrash()
	if self.enableGenericTrash then return end
	self.enableGenericTrash = true
	if self.inCombat and DBM.UpdateGenericTrashOptions then
		DBM:UpdateGenericTrashOptions(true)
	end
end

---Default this raid/lair boss mod's per-boss "Auto Release" (on wipe) option to enabled.
---No-op for mods that don't support the option (other addon types or clients without the release API).
function bossModPrototype:SetAutoReleaseDefault()
	if self.DefaultOptions.AutoRelease == nil then return end
	self.DefaultOptions.AutoRelease = true
	self.Options.AutoRelease = true
end

function bossModPrototype:SetZone(...)
	if select("#", ...) == 0 then
		self.zones = {}
		if self.addon and self.addon.mapId then
			for _, v in ipairs(self.addon.mapId) do
				self.zones[v] = true
			end
		end
	elseif select(1, ...) ~= DBM_DISABLE_ZONE_DETECTION then
		self.zones = {}
		for i = 1, select("#", ...) do
			self.zones[select(i, ...)] = true
		end
	else -- disable zone detection
		self.zones = nil
	end
end

function bossModPrototype:Toggle()
	if self.Options.Enabled then
		self:DisableMod()
	else
		self:EnableMod()
	end
end

function bossModPrototype:EnableMod()
	self.Options.Enabled = true
	private.updateFunctionsDirty = true
	-- Ensure scheduler is running if this mod has an update handler
	if private.updateFunctions[self] then
		scheduler:StartScheduler()
	end
	if self.inCombat and DBM.UpdateGenericTrashOptions then
		DBM:UpdateGenericTrashOptions(true)
	end
end

function bossModPrototype:DisableMod()
	self:Stop()
	self.Options.Enabled = false
	private.updateFunctionsDirty = true
	if self.inCombat and DBM.UpdateGenericTrashOptions then
		DBM:UpdateGenericTrashOptions(true)
	end
end

---@param killNameplates boolean? Should only be called by trash mods. Bosses should never call this
function bossModPrototype:Stop(killNameplates)
	for _, v in ipairs(self.timers) do
		v:Stop()
	end
	if self.warnings then self:ClearPendingWarnings() end
	if killNameplates then
		DBM:FireEvent("DBM_NameplateStopAll")
	end
	self:Unschedule()
end

function bossModPrototype:SetUsedIcons(...)
	self.usedIcons = {}
	for i = 1, select("#", ...) do
		self.usedIcons[select(i, ...)] = true
	end
end

function bossModPrototype:RegisterOnUpdateHandler(func, interval)
	if type(func) ~= "function" then return end
	DBM:Debug("Registering RegisterOnUpdateHandler")
	scheduler:StartScheduler()
	self.elapsed = 0
	self.updateInterval = interval or 0
	private.updateFunctions[self] = func
	private.updateFunctionsDirty = true
end

function bossModPrototype:UnregisterOnUpdateHandler()
	self.elapsed = nil
	self.updateInterval = nil
	private.updateFunctions[self] = nil
	private.updateFunctionsDirty = true
end

---Set the stage number.
---<br>Use 0 to auto increment by 1
---<br>Use 0.5 to auto increment by 0.5
---@param stage number
function bossModPrototype:SetStage(stage)
	if stage == 0 then--Increment request instead of hard value
		if not self.vb.phase then return end--Person DCed mid fight and somehow managed to perfectly time running SetStage with a value of 0 before getting variable recovery
		self.vb.phase = self.vb.phase + 1
	elseif stage == 0.5 then--Half Increment request instead of hard value
		self.vb.phase = self.vb.phase + 0.5
	else
		self.vb.phase = stage
	end
	--Separate variable to use SetStage totality for very niche weak aura practices
	if not self.vb.stageTotality then
		self.vb.stageTotality = 0
	end
	self.vb.stageTotality = self.vb.stageTotality + 1
	if self.inCombat then--Safety, in event mod manages to run any phase change calls out of combat/during a wipe we'll just safely ignore it
		DBM:FireEvent("DBM_SetStage", self, self.id, self.vb.phase, self.multiEncounterPullDetection and self.multiEncounterPullDetection[1] or self.encounterId, self.vb.stageTotality)--Mod, modId, Stage, Encounter Id (if available), total number of times SetStage has been called since combat start
		--Note, some encounters have more than one encounter Id, for these encounters, the first ID from mod is always returned regardless of actual engage ID triggered fight
		DBM:Debug("DBM_SetStage: " .. self.vb.phase .. "/" .. self.vb.stageTotality, nil, nil, nil, true)
	end
end

---If args are passed, returns true or false for specific Stage
---<br>If no args given, just returns current stage and stage total
---@meta
---@alias stageChecks
---|0: 0 or nil for current stage match
---|1: 1 for less than check
---|2: 2 for greater than check
---|3: 3 not equal check
---@param stage number? stage value to checkf or true/false rules
---@param checkType stageChecks|nil
---@param useTotal boolean? uses stage total instead of current
function bossModPrototype:GetStage(stage, checkType, useTotal)
	local currentStage, currentTotal = self.vb.phase or 0, self.vb.stageTotality or 0
	if stage then
		checkType = checkType or 0--Optional pass if just an exact match check
		if (checkType == 0) and (useTotal and currentTotal or currentStage) == stage then
			return true
		elseif (checkType == 1) and (useTotal and currentTotal or currentStage) < stage then
			return true
		elseif (checkType == 2) and (useTotal and currentTotal or currentStage) > stage then
			return true
		elseif (checkType == 3) and (useTotal and currentTotal or currentStage) ~= stage then
			return true
		end
		return false
	else
		return currentStage, currentTotal--This api doesn't need encounter Id return, since this is the local mod prototype version, which means it's already linked to specific encounter
	end
end

---Used to flag an event during a boss fight that affects Raid affixes
---@param eventType number 0 = Stop, 1 = Start, 2 = extend due to spell queue/delay
---@param stage number?
---@param timeAdjust number? Used to define extend amount for eventType 2
---@param spellDebit boolean? The extended timer is debited from next cast
function bossModPrototype:AffixEvent(eventType, stage, timeAdjust, spellDebit)
	if self.inCombat then--Safety, in event mod manages to run any phase change calls out of combat/during a wipe we'll just safely ignore it
		DBM:FireEvent("DBM_AffixEvent", self, self.id, eventType, self.multiEncounterPullDetection and self.multiEncounterPullDetection[1] or self.encounterId, stage or 1, timeAdjust, spellDebit)--Mod, modId, type (0 end, 1, begin, 2, timerExtend), Encounter Id (if available), stage, amount of time to extend to, spellDebit, whether to subtrack the previous extend arg from next timer
	end
end

local function addIdsToExistingEvent(event, ...)
	for i = 1, select("#", ...) do
		local id = select(i, ...)
		if not event:match(" " .. id .. " ") and not event:match(" " .. id .. "$") then
			event = event .. " " .. id
		end
	end
	return event
end

---@param ... DBMEvent|string
function bossModPrototype:RegisterEventsInCombat(...)
	if self.inCombatOnlyEvents and select("#", ...) > 1 then
		geterrorhandler()("combat events already set")
	end
	if self.inCombatOnlyEvents then
		-- Special case: allow registrating additional events if you do it one-by-one (check in the abort above)
		-- FIXME: allow this in general if we end up keeping the new event handlers
		local event = ...
		local prefix, ids = string.split(" ", event, 2)
		for i, v in ipairs(self.inCombatOnlyEvents) do
			if string.split(" ", v, 2) == prefix then
				-- Warning: Registering an event twice with different spell IDs will not work -- it will trigger the handler twice for both IDs
				-- This is kinda annoying to fix in the handler, so we instead modify the existing event definition here.
				self.inCombatOnlyEvents[i] = addIdsToExistingEvent(v, string.split(" ", ids))
				return
			end
		end
		self.inCombatOnlyEvents[#self.inCombatOnlyEvents + 1] = event
	else
		self.inCombatOnlyEvents = {...}
	end
	for k, v in ipairs(self.inCombatOnlyEvents) do
		if v:sub(0, 5) == "UNIT_" and v:sub(-11) ~= "_UNFILTERED" and not v:find(" ") and v ~= "UNIT_DIED" and v ~= "UNIT_DESTROYED" then
			-- legacy event, oh noes
			self.inCombatOnlyEvents[k] = v .. " boss1 boss2 boss3 boss4 boss5 target focus"
		end
	end
end

---@param ... DBMEvent|string
function bossModPrototype:RegisterSafeEventsInCombat(...)
	if self.inCombatOnlySafeEvents and select("#", ...) > 1 then
		geterrorhandler()("combat events already set")
	end
	if self.inCombatOnlySafeEvents then
		-- Special case: allow registrating additional events if you do it one-by-one (check in the abort above)
		-- FIXME: allow this in general if we end up keeping the new event handlers
		local event = ...
		local prefix, ids = string.split(" ", event, 2)
		for i, v in ipairs(self.inCombatOnlySafeEvents) do
			if string.split(" ", v, 2) == prefix then
				-- Warning: Registering an event twice with different spell IDs will not work -- it will trigger the handler twice for both IDs
				-- This is kinda annoying to fix in the handler, so we instead modify the existing event definition here.
				self.inCombatOnlySafeEvents[i] = addIdsToExistingEvent(v, string.split(" ", ids))
				return
			end
		end
		self.inCombatOnlySafeEvents[#self.inCombatOnlySafeEvents + 1] = event
	else
		self.inCombatOnlySafeEvents = {...}
	end
	for k, v in ipairs(self.inCombatOnlySafeEvents) do
		if v:sub(0, 5) == "UNIT_" and v:sub(-11) ~= "_UNFILTERED" and not v:find(" ") and v ~= "UNIT_DIED" and v ~= "UNIT_DESTROYED" then
			-- legacy event, oh noes
			self.inCombatOnlySafeEvents[k] = v .. " boss1 boss2 boss3 boss4 boss5 target focus"
		end
	end
end

---Used to filter casts from non combat units
---@param sourceGUID string
---@param customunitID string? if provided, makes check require GUID match this unitID (such as "target")
---@param loose boolean? In a loose check, this just checks if we're in combat and alone. Designed for solo runs like torghast or delves
---@param allowFriendly boolean?
---@param strict boolean? Used for even more strict filtering that makes it also require player themselves are in combat (usually used in outdoor world such as timeless isle)
---@return boolean
function bossModPrototype:IsValidWarning(sourceGUID, customunitID, loose, allowFriendly, strict)
	if self:MidRestrictionsActive() then return true end--GUID checks not allowed in Midnight+ during combat
	if loose and InCombatLockdown() and GetNumGroupMembers() < 2 then return true end
	if customunitID then
		if UnitExists(customunitID) and UnitGUID(customunitID) == sourceGUID and UnitAffectingCombat(customunitID) and (allowFriendly or not UnitIsFriend("player", customunitID)) then return true end
	else
		local unitId = DBM:GetUnitIdFromGUID(sourceGUID)
		if unitId and UnitExists(unitId) and UnitAffectingCombat(unitId) and (allowFriendly or not UnitIsFriend("player", unitId)) then
			if strict and not InCombatLockdown() then
				return false
			else
				return true
			end
		end
	end
	return false
end

function bossModPrototype:IsCriteriaCompleted(criteriaIDToCheck)
	if not private.isRetail and not private.isMop then
		print("bossModPrototype:IsCriteriaCompleted should not be called in classic, report this message")
		return false
	end
	if not criteriaIDToCheck then
		error("usage: mod:IsCriteriaComplected(criteriaId)")
		return false
	end
	local _, _, numCriteria = C_Scenario.GetStepInfo()
	local GetCriteriaInfo = C_ScenarioInfo.GetCriteriaInfo or C_Scenario.GetCriteriaInfo
	for i = 1, numCriteria do
		local info, _, criteriaCompleted, _, _, _, _, _, criteriaID = GetCriteriaInfo(i)
		--Quick/lazy fix for War Within. Cleanup later when all clients are updated
		if type(info) == "table" then
			criteriaCompleted = info.completed
			criteriaID = info.criteriaID
		end
		if criteriaID and criteriaID == criteriaIDToCheck and criteriaCompleted then
			return true
		end
	end
	return false
end

---Used to restrict enclosed code to only run if player is under a certain latency threshold
---@param custom number? Custom latency threshold to check against, otherwise global threshold is used
---@return boolean
function bossModPrototype:LatencyCheck(custom)
	return select(4, GetNetStats()) < (custom or DBM.Options.LatencyThreshold)
end

bossModPrototype.IconNumToString = DBM.IconNumToString
bossModPrototype.IconNumToTexture = DBM.IconNumToTexture
bossModPrototype.AntiSpam = DBM.AntiSpam
bossModPrototype.HasMapRestrictions = DBM.HasMapRestrictions
bossModPrototype.GetUnitCreatureId = DBM.GetUnitCreatureId
bossModPrototype.GetCIDFromGUID = DBM.GetCIDFromGUID
bossModPrototype.IsCreatureGUID = DBM.IsCreatureGUID
bossModPrototype.GetUnitIdFromCID = DBM.GetUnitIdFromCID
bossModPrototype.GetUnitIdFromGUID = DBM.GetUnitIdFromGUID
bossModPrototype.CheckNearby = DBM.CheckNearby
bossModPrototype.GetUnitMinMaxRange = DBM.GetUnitMinMaxRange
bossModPrototype.GetGossipID = DBM.GetGossipID
bossModPrototype.SelectMatchingGossip = DBM.SelectMatchingGossip
bossModPrototype.SelectGossip = DBM.SelectGossip

do
	local bossCache = {}
	local lastTank

	---Returns current name and unitID of person tanking requested target if possible, false otherwise
	---@param cidOrGuid number|string
	function bossModPrototype:GetCurrentTank(cidOrGuid)
		if self:MidRestrictionsActive() then return false end--GUID checks not allowed in Midnight+ during combat
		if lastTank and GetTime() - (bossCache[cidOrGuid] or 0) < 2 then -- return last tank within 2 seconds of call
			return lastTank
		else
			cidOrGuid = cidOrGuid or self.creatureId--GetBossTarget supports GUID or CID and it will automatically return correct values with EITHER ONE
			local uId
			local _, fallbackuId, mobuId = self:GetBossTarget(cidOrGuid)
			if mobuId then--Have a valid mob unit ID
				--First, use trust threat more than fallbackuId and see what we pull from it first.
				--This is because for GetCurrentTank we want to know who is tanking it, not who it's targeting.
				local unitId = (IsInRaid() and "raid") or "party"
				for i = 0, GetNumGroupMembers() do
					local id = (i == 0 and "target") or unitId .. i
					local tanking, status = UnitDetailedThreatSituation(id, mobuId)--Tanking may return 0 if npc is temporarily looking at an NPC (IE fracture) but status will still be 3 on true tank
					if tanking or (status == 3) then uId = id end--Found highest threat target, make them uId
					if uId then break end
				end
				--Did not get anything useful from threat, so use who the boss was looking at, at time of cast (ie fallbackuId)
				if fallbackuId and not uId then
					uId = fallbackuId
				end
			end
			if uId then--Now we have a valid uId
				bossCache[cidOrGuid] = GetTime()
				lastTank = UnitName(uId)
				return lastTank, uId
			end
			return false
		end
	end
end

--Now this function works perfectly. But have some limitation due to DBM.RangeCheck:GetDistance() function.
--Unfortunely, DBM.RangeCheck:GetDistance() function cannot reflects altitude difference. This makes range unreliable.
--So, we need to cafefully check range in difference altitude (Especially, tower top and bottom)
do
	local rangeCache = {}
	local rangeUpdated = {}
	local IsItemInRange = C_Item and C_Item.IsItemInRange or IsItemInRange

	---Used when we want to alert or filter based on proximity to the casting boss
	---@param cidOrGuid number|string? Creature ID, GUID, or direct unit token (such as "boss1").
	---@param onlyBoss boolean? Used when you only need to check "boss" unitids
	---@param itemId number? Explicit item override; omit to select a client-appropriate item from RangeCheck.
	---@param distance number? Desired range in yards when itemId is omitted; defaults to 48, rounds up to an item-backed range, and caps at the client's maximum.
	---@param defaultReturn boolean? Fallback return if all checks fail (whether a failure returns true or false)
	---@param restrictedCheck boolean? Requires a direct unit token and forbids CID/GUID lookups and tank-distance fallback.
	---@return boolean
	function bossModPrototype:CheckBossDistance(cidOrGuid, onlyBoss, itemId, distance, defaultReturn, restrictedCheck)
		if not DBM.Options.DontShowFarWarnings then return true end--Global disable.
		if restrictedCheck and (type(cidOrGuid) == "string" and UnitExists(cidOrGuid)) then
			--IsItemInRange permits secret units. Pass the unit through without inspecting its identity.
			--Direct tokens never enter the CID/GUID-based tank fallback, even outside restrictions.
			itemId = itemId or DBM.RangeCheck:GetItemIdForRange(distance)
			local inRange = IsItemInRange(itemId, cidOrGuid)
			if inRange == nil then return (defaultReturn == nil) or defaultReturn end
			return inRange
		end
		if self:MidRestrictionsActive() then return true end--CID/GUID checks and tank fallback are not allowed during restrictions.
		cidOrGuid = cidOrGuid or self.creatureId
		local uId
		if type(cidOrGuid) == "number" then--CID passed
			uId = DBM:GetUnitIdFromCID(cidOrGuid, onlyBoss)
		else--GUID
			uId = DBM:GetUnitIdFromGUID(cidOrGuid, onlyBoss)
		end
		if uId then
			if not UnitIsFriend("player", uId) then--API only allowed on hostile unit
				itemId = itemId or DBM.RangeCheck:GetItemIdForRange(distance)
				local inRange = IsItemInRange(itemId, uId)
				if inRange ~= nil then--IsItemInRange was a success if it returned true or false, if it failed it returns nil
					return inRange
				else--IsItemInRange doesn't work on all bosses/npcs, but tank checks do
					DBM:Debug("CheckBossDistance failed on IsItemInRange due to bad check/unitId: " .. cidOrGuid, 2)
					return self:CheckTankDistance(cidOrGuid, distance, onlyBoss, defaultReturn)--Return tank distance check fallback
				end
			else--Non hostile, immediately forward to very gimped TankDistance check (43 yards within tank target)
				DBM:Debug("CheckBossDistance failed on IsItemInRange due to friendly unit: " .. cidOrGuid, 2)
				return self:CheckTankDistance(cidOrGuid, distance, onlyBoss, defaultReturn)--Return tank distance check fallback
			end
		end
		DBM:Debug("CheckBossDistance failed on uId for: " .. cidOrGuid, 2)
		return (defaultReturn == nil) or defaultReturn--When we simply can't figure anything out, return true and allow warnings using this filter to fire
	end

	---This is still restricted because it uses friendly api, which isn't available to us in combat
	---@param cidOrGuid number|string
	---@param onlyBoss boolean? Used when you only need to check "boss" unitids
	---@param defaultReturn boolean? Fallback return if all checks fail (whether a failure returns true or false)
	---@return boolean
	function bossModPrototype:CheckTankDistance(cidOrGuid, _, onlyBoss, defaultReturn)--distance
		if not DBM.Options.DontShowFarWarnings then return true end--Global disable.
		--distance = distance or 43--Basically unused
		if rangeCache[cidOrGuid] and (GetTime() - (rangeUpdated[cidOrGuid] or 0)) < 2 then -- return same range within 2 sec call
			return rangeCache[cidOrGuid]
		else
			cidOrGuid = cidOrGuid or self.creatureId--GetBossTarget supports GUID or CID and it will automatically return correct values with EITHER ONE
			local uId
			local _, fallbackuId, mobuId = self:GetBossTarget(cidOrGuid, onlyBoss)
			if mobuId then--Have a valid mob unit ID
				--First, use trust threat more than fallbackuId and see what we pull from it first.
				--This is because for CheckTankDistance we want to know who is tanking it, not who it's targeting.
				local unitId = (IsInRaid() and "raid") or "party"
				for i = 0, GetNumGroupMembers() do
					local id = (i == 0 and "target") or unitId .. i
					local tanking, status = UnitDetailedThreatSituation(id, mobuId)--Tanking may return 0 if npc is temporarily looking at an NPC (IE fracture) but status will still be 3 on true tank
					if tanking or (status == 3) then uId = id end--Found highest threat target, make them uId
					if uId then break end
				end
				--Did not get anything useful from threat, so use who the boss was looking at, at time of cast (ie fallbackuId)
				if fallbackuId and not uId then
					uId = fallbackuId
				end
			end
			if uId then--Now we have a valid uId
				if UnitIsUnit("player", uId) then return true end--If "player" is target, avoid doing any complicated stuff
				if not UnitIsPlayer(uId) then
					local inRange2, checkedRange = UnitInRange(uId)--43
					if checkedRange then--checkedRange only returns true if api worked, so if we get false, true then we are not near npc
						rangeCache[cidOrGuid] = inRange2
						return inRange2
					else--Its probably a totem or just something we can't assess. Fall back to no filtering
						rangeCache[cidOrGuid] = true
						return true
					end
				end
				--Return true as safety
				rangeCache[cidOrGuid] = true
				return true
			end
			DBM:Debug("CheckTankDistance failed on uId for: " .. cidOrGuid, 2)
			return (defaultReturn == nil) or defaultReturn--When we simply can't figure anything out, return true and allow warnings using this filter to fire. But some spells will prefer not to fire(i.e : Galakras tower spell), we can define it on this function calling.
		end
	end
end

-----------------------
--  Filter Methods  --
-----------------------

do
	local interruptSpells = {
		[72] = true,--Warrior Shield Bash (Rank 1)
		[1671] = true,--Warrior Shield Bash (Rank 2)
		[1672] = true,--Warrior Shield Bash (Rank 3)
		[1766] = true,--Rogue Kick (Rank 1)
		[1767] = true,--Rogue Kick (Rank 2)
		[1768] = true,--Rogue Kick (Rank 3)
		[1769] = true,--Rogue Kick (Rank 4)
		[2139] = true,--Mage Counterspell
		[6552] = true,--Warrior Pummel (Rank 1)
		[6554] = true,--Warrior Pummel (Rank 2)
		[15487] = true,--Priest Silence
		[19244] = true,--Warlock pet Spell Lock (Rank 1)
		[19647] = true,--Warlock pet Spell Lock (Rank 2)
		[47528] = true,--Death Knight Mind Freeze
		[57994] = true,--Shaman Wind Shear
		[78675] = true,--Druid Solar Beam
		[89766] = true,--Warlock Pet Axe Toss
		[96231] = true,--Paldin Rebuke
		[106839] = true,--Druid Skull Bash
		[116705] = true,--Monk Spear Hand Strike
		[147362] = true,--Hunter Countershot
		[183752] = true,--Demon Hunter Disrupt
		[202137] = true,--Demon Hunter Sigil of Silence
		[351338] = true,--Evoker Quell
	}
	if private.isClassic or private.isBCC then
		interruptSpells[8042] = true -- Shaman Earth Shock
		interruptSpells[16979] = true -- Druid Feral Charge
	elseif private.isWrath then
		interruptSpells[16979] = true -- Druid Feral Charge
	end
	---@param sourceGUID string source GUID of the caster
	---@param checkOnlyTandF boolean? is used when CheckInterruptFilter is actually being used for a simpe target/focus check and nothing more.
	---@param checkCooldown boolean? should always be passed true except for special rotations like count warnings when you should be alerted it's your turn even if you dropped ball and put it on CD at wrong time
	---@param ignoreTandF boolean? is usually used when interrupt is on a main boss or event that is global to entire raid and should always be alerted regardless of targetting.
	---@return boolean
	function bossModPrototype:CheckInterruptFilter(sourceGUID, checkOnlyTandF, checkCooldown, ignoreTandF)
		if self:IsRestricted() then return true end--No filtering during restricted periods since CD checks and GUID checks not allowed
		-- Check healer spec filter
		if not checkOnlyTandF and self:IsHealer() and (self.isTrashMod and DBM.Options.FilterTInterruptHealer or not self.isTrashMod and DBM.Options.FilterBInterruptHealer) then
			return false
		end

		-- Check if cooldown check is required
		if checkCooldown and (self.isTrashMod and DBM.Options.FilterTInterruptCooldown or not self.isTrashMod and DBM.Options.FilterBInterruptCooldown) then
			local hasInterrupt = false
			for spellID, _ in pairs(interruptSpells) do
				-- Spell isn't on cooldown, and is known
				if (DBM:GetSpellCooldown(spellID)) == 0 and DBMExtraGlobal:IsSpellKnown(spellID) then
					hasInterrupt = true
					break
				end
			end
			if not hasInterrupt then
				return false
			end
		end

		local unitID
		if UnitGUID("target") == sourceGUID then
			unitID = "target"
		elseif not private.isClassic and (UnitGUID("focus") == sourceGUID) then
			unitID = "focus"
		elseif private.isRetail and (UnitGUID("softenemy") == sourceGUID) then
			unitID = "softenemy"
		end
		--Check if target/focus is required (or if checkOnlyTandF is used, meaning this isn't actually an interrupt API check)
		if checkOnlyTandF or (self.isTrashMod and DBM.Options.FilterTTargetFocus or not self.isTrashMod and DBM.Options.FilterBTargetFocus) then
			--Just return false if source isn't our target or focus, no need to do further checks
			if not ignoreTandF and not unitID then
				return false
			end
		end

		--Check if it's casting something that's not interruptable at the moment
		--needed for torghast since many mobs can have interrupt immunity with same spellIds as other mobs that can be interrupted
		if not checkOnlyTandF and private.isRetail and unitID then
			if UnitCastingInfo(unitID) then
				local _, _, _, _, _, _, _, notInterruptible = UnitCastingInfo(unitID)
				if notInterruptible then return false end
			elseif UnitChannelInfo(unitID) then
				local _, _, _, _, _, _, notInterruptible = UnitChannelInfo(unitID)
				if notInterruptible then return false end
			end
		end
		return true
	end
end

do
	--Only checks spells relevant for the dispel type
	---@enum (key) DispelType
	local typeCheck = {
		["magic"] = {
			[88423] = true,--Druid: Nature's Cure (Dps: Magic only. Healer: Magic, Curse, Poison)
			[115450] = true,--Monk: Detox (Healer) (Magic, Poison, and Disease)
			[527] = true,--Priest: Purify (Magic and Disease)
			[4987] = true,--Paladin: Cleanse ( Dps/Healer: Magic. Healer Only: Poison, Disease)
			[77130] = true,--Shaman: Purify Spirit (Magic and Curse)
			[89808] = true,--Warlock: Singe Magic (Magic)
			[360823] = true,--Evoker: Naturalize (Magic and Poison)
		},
		["curse"] = {
			[88423] = true,--Druid: Nature's Cure (Dps: Magic only. Healer: Magic, Curse, Poison)
			[2782] = true,--Druid: Remove Corruption (Curse and Poison)
			[51886] = true,--Shaman: Cleanse Spirit (Curse)
			[77130] = true,--Shaman: Purify Spirit (Magic and Curse)
			[475] = true,--Mage: Remove Curse (Curse)
			[374251] = true,--Evoker: Cauterizing Flame (Bleed, Poison, Curse, and Disease)
		},
		["poison"] = {
			[88423] = true,--Druid: Nature's Cure (Dps: Magic only. Healer: Magic, Curse, Poison)
			[2782] = true,--Druid: Remove Corruption (Curse and Poison)
			[115450] = true,--Monk: Detox (Healer) (Magic, Poison, and Disease)
			[218164] = true,--Monk: Detox (non Healer) (Poison and Disease)
			[4987] = true,--Paladin: Cleanse ( Dps/Healer: Magic. Healer Only: Poison, Disease)
			[360823] = true,--Evoker: Naturalize (Magic and Poison)
			[374251] = true,--Evoker: Cauterizing Flame (Bleed, Poison, Curse, and Disease)
			[365585] = true,--Evoker: Expunge (Poison)
		},
		["disease"] = {
			[115450] = true,--Monk: Detox (Healer) (Magic, Poison, and Disease)
			[218164] = true,--Monk: Detox (non Healer) (Poison and Disease)
			[527] = true,--Priest: Purify (Magic and Disease)
			[213634] = true,--Priest: Purify Disease (Disease)
			[4987] = true,--Paladin: Cleanse ( Dps/Healer: Magic. Healer Only: Poison, Disease)
			[374251] = true,--Evoker: Cauterizing Flame (Bleed, Poison, Curse, and Disease)
		},
		["bleed"] = {
			[374251] = true,--Evoker: Cauterizing Flame (Bleed, Poison, Curse, and Disease)
		},
	}
	local lastCheck, lastReturn = 0, true
	---Smart alert filtering based on cooldown check for dispel type
	---@param dispelType DispelType
	function bossModPrototype:CheckDispelFilter(dispelType)
		if not DBM.Options.FilterDispel or self:IsRestricted() then return true end
		-- Retail - Druid: Nature's Cure (88423), Remove Corruption (2782), Monk: Detox (115450) Monk: Detox (218164), Priest: Purify (527) Priest: Purify Disease (213634), Paladin: Cleanse (4987), Shaman: Cleanse Spirit (51886), Purify Spirit (77130), Mage: Remove Curse (475), Warlock: Singe Magic (89808)
		-- Classic - Druid: Remove Curse (2782), Priest: Purify (527), Paladin: Cleanse (4987), Mage: Remove Curse (475)
		--start, duration, enable = GetSpellCooldown
		--start & duration == 0 if spell not on cd
		if UnitIsDeadOrGhost("player") then return false end--if dead, can't dispel
		if GetTime() - lastCheck < 0.1 then--Recently returned status, return same status to save cpu from aggressive api checks caused by CheckDispelFilter running on multiple raid members getting debuffed at once
			return lastReturn
		end
		if dispelType then
			--Singe magic requires checking if pet is out
			if dispelType == "magic" and (DBM:GetSpellCooldown(89808)) == 0 and (UnitExists("pet") and self:GetCIDFromGUID(UnitGUID("pet")) == 416) then
				lastCheck = GetTime()
				lastReturn = true
				return true
			end
			--We cannot do inverse check here because some classes actually have two dispels for same type (such as evoker)
			--Therefor, we can't go false if only one of them are on cooldown. We have to go true of any of them aren't on CD instead
			--As such, we have to check if a spell is known in addition to it not being on cooldown
			for spellID, _ in pairs(typeCheck[dispelType]) do
				if typeCheck[dispelType][spellID] and DBMExtraGlobal:IsSpellKnown(spellID) and (DBM:GetSpellCooldown(spellID)) == 0 then--Spell is known and not on cooldown
					lastCheck = GetTime()
					if (spellID == 4987 or spellID == 88423) and not DBM:IsHealer() then--These spellIds can only dispel if healer specced
						lastReturn = false
					else--We trust the table return
						lastReturn = true
					end
					return lastReturn
				end
			end
		else--use lazy check until all mods are migrated to define type
			error("DBM CheckDispelFilter must provide dispel type")
		end
		lastCheck = GetTime()
		lastReturn = false
		return false
	end
end

do
	--Spell tables likely missing stuff
	---@enum (key) CCType
	local typeCheck = {
		["disrupt"] = {--used for abilities that any CC will break (except root and slow type spells since they don't stop casts)
			[107570] = true,--Warrior: Storm Bolt (Stun)
			[46968] = true,--Warrior: Shockwave (Stun)
			[221562] = true,--DK: Asphyxiate (Stun)
			[179057] = true,--DH: Chaos Nova (Stun)
		},
		["stun"] = {
			[107570] = true,--Warrior: Storm Bolt (Stun)
			[46968] = true,--Warrior: Shockwave (Stun)
			[221562] = true,--DK: Asphyxiate (Stun)
			[5211] = true,--Druid: Mighty Bash (Stun)
			[408] = true,--Rogue: Kidney Shot (Stun)
			[1833] = true,--Rogue: Cheap Shot (Stun)
			[192058] = true,--Shaman: Capacitor Totem (Stun)
		},
		["knock"] = {
			[132469] = true,--Druid: Typhoon
			--[102793] = true,--Druid: Ursol's Vortex
			[108199] = true,--DK: Gorefiends Grasp
			[49576] = true,--DK: Death Grip (!Also a taunt!)
			[157981] = true,--Mage: Blast Wave
			[51490] = true,--Shaman: Thunderstorm
		},
		["disorient"] = {
			[5246] = true,--Warrior: Intimidating Shout
			[33786] = true,--Druid: Cyclone
			[2094] = true,--Rogue: Blind
			[31661] = true,--Mage: Dragon's Breath
		},
		["incapacitate"] = {
			[99] = true,--Druid: Incapacitating Roar
			[217832] = true,--DH: Imprison
			[118] = true,--Mage: Polymorph (Should be shared CD with all variants, so only need one ID)
			[383121] = true,--Mage: Mass Polymorph
			[197214] = true,--Shaman: Sundering
			[51514] = true,--Shaman: Hex
		},
		["root"] = {
			[339] = true,--Druid: Entangling roots
			[122] = true,--Mage: Frost Nova
			[51485] = true,--Shaman: Earthgrab Totem
		},
		--Many slows are spamable abilities, but can still be used in inverse CD filter
		--Since this filter checks if it's available, not if it isn't
		--So can still also be used as an "Is a slow spell known" check :D
		["slow"] = {
			[1715] = true,--Warrior: Hamstring
			[45524] = true,--DK: Chains of Ice
			[202138] = true,--DH: Sigil of Chains (also a knock?)
			[120] = true,--Mage: Cone of Cold
			[2484] = true,--Shaman: Earthbind Totem
		},
		["sleep"] = {
			[2637] = true,--Druid: Hibernate
		},
	}
	local lastCheck, lastReturn = 0, true
	---Smart alert filtering based on cooldown check for cc type
	---@param ccType CCType
	function bossModPrototype:CheckCCFilter(ccType)
		if not DBM.Options.FilterCrowdControl or DBM:IsRestricted() then return true end
		--start, duration, enable = GetSpellCooldown
		--start & duration == 0 if spell not on cd
		if UnitIsDeadOrGhost("player") then return false end--if dead, can't crowd control
		if GetTime() - lastCheck < 0.1 then--Recently returned status, return same status to save cpu from aggressive api checks caused by CheckCCFilter running from multiple mobs casting at once
			return lastReturn
		end
		--We cannot do inverse check here because some classes actually have two ccs for same type (such as warrior)
		--Therefor, we can't go false if only one of them are on cooldown. We have to go true of any of them aren't on CD instead
		--As such, we have to check if a spell is known in addition to it not being on cooldown
		for spellID, _ in pairs(typeCheck[ccType]) do
			if typeCheck[ccType][spellID] and DBMExtraGlobal:IsSpellKnown(spellID) and (DBM:GetSpellCooldown(spellID)) == 0 then--Spell is known and not on cooldown
				lastCheck = GetTime()
				lastReturn = true
				return lastReturn
			end
		end
		lastCheck = GetTime()
		lastReturn = false
		return false
	end
end

---Automatic parsing of allTimers tables in boss mods
---@param table table the table name that contains all the data
---@param difficultyName string|boolean string for difficulty name, false otherwise
---@param phase number|boolean number for phase number, false otherwise
---@param spellId number
---@param count number|boolean? cast count if count object, false/nil otherwise
---@param subcount number|boolean? sub count if subcount object, false/nil otherwise
function bossModPrototype:GetFromTimersTable(table, difficultyName, phase, spellId, count, subcount)
	local prev = table

	if difficultyName ~= false then
		if not difficultyName or not prev[difficultyName] then
			DBM:Debug("difficultyName is missing from table")
			return
		end
		prev = prev[difficultyName]
	end

	if phase ~= false then
		if not phase or not prev[phase] then
			DBM:Debug("phase is missing from table")
			return
		end
		prev = prev[phase]
	end

	if not prev[spellId] then
		DBM:Debug("spellId is missing from table")
		return
	end
	prev = prev[spellId]

	if count then
		prev = prev[count]
	end

	if subcount and count then
		prev = prev[subcount]
	end

	return prev
end

---Helper for routing timeline durations with controlled tolerance.
---
---Why this exists:
---Encounter timeline durations can drift slightly across logs/builds (for example 49.96 vs 50.02),
---and many hardcoded mods route abilities by duration buckets. This helper provides a consistent
---"within range" check so modules remain stable without hardcoding brittle exact comparisons.
---
---Behavior:
---Returns true when `timer` is inside `[expected - variance, expected + variance]`.
---Default variance is 1 second.
---
---Recommended usage patterns:
--- - Use small variance for high precision (for example 0.1-0.3) on tight overlaps.
--- - Order checks from most specific to most general so broad ranges don't steal matches.
--- - When there is no overlap/collision risk, prefer one broader bucket over multiple narrow
---   adjacent buckets (for example prefer expected=22, variance=1 over separate checks around
---   21.5/22.5). This keeps routing simpler and avoids redundant branching.
--- - Keep routing on duration (`timer`/rounded bucket), but pass raw `timerExact` into TLStart
---   and resolver context APIs when recording/starting events.
---
---This pattern is especially useful in complex mods (such as Vaelgor-style multi-stage lanes)
---where small timer variance and overlapping buckets are common.
---@param timer number
---@param expected number
---@param variance number? Defaults to 1 second.
---@return boolean
function bossModPrototype:IsRoundedTimer(timer, expected, variance)
	variance = variance or 1
	return timer >= (expected - variance) and timer <= (expected + variance)
end

do
	local function getTLCountState(self)
		if not self.tlCountState then
			self.tlCountState = {
				events = {},
				pending = {},
			}
		end
		return self.tlCountState
	end

	local function removePendingEvent(pendingEvents, eventID)
		if not pendingEvents then return end
		for i = 1, #pendingEvents do
			if pendingEvents[i] == eventID then
				table.remove(pendingEvents, i)
				return
			end
		end
	end

	local function reindexPendingCounts(self, state, eventType)
		local pendingEvents = state.pending[eventType]
		if not pendingEvents then return end
		for i, pendingEventID in ipairs(pendingEvents) do
			local eventInfo = state.events[pendingEventID]
			if eventInfo and eventInfo.countKey then
				local currentCount = self.vb[eventInfo.countKey]
				if type(currentCount) == "number" then
					eventInfo.count = currentCount + i - 1
				end
			end
		end
	end

	local function cleanupTLCountState(self, state, eventType)
		local pendingEvents = eventType and state.pending[eventType]
		if pendingEvents and #pendingEvents == 0 then
			state.pending[eventType] = nil
		end
		if not next(state.events) and not next(state.pending) then
			self.tlCountState = nil
		end
	end

	---Reserve (claim) a count slot for a timeline event when its bar is started.
	---
	---Use this from ENCOUNTER_TIMELINE_EVENT_ADDED at the same time you call TLStart.
	---The reservation is keyed by eventID so parallel same-type events keep stable counts.
	---
	---Lifecycle:
	--- - TLCountStart(eventID, ...): reserve count
	--- - TLCountFinish(eventID): commit reservation + advance vb counter
	--- - TLCountCancel(eventID): drop reservation without advancing
	---
	---For non-count events (stage markers, etc.), omit countKey.
	---@param eventID number
	---@param eventType string Name of event type checked in mod for ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED
	---@param countKey string? Name of the vb count field to reserve against. Omit for non-count events.
	---@return number? count Reserved cast count for this event instance (nil when countKey is omitted).
	function bossModPrototype:TLCountStart(eventID, eventType, countKey)
		if private.debugSelectTimeline then private.debugSelectTimeline(eventID, self) end
		local state = getTLCountState(self)
		if state.events[eventID] then
			self:TLCountCancel(eventID)
			state = getTLCountState(self)
		end
		local eventInfo = {
			eventType = eventType,
			countKey = countKey,
		}
		if countKey then
			local currentCount = self.vb[countKey]
			if type(currentCount) ~= "number" then
				DBM:Debug("|cffff0000TLCountStart received invalid count key '" .. tostring(countKey) .. "' for eventType '" .. tostring(eventType) .. "'|r", 2, nil, nil, true)
				currentCount = 1
			end
			local pendingEvents = state.pending[eventType]
			if not pendingEvents then
				pendingEvents = {}
				state.pending[eventType] = pendingEvents
			end
			eventInfo.count = currentCount + #pendingEvents
			pendingEvents[#pendingEvents + 1] = eventID
		end
		state.events[eventID] = eventInfo
		return eventInfo.count
	end

	---Commit a previously reserved timeline count when an event reaches finished state.
	---
	---Behavior:
	--- - Returns the reserved eventType (and count, when present).
	--- - Advances self.vb[countKey] to the next value after the committed count.
	--- - Reindexes pending reservations of the same eventType so parallel bars stay correct.
	---
	---If onlyEventType is provided, commit occurs only when the reserved eventType matches.
	---When no reservation exists (or type does not match), returns nil,nil.
	---@param eventID number
	---@param onlyEventType string? Only commit/advance count when reserved eventType matches this value
	---@return string? eventType Event type cached at TLCountStart time.
	---@return number? count Reserved count for this event instance (before vb increment).
	function bossModPrototype:TLCountFinish(eventID, onlyEventType)
		local state = self.tlCountState
		if not state then return nil, nil end
		local eventInfo = state.events[eventID]
		if not eventInfo then return nil, nil end
		if onlyEventType and eventInfo.eventType ~= onlyEventType then
			return nil, nil
		end
		if private.debugSelectTimeline then private.debugSelectTimeline(eventID, self, true) end
		state.events[eventID] = nil
		local eventType = eventInfo.eventType
		local eventCount = eventInfo.count
		if eventInfo.countKey then
			local currentCount = self.vb[eventInfo.countKey]
			if type(currentCount) == "number" then
				eventCount = eventCount or currentCount
				if eventCount >= currentCount then
					self.vb[eventInfo.countKey] = eventCount + 1
				end
			else
				DBM:Debug("|cffff0000TLCountFinish received invalid count key '" .. tostring(eventInfo.countKey) .. "' for eventType '" .. tostring(eventType) .. "'|r", 2, nil, nil, true)
			end
			removePendingEvent(state.pending[eventType], eventID)
			reindexPendingCounts(self, state, eventType)
		end
		cleanupTLCountState(self, state, eventType)
		return eventType, eventCount
	end

	---Cancel a reserved timeline event without advancing its vb count.
	---
	---Use this when timeline state changes to canceled (or when replacing an existing
	---reservation for the same eventID). This removes the reservation and reindexes remaining
	---pending entries for that eventType so later finishes keep correct cast numbers.
	---
	---Returns nil when no reservation exists for eventID.
	---@param eventID number
	---@return string? eventType Event type that was canceled.
	function bossModPrototype:TLCountCancel(eventID)
		local state = self.tlCountState
		if not state then return nil end
		local eventInfo = state.events[eventID]
		if not eventInfo then return nil end
		state.events[eventID] = nil
		if eventInfo.countKey then
			removePendingEvent(state.pending[eventInfo.eventType], eventID)
			reindexPendingCounts(self, state, eventInfo.eventType)
		end
		cleanupTLCountState(self, state, eventInfo.eventType)
		return eventInfo.eventType
	end

	---Clear all TLCount reservation state for this mod.
	---
	---Call at encounter boundaries (combat start/end) to ensure no pending reservations
	---from prior pulls leak into new routing/count decisions.
	---
	---This resets TLCount only; TLResolve context is separate (use TLResolveReset for that).
	function bossModPrototype:TLCountReset()
		self.tlCountState = nil
	end

	---Claim a currently active encounter timeline runtime event ID.
	---
	---Purpose:
	---Blizzard can resend ENCOUNTER_TIMELINE_EVENT_ADDED for an event which is already
	---active, sometimes with a changed/remaining duration. Runtime event IDs uniquely
	---identify one timeline instance, so an active ID must be routed only once. Accepting
	---a resend can create duplicate bars, reserve an extra TLCount, or route its remaining
	---duration as a different ability.
	---
	---Lifecycle:
	--- - TLTrackActiveEvent(eventID): call from ENCOUNTER_TIMELINE_EVENT_ADDED after
	---   verifying C_EncounterTimeline.GetEventState(eventID) is 0. Continue routing only
	---   when this returns true.
	--- - TLReleaseActiveEvent(eventID): call only for terminal state 2 (finished) or 3
	---   (canceled). Do not release on state 0/1 resume/pause transitions; the event is
	---   still active and a subsequent ADDED remains a resend.
	--- - TLActiveEventReset(): call at combat start and end.
	---
	---This is event-ID idempotency only. It deliberately does not deduplicate different
	---event IDs that share a duration; use TLBatch* only for separately confirmed
	---same-dispatch timer-batch behavior.
	---@param eventID number Encounter timeline runtime event ID.
	---@return boolean accepted True for the first active ADDED; false for a resend.
	function bossModPrototype:TLTrackActiveEvent(eventID)
		if not self.tlActiveEventIDs then
			self.tlActiveEventIDs = {}
		end
		if self.tlActiveEventIDs[eventID] then
			return false
		end
		self.tlActiveEventIDs[eventID] = true
		return true
	end

	---Release a terminal encounter timeline event ID claimed by TLTrackActiveEvent.
	---
	---Only release after state 2 (finished) or state 3 (canceled). Releasing an ID on a
	---pause/resume state transition defeats resend protection while the timeline instance
	---is still alive.
	---@param eventID number Encounter timeline runtime event ID.
	---@return boolean released True when this event ID had been tracked.
	function bossModPrototype:TLReleaseActiveEvent(eventID)
		local activeEventIDs = self.tlActiveEventIDs
		if not activeEventIDs or not activeEventIDs[eventID] then return false end
		activeEventIDs[eventID] = nil
		if not next(activeEventIDs) then
			self.tlActiveEventIDs = nil
		end
		return true
	end

	---Clear active encounter timeline event IDs for this mod.
	---
	---Call at combat boundaries so an ID from an incomplete prior pull cannot suppress a
	---new event. This state is independent of TLCount, TLResolve, and TLBatch helpers.
	function bossModPrototype:TLActiveEventReset()
		self.tlActiveEventIDs = nil
	end

	---Determine whether a hardcoded timeline fallback occurred immediately before combat ended.
	---
	---Blizzard can resend timer rows while an encounter is wiping down. A module should retain
	---its fallback for the current pull, but may use this predicate from OnCombatEnd to restore
	---hardcoded routing for the next pull when the failure was sufficiently close to that end.
	---@param badStateDetectedAt number? Timestamp recorded when the module entered fallback.
	---@param recoveryWindow number? Maximum elapsed time in seconds; defaults to 5.
	---@return boolean shouldRecover True when the fallback is within the recovery window.
	function bossModPrototype:TLShouldRecoverBadState(badStateDetectedAt, recoveryWindow)
		if not badStateDetectedAt then return false end
		return (GetTime() - badStateDetectedAt) <= (recoveryWindow or 5)
	end

	---Reset short-term resolver history used by hardcoded timeline disambiguation.
	---Use this at encounter boundaries (combat start/end) so stale context from prior pulls
	---cannot influence current routing decisions.
	---
	---Typical usage in mods:
	--- - OnLimitedCombatStart: self:TLResolveReset()
	--- - OnCombatEnd: self:TLResolveReset()
	---
	---This does NOT affect TLCount state; TLCount* APIs are separate and should be reset
	---independently with TLCountReset.
	function bossModPrototype:TLResolveReset()
		self.tlResolveState = nil
	end

	---Record one resolved timeline decision for later ambiguity checks.
	---
	---Purpose:
	---Some encounters emit overlapping/ambiguous timer buckets (same rounded duration can map
	---to multiple abilities). Hardcoded mods can resolve such overlaps by looking at the most
	---recent resolved event(s) via TLResolvePeek.
	---
	---Recommended flow in ENCOUNTER_TIMELINE_EVENT_ADDED handlers:
	--- 1) Route event using local rules (duration/stage/occurrence/context).
	--- 2) Start bar with TLStart(...).
	--- 3) Push resolved context with TLResolvePush(eventType, timerExact).
	---
	---Data semantics:
	--- - eventType: stable module-local key used by that mod's state machine (for example
	---   "voidstalkerSting", "grasp", "nullCorona").
	--- - timer: timer value to persist as context for future decisions. For hardcoded timeline
	---   mods this should usually be the raw exact duration (timerExact), not rounded timer.
	---
	---History window:
	---Only the most recent maxEntries values are retained (default 4). Increase only if the
	---encounter genuinely requires deeper lookback.
	---@param eventType string
	---@param timer number
	---@param maxEntries number? default 4
	function bossModPrototype:TLResolvePush(eventType, timer, maxEntries)
		if not self.tlResolveState then
			self.tlResolveState = {}
		end
		local state = self.tlResolveState
		state[#state + 1] = {
			eventType = eventType,
			timer = timer,
		}
		maxEntries = maxEntries or 4
		if #state > maxEntries then
			table.remove(state, 1)
		end
	end

	---Read previously stored resolver context without mutating it.
	---
	---Common use case:
	---When current duration is ambiguous, inspect most recent context to decide which ability
	---the event should map to, then call TLResolvePush for the newly resolved result.
	---
	---Offset rules:
	--- - offset 0 (default): latest resolved event.
	--- - offset 1: one event before latest.
	--- - offset N: N events before latest.
	---
	---Return contract:
	---Returns nil,nil when no history exists (or offset is out of range). Callers should always
	---nil-check both return values before using them in branch logic.
	---@param offset number? 0 = latest, 1 = one before latest, etc.
	---@return string? eventType
	---@return number? timer
	function bossModPrototype:TLResolvePeek(offset)
		local state = self.tlResolveState
		if not state then return nil, nil end
		local entry = state[#state - (offset or 0)]
		if not entry then return nil, nil end
		return entry.eventType, entry.timer
	end
end

do
	local function getTLBatchState(self)
		if not self.tlBatchState then
			self.tlBatchState = {
				latestByTimer = {},
				timerByEvent = {},
				pendingStarts = {},
				initialGate = {},
			}
		end
		return self.tlBatchState
	end

	local function cleanupTLBatchState(self, state)
		if not next(state.latestByTimer) and not next(state.timerByEvent) and not next(state.pendingStarts) and not next(state.initialGate) then
			self.tlBatchState = nil
		end
	end

	local function startTLBatch(self, eventID)
		local state = self.tlBatchState
		if not state then return end
		local entry = state.pendingStarts[eventID]
		if not entry then return end
		state.pendingStarts[eventID] = nil
		if state.latestByTimer[entry.timer] ~= eventID then
			cleanupTLBatchState(self, state)
			return
		end
		--The batch window is only the current event dispatch. Releasing it here prevents
		--a later, legitimate overlapping timer with the same rounded duration from replacing this one.
		state.latestByTimer[entry.timer] = nil
		state.timerByEvent[eventID] = nil
		local timerObj, eventType, countKey = entry.timerObj, entry.eventType, entry.countKey
		if type(timerObj) == "function" then
			timerObj, eventType, countKey = timerObj(self, eventID)
		end
		if timerObj and eventType then
			timerObj:TLStart(entry.timerExact, eventID, self:TLCountStart(eventID, eventType, countKey))
		end
		cleanupTLBatchState(self, state)
	end

	---Track a timeline event as the latest entry for its rounded timer bucket.
	---
	---Purpose:
	---Some encounters emit batched duplicate timeline rows where earlier rows in the same
	---timer bucket are immediately canceled. This helper keeps only the latest event per
	---timer and cancels the previous reservation automatically.
	---
	---Behavior:
	--- - Optional filter via trackedTimers set (for example {[4]=true, [6]=true}).
	--- - If an older event exists for this timer, calls TLCountCancel(oldEventID).
	--- - If the active event is resent with the same eventID, returns that eventID without re-registering it.
	--- - Marks eventID as latest for this timer and records reverse lookup for cleanup.
	---
	---Prefer TLBatchStart for timers; use this lower-level helper only when no timer start is needed.
	---@param timer number Rounded timer bucket used by module routing.
	---@param eventID number Encounter timeline runtime eventID.
	---@param trackedTimers table<number, boolean>? Optional timer set to limit which buckets are deduped.
	---@return number? replacedEventID Previous eventID replaced/canceled for this timer (if any).
	function bossModPrototype:TLBatchTrackLatest(timer, eventID, trackedTimers)
		if trackedTimers and not trackedTimers[timer] then
			return nil
		end
		local state = getTLBatchState(self)
		local replacedEventID = state.latestByTimer[timer]
		if replacedEventID == eventID then
			return eventID
		end
		if replacedEventID and replacedEventID ~= eventID then
			state.pendingStarts[replacedEventID] = nil
			self:TLCountCancel(replacedEventID)
			state.timerByEvent[replacedEventID] = nil
		end
		state.latestByTimer[timer] = eventID
		state.timerByEvent[eventID] = timer
		return replacedEventID
	end

	---Queue a timeline timer start until the current event dispatch has completed.
	---
	---Use instead of TLBatchTrackLatest + timerObj:TLStart for timer buckets where
	---Blizzard emits duplicate rows before immediately canceling all but the last row.
	---The core tracks only the latest row per bucket, drops superseded queued starts,
	---and reserves a TLCount only when the surviving timer actually starts.
	---@param timer number Rounded timer bucket used by module routing.
	---@param timerObj any|fun(self: DBMMod, eventID: number): any, string, string? Timer object, or resolver returning timer object/event type/count key for the surviving event.
	---@param timerExact number Raw duration passed to TLStart.
	---@param eventID number Encounter timeline runtime eventID.
	---@param eventType string? Module-local event type for TLCountFinish, supplied by timerObj when it is a resolver.
	---@param countKey string? vb counter key for TLCount.
	---@param trackedTimers table<number, boolean>? Optional timer set to limit which buckets are deduped.
	---@return boolean queued False when this was a resend of an already queued event.
	function bossModPrototype:TLBatchStart(timer, timerObj, timerExact, eventID, eventType, countKey, trackedTimers)
		if trackedTimers and not trackedTimers[timer] then
			if type(timerObj) == "function" then
				timerObj, eventType, countKey = timerObj(self, eventID)
			end
			if not timerObj or not eventType then return false end
			timerObj:TLStart(timerExact, eventID, self:TLCountStart(eventID, eventType, countKey))
			return true
		end
		if self:TLBatchTrackLatest(timer, eventID, trackedTimers) == eventID then
			return false
		end
		local state = getTLBatchState(self)
		state.pendingStarts[eventID] = {
			timer = timer,
			timerObj = timerObj,
			timerExact = timerExact,
			eventType = eventType,
			countKey = countKey,
		}
		self:Schedule(0, startTLBatch, self, eventID)
		return true
	end

	---Release one timeline event from batch-tracking state.
	---
	---Use from ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED for any state transition so the
	---internal latest/reverse maps stay compact and never leak between events.
	---@param eventID number Encounter timeline runtime eventID.
	---@return number? timer Rounded timer bucket this event was tracked under.
	function bossModPrototype:TLBatchUntrack(eventID)
		local state = self.tlBatchState
		if not state then return nil end
		local timer = state.timerByEvent[eventID]
		if not timer then return nil end
		if state.latestByTimer[timer] == eventID then
			state.latestByTimer[timer] = nil
		end
		state.pendingStarts[eventID] = nil
		state.timerByEvent[eventID] = nil
		cleanupTLBatchState(self, state)
		return timer
	end

	---Handle generic terminal bookkeeping for ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED.
	---
	---Returns the current state without changing anything for active or paused events.
	---For terminal state 2 (finished), releases any batch/active-event tracking and commits
	---the count reservation. For terminal state 3 (canceled), releases the same tracking and
	---cancels the count reservation without advancing its counter, unless state3Completes is
	---true for a module-verified event that completes on state 3.
	---
	---Modules retain ownership of warnings, derived-timer cleanup, stage transitions, and any
	---special ordering. Use the individual helpers instead when the return value of
	---TLBatchUntrack is needed or cleanup must happen between these operations.
	---@param eventID number? Encounter timeline runtime event ID.
	---@param state3Completes boolean? True only when module-local evidence verifies this event's state 3 is completion.
	---@return number? eventState Current timeline state, or nil when unavailable.
	---@return string? eventType Finished, state-3-completed, or canceled event type from the count reservation.
	---@return number? eventCount Finished or state-3-completed event's reserved count; nil for canceled events.
	function bossModPrototype:TLHandleStateChanged(eventID, state3Completes)
		if not eventID then return nil, nil, nil end
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventState then return nil, nil, nil end
		if eventState < 2 then return eventState, nil, nil end
		self:TLBatchUntrack(eventID)
		self:TLReleaseActiveEvent(eventID)
		if eventState == 2 or (eventState == 3 and state3Completes) then
			local eventType, eventCount = self:TLCountFinish(eventID)
			return eventState, eventType, eventCount
		elseif eventState == 3 then
			return eventState, self:TLCountCancel(eventID), nil
		end
		return eventState, nil, nil
	end

	---Ignore initial timeline batch noise until a known unlock timer appears.
	---
	---Purpose:
	---Some encounters emit one known-bad initial batch at pull. Modules previously handled
	---this with local booleans. This helper centralizes that gate logic.
	---
	---Behavior:
	--- - First call for gateKey initializes the gate as locked.
	--- - While locked, returns true (caller should ignore current event).
	--- - If timer matches unlockTimer while locked, unlocks gate and still returns true for
	---   that unlock event (preserves existing module behavior that drops the whole bad set).
	--- - After unlock, returns false.
	---@param gateKey string Module-local key for one gate (for example "opener").
	---@param timer number Rounded timer for current event.
	---@param unlockTimer number Timer bucket that marks end of initial bad batch.
	---@return boolean shouldIgnore True when caller should skip current event.
	function bossModPrototype:TLBatchIgnoreInitialUntil(gateKey, timer, unlockTimer)
		local state = getTLBatchState(self)
		if state.initialGate[gateKey] == nil then
			state.initialGate[gateKey] = true
		end
		if state.initialGate[gateKey] then
			if timer == unlockTimer then
				state.initialGate[gateKey] = false
			end
			return true
		end
		return false
	end

	---Clear all timeline batch utility state for this mod.
	---
	---Call at encounter boundaries (combat start/end) alongside TLCountReset.
	function bossModPrototype:TLBatchReset()
		self:Unschedule(startTLBatch)
		self.tlBatchState = nil
	end
end


----------------------------------
--  Private/Secret API Methods  --
----------------------------------
do
	local AddAuraSound = C_UnitAuras.AddAuraSound
	local RemoveAuraSound = C_UnitAuras.RemoveAuraSound or C_UnitAuras.RemovePrivateAuraAppliedSound
	local coTankOptions, coTankFrame, coTankTimer
	local coTankPending = false

	local function coTankRestricted()
		if C_ChatInfo.InChatMessagingLockdown() or C_Secrets.ShouldAurasBeSecret() then
			return true
		end
		if C_RestrictedActions and C_RestrictedActions.IsAddOnRestrictionActive then
			local isActive = C_RestrictedActions.IsAddOnRestrictionActive
			return isActive(Enum.AddOnRestrictionType.Encounter) or isActive(Enum.AddOnRestrictionType.ChallengeMode)
		end
		return false
	end

	local function refreshCoTankAuraSounds()
		if not coTankOptions then return end
		if coTankRestricted() then
			coTankPending = true
			return
		end
		local auraHandler = DBM.Auras
		if not auraHandler then
			DBM:Debug("Cannot refresh co-tank aura sounds: aura tracking is unavailable.", 2)
			return
		end
		coTankPending = false
		local first, second = auraHandler:ResolveCoTankUnits()
		local refresh = {}
		for mod, options in pairs(coTankOptions) do
			for optionId, units in pairs(options) do
				if units[1] ~= first or units[2] ~= second then
					refresh[#refresh + 1] = {mod, optionId}
				end
			end
		end
		for _, entry in ipairs(refresh) do
			entry[1]:RefreshAuraSound(entry[2])
		end
	end

	local function watchCoTankOption(mod, optionId, first, second)
		if not coTankOptions then
			coTankOptions = {}
			if not coTankFrame then
				coTankFrame = CreateFrame("Frame")
				coTankFrame:SetScript("OnEvent", function(_, event, unitOrType, state)
					if event == "ADDON_RESTRICTION_STATE_CHANGED" then
						if state ~= Enum.AddOnRestrictionState.Inactive or not coTankPending or coTankTimer then return end
						coTankTimer = C_Timer.NewTimer(0, function()
							coTankTimer = nil
							refreshCoTankAuraSounds()
						end)
					elseif event == "PLAYER_SPECIALIZATION_CHANGED" and private.isRetail and unitOrType == "player" then
						return
					else
						refreshCoTankAuraSounds()
					end
				end)
			end
			coTankFrame:RegisterEvent("PLAYER_ROLES_ASSIGNED")
			coTankFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
			coTankFrame:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
			private.refreshCoTankAuraSounds = refreshCoTankAuraSounds
		end
		coTankOptions[mod] = coTankOptions[mod] or {}
		coTankOptions[mod][optionId] = {first, second}
	end

	local function unwatchCoTankOption(mod, optionId)
		if not coTankOptions or not coTankOptions[mod] then return end
		if optionId then
			coTankOptions[mod][optionId] = nil
			if not next(coTankOptions[mod]) then
				coTankOptions[mod] = nil
			end
		else
			coTankOptions[mod] = nil
		end
		if not next(coTankOptions) then
			coTankOptions = nil
			coTankPending = false
			private.refreshCoTankAuraSounds = nil
			coTankFrame:UnregisterAllEvents()
			if coTankTimer then
				coTankTimer:Cancel()
				coTankTimer = nil
			end
		end
	end

	-- Helper function to register an aura sound for a single spell ID
	---@param self DBMMod
	---@param optionId number|string
	---@param spellId number
	---@param media number|string
	---@param soundType number? UnitAuraSoundTrigger: 0 = added, 1 = applications increased, 2 = removed
	---@param throttleSeconds number? Optional throttle time in seconds to limit sound spam
	---@param unit string
	local function registerAuraSound(self, optionId, spellId, media, soundType, throttleSeconds, unit)
		if not AddAuraSound then
			DBM:Debug("Attempting to register aura sound failed because no aura sound API is available for mod " .. self.id, 2)
			return
		end
		local soundSetting = DBM.Options.UseSoundChannel or "Master"
		if not self.paSounds then
			self.paSounds = {}
		end
		if not self.paSounds[optionId] then
			self.paSounds[optionId] = {}
		end
		local soundInfo = {
			spellID = spellId,
			unitToken = unit,
			outputChannel = soundSetting,
		}
		--Absolute media path is still a number, so at this point we know it's file data Id, we need to set soundFileID
		if type(media) == "number" then
			soundInfo.soundFileID = media
		else--It's a string, so it's not an ID, we need to set soundFileName instead
			soundInfo.soundFileName = media
		end
		--In patch 12.1.5, Blizzard added a new optional field to the soundInfo table called "throttleSeconds"
		--that allows you to limit how often the sound can be played. DBM defaults to 3 seconds.
		soundInfo.throttleSeconds = throttleSeconds or 3
		local auraSoundId = AddAuraSound(soundType or 0, soundInfo)
		if auraSoundId then
			self.paSounds[optionId][#self.paSounds[optionId] + 1] = auraSoundId
		else
			DBM:Debug("Attempting to register aura sound for spell ID " .. spellId .. " on " .. unit .. " failed for mod " .. self.id, 2)
		end
	end

	---@param mod DBMMod
	---@param optionId number|string
	---@param auraIds number|number[]
	---@param media number|string
	---@param soundType number?
	---@param throttleSeconds number?
	---@param unit string
	local function registerAuraSoundForUnit(mod, optionId, auraIds, media, soundType, throttleSeconds, unit)
		if type(auraIds) == "table" then
			for _, spellId in ipairs(auraIds) do
				registerAuraSound(mod, optionId, spellId, media, soundType, throttleSeconds, unit)
			end
		else
			registerAuraSound(mod, optionId, auraIds, media, soundType, throttleSeconds, unit)
		end
	end

	---@param self DBMMod
	---@param optionId number|string
	local function disableAuraSoundOption(self, optionId)
		if coTankOptions then
			unwatchCoTankOption(self, optionId)
		end
		if not self.paSounds or not self.paSounds[optionId] then return end
		for _, id in ipairs(self.paSounds[optionId]) do
			if RemoveAuraSound then
				RemoveAuraSound(id)
			end
		end
		self.paSounds[optionId] = nil
		if not next(self.paSounds) then
			self.paSounds = nil
		end
	end

	---Function to check valid voice pack sound
	---@param self DBMMod
	---@param optionType string "SpecialWarningSound" or "PrivateAuraSound"
	---@param optionId number|string
	---@param voice VPSound voice pack media path
	---@param voiceVersion number
	---@param customOption string? Used when event supports hardcoded warnings and needs different option table lookup
	---@param notSpecial boolean? Used to determine if this is for a special warning or not
	---@return number|string
	local function checkValidVPSound(self, optionType, optionId, voice, voiceVersion, customOption, notSpecial)
		local soundId = customOption and self.Options[customOption .. "SWSound"] or self.Options[optionType .. optionId .. "SWSound"] or DBM.Options.SpecialWarningSound--Shouldn't be nil value, but just in case options fail to load, fallback to default SW1 sound
		local mediaPath
		local chosenVoice = DBM.Options.ChosenVoicePack2
		if not DBM:IsNoneValue(chosenVoice) and not private.voiceSessionDisabled and voiceVersion <= private.swFilterDisabled then
			local isVoicePackUsed
			--Vet if user has voice pack enabled by sound ID
			if notSpecial or type(soundId) == "number" and soundId < 5 then--Value 1-4 are SW1 defaults, otherwise it's file data ID and handled by Custom
				isVoicePackUsed = DBM.Options.VPReplacesSADefault
			end
			if isVoicePackUsed then
				mediaPath = "Interface\\AddOns\\DBM-VP" .. chosenVoice .. "\\" .. voice .. ".ogg"
			else
				mediaPath = type(soundId) == "number" and DBM.Options["SpecialWarningSound" .. (soundId == 1 and "" or soundId)] or soundId
			end
		else
			mediaPath = type(soundId) == "number" and DBM.Options["SpecialWarningSound" .. (soundId == 1 and "" or soundId)] or soundId
		end
		--LuaLS does some bullshit where it thinks it can an impossible bool, so we have to force set it here
		---@cast mediaPath number|string
		return mediaPath
	end

	--Internal function for zone-based registration of a single pending PA sound entry
	---@param mod DBMMod
	---@param auraspellId number|number[] ID(s) of the aura(s) to register sound for
	---@param voice VPSound voice pack media path
	---@param voiceVersion number Required voice pack version (if not met, falls back to default special warning sounds)
	---@param soundType number? UnitAuraSoundTrigger: 0 = added, 1 = applications increased, 2 = removed
	---@param difficultyVoices table<number, VPSound>? voice pack media path overrides keyed by Blizzard difficulty index
	---@param throttleSeconds number? Optional throttle time in seconds to limit sound spam
	---@param subType paSubTypes? Only subtype 2 permits the global GTFO override.
	---@param unit string?
	---@param optionKey number|string?
	local function enableAuraSound(mod, auraspellId, voice, voiceVersion, soundType, difficultyVoices, throttleSeconds, subType, unit, optionKey)
		local optionId
		if type(auraspellId) == "table" then
			optionId = auraspellId[1]
		else
			optionId = auraspellId
		end
		if type(optionId) ~= "number" then
			DBM:Debug("Attempting to register aura sound failed due to invalid optionId type for mod " .. mod.id, 2)
			return
		end
		optionKey = optionKey or optionId
		if C_ChatInfo.InChatMessagingLockdown() then
			DBM:Debug("Attempting to register aura sound for spell ID " .. optionId .. " failed due to combat restriction. This sound will not be registered.", 2)
			return
		end
		if not DBM:GetSpellInfo(optionId) then
			DBM:Debug("Attempting to register aura sound for spell ID " .. optionId .. " which is not a valid spell ID. This sound will not be registered.", 2)
			return
		end
		if DBM.Options.DontPlayPrivateAuraSound then return end
		if mod.Options["PrivateAuraSound" .. optionKey] then
			local difficulty = DBM:GetCurrentDifficulty()
			if difficulty and difficultyVoices and difficultyVoices[difficulty] then
				voice = difficultyVoices[difficulty]
			end
			local overrideSound
			if subType == 2 and DBM.Options.GTFOOverrideEnabled then
				local soundId = mod.Options["PrivateAuraSound" .. optionKey .. "SWSound"]
				if type(soundId) == "number" and soundId >= 1 and soundId <= 4 then
					overrideSound = DBM:GetGTFOOverrideSound()
				end
			end
			local mediaPath = overrideSound or checkValidVPSound(mod, "PrivateAuraSound", optionKey, voice, voiceVersion)
			if DBM:IsNoneValue(mediaPath) then return end--Don't register if media path is none, even if option is enabled
			if unit == "boss" or unit == "nameplate" then
				for i = 1, unit == "boss" and 10 or 40 do
					registerAuraSoundForUnit(mod, optionKey, auraspellId, mediaPath, soundType, throttleSeconds, unit .. i)
				end
			elseif unit == "cotank" then
				local first, second
				if not DBM.Auras then
					DBM:Debug("Cannot register co-tank aura sounds: aura tracking is unavailable.", 2)
					coTankPending = true
				elseif not coTankRestricted() then
					first, second = DBM.Auras:ResolveCoTankUnits()
				else
					coTankPending = true
				end
				watchCoTankOption(mod, optionKey, first, second)
				if first then
					registerAuraSoundForUnit(mod, optionKey, auraspellId, mediaPath, soundType, throttleSeconds, first)
				end
				if second then
					registerAuraSoundForUnit(mod, optionKey, auraspellId, mediaPath, soundType, throttleSeconds, second)
				end
			else
				registerAuraSoundForUnit(mod, optionKey, auraspellId, mediaPath, soundType, throttleSeconds, unit or "player")
			end
		end
	end

	---Called by Loading's SecondaryLoadCheck when entering a zone.
	---Registers only the pending aura sounds stored for the current zone.
	---@param mapID number
	function bossModPrototype:RegisterZoneAuraSounds(mapID)
		if not self.pendingPASoundsByZone then return end
		local zoneEntries = self.pendingPASoundsByZone[mapID]
		if not zoneEntries then return end
		for _, entry in ipairs(zoneEntries) do
			enableAuraSound(self, entry[1], entry[2], entry[3], entry[4], entry[5], entry[6], entry[7], entry[8], entry[9])
		end
	end

	---Refresh a single currently active aura sound option for this mod using the player's current zone.
	---@param optionId number|string
	---@return boolean refreshed Returns false if the refresh could not be performed safely.
	function bossModPrototype:RefreshAuraSound(optionId)
		if C_ChatInfo.InChatMessagingLockdown() then
			return false
		end
		disableAuraSoundOption(self, optionId)
		local mapID = DBM:GetCurrentArea()
		if not mapID or mapID <= 0 or not self.pendingPASoundsByZone then
			return true
		end
		local zoneEntries = self.pendingPASoundsByZone[mapID]
		if not zoneEntries then
			return true
		end
		for _, entry in ipairs(zoneEntries) do
			local entryOptionId = entry[9] or (type(entry[1]) == "table" and entry[1][1] or entry[1])
			if entryOptionId == optionId then
				enableAuraSound(self, entry[1], entry[2], entry[3], entry[4], entry[5], entry[6], entry[7], entry[8], entry[9])
			end
		end
		return true
	end

	---Refresh currently active aura sounds for this mod using the player's current zone.
	---@return boolean refreshed Returns false if the refresh could not be performed safely.
	function bossModPrototype:RefreshAuraSounds()
		--Restriction must remain because adding sounds still combat restricted
		if C_ChatInfo.InChatMessagingLockdown() then
			return false
		end
		self:DisableAuraSounds()
		local mapID = DBM:GetCurrentArea()
		if mapID and mapID > 0 then
			self:RegisterZoneAuraSounds(mapID)
		end
		return true
	end

	---Refresh active GTFO aura options without disturbing other registered aura sounds.
	---@return boolean refreshed
	function DBM:RefreshGTFOAuraSounds()
		if C_ChatInfo.InChatMessagingLockdown() then
			self:Debug("GTFO aura sound refresh deferred by combat restriction; new settings apply on the next zone registration.", 2)
			return false
		end
		local mapID = self:GetCurrentArea()
		for _, mod in ipairs(self.Mods) do
			local entries = mod.pendingPASoundsByZone and mod.pendingPASoundsByZone[mapID]
			if entries and mod.paSounds then
				local refreshed = {}
				for _, entry in ipairs(entries) do
					local auraIds = entry[1]
					local optionId
					if entry[9] then
						optionId = entry[9]
					elseif type(auraIds) == "table" then
						optionId = auraIds[1]
					else
						optionId = auraIds
					end
					---@cast optionId number|string
					if entry[7] == 2 and mod.paSounds[optionId] and not refreshed[optionId] then
						refreshed[optionId] = true
						mod:RefreshAuraSound(optionId)
					end
				end
			end
		end
		return true
	end

	function bossModPrototype:DisableAuraSounds()
		--Removal doesn't have same restrictions as adding (allowed in combat)
		if coTankOptions then
			unwatchCoTankOption(self)
		end
		while self.paSounds do
			local optionId = next(self.paSounds)
			if not optionId then
				break
			end
			disableAuraSoundOption(self, optionId)
		end
	end

	---Event for registering timeline options to encounter events
	---@param optionId number spellId or JournalId that must match option ID
	---@param encounterEventId number|table EncounterEventID from EncounterEvent.db2 that matches event we're targetting
	---@param customOption string? Used when event supports hardcoded timers and needs different option table lookup
	---@param onlyColor boolean? Set to true to only set color and not countdown sounds, used for non timer events that still want color options
	function bossModPrototype:EnableTimelineOptions(optionId, encounterEventId, customOption, onlyColor)
		--Set Color (done outside option check since right now option check isnt supported until a future patch
		--And we want to set colors on any bar even if it's "disabled" for now
		if not DBM.Options.DontSetTimelineColors then
			local colorType = customOption and self.Options[customOption .. "TColor"] or self.Options["CustomTimerOption" .. optionId .. "TColor"] or 0
			local timerStartRed, timerStartGreen, timerStartBlue = DBT:GetColorForType(colorType)
			local timerEndRed, timerEndGreen, timerEndBlue = DBT:GetColorForType(colorType, true)
			if type(encounterEventId) == "table" then
				for _, id in ipairs(encounterEventId) do
					DBM:EE_SetEventColor(id, timerStartRed, timerStartGreen, timerStartBlue, timerEndRed, timerEndGreen, timerEndBlue)
				end
			else
				DBM:EE_SetEventColor(encounterEventId, timerStartRed, timerStartGreen, timerStartBlue, timerEndRed, timerEndGreen, timerEndBlue)
			end
		end
		if not onlyColor and optionId and (customOption and self.Options[customOption] or self.Options["CustomTimerOption" .. optionId]) then
			--Set Countdown
			--Known Caveats. If a bar starts with a duration shorter than highlight duration (ie a 3 second bar starts already highlighted, countdown will start at 3 and count from 5
			--This is far less likely to happen when using a highlight value of 5000 ms but with a value of 10000ms it might happen quite a bit for initial timers that are < 10
			local timerCountdown = not DBM.Options.DontPlayCountdowns and (customOption and self.Options[customOption .. "CVoice"] or self.Options["CustomTimerOption" .. optionId .. "CVoice"]) or 0
			if timerCountdown ~= 0 and self.tlCountValue then
				if not self.tlTimerEvents then self.tlTimerEvents = {} end
				local maxCount = DBM:GetCountMaxCountForVoice(timerCountdown)
				local countSizePath
				if maxCount == 3 or DBM.Options.CountSize == 3 then
					countSizePath = self.tlCountValue == 10000 and "threecount_5s.ogg" or "threecount.ogg"
				else
					countSizePath = self.tlCountValue == 10000 and "fivecount_5s.ogg" or "fivecount.ogg"
				end
				local path
				if type(timerCountdown) == "string" then
					path = timerCountdown..countSizePath
				elseif timerCountdown == 2 then
					path = "Interface\\AddOns\\DBM-Core\\Sounds\\Kolt\\" .. countSizePath
				elseif timerCountdown == 3 then
					path = "Interface\\AddOns\\DBM-Core\\Sounds\\Smooth\\" .. countSizePath
				elseif timerCountdown == 1 then
					path = "Interface\\AddOns\\DBM-Core\\Sounds\\Corsica\\" .. countSizePath
				end
				--Unlike aura sounds, this api accepts both file data ID AND path
				local soundSetting = DBM.Options.UseSoundChannel or "Master"
				if type(encounterEventId) == "table" then
					for _, id in ipairs(encounterEventId) do
						if not self.tlTimerEvents[id] then
							--Another ignore that has to be added due to wow API extension bugs
							---@diagnostic disable-next-line: assign-type-mismatch
							C_EncounterEvents.SetEventSound(id, 2, {file = path, channel = soundSetting, volume = 1})
							self.tlTimerEvents[id] = true
						else
							DBM:Debug("|cffff0000Timeline option for " .. optionId .. " already set for encounter event id: " .. id .. "|r", 1)
						end
					end
				else
					if not self.tlTimerEvents[encounterEventId] then
						---@diagnostic disable-next-line: assign-type-mismatch
						C_EncounterEvents.SetEventSound(encounterEventId, 2, {file = path, channel = soundSetting, volume = 1})
						self.tlTimerEvents[encounterEventId] = true
					else
						DBM:Debug("|cffff0000Timeline option for " .. optionId .. " already set for encounter event id: " .. encounterEventId .. "|r", 1)
					end
				end
			end
		end
	end

	--Called automatically on combat end to clear any custom timeline countdown sounds
	---@param specificEvent table? Used to clear only custom events instead of all events.
	function bossModPrototype:DisableTimelineOptions(specificEvent)
		--Note. Currently this doesn't wipe color since we don't want to wipe default generic colors until blizzard
		--adds function that lets us set a default color to use when a custom one isn't set since we set defaults
		--for ALL events on login as a workaround right now
		if self.tlTimerEvents then
			if specificEvent then
				for encounterEventId in next, specificEvent do
					C_EncounterEvents.SetEventSound(encounterEventId, 2, nil)
					self.tlTimerEvents[encounterEventId] = nil
				end
				return
			else
				for encounterEventId in next, self.tlTimerEvents do
					C_EncounterEvents.SetEventSound(encounterEventId, 2, nil)
				end
			end
			self.tlTimerEvents = nil
		end
	end

	---Event for registering timeline options to encounter events
	---@param optionId number|string spellId or JournalId that must match option ID
	---@param encounterEventId number|table EncounterEventID from EncounterEvent.db2 that matches event we're targetting
	---@param voice VPSound voice pack media path
	---@param voiceVersion number Required voice pack verion (if not met, falls back to default special warning sounds)
	---@param color warningColorType? ColorId 1-4
	---@param overrideType number? Used when we explicitely need to set sound to play on a specific type of event (0 - Text Event, 1 - Timer Finished, 2 - 5 seconds before Timer Finished)
	---@param customOption string? Used when event supports hardcoded warnings and needs different option table lookup
	---@param notSpecial boolean? Used to determine if this is for a special warning or not
	---@param warningMedia number|string? Media already resolved for a universal warning's selected presentation
	function bossModPrototype:EnableAlertOptions(optionId, encounterEventId, voice, voiceVersion, color, overrideType, customOption, notSpecial, warningMedia)
		-- Universal warnings have already applied the sound toggle separately from voice replacement.
		if DBM.Options.HideDBMWarnings or (DBM.Options.DontPlaySpecialWarningSound and not warningMedia) then return end
		--Filter tank specific voice alerts for non tanks if tank filter enabled
		if (voice == "changemt" or voice == "tauntboss") and not self:IsTank() then return end
		if optionId then
			--if optionId and (customOption and self.Options[customOption] or self.Options["CustomTimerOption" .. optionId]) then
			local enabled = customOption and self.Options[customOption] or self.Options["CustomAlertOption" .. optionId]
			local mediaPath = warningMedia or checkValidVPSound(self, "CustomAlertOption", optionId, voice, voiceVersion, customOption, notSpecial)
			if enabled and not DBM:IsNoneValue(mediaPath) then
				if not self.tlSoundEvents then
					self.tlSoundEvents = {}
					self:DisableSpecialWarningSounds()
				end
				local soundSetting = DBM.Options.UseSoundChannel or "Master"
				--Unlike aura sounds, this api accepts both file data ID AND path
				if type(encounterEventId) == "table" then
					for _, id in ipairs(encounterEventId) do
						--Once again working around bugs in Wow Api extension
						---@diagnostic disable-next-line: assign-type-mismatch
						C_EncounterEvents.SetEventSound(id, overrideType or 1, {file = mediaPath, channel = soundSetting, volume = 1})
						self.tlSoundEvents[id] = true
					end
				else
					--Once again working around bugs in Wow Api extension
					---@diagnostic disable-next-line: assign-type-mismatch
					C_EncounterEvents.SetEventSound(encounterEventId, overrideType or 1, {file = mediaPath, channel = soundSetting, volume = 1})
					self.tlSoundEvents[encounterEventId] = true
				end
				--TODO, add color api when blizzard adds it. Right now it's unused but still setup in mods.
			end
		end
	end

	--Called automatically on combat end to clear any custom timeline/warning alert sounds
	---@param specificEvent table? Used to clear only custom events instead of all events.
	function bossModPrototype:DisableAlertOptions(specificEvent)
		if self.tlSoundEvents then
			if specificEvent then
				for encounterEventId in next, specificEvent do
					C_EncounterEvents.SetEventSound(encounterEventId, 1, nil)
					C_EncounterEvents.SetEventSound(encounterEventId, 0, nil)
					self.tlSoundEvents[encounterEventId] = nil
				end
			else
				for encounterEventId in next, self.tlSoundEvents do
					C_EncounterEvents.SetEventSound(encounterEventId, 1, nil)
					C_EncounterEvents.SetEventSound(encounterEventId, 0, nil)
				end
				self.tlSoundEvents = nil
			end
		end
	end
end

---@param t number
---@param f function
---@param ... any?
function bossModPrototype:Schedule(t, f, ...)
	return scheduler:Schedule(t, f, self, ...)
end

---@param f function? If nil, all schedules for this mod are unscheduled
---@param ... any?
function bossModPrototype:Unschedule(f, ...)
	return scheduler:Unschedule(f, self, ...)
end

---@param t number
---@param method string
---@param ... any?
function bossModPrototype:ScheduleMethod(t, method, ...)
	if not self[method] then
		error(("Method %s does not exist"):format(tostring(method)), 2)
	end
	local id = self:Schedule(t, self[method], self, ...)
	return id
end
bossModPrototype.ScheduleEvent = bossModPrototype.ScheduleMethod

---@param method string
---@param ... any?
function bossModPrototype:UnscheduleMethod(method, ...)
	if not self[method] then
		error(("Method %s does not exist"):format(tostring(method)), 2)
	end
	return self:Unschedule(self[method], self, ...)
end
bossModPrototype.UnscheduleEvent = bossModPrototype.UnscheduleMethod

-----------------------
--  Model Functions  --
-----------------------
function bossModPrototype:SetModelScale(scale)
	self.modelScale = scale
end

function bossModPrototype:SetModelOffset(x, y, z)
	self.modelOffsetX = x
	self.modelOffsetY = y
	self.modelOffsetZ = z
end

function bossModPrototype:SetModelRotation(r)
	self.modelRotation = r
end

function bossModPrototype:SetModelSequence(v)
	self.modelSequence = v
end

function bossModPrototype:SetModelID(id)
	self.modelId = id
end

function bossModPrototype:SetModelSound(long, short)--PlaySoundFile prototype for model viewer, long is long sound, short is a short clip, configurable in UI, both sound paths defined in boss mods.
	self.modelSoundLong = long
	self.modelSoundShort = short
end

function bossModPrototype:GetLocalizedStrings()
	self.localization.miscStrings.name = self.localization.general.name
	return self.localization.miscStrings
end
