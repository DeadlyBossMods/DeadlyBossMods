if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2906, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3544)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--Blizz has encounter event warning for black whole emerging but it can be extremely spammy
--Calamity Foretold phases into futures, but it doesn't have event trigger at all so it's hardcode only phasing
--Cosmic Release phases out of futures, but it also doesn't have event trigger so hardcore only phasing
--Desolatation Beam is currently bugged on blizzards end and not firing timeline or warning events yet
--Stage One: Rift Expanse
mod:AddTimerLine(DBM:EJ_GetSectionInfo(35958))
local specWarnDarkDischarge			= mod:Warning({type = "defensive", spellId = 1325608, color = 1, special = true, voiceVersion = 2, voice = "defensive"})
local specWarnPhantasmalInvocation	= mod:Warning({type = "count", spellId = 1317638, color = 2, special = true, voiceVersion = 21, voice = "staggeredkicks"})
--local specWarnFixate				= mod:Warning({type = "blizzyou", spellId = 1324021, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})--Debuff used instead, since it's throttled
local specWarnCosmicThreads			= mod:Warning({type = "dodgecount", spellId = 1316609, color = 2, special = true, voiceVersion = 2, voice = "farfromline"})
local specWarnShadeInvocation		= mod:Warning({type = "switchcount", spellId = 1324007, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob"})
local specWarnRiftshred				= mod:Warning({type = "count", spellId = 1318075, color = 2, special = true, voiceVersion = 2, voice = "helpsoak"})

local timerDarkDischargeCD			= mod:NewCDCountTimer(20.5, 1325608, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerCosmicThreadsCD			= mod:NewCDCountTimer(20.5, 1316609, nil, nil, nil, 3)
local timerRiftshredCD				= mod:NewCDCountTimer(20.5, 1318075, nil, nil, nil, 5, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerPhantasmalInvocationCD	= mod:NewCDCountTimer(20.5, 1317638, nil, nil, nil, 1, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerShadeInvocationCD		= mod:NewCDCountTimer(20.5, 1324007, nil, nil, nil, 1)

mod:AddAuraSoundOption(1322183, false, 1325608, 1, 3, "debuffyou", 2)--Dark Remnants (Dark Discharge)
mod:AddAuraSoundOption(1326654, true, 1324007, 1, 1, "fixateyou", 19)--Fixate (Shade Invocation)
mod:AddAuraSoundOption(1326672, true, 1324007, 1, 3, "stunyou", 19)--Consume
mod:AddAuraSoundOption(1334881, false, 1324007, 1, 1, "stilldanger", 2, nil, nil, nil, "nameplate")--Rift-Charged
--Turalyan
--mod:AddTimerLine(DBM:EJ_GetSectionInfo(35960))
local specWarnRallytheLight			= mod:Warning({type = "switchcount", spellId = 1322753, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobsoon"})
--local specWarnLightsHammer		= mod:Warning({type = "count", spellId = 1317592, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})--Heroic+Mythic only
local specWarnAtonementStrike		= mod:Warning({type = "defensive", spellId = 1319530, color = 1, special = true, voiceVersion = 2, voice = "lineyou"})

local timerRallytheLightCD			= mod:NewCDCountTimer(20.5, 1322753, nil, nil, nil, 1)
local timerLightsHammerCD			= mod:NewCDCountTimer(20.5, 1317592, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)--Heroic+Mythic only
local timerAtonementStrikeCD		= mod:NewCDCountTimer(20.5, 1319530, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerFutureMaterializedCD		= mod:NewNextCountTimer(20.5, 1322765, nil, nil, nil, 0, nil, DBM_COMMON_L.DEADLY_ICON)--Phase berserk basically

mod:AddAuraSoundOption(1317594, true, 1317592, 1, 1, "poolyou", 18)--Lights Hammer (pool)
mod:AddAuraSoundOption(1317597, "Tank", 1317592, 1, 1, "moveboss", 2, nil, nil, nil, "nameplate")--Lights Hammer (boss) (might be spammy, it'll warn for adds and boss)
mod:AddAuraSoundOption(1317550, true, 1322753, 1, 3, "stunyou", 19)--Blinding Light
mod:AddAuraSoundOption(1319533, false, 1319530, 1, 3, "debuffyou", 2)--Light's Scars (Atonement Strike)
--Arathor
mod:AddTimerLine(DBM:EJ_GetSectionInfo(37401))
local specWarnLonelinessManifest		= mod:Warning({type = "switchcount", spellId = 1319544, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob"})
local specWarnHymnoftheForgotten		= mod:Warning({type = "dodgecount", spellId = 1321215, color = 2, special = true, voiceVersion = 2, voice = "watchstep"})
--local specWarnResentmentManifest		= mod:Warning({type = "count", spellId = 1323448, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

local timerLonelinessManifestCD		= mod:NewCDCountTimer(20.5, 1319544, nil, nil, nil, 1)
local timerHymnoftheForgottenCD		= mod:NewCDCountTimer(20.5, 1321215, nil, nil, nil, 2)
--local timerResentmentManifestCD		= mod:NewCDCountTimer(20.5, 1323448, nil, nil, nil, 3)

mod:AddAuraSoundOption(1334201, true, 1320608, 1, 3, "debuffyou", 2)--Fire of Resentment (Waves of Agony)
mod:AddAuraSoundOption(1321084, true, 1319544, 1, 3, "stunyou", 19)--Touch of Emptiness (Loneliness Manifest)
--Stage Two: Desolation Strikes
mod:AddTimerLine(DBM:EJ_GetSectionInfo(37409))
local specWarnMindCrush				= mod:Warning({type = "soakcount", spellId = 1326343, color = 2, special = true, voiceVersion = 2, voice = "gathershare"})
local specWarnDesolationBeam		= mod:Warning({type = "dodgecount", spellId = 1319578, color = 3, special = true, voiceVersion = 2, voice = "beamincoming"})

local timerDesolationBeamCD			= mod:NewCDCountTimer(20.5, 1319578, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
local timerMindCrushCD				= mod:NewCDCountTimer(20.5, 1326343, nil, nil, nil, 3)--Parent effect of Mind Assault

mod:AddAuraSoundOption(1319371, true, 1326343, 1, 1, "targetyou", 2)--Mindshatter Assault (Mind Crush)
mod:AddAuraSoundOption(1319387, true, 1326343, 1, 3, "fearyou", 19)--Shattered Mind (Mind Crush failure)
mod:AddAuraSoundOption(1319411, true, 1326343, 1, 2, "watchfeet", 8)--Void Mist (Mind Crush GTFO)

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		if self:IsTank() then
			specWarnDarkDischarge:SetAlert(1145, "defensive", 2, 2)
			specWarnAtonementStrike:SetAlert(1159, "lineyou", 2, 2)--Doesn't have debuff or encounter warning, so inaccurate outside hardcode (ie it'll warn both tanks)
		end
		specWarnPhantasmalInvocation:SetAlert(1146, "staggeredkicks", 21, 2)
		--specWarnFixate:SetAlert(1147, "placeholder", 2, 2)
		specWarnCosmicThreads:SetAlert(1150, "farfromline", 2, 2)
		specWarnShadeInvocation:SetAlert(1151, "killmob", 2, 2)
		specWarnRiftshred:SetAlert(1152, "helpsoak", 2, 2)
		specWarnRallytheLight:SetAlert(1157, "mobsoon", 2, 2)
		--specWarnLightsHammer:SetAlert(1158, "placeholder", 2, 2)
		specWarnHymnoftheForgotten:SetAlert(1160, "aesoon", 2, 2)
		specWarnLonelinessManifest:SetAlert(1161, "killmob", 2, 2)
		--specWarnResentmentManifest:SetAlert(1162, "placeholder", 2, 2)
		specWarnMindCrush:SetAlert(1163, "gathershare", 2, 2)
		specWarnDesolationBeam:SetAlert(1254, "beamincoming", 19, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerDarkDischargeCD:SetTimeline(1145, onlyColor)
	timerCosmicThreadsCD:SetTimeline(1150, onlyColor)
	timerRiftshredCD:SetTimeline(1152, onlyColor)
	timerPhantasmalInvocationCD:SetTimeline(1146, onlyColor)
	timerShadeInvocationCD:SetTimeline(1151, onlyColor)
	--Turalyan
	timerRallytheLightCD:SetTimeline(1157, onlyColor)
	timerLightsHammerCD:SetTimeline(1158, onlyColor)
	timerAtonementStrikeCD:SetTimeline(1159, onlyColor)
	timerFutureMaterializedCD:SetTimeline(1167, onlyColor)
	--Arathor
	timerHymnoftheForgottenCD:SetTimeline(1160, onlyColor)
	timerLonelinessManifestCD:SetTimeline(1161, onlyColor)
	--timerResentmentManifestCD:SetTimeline(1162, onlyColor)
	--Boss stage 2
	timerDesolationBeamCD:SetTimeline(1254, onlyColor)
	timerMindCrushCD:SetTimeline(1163, onlyColor)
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
