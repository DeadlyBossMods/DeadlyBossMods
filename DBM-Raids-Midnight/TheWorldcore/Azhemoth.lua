if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2902, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3540)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local warnCrystallineSling			= mod:Warning({type = "count", spellId = 1308551, color = 2})--Hardcode only
--local warnRupturingSpikes				= mod:Warning({type = "count", spellId = 1310958, color = 2})--Hardcode only

--local specWarnCrystallineSling		= mod:Warning({type = "blizzyou", spellId = 1308551, color = 1, special = true, voiceVersion = 17, voice = "lineyou"})--To be used when hardcodes more polished. aura sound for now
local specWarnEarthfractureStomp		= mod:Warning({type = "count", spellId = 1310265, color = 2, special = true, voiceVersion = 2, voice = "aesoon"})
local specWarnBonecrumbleSlam			= mod:Warning({type = "defensive", spellId = 1313406, color = 1, special = true, voiceVersion = 2, voice = "defensive"})
local specWarnCrystallineRebound		= mod:Warning({type = "dodgecount", spellId = 1308615, color = 2, special = true, voiceVersion = 2, voice = "farfromline"})
local specWarnRadiantDeluge				= mod:Warning({type = "count", spellId = 1311019, color = 2, special = true, voiceVersion = 2, voice = "watchorb"})
local specWarnShatteringDescent			= mod:Warning({type = "count", spellId = 1311557, color = 2, special = true, voiceVersion = 2, voice = "watchstep"})

local timerCrystallineSlingCD			= mod:NewCDCountTimer(20.5, 1308551, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerEarthfractureStompCD			= mod:NewCDCountTimer(20.5, 1310265, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerBonecrumbleSlamCD			= mod:NewCDCountTimer(20.5, 1313406, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRupturingSpikesCD			= mod:NewCDCountTimer(20.5, 1310958, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerCrystallineReboundCD			= mod:NewCDCountTimer(20.5, 1308615, nil, nil, nil, 3)
local timerRadiantDelugeCD				= mod:NewCDCountTimer(20.5, 1311019, nil, nil, nil, 3)
--local timerShatteringDescentCD		= mod:NewCDCountTimer(20.5, 1311557, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)

mod:AddAuraSoundOption(1308553, true, 1308551, 1, 1, "lineyou", 17)--Crystalline Impact (Crystalline Sling)
mod:AddAuraSoundOption(1310229, true, 1308551, 1, 3, "stunyou", 19)--Crystalline Collision (Crystalline Sling)
mod:AddAuraSoundOption(1310960, true, 1310958, 1, 1, "runout", 2)--Rupturing Spikes (Switch to BlizzYou if possible later)
mod:AddAuraSoundOption(1310268, true, 1310268, 1, 2, "watchfeet", 8)--Fractured Earth (Triggered by: Rupturing Spikes, Earthfracture Stomp)
mod:AddAuraSoundOption(1309212, "Tank", 1309209, 1, 0, "moveboss", 2, nil, nil, nil, "boss2")--Amplified Resonance (Resonant Bond)
mod:AddAuraSoundOption(1313460, true, 1313460, 1, 1, "fixateyou", 19)--Fixate (This has encounter warning but auras have better throttle tech so we prefer it)

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		specWarnEarthfractureStomp:SetAlert({989, 1032}, "aesoon", 2, 2)
		if self:IsTank() then
			specWarnBonecrumbleSlam:SetAlert(990, "defensive", 2, 2)
		end
		specWarnCrystallineRebound:SetAlert(992, "farfromline", 2, 2)
		specWarnRadiantDeluge:SetAlert({993, 1186}, "watchorb", 2, 2)
		specWarnShatteringDescent:SetAlert(1004, "watchstep", 2, 2, 0)--No timer, just ENCOUNTER_WARNING
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerCrystallineSlingCD:SetTimeline(988, onlyColor)
	timerEarthfractureStompCD:SetTimeline({989, 1032}, onlyColor)
	timerBonecrumbleSlamCD:SetTimeline(990, onlyColor)
	timerRupturingSpikesCD:SetTimeline(991, onlyColor)
	timerCrystallineReboundCD:SetTimeline(992, onlyColor)
	timerRadiantDelugeCD:SetTimeline({993, 1186}, onlyColor)
	--timerShatteringDescentCD:SetTimeline(1004, onlyColor)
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
