local mod = DBM:NewMod(2902, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3540)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnCrystallineSling		= mod:NewSpecialWarningCount(1308551, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnEarthfractureStomp	= mod:NewSpecialWarningCount(1310265, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnBonecrumbleSlam		= mod:NewSpecialWarningCount(1313406, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnRupturingSpikes		= mod:NewSpecialWarningCount(1310958, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnCrystallineRebound	= mod:NewSpecialWarningCount(1308615, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnRadiantDeluge		= mod:NewSpecialWarningCount(1311019, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnShatteringDescent	= mod:NewSpecialWarningCount(1311557, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--Likely primary timers
local timerCrystallineSlingCD		= mod:NewCDCountTimer(20.5, 1308551, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerEarthfractureStompCD		= mod:NewCDCountTimer(20.5, 1310265, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
--local timerBonecrumbleSlamCD		= mod:NewCDCountTimer(20.5, 1313406, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerRupturingSpikesCD		= mod:NewCDCountTimer(20.5, 1310958, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerCrystallineReboundCD		= mod:NewCDCountTimer(20.5, 1308615, nil, nil, nil, 3)
--local timerRadiantDelugeCD			= mod:NewCDCountTimer(20.5, 1311019, nil, nil, nil, 3)
--local timerShatteringDescentCD		= mod:NewCDCountTimer(20.5, 1311557, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)

--mod:AddAuraSoundOption(1310225, true, 1310225, 1, 1, "placeholder", 2)--Crystalline Impact (Triggered by: Crystalline Sling, Crystalline Rebound)
--mod:AddAuraSoundOption(1308609, true, 1308551, 1, 1, "placeholder", 2)--Crystalline Tremor (Crystalline Sling)
--mod:AddAuraSoundOption(1310229, true, 1308551, 1, 1, "placeholder", 2)--Crystalline Collision (Crystalline Sling)
--mod:AddAuraSoundOption(1310268, true, 1310268, 1, 1, "placeholder", 2)--Fractured Earth (Triggered by: Rupturing Spikes, Earthfracture Stomp)
--mod:AddAuraSoundOption(1309281, true, 1309281, 1, 1, "placeholder", 2)--Crystalized Crust
--mod:AddAuraSoundOption(1309209, true, 1309209, 1, 1, "placeholder", 2)--Resonant Bond
--mod:AddAuraSoundOption(1309212, true, 1309209, 1, 1, "placeholder", 2)--Amplified Resonance (Resonant Bond)
--mod:AddAuraSoundOption(1309207, true, 1309207, 1, 1, "placeholder", 2)--Radiant Blast
--mod:AddAuraSoundOption(1313460, true, 1313460, 1, 1, "placeholder", 2)--Fixate
--mod:AddAuraSoundOption(1315453, true, 1311557, 1, 1, "placeholder", 2)--Crumbled Azerite (Shattering Descent)
--mod:AddAuraSoundOption(1315882, true, 1315882, 1, 1, "placeholder", 2)--Pulsing Core
--mod:AddAuraSoundOption(1311489, true, 1311489, 1, 1, "placeholder", 2)--Aerial Aegis
--mod:AddAuraSoundOption(1327918, true, 1327918, 1, 1, "placeholder", 2)--Jagged Fists
--mod:AddAuraSoundOption(1328249, true, 1308551, 1, 1, "placeholder", 2)--Splintering Shield (Crystalline Sling)
--mod:AddAuraSoundOption(1328247, true, 1308551, 1, 1, "placeholder", 2)--Explode (Crystalline Sling)
--mod:AddAuraSoundOption(1329348, true, 1329348, 1, 1, "placeholder", 2)--Unbound Echoes

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnCrystallineSling:SetAlert(988, "placeholder", 2, 2)
		--specWarnEarthfractureStomp:SetAlert({989, 1032}, "placeholder", 2, 2)
		--specWarnBonecrumbleSlam:SetAlert(990, "placeholder", 2, 2)
		--specWarnRupturingSpikes:SetAlert(991, "placeholder", 2, 2)
		--specWarnCrystallineRebound:SetAlert(992, "placeholder", 2, 2)
		--specWarnRadiantDeluge:SetAlert({993, 1186}, "placeholder", 2, 2)
		--specWarnShatteringDescent:SetAlert(1004, "placeholder", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	timerCrystallineSlingCD:SetTimeline(988, onlyColor)
	--timerEarthfractureStompCD:SetTimeline({989, 1032}, onlyColor)
	--timerBonecrumbleSlamCD:SetTimeline(990, onlyColor)
	--timerRupturingSpikesCD:SetTimeline(991, onlyColor)
	--timerCrystallineReboundCD:SetTimeline(992, onlyColor)
	--timerRadiantDelugeCD:SetTimeline({993, 1186}, onlyColor)
	--timerShatteringDescentCD:SetTimeline(1004, onlyColor)
end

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
