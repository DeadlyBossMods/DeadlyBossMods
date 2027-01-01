if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2905, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3543)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--NOTE: blizzard fires ENCOUNTER_WARNING for https://www.wowhead.com/ptr-2/spell=1312103/volatile-detonation when triggered by player
--local warnUnstableEnergy			= mod:Warning({type = "count", spellId = 1307616, color = 1})--Hardcode Only

local specWarnVoidclawSlam			= mod:Warning({type = "defensive", spellId = 1307463, color = 1, special = true, voiceVersion = 2, voice = "defensive"})
local specWarnCosmicCollision		= mod:Warning({type = "count", spellId = 1308158, color = 2, special = true, voiceVersion = 2, voice = "gathershare"})
local specWarnOmegaBeam				= mod:Warning({type = "count", spellId = 1308392, color = 3, special = true, voiceVersion = 2, voice = "stilldanger"})
local specWarnCannonPrimed			= mod:Warning({type = "count", spellId = 1308560, color = 2, special = true, voiceVersion = 21, voice = "cannonsactive"})
--local specWarnTheOracle			= mod:Warning({type = "count", spellId = 1327606, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

local timerVoidclawSlamCD			= mod:NewCDCountTimer(20.5, 1307463, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerCosmicCollisionCD		= mod:NewCDCountTimer(20.5, 1308158, nil, nil, nil, 3)
local timerUnstableEnergyCD			= mod:NewCDCountTimer(20.5, 1307616, nil, nil, nil, 3)
local timerOmegaBeamCD				= mod:NewCDCountTimer(20.5, 1308392, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerCannonPrimedCD			= mod:NewCDCountTimer(20.5, 1308560, nil, nil, nil, 5)

--Uncertain timer candidates
--local timerBerserkCD				= mod:NewBerserkTimer(20.5)
--local timerTheOracleCD			= mod:NewCDCountTimer(20.5, 1327606, nil, nil, nil, 3)

mod:AddAuraSoundOption({1324218, 1324212, 1324214, 1324208}, true, 1307616, 1, 1, "runout", 2)--Unstable Energy
mod:AddAuraSoundOption(1307583, true, 1307583, 1, 3, "crystalyou", 21)--Umbral Formation (Secondary effect of many mechanics.)
--mod:AddAuraSoundOption(1308577, true, 1308560, 1, 1, "placeholder", 2)--Colossal Titanshell (Cannon Primed!)
mod:AddAuraSoundOption(1308611, true, 1308560, 1, 3, "safenow", 2)--Aegisguard Canister (Cannon Primed!)
--mod:AddAuraSoundOption(1308621, true, 1308560, 1, 1, "placeholder", 2)--Realmbreaker Round (Cannon Primed!)
--mod:AddAuraSoundOption(1308828, true, 1308828, 1, 1, "placeholder", 2)--Request Munitions
mod:AddAuraSoundOption(1312261, true, 1312261, 1, 3, "slowyou", 20)--Void Spit
mod:AddAuraSoundOption(1312506, true, 1312506, 1, 3, "stunyou", 19)--Frantic Leap
--mod:AddAuraSoundOption(1307630, true, 1307616, 1, 1, "placeholder", 2)--Void Eruption (Unstable Energy)
mod:AddAuraSoundOption(1308158, true, 1308158, 1, 2, "targetyou", 2)--Cosmic Collision target
mod:AddAuraSoundOption(1308363, true, 1308158, 1, 2, "watchfeet", 8)--Cosmic Miasma (Cosmic Collision)
--mod:AddAuraSoundOption(1308563, true, 1308563, 1, 1, "placeholder", 2)--Heat Vent
mod:AddAuraSoundOption(1308923, false, 1308923, 1, 3, "debuffyou", 17)--Titanic Resistance (Triggered by: Cannon Primed!)
--mod:AddAuraSoundOption(1312103, true, 1312103, 1, 1, "placeholder", 2)--Volatile Detonation (Triggered by: Umbral Formation, Dark Force, Frantic Leap, Cosmic Collision)
mod:AddAuraSoundOption(1310059, true, 1308560, 1, 1, "movetocrystal", 21)--Destabilize (Cannon Primed!)
--mod:AddAuraSoundOption(1326911, true, 1326911, 1, 1, "placeholder", 2)--Shadowclaw
--mod:AddAuraSoundOption(1327510, true, 1307583, 1, 1, "placeholder", 2)--Shuddering Tremor (Umbral Formation)
--mod:AddAuraSoundOption(1327370, true, 1327370, 1, 1, "placeholder", 2)--Cosmic Threads
--mod:AddAuraSoundOption(1327501, true, 1327501, 1, 1, "placeholder", 2)--Whispers of Fate
--mod:AddAuraSoundOption(1327373, true, 1327373, 1, 1, "placeholder", 2)--Void Shell

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		if self:IsTank() then
			specWarnVoidclawSlam:SetAlert(1033, "defensive", 2, 2)
		end
		specWarnCosmicCollision:SetAlert(1034, "gathershare", 2, 2)
		specWarnOmegaBeam:SetAlert(1036, "stilldanger", 2, 2)
		specWarnCannonPrimed:SetAlert(1037, "cannonsactive", 2, 2)
		--specWarnBerserk:SetAlert(1039, "placeholder", 2, 2)
		--specWarnTheOracle:SetAlert(1185, "placeholder", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerVoidclawSlamCD:SetTimeline(1033, onlyColor)
	timerCosmicCollisionCD:SetTimeline(1034, onlyColor)
	timerUnstableEnergyCD:SetTimeline(1035, onlyColor)
	timerOmegaBeamCD:SetTimeline(1036, onlyColor)
	timerCannonPrimedCD:SetTimeline(1037, onlyColor)

	--Uncertain timer candidates
	--timerBerserkCD:SetTimeline(1039, onlyColor)
	--timerTheOracleCD:SetTimeline(1185, onlyColor)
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
