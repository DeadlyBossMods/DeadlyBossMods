local mod = DBM:NewMod(2910, "DBM-Lairs-Midnight", 4, 1328)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3549)
mod:SetZone(3086)

mod:RegisterCombat("combat")

--local specWarnResonatingScreech		= mod:NewSpecialWarningCount(1294383, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDivebomb			= mod:NewSpecialWarningCount(1297079, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnEchoAssault		= mod:NewSpecialWarningCount(1302850, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnShatterfall			= mod:NewSpecialWarningCount(1294387, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnSonicBlast			= mod:NewSpecialWarningCount(1323462, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnFallingFragments		= mod:NewSpecialWarningCount(1323566, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--local timerResonatingScreechCD		= mod:NewCDCountTimer(20.5, 1294383, nil, nil, nil, 3)
--local timerDivebombCD			= mod:NewCDCountTimer(20.5, 1297079, nil, nil, nil, 3)
--local timerEchoAssaultCD			= mod:NewCDCountTimer(20.5, 1302850, nil, nil, nil, 3)
--local timerShatterfallCD			= mod:NewCDCountTimer(20.5, 1294387, nil, nil, nil, 3)
--local timerSonicBlastCD			= mod:NewCDCountTimer(20.5, 1323462, nil, nil, nil, 3)
--local timerFallingFragmentsCD		= mod:NewCDCountTimer(20.5, 1323566, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1294390, true, 1294390, 1, 1, "placeholder", 2)--Brittle
--mod:AddAuraSoundOption(1294385, true, 1294385, 1, 1, "placeholder", 2)--Azerite Shards
--mod:AddAuraSoundOption(1298667, true, 1298667, 1, 1, "placeholder", 2)--Azerite Resonance
--mod:AddAuraSoundOption(1312129, true, 1312129, 1, 1, "placeholder", 2)--Purified Resonance
--mod:AddAuraSoundOption(1323668, true, 1323668, 1, 1, "placeholder", 2)--Malignant Echo
--mod:AddAuraSoundOption(1325410, true, 1325410, 1, 1, "placeholder", 2)--Fixate
--mod:AddAuraSoundOption(1323836, true, 1323836, 1, 1, "placeholder", 2)--Azerite Surge
--mod:AddAuraSoundOption(1328963, true, 1328963, 1, 1, "placeholder", 2)--Discordant Ringing

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnResonatingScreech:SetAlert(784, "placeholder", 2, 2)
		--specWarnDivebomb:SetAlert(785, "placeholder", 2, 2)
		--specWarnEchoAssault:SetAlert(786, "placeholder", 2, 2)
		--specWarnShatterfall:SetAlert(820, "placeholder", 2, 2)
		--specWarnSonicBlast:SetAlert(1117, "placeholder", 2, 2)
		--specWarnFallingFragments:SetAlert(1122, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--timerResonatingScreechCD:SetTimeline(784, onlyColor)
	--timerDivebombCD:SetTimeline(785, onlyColor)
	--timerEchoAssaultCD:SetTimeline(786, onlyColor)
	--timerShatterfallCD:SetTimeline(820, onlyColor)
	--timerSonicBlastCD:SetTimeline(1117, onlyColor)
	--timerFallingFragmentsCD:SetTimeline(1122, onlyColor)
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
