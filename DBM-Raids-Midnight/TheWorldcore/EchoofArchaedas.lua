local mod = DBM:NewMod(2908, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3546)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnLockdown			= mod:NewSpecialWarningCount(1319949, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDeployConstructs		= mod:NewSpecialWarningCount(1321060, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnProjectGuardians		= mod:NewSpecialWarningCount(1321059, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnForgingStrike		= mod:NewSpecialWarningCount(1321857, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnMeltdown			= mod:NewSpecialWarningCount(1324565, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnEclipsedVerdict		= mod:NewSpecialWarningCount(1318047, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDirectiveConsume		= mod:NewSpecialWarningCount(1323999, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDirectiveWhirlwind		= mod:NewSpecialWarningCount(1322074, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDirectiveEradicate		= mod:NewSpecialWarningCount(1328684, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Heroic+Mythic only
--local specWarnDarkenedCosmos		= mod:NewSpecialWarningCount(1330345, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDyingStar			= mod:NewSpecialWarningCount(1329919, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnReverberatingSlams		= mod:NewSpecialWarningCount(1331541, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnTitanicCleave		= mod:NewSpecialWarningCount(1319743, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnContainment		= mod:NewSpecialWarningCount(1326854, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDarkLightning		= mod:NewSpecialWarningCount(1325254, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnParticleBeam		= mod:NewSpecialWarningCount(1327103, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnNeutralizingShield		= mod:NewSpecialWarningCount(1334568, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Heroic+Mythic only

--Likely primary timers
--local timerLockdownCD			= mod:NewCDCountTimer(20.5, 1319949, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerDeployConstructsCD		= mod:NewCDCountTimer(20.5, 1321060, nil, nil, nil, 3)
--local timerForgingStrikeCD		= mod:NewCDCountTimer(20.5, 1321857, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerEclipsedVerdictCD		= mod:NewCDCountTimer(20.5, 1318047, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.IMPORTANT_ICON)
--local timerDirectiveEradicateCD		= mod:NewCDCountTimer(20.5, 1328684, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)--Heroic+Mythic only
--local timerDarkenedCosmosCD		= mod:NewCDCountTimer(20.5, 1330345, nil, nil, nil, 3)
--local timerDarkLightningCD			= mod:NewCDCountTimer(20.5, 1325254, nil, nil, nil, 3)

--Likely secondary timers
--local timerDirectiveWhirlwindCD		= mod:NewCDCountTimer(20.5, 1322074, nil, nil, nil, 3)
--local timerReverberatingSlamsCD		= mod:NewCDCountTimer(20.5, 1331541, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
--local timerContainmentCD			= mod:NewCDCountTimer(20.5, 1326854, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerNeutralizingShieldCD		= mod:NewCDCountTimer(20.5, 1334568, nil, nil, nil, 5, nil, DBM_COMMON_L.HEROIC_ICON..DBM_COMMON_L.DAMAGE_ICON)--Heroic+Mythic only

--Uncertain timer candidates
--local timerProjectGuardiansCD		= mod:NewCDCountTimer(20.5, 1321059, nil, nil, nil, 3)
--local timerMeltdownCD			= mod:NewCDCountTimer(20.5, 1324565, nil, nil, nil, 3)
--local timerDirectiveConsumeCD		= mod:NewCDCountTimer(20.5, 1323999, nil, nil, nil, 3)
--local timerDyingStarCD			= mod:NewCDCountTimer(20.5, 1329919, nil, nil, nil, 3)
--local timerTitanicCleaveCD			= mod:NewCDCountTimer(20.5, 1319743, nil, nil, nil, 3)
--local timerParticleBeamCD			= mod:NewCDCountTimer(20.5, 1327103, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1317303, true, 1317303, 1, 1, "placeholder", 2)--The Dark Eclipse
--mod:AddAuraSoundOption(1326106, true, 1319949, 1, 1, "placeholder", 2)--Unauthorized Access (Lockdown)
--mod:AddAuraSoundOption(1319895, true, 1319949, 1, 1, "placeholder", 2)--Lockdown Network (Lockdown)
--mod:AddAuraSoundOption(1323334, true, 1321060, 1, 1, "placeholder", 2)--Corruption Overload (Deploy Constructs)
--mod:AddAuraSoundOption(1319665, true, 1321060, 1, 1, "placeholder", 2)--Titanic Resonance (Deploy Constructs)
--mod:AddAuraSoundOption(1321071, true, 1321060, 1, 1, "placeholder", 2)--Projected Plating (Deploy Constructs)
--mod:AddAuraSoundOption(1333946, true, 1319949, 1, 1, "placeholder", 2)--Purging Protocol (Lockdown)
--mod:AddAuraSoundOption(1334571, true, 1321060, 1, 1, "placeholder", 2)--Neutralization (Deploy Constructs)
--mod:AddAuraSoundOption(1321042, true, 1325471, 1, 1, "placeholder", 2)--Core Discharge (Runaway Meltdown)
--mod:AddAuraSoundOption(1318179, true, 1321857, 1, 1, "placeholder", 2)--Directive: Bulwark (Forging Strike)
--mod:AddAuraSoundOption(1324619, true, 1329135, 1, 1, "placeholder", 2)--Mainframe Component (Malevolent Upload)
--mod:AddAuraSoundOption(1326117, true, 1329135, 1, 1, "placeholder", 2)--Overwrite (Malevolent Upload)
--mod:AddAuraSoundOption(1325471, true, 1325471, 1, 1, "placeholder", 2)--Runaway Meltdown
--mod:AddAuraSoundOption(1323561, true, 1318047, 1, 1, "placeholder", 2)--Corrupted Mass (Eclipsed Verdict)
--mod:AddAuraSoundOption(1323705, true, 1318047, 1, 1, "placeholder", 2)--Corruption (Eclipsed Verdict)
--mod:AddAuraSoundOption(1325973, true, 1325973, 1, 1, "placeholder", 2)--Resonance of the Worldsoul
--mod:AddAuraSoundOption(1326588, true, 1326588, 1, 1, "placeholder", 2)--Whispers of the Worldsoul
--mod:AddAuraSoundOption(1326870, true, 1321060, 1, 1, "placeholder", 2)--Defense Matrix (Deploy Constructs)
--mod:AddAuraSoundOption(1326892, true, 1321060, 1, 1, "placeholder", 2)--Extermination Beam (Deploy Constructs)
--mod:AddAuraSoundOption(1323491, true, 1318047, 1, 1, "placeholder", 2)--Null Fracture (Eclipsed Verdict)
--mod:AddAuraSoundOption(1327328, true, 1327328, 1, 1, "placeholder", 2)--Void Convulsions
--mod:AddAuraSoundOption(1329402, true, 1321857, 1, 1, "placeholder", 2)--Replication Circuit (Forging Strike)
--mod:AddAuraSoundOption(1324139, true, 1324139, 1, 1, "placeholder", 2)--Totality
--mod:AddAuraSoundOption(1329815, true, 1321857, 1, 1, "placeholder", 2)--Fractured Will (Forging Strike)
--mod:AddAuraSoundOption(1319739, true, 1321060, 1, 1, "placeholder", 2)--Titanic Barrage (Deploy Constructs)
--mod:AddAuraSoundOption(1329135, true, 1329135, 1, 1, "placeholder", 2)--Malevolent Upload
--mod:AddAuraSoundOption(1330971, true, 1330345, 1, 1, "placeholder", 2)--Umbral Constellation (Darkened Cosmos)
--mod:AddAuraSoundOption(1335031, true, 1321060, 1, 1, "placeholder", 2)--Power Failure (Deploy Constructs)

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnLockdown:SetAlert({1169, 1183}, "placeholder", 2, 2)
		--specWarnDeployConstructs:SetAlert(1170, "placeholder", 2, 2)
		--specWarnProjectGuardians:SetAlert(1171, "placeholder", 2, 2)
		--specWarnForgingStrike:SetAlert({1172, 1265}, "placeholder", 2, 2)
		--specWarnMeltdown:SetAlert(1173, "placeholder", 2, 2)
		--specWarnEclipsedVerdict:SetAlert({1174, 1266}, "placeholder", 2, 2)
		--specWarnDirectiveConsume:SetAlert({1175, 1184}, "placeholder", 2, 2)
		--specWarnDirectiveWhirlwind:SetAlert(1187, "placeholder", 2, 2)
		--specWarnDirectiveEradicate:SetAlert({1242, 1267}, "placeholder", 2, 2)
		--specWarnDarkenedCosmos:SetAlert({1243, 1247}, "placeholder", 2, 2)
		--specWarnDyingStar:SetAlert({1244, 1250}, "placeholder", 2, 2)
		--specWarnReverberatingSlams:SetAlert(1245, "placeholder", 2, 2)
		--specWarnTitanicCleave:SetAlert(1246, "placeholder", 2, 2)
		--specWarnContainment:SetAlert(1248, "placeholder", 2, 2)
		--specWarnDarkLightning:SetAlert(1249, "placeholder", 2, 2)
		--specWarnParticleBeam:SetAlert(1251, "placeholder", 2, 2)
		--specWarnNeutralizingShield:SetAlert(1280, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerLockdownCD:SetTimeline({1169, 1183}, onlyColor)
	--timerDeployConstructsCD:SetTimeline(1170, onlyColor)
	--timerForgingStrikeCD:SetTimeline({1172, 1265}, onlyColor)
	--timerEclipsedVerdictCD:SetTimeline({1174, 1266}, onlyColor)
	--timerDirectiveEradicateCD:SetTimeline({1242, 1267}, onlyColor)
	--timerDarkenedCosmosCD:SetTimeline({1243, 1247}, onlyColor)
	--timerDarkLightningCD:SetTimeline(1249, onlyColor)

	--Likely secondary timers
	--timerDirectiveWhirlwindCD:SetTimeline(1187, onlyColor)
	--timerReverberatingSlamsCD:SetTimeline(1245, onlyColor)
	--timerContainmentCD:SetTimeline(1248, onlyColor)
	--timerNeutralizingShieldCD:SetTimeline(1280, onlyColor)

	--Uncertain timer candidates
	--timerProjectGuardiansCD:SetTimeline(1171, onlyColor)
	--timerMeltdownCD:SetTimeline(1173, onlyColor)
	--timerDirectiveConsumeCD:SetTimeline({1175, 1184}, onlyColor)
	--timerDyingStarCD:SetTimeline({1244, 1250}, onlyColor)
	--timerTitanicCleaveCD:SetTimeline(1246, onlyColor)
	--timerParticleBeamCD:SetTimeline(1251, onlyColor)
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
