local mod = DBM:NewMod(2910, "DBM-Lairs-Midnight", 4, 1328)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3549)
mod:SetZone(3086)

mod:RegisterCombat("combat")

--TODO, sonic blast will do threat check in hard code and use frontalyou instead of frontal if you're highest threat
--TODO, a divebomb target announce will work in hardcode
local specWarnResonatingScreech		= mod:NewSpecialWarningCount(1294383, nil, nil, nil, 2, 2, nil, nil, "aesoon")
local specWarnDivebomb				= mod:NewSpecialWarningCount(1297079, nil, nil, nil, 1, 2, nil, nil, "gathershare")
local specWarnEchoAssault			= mod:NewSpecialWarningMoveAwayCount(1302850, nil, nil, nil, 2, 2, nil, nil, "scatter")
local specWarnShatterfall			= mod:NewSpecialWarningCount(1294387, nil, nil, nil, 2, 2, nil, nil, "watchstep")
local specWarnSonicBlast			= mod:NewSpecialWarningCount(1323462, nil, nil, nil, 2, 15, nil, nil, "frontal")
--local specWarnFallingFragments	= mod:NewSpecialWarningCount(1323566, nil, nil, nil, 2, 2, nil, nil, "placeholder")

local timerResonatingScreechCD		= mod:NewCDCountTimer(20.5, 1294383, nil, nil, nil, 2)
local timerDivebombCD				= mod:NewCDCountTimer(20.5, 1297079, nil, nil, nil, 3)
local timerEchoAssaultCD			= mod:NewCDCountTimer(20.5, 1302850, nil, nil, nil, 3)
local timerShatterfallCD			= mod:NewCDCountTimer(20.5, 1294387, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
local timerSonicBlastCD				= mod:NewCDCountTimer(20.5, 1323462, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerFallingFragmentsCD		= mod:NewCDCountTimer(20.5, 1323566, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)

mod:AddAuraSoundOption(1294385, true, 1294383, 1, 1, "defensive", 2, 1)--Azerite Shards (Resonating Screech)
mod:AddAuraSoundOption(1325410, true, -36002, 1, 1, "fixateyou", 19)--Fixate (Living Crystal)
mod:AddAuraSoundOption(1328963, false, 1323462, 1, 1, "debuffyou", 17)--Discordant Ringing (Sonic Blast)

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		specWarnResonatingScreech:SetAlert(784, "aesoon", 2, 2)
		specWarnDivebomb:SetAlert(785, "gathershare", 2, 2)--Need to confirm personal player targetting message
		specWarnEchoAssault:SetAlert(786, "scatter", 2, 2)
		specWarnShatterfall:SetAlert(820, "watchstep", 2, 2)
		specWarnSonicBlast:SetAlert(1117, "frontal", 2, 2)
		--specWarnFallingFragments:SetAlert(1122, "placeholder", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerResonatingScreechCD:SetTimeline(784, onlyColor)
	timerDivebombCD:SetTimeline(785, onlyColor)
	timerEchoAssaultCD:SetTimeline(786, onlyColor)
	timerShatterfallCD:SetTimeline(820, onlyColor)
	timerSonicBlastCD:SetTimeline(1117, onlyColor)
	timerFallingFragmentsCD:SetTimeline(1122, onlyColor)
end

function mod:OnLimitedCombatStart()
	--self:TLCountReset()
	--if DBM.Options.HardcodedTimer and not badStateDetected then
	--	self:IgnoreBlizzardAPI()
	--	self:RegisterShortTermEvents(
	--		"ENCOUNTER_TIMELINE_EVENT_ADDED",
	--		"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
	--	)
	--	setFallback(self, true)
	--else
		setFallback(self)
	--end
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
