if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2908, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3546)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--Blizzard coded containment warnings to spam with no throttle, so using ENCOUNTER_WARNING for it is banned
--Totality is phase change ability, but batch timer stops/starts should pick it up, otherwise meltdown expiring should
--local warnLockdown				= mod:NewCountAnnounce(1319949, 2)--Hardcode only
--local warnReverberatingSlams		= mod:NewCountAnnounce(1331541, 2)--Hardcode only

local specWarnLockdown				= mod:NewSpecialWarningBlizzYou(1319949, nil, nil, nil, 1, 2, nil, nil, "scatter")
local specWarnDeployConstructs		= mod:NewSpecialWarningCount(1321060, nil, nil, nil, 1, 2, nil, nil, "killmob")
--local specWarnProjectGuardians		= mod:NewSpecialWarningCount(1321059, nil, nil, nil, 2, 2, nil, nil, "placeholder")
local specWarnForgingStrike			= mod:NewSpecialWarningCount(1321857, nil, nil, nil, 2, 2, nil, nil, "defensive")
local specWarnMeltdown				= mod:NewSpecialWarningSpell(1324565, nil, nil, nil, 2, 2, nil, nil, "phasechange")
local specWarnEclipsedVerdict		= mod:NewSpecialWarningDefensive(1318047, nil, nil, nil, 1, 2, nil, nil, "defensive")
--local specWarnDirectiveConsume		= mod:NewSpecialWarningCount(1323999, nil, nil, nil, 2, 2, nil, nil, "placeholder")
local specWarnDirectiveWhirlwind		= mod:NewSpecialWarningCount(1322074, nil, nil, nil, 2, 2, nil, nil, "watchstep")
--local specWarnDirectiveEradicate		= mod:NewSpecialWarningCount(1328684, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Heroic+Mythic only
local specWarnDarkenedCosmos		= mod:NewSpecialWarningBlizzYou(1330345, nil, nil, nil, 1, 2, nil, nil, "targetyou")
--local specWarnDyingStar			= mod:NewSpecialWarningCount(1329919, nil, nil, nil, 2, 2, nil, nil, "placeholder")
local specWarnReverberatingSlams	= mod:NewSpecialWarningCount(1331541, nil, nil, nil, 2, 2, nil, nil, "aesoon")--Remove if it feels too spammy
--local specWarnTitanicCleave		= mod:NewSpecialWarningCount(1319743, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnContainment			= mod:NewSpecialWarningBlizzYou(1326854, nil, nil, nil, 1, 19, nil, nil, "fixateyou")--DO NOT USE, SPAMMY
local specWarnDarkLightning			= mod:NewSpecialWarningBlizzYou(1325254, nil, nil, nil, 1, 2, nil, nil, "scatter")
--local specWarnParticleBeam		= mod:NewSpecialWarningCount(1327103, nil, nil, nil, 2, 2, nil, nil, "placeholder")
local specWarnNeutralizingShield	= mod:NewSpecialWarningSwitchCount(1334568, "Dps", nil, nil, 2, 2, nil, nil, "attackshield")--Heroic+Mythic only

--Likely primary timers
local timerLockdownCD				= mod:NewCDCountTimer(20.5, 1319949, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerDeployConstructsCD		= mod:NewCDCountTimer(20.5, 1321060, nil, nil, nil, 3)
local timerForgingStrikeCD			= mod:NewCDCountTimer(20.5, 1321857, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerDirectiveWhirlwindCD		= mod:NewCDCountTimer(20.5, 1322074, nil, nil, nil, 3)
local timerReverberatingSlamsCD		= mod:NewCDCountTimer(20.5, 1331541, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerMeltdownCD				= mod:NewCDCountTimer(20.5, 1324565, nil, nil, nil, 6)

local timerEclipsedVerdictCD		= mod:NewCDCountTimer(20.5, 1318047, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.IMPORTANT_ICON)
local timerDirectiveEradicateCD		= mod:NewCDCountTimer(20.5, 1328684, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)--Heroic+Mythic only
local timerDarkenedCosmosCD			= mod:NewCDCountTimer(20.5, 1330345, nil, nil, nil, 3)
--local timerDarkLightningCD			= mod:NewCDCountTimer(20.5, 1325254, nil, nil, nil, 3)

--Uncertain timer candidates
--local timerProjectGuardiansCD		= mod:NewCDCountTimer(20.5, 1321059, nil, nil, nil, 3)--Not in journal, mythic?
--local timerDirectiveConsumeCD		= mod:NewCDCountTimer(20.5, 1323999, nil, nil, nil, 3)--Not in journal, mythic?
--local timerDyingStarCD			= mod:NewCDCountTimer(20.5, 1329919, nil, nil, nil, 3)--Not in journal, mythic?
--local timerTitanicCleaveCD		= mod:NewCDCountTimer(20.5, 1319743, nil, nil, nil, 3)--Not in journal, mythic?
--local timerParticleBeamCD			= mod:NewCDCountTimer(20.5, 1327103, nil, nil, nil, 3)--Not in journal, mythic?

--mod:AddAuraSoundOption(1321541, true, 1319949, 1, 1, "scatter", 2)--Lockdown (ENCOUNTER_WARNING used)
mod:AddAuraSoundOption(1319895, true, 1319949, 1, 1, "lineyou", 17)--Lockdown Network (Lockdown)
mod:AddAuraSoundOption(1326106, true, 1319949, 1, 3, "safenow", 2)--Unauthorized Access (Lockdown)
mod:AddAuraSoundOption(1333946, true, 1319949, 1, 2, "movetovoid", 21)--Purging Protocol (Lockdown)
mod:AddAuraSoundOption(1326854, true, 1321060, 1, 1, "fixateyou", 19, nil, nil, 3.5)--Containment (Spammy, max throttle of 5 used, has ENCOUNTER_WARNING but we avoid since that one is NOT throttled)
mod:AddAuraSoundOption(1317303, true, 1317303, 1, 1, "voidyou", 19)--The Dark Eclipse
mod:AddAuraSoundOption(1329815, true, 1321857, 1, 1, "debuffyou", 17)--Fractured Will (Forging Strike)
mod:AddAuraSoundOption(1326934, true, 1321060, 1, 1, "moveboss", 2, nil, nil, nil, "boss")--Projected Plating (Deploy Constructs)
mod:AddAuraSoundOption(1323705, true, 1318047, 1, 1, "absorbyou", 19)--Corruption (Eclipsed Verdict)
mod:AddAuraSoundOption(1323491, true, 1318047, 1, 1, "debuffyou", 2)--Null Fracture (Eclipsed Verdict)
mod:AddAuraSoundOption(1324619, true, 1324619, 1, 1, "useitem", 2)--Mainframe Component (Malevolent Upload)

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		specWarnLockdown:SetAlert({1169, 1183}, "scatter", 2, 2, 0)
		specWarnDeployConstructs:SetAlert(1170, "killmob", 2, 2)
		--specWarnProjectGuardians:SetAlert(1171, "placeholder", 2, 2)
		--TODO, figure out which ID is tank and which ID is lines that come after, so it can be type 0'd and targeted better
		specWarnForgingStrike:SetAlert({1172, 1265}, self:IsTank() and "defensive" or "watchstep", 2, 2)
		specWarnMeltdown:SetAlert(1173, "phasechange", 2, 2)
		if self:IsTank() then
			specWarnEclipsedVerdict:SetAlert({1174, 1266}, "defensive", 2, 2)
		end
		--specWarnDirectiveConsume:SetAlert({1175, 1184}, "placeholder", 2, 2)
		specWarnDirectiveWhirlwind:SetAlert(1187, "watchstep", 2, 2)
		--specWarnDirectiveEradicate:SetAlert({1242, 1267}, "placeholder", 2, 2)
		specWarnDarkenedCosmos:SetAlert({1243, 1247}, "targetyou", 2, 2, 0)
		--specWarnDyingStar:SetAlert({1244, 1250}, "placeholder", 2, 2)
		specWarnReverberatingSlams:SetAlert(1245, "aesoon", 2, 2)
		--specWarnTitanicCleave:SetAlert(1246, "placeholder", 2, 2)
		--specWarnContainment:SetAlert(1248, "placeholder", 2, 2)
		specWarnDarkLightning:SetAlert(1249, "scatter", 2, 2, 0)
		--specWarnParticleBeam:SetAlert(1251, "placeholder", 2, 2)
		specWarnNeutralizingShield:SetAlert(1280, "attackshield", 2, 2, 0)--No timer, health based
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerLockdownCD:SetTimeline({1169, 1183}, onlyColor)
	timerDeployConstructsCD:SetTimeline(1170, onlyColor)
	timerForgingStrikeCD:SetTimeline({1172, 1265}, onlyColor)
	timerDirectiveWhirlwindCD:SetTimeline(1187, onlyColor)
	timerReverberatingSlamsCD:SetTimeline(1245, onlyColor)
	timerMeltdownCD:SetTimeline(1173, onlyColor)

	timerEclipsedVerdictCD:SetTimeline({1174, 1266}, onlyColor)
	timerDirectiveEradicateCD:SetTimeline({1242, 1267}, onlyColor)
	timerDarkenedCosmosCD:SetTimeline({1243, 1247}, onlyColor)
	--timerDarkLightningCD:SetTimeline(1249, onlyColor)

	--Likely secondary timers
	--timerContainmentCD:SetTimeline(1248, onlyColor)
	--timerNeutralizingShieldCD:SetTimeline(1280, onlyColor)

	--Uncertain timer candidates
	--timerProjectGuardiansCD:SetTimeline(1171, onlyColor)
	--timerDirectiveConsumeCD:SetTimeline({1175, 1184}, onlyColor)
	--timerDyingStarCD:SetTimeline({1244, 1250}, onlyColor)
	--timerTitanicCleaveCD:SetTimeline(1246, onlyColor)
	--timerParticleBeamCD:SetTimeline(1251, onlyColor)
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
