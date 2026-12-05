local mod = DBM:NewMod(2904, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3542)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnProtocolForgeOrder		= mod:NewSpecialWarningCount(1321644, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnTitanicMatrices		= mod:NewSpecialWarningCount(1318082, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnCelestialStatic		= mod:NewSpecialWarningCount(1318610, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnHammerofConviction		= mod:NewSpecialWarningCount(1319247, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnContainmentField		= mod:NewSpecialWarningCount(1319242, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Heroic only (unconfirmed)
--local specWarnNOTUSEDHolographicCrash	= mod:NewSpecialWarningCount(1320699, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnConstellatingArrow		= mod:NewSpecialWarningCount(1321025, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnAlignmentBlade		= mod:NewSpecialWarningCount(1321359, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnLensFlare			= mod:NewSpecialWarningCount(1319034, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnValdenarPerfected		= mod:NewSpecialWarningCount(1325070, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnCynosureStaff		= mod:NewSpecialWarningCount(1326252, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--Likely primary timers
--local timerProtocolForgeOrderCD		= mod:NewCDCountTimer(20.5, 1321644, nil, nil, nil, 3)
--local timerTitanicMatricesCD		= mod:NewCDCountTimer(20.5, 1318082, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerCelestialStaticCD		= mod:NewCDCountTimer(20.5, 1318610, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
--local timerHammerofConvictionCD		= mod:NewCDCountTimer(20.5, 1319247, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerContainmentFieldCD		= mod:NewCDCountTimer(20.5, 1319242, nil, nil, nil, 3)--Heroic only (unconfirmed)
--local timerConstellatingArrowCD		= mod:NewCDCountTimer(20.5, 1321025, nil, nil, nil, 3)
--local timerAlignmentBladeCD		= mod:NewCDCountTimer(20.5, 1321359, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
--local timerLensFlareCD			= mod:NewCDCountTimer(20.5, 1319034, nil, nil, nil, 3)
--local timerCynosureStaffCD			= mod:NewCDCountTimer(20.5, 1326252, nil, nil, nil, 3)

--Uncertain timer candidates
--local timerNOTUSEDHolographicCrashCD	= mod:NewCDCountTimer(20.5, 1320699, nil, nil, nil, 3)
--local timerValdenarPerfectedCD		= mod:NewCDCountTimer(20.5, 1325070, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1319071, true, 1319034, 1, 1, "placeholder", 2)--Matrix Obliteration (Lens Flare)
--mod:AddAuraSoundOption(1323851, true, 1321644, 1, 1, "placeholder", 2)--Energy Beam (Protocol: Forge Order)
--mod:AddAuraSoundOption(1330931, true, 1318082, 1, 1, "placeholder", 2)--Stellar Shrapnel (Titanic Matrices)
--mod:AddAuraSoundOption(1331633, true, 1331633, 1, 1, "placeholder", 2)--Holographic Crash

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnProtocolForgeOrder:SetAlert(1107, "placeholder", 2, 2)
		--specWarnTitanicMatrices:SetAlert(1108, "placeholder", 2, 2)
		--specWarnCelestialStatic:SetAlert(1109, "placeholder", 2, 2)
		--specWarnHammerofConviction:SetAlert(1110, "placeholder", 2, 2)
		--specWarnContainmentField:SetAlert(1111, "placeholder", 2, 2)
		--specWarnNOTUSEDHolographicCrash:SetAlert(1112, "placeholder", 2, 2)
		--specWarnConstellatingArrow:SetAlert(1113, "placeholder", 2, 2)
		--specWarnAlignmentBlade:SetAlert(1114, "placeholder", 2, 2)
		--specWarnLensFlare:SetAlert(1116, "placeholder", 2, 2)
		--specWarnValdenarPerfected:SetAlert(1140, "placeholder", 2, 2)
		--specWarnCynosureStaff:SetAlert(1154, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerProtocolForgeOrderCD:SetTimeline(1107, onlyColor)
	--timerTitanicMatricesCD:SetTimeline(1108, onlyColor)
	--timerCelestialStaticCD:SetTimeline(1109, onlyColor)
	--timerHammerofConvictionCD:SetTimeline(1110, onlyColor)
	--timerContainmentFieldCD:SetTimeline(1111, onlyColor)
	--timerConstellatingArrowCD:SetTimeline(1113, onlyColor)
	--timerAlignmentBladeCD:SetTimeline(1114, onlyColor)
	--timerLensFlareCD:SetTimeline(1116, onlyColor)
	--timerCynosureStaffCD:SetTimeline(1154, onlyColor)

	--Uncertain timer candidates
	--timerNOTUSEDHolographicCrashCD:SetTimeline(1112, onlyColor)
	--timerValdenarPerfectedCD:SetTimeline(1140, onlyColor)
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
