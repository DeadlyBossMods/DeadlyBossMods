local mod = DBM:NewMod(2904, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3542)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnFixateParasite		= mod:NewSpecialWarningYou(1254112, nil, nil, nil, 1, 2)
--local timerVoidBreathCD			= mod:NewCDCountTimer(20.5, 1243853, nil, nil, nil, 3)

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then

	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
end
--]]

function mod:OnLimitedCombatStart()
	--self:TLCountReset()
	--[[
	if DBM.Options.HardcodedTimer and not badStateDetected then
		self:IgnoreBlizzardAPI()
		self:RegisterShortTermEvents(
			"ENCOUNTER_TIMELINE_EVENT_ADDED",
			"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
		)
		setFallback(self, true)
	else
		setFallback(self)
	end
	--]]
end

function mod:OnCombatEnd()
	--self:TLCountReset()
	--self:UnregisterShortTermEvents()
end

--[[
do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersAll(self, timer, timerExact, eventID)
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
	end
end
--]]
