local mod = DBM:NewMod(2903, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3541)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnWrithingMadness		= mod:NewSpecialWarningCount(1306093, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnAbyssalDomain		= mod:NewSpecialWarningCount(1306640, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnPhantasmalEchoes		= mod:NewSpecialWarningCount(1307759, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnAbyssalEnd			= mod:NewSpecialWarningCount(1308765, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--Likely primary timers
--local timerWrithingMadnessCD		= mod:NewCDCountTimer(20.5, 1306093, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
--local timerAbyssalDomainCD			= mod:NewCDCountTimer(20.5, 1306640, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

--Uncertain timer candidates
--local timerPhantasmalEchoesCD		= mod:NewCDCountTimer(20.5, 1307759, nil, nil, nil, 3)
--local timerAbyssalEndCD			= mod:NewCDCountTimer(20.5, 1308765, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1306935, true, 1306640, 1, 1, "placeholder", 2)--Abyssal Crush (Abyssal Domain)
--mod:AddAuraSoundOption(1307546, true, 1306640, 1, 1, "placeholder", 2)--Unchecked Anger (Abyssal Domain)
--mod:AddAuraSoundOption(1310859, true, 1306640, 1, 1, "placeholder", 2)--Void-Tempered (Abyssal Domain)
--mod:AddAuraSoundOption(1310880, true, 1310880, 1, 1, "placeholder", 2)--Phantasmal Wrath
--mod:AddAuraSoundOption(1309589, true, 1309589, 1, 1, "placeholder", 2)--Abyssal Assault
--mod:AddAuraSoundOption(1315707, true, 1309589, 1, 1, "placeholder", 2)--Oblivion's End (Abyssal Assault)
--mod:AddAuraSoundOption(1305304, true, 1306093, 1, 1, "placeholder", 2)--Consuming Horror (Writhing Madness)
--mod:AddAuraSoundOption(1309615, true, 1309589, 1, 1, "placeholder", 2)--Unchecked Rage (Abyssal Assault)
--mod:AddAuraSoundOption(1308484, true, 1308484, 1, 1, "placeholder", 2)--Phantasmal Oblivion (Triggered by: Phantasmal Wrath, Phantasmal Echoes)
--mod:AddAuraSoundOption(1317945, true, 1317945, 1, 1, "placeholder", 2)--Oblivion's Grasp
--mod:AddAuraSoundOption(1304906, true, 1317945, 1, 1, "placeholder", 2)--Void Bound (Oblivion's Grasp)

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnWrithingMadness:SetAlert({922, 936, 1084}, "placeholder", 2, 2)
		--specWarnAbyssalDomain:SetAlert(923, "placeholder", 2, 2)
		--specWarnPhantasmalEchoes:SetAlert(924, "placeholder", 2, 2)
		--specWarnAbyssalEnd:SetAlert(925, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerWrithingMadnessCD:SetTimeline({922, 936, 1084}, onlyColor)
	--timerAbyssalDomainCD:SetTimeline(923, onlyColor)

	--Uncertain timer candidates
	--timerPhantasmalEchoesCD:SetTimeline(924, onlyColor)
	--timerAbyssalEndCD:SetTimeline(925, onlyColor)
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
