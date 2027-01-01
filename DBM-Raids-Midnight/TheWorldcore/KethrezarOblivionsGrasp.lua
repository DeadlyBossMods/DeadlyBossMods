if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2903, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3541)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--TODO, tankswap in hardcode
--TODO, maybe add extra soak warnings for 3 soaks after abyssal domain
--TODO, stage 2 stuff, never saw it on PTR so can't confirm timers
--local warnPhantasmalEchoes			= mod:Warning({type = "count", spellId = 1307759, color = 1})--Hardcode Only

local specWarnWrithingMadness		= mod:Warning({type = "count", spellId = 1306093, color = 2, special = true, voiceVersion = 19, voice = "orbsincoming"})
local specWarnAbyssalDomain			= mod:Warning({type = "count", spellId = 1306640, color = 2, special = true, voiceVersion = 2, voice = "gathershare"})
--local specWarnAbyssalEnd			= mod:Warning({type = "count", spellId = 1308765, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

local timerWrithingMadnessCD		= mod:NewCDCountTimer(20.5, 1306093, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
local timerAbyssalDomainCD			= mod:NewCDCountTimer(20.5, 1306640, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerPhantasmalEchoesCD		= mod:NewCDCountTimer(20.5, 1307759, nil, nil, nil, 3)
--Uncertain timer candidates
--local timerAbyssalEndCD			= mod:NewCDCountTimer(20.5, 1308765, nil, nil, nil, 3)

mod:AddAuraSoundOption(1307546, true, 1306640, 1, 3, "stunyou", 19)--Unchecked Anger (Abyssal Domain, ie player messed up abyssal crush soak)
mod:AddAuraSoundOption(1310859, true, 1306640, 1, 1, "debuffyou", 17)--Void-Tempered (Abyssal Domain)
--mod:AddAuraSoundOption(1309589, true, 1309589, 1, 1, "placeholder", 2)--Abyssal Assault
mod:AddAuraSoundOption(1315707, true, 1309589, 1, 3, "debuffyou", 2)--Oblivion's End (Abyssal Assault)
--mod:AddAuraSoundOption(1305304, true, 1306093, 1, 1, "placeholder", 2)--Consuming Horror (Writhing Madness)
mod:AddAuraSoundOption(1309615, true, 1309589, 1, 3, "stunyou", 19)--Unchecked Rage (Abyssal Assault, ie player messed up soak)
mod:AddAuraSoundOption(1308484, true, 1308484, 1, 1, "lineyou", 17)--Phantasmal Oblivion (Triggered by: Phantasmal Wrath, Phantasmal Echoes)
mod:AddAuraSoundOption(1317945, true, 1317945, 1, 1, "graspyou", 19)--Oblivion's Grasp (iffy if right id)
--mod:AddAuraSoundOption(1304906, false, 1317945, 1, 3, "debuffyou", 2)--Void Bound (Oblivion's Grasp)

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		specWarnWrithingMadness:SetAlert({922, 936, 1084}, "orbsincoming", 19, 2)
		specWarnAbyssalDomain:SetAlert(923, "gathershare", 2, 2)
		--specWarnAbyssalEnd:SetAlert(925, "placeholder", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerWrithingMadnessCD:SetTimeline({922, 936, 1084}, onlyColor)
	timerAbyssalDomainCD:SetTimeline(923, onlyColor)

	--Uncertain timer candidates
	timerPhantasmalEchoesCD:SetTimeline(924, onlyColor)
	--timerAbyssalEndCD:SetTimeline(925, onlyColor)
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
