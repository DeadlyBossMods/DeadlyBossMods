local mod = DBM:NewMod(2905, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3543)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnVoidclawSlam		= mod:NewSpecialWarningCount(1307463, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnCosmicCollision		= mod:NewSpecialWarningCount(1308158, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnUnstableEnergy		= mod:NewSpecialWarningCount(1307616, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnOmegaBeam			= mod:NewSpecialWarningCount(1308392, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnCannonPrimed		= mod:NewSpecialWarningCount(1308560, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnBerserk			= mod:NewSpecialWarningCount(26662, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnTheOracle			= mod:NewSpecialWarningCount(1327606, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--Likely primary timers
--local timerVoidclawSlamCD			= mod:NewCDCountTimer(20.5, 1307463, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerCosmicCollisionCD		= mod:NewCDCountTimer(20.5, 1308158, nil, nil, nil, 3)
--local timerUnstableEnergyCD		= mod:NewCDCountTimer(20.5, 1307616, nil, nil, nil, 3)
--local timerOmegaBeamCD			= mod:NewCDCountTimer(20.5, 1308392, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
--local timerCannonPrimedCD			= mod:NewCDCountTimer(20.5, 1308560, nil, nil, nil, 3)

--Uncertain timer candidates
--local timerBerserkCD			= mod:NewCDCountTimer(20.5, 26662, nil, nil, nil, 3)
--local timerTheOracleCD			= mod:NewCDCountTimer(20.5, 1327606, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1307583, true, 1307583, 1, 1, "placeholder", 2)--Umbral Formation
--mod:AddAuraSoundOption(1308577, true, 1308560, 1, 1, "placeholder", 2)--Colossal Titanshell (Cannon Primed!)
--mod:AddAuraSoundOption(1308611, true, 1308560, 1, 1, "placeholder", 2)--Aegisguard Canister (Cannon Primed!)
--mod:AddAuraSoundOption(1308621, true, 1308560, 1, 1, "placeholder", 2)--Realmbreaker Round (Cannon Primed!)
--mod:AddAuraSoundOption(1308828, true, 1308828, 1, 1, "placeholder", 2)--Request Munitions
--mod:AddAuraSoundOption(1312261, true, 1312261, 1, 1, "placeholder", 2)--Void Spit
--mod:AddAuraSoundOption(1312407, true, 1312407, 1, 1, "placeholder", 2)--Dark Force
--mod:AddAuraSoundOption(1312506, true, 1312506, 1, 1, "placeholder", 2)--Frantic Leap
--mod:AddAuraSoundOption(1307630, true, 1307616, 1, 1, "placeholder", 2)--Void Eruption (Unstable Energy)
--mod:AddAuraSoundOption(1308363, true, 1308158, 1, 1, "placeholder", 2)--Cosmic Miasma (Cosmic Collision)
--mod:AddAuraSoundOption(1308563, true, 1308563, 1, 1, "placeholder", 2)--Heat Vent
--mod:AddAuraSoundOption(1308923, true, 1308923, 1, 1, "placeholder", 2)--Titanic Resistance (Triggered by: Cannon Primed!)
--mod:AddAuraSoundOption(1312103, true, 1312103, 1, 1, "placeholder", 2)--Volatile Detonation (Triggered by: Umbral Formation, Dark Force, Frantic Leap, Cosmic Collision)
--mod:AddAuraSoundOption(1310059, true, 1308560, 1, 1, "placeholder", 2)--Destabilize (Cannon Primed!)
--mod:AddAuraSoundOption(1326911, true, 1326911, 1, 1, "placeholder", 2)--Shadowclaw
--mod:AddAuraSoundOption(1327510, true, 1307583, 1, 1, "placeholder", 2)--Shuddering Tremor (Umbral Formation)
--mod:AddAuraSoundOption(1327370, true, 1327370, 1, 1, "placeholder", 2)--Cosmic Threads
--mod:AddAuraSoundOption(1327501, true, 1327501, 1, 1, "placeholder", 2)--Whispers of Fate
--mod:AddAuraSoundOption(1327373, true, 1327373, 1, 1, "placeholder", 2)--Void Shell

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnVoidclawSlam:SetAlert(1033, "placeholder", 2, 2)
		--specWarnCosmicCollision:SetAlert(1034, "placeholder", 2, 2)
		--specWarnUnstableEnergy:SetAlert(1035, "placeholder", 2, 2)
		--specWarnOmegaBeam:SetAlert(1036, "placeholder", 2, 2)
		--specWarnCannonPrimed:SetAlert(1037, "placeholder", 2, 2)
		--specWarnBerserk:SetAlert(1039, "placeholder", 2, 2)
		--specWarnTheOracle:SetAlert(1185, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerVoidclawSlamCD:SetTimeline(1033, onlyColor)
	--timerCosmicCollisionCD:SetTimeline(1034, onlyColor)
	--timerUnstableEnergyCD:SetTimeline(1035, onlyColor)
	--timerOmegaBeamCD:SetTimeline(1036, onlyColor)
	--timerCannonPrimedCD:SetTimeline(1037, onlyColor)

	--Uncertain timer candidates
	--timerBerserkCD:SetTimeline(1039, onlyColor)
	--timerTheOracleCD:SetTimeline(1185, onlyColor)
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
