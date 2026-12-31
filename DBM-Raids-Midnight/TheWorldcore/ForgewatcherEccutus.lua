if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2904, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3542)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--NOTE, targetted by Titantic Matrices doesn't have a debuff, but has an ENCOUNTER_WARNING. review in logs
--TODO, change containment field audio later to be more clear? (maybe 'find safe spot' or 'walls incoming'?)
--TODO, timer for perfected weapon (enrage)
--local warnCelestialStatic				= mod:Warning({type = "count", spellId = 1318610, color = 1})--Hardcode only
--local warnAlignmentBlade				= mod:Warning({type = "count", spellId = 1321359, color = 1})--Hardcode only
--local warnConstellatingArrow			= mod:Warning({type = "count", spellId = 1321025, color = 1})--Hardcode only
--local warnCynosureStaff				= mod:Warning({type = "count", spellId = 1326252, color = 1})--Hardcode only

local specWarnProtocolForgeOrder		= mod:Warning({type = "count", spellId = 1321644, color = 2, special = true, voiceVersion = 2, voice = "phasechange"})
local specWarnTitanicMatrices			= mod:Warning({type = "count", spellId = 1318082, color = 2, special = true, voiceVersion = 19, voice = "orbsincoming"})
local specWarnHammerofConviction		= mod:Warning({type = "count", spellId = 1319247, color = 2, special = true, voiceVersion = 15, voice = "frontal"})
local specWarnContainmentField			= mod:Warning({type = "dodgecount", spellId = 1319242, color = 2, special = true, voiceVersion = 2, voice = "watchstep"})--Heroic only (unconfirmed)
--local specWarnAlignmentBlade			= mod:Warning({type = "blizzyou", spellId = 1321359, color = 2, special = true, voiceVersion = 17, voice = "lineyou"})--Fires at same time as aura sound for targetting signature
local specWarnLensFlare					= mod:Warning({type = "count", spellId = 1319034, color = 2, special = true, voiceVersion = 2, voice = "aesoon"})
--local specWarnValdenarPerfected		= mod:Warning({type = "count", spellId = 1325070, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
local specWarnCynosureStaff				= mod:Warning({type = "blizzyou", spellId = 1326252, color = 2, special = true, voiceVersion = 17, voice = "lineyou"})--Has no debuff

local timerProtocolForgeOrderCD			= mod:NewCDCountTimer(20.5, 1321644, nil, nil, nil, 6)
local timerTitanicMatricesCD			= mod:NewCDCountTimer(20.5, 1318082, nil, nil, nil, 5, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerCelestialStaticCD			= mod:NewCDCountTimer(20.5, 1318610, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerHammerofConvictionCD			= mod:NewCDCountTimer(20.5, 1319247, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerContainmentFieldCD			= mod:NewCDCountTimer(20.5, 1319242, nil, nil, nil, 3)--Heroic only (unconfirmed)
local timerConstellatingArrowCD			= mod:NewCDCountTimer(20.5, 1321025, nil, nil, nil, 3)
local timerAlignmentBladeCD				= mod:NewCDCountTimer(20.5, 1321359, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
local timerLensFlareCD					= mod:NewCDCountTimer(20.5, 1319034, nil, nil, nil, 2)
local timerCynosureStaffCD				= mod:NewCDCountTimer(20.5, 1326252, nil, nil, nil, 3)

mod:AddAuraSoundOption({1321121, 1326797, 1326794, 1326795}, true, 1321359, 1, 1, "lineyou", 17)--Targetting Signature (Alignment Blade)
mod:AddAuraSoundOption(1326097, false, 1319247, 1, 3, "debuffyou", 2)--Hammer of Conviction
mod:AddAuraSoundOption(1321001, true, 1321025, 1, 1, "lineyou", 17)--Constellating Arrow

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		specWarnProtocolForgeOrder:SetAlert(1107, "phasechange", 2, 2)
		specWarnTitanicMatrices:SetAlert(1108, "orbsincoming", 19, 2)
		specWarnHammerofConviction:SetAlert(1110, "frontal", 15, 2)
		specWarnContainmentField:SetAlert(1111, "watchstep", 2, 2)
		--specWarnNOTUSEDHolographicCrash:SetAlert(1112, "placeholder", 2, 2)
		--specWarnAlignmentBlade:SetAlert(1114, "placeholder", 2, 2, 0)
		specWarnLensFlare:SetAlert(1116, "aesoon", 2, 2)
		--specWarnValdenarPerfected:SetAlert(1140, "placeholder", 2, 2)
		specWarnCynosureStaff:SetAlert(1154, "lineyou", 2, 2, 0)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerProtocolForgeOrderCD:SetTimeline(1107, onlyColor)
	timerTitanicMatricesCD:SetTimeline(1108, onlyColor)
	timerCelestialStaticCD:SetTimeline(1109, onlyColor)
	timerHammerofConvictionCD:SetTimeline(1110, onlyColor)
	timerContainmentFieldCD:SetTimeline(1111, onlyColor)
	timerConstellatingArrowCD:SetTimeline(1113, onlyColor)
	timerAlignmentBladeCD:SetTimeline(1114, onlyColor)
	timerLensFlareCD:SetTimeline(1116, onlyColor)
	timerCynosureStaffCD:SetTimeline(1154, onlyColor)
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
