---@class DBMCoreNamespace
local private = select(2, ...)
local L, CL = DBM_CORE_L, DBM_COMMON_L
---@class DBM
local DBM = private:GetPrototype("DBM")
---@class DBMMod
local bossModPrototype = private:GetPrototype("DBMMod")
local scheduler = private:GetModule("DBMScheduler")
local stringUtils = private:GetPrototype("StringUtils")
local checkEntry = private:GetPrototype("TableUtils").checkEntry

---@alias DBMWarningType
---|"spell"
---|"spellsource"
---|"begin"
---|"begincount"
---|"count"
---|"cast"
---|"stopcast"
---|"ends"
---|"endtarget"
---|"fades"
---|"fadesoon"
---|"soon"
---|"sooncount"
---|"prewarn"
---|"countdown"
---|"incoming"
---|"incomingcount"
---|"bait"
---|"target"
---|"targetsource"
---|"targetcount"
---|"blizztarget"
---|"blizzyou"
---|"you"
---|"youcount"
---|"youpos"
---|"youposcount"
---|"link"
---|"stack"
---|"stackyou"
---|"dispel"
---|"interrupt"
---|"interruptcount"
---|"defensive"
---|"taunt"
---|"close"
---|"move"
---|"keepmove"
---|"stopmove"
---|"dodge"
---|"dodgecount"
---|"dodgeloc"
---|"moveaway"
---|"moveawaycount"
---|"moveawaytarget"
---|"moveto"
---|"soak"
---|"soakcount"
---|"soakpos"
---|"jump"
---|"run"
---|"runcount"
---|"lookaway"
---|"reflect"
---|"switch"
---|"switchcount"
---|"switchcustom"
---|"gtfo"
---|"adds"
---|"addsleft"
---|"addscount"
---|"addscustom"
---|"targetchange"
---|"stage"
---|"prestage"
---|"stagechange"
---|"text"

---@alias DBMWarningColor 0|1|2|3|4
---@class (exact) DBMWarningArgs
---@field type DBMWarningType
---@field spellId? number|string Spell or journal ID; optional for custom text
---@field text? string Warning localization key for type "text"
---@field color? DBMWarningColor Priority, default 1. Zero is a positive message.
---@field special? boolean Author default, independent of eligibility and user overrides
---@field voice? VPSound
---@field voiceVersion? number Minimum voice pack version; a supplied voice defaults to version 1
---@field sound? boolean Set false for a muted default
---@field optionDefault? SpecFlags|boolean
---@field optionName? string|false Custom localized option key, or false to omit the option
---@field optionVersion? number
---@field legacyOption? string Exact old option key to migrate, including any version suffix
---@field icon? number|string Spell/journal ID or texture ID as a string
---@field iconOverride? number|string Raw texture override
---@field difficulty? number
---@field waCustomName? string
---@field noFilter? boolean
---@field stacks? number
---@field castTime? number
---@field preWarnTime? number

---@class DBMWarning
---@field mod DBMMod
---@field type DBMWarningType
---@field announceType DBMWarningType
---@field special boolean
---@field color DBMWarningColor
---@field defaultSound number|"None" Authored sound used when the saved selection is Auto (0)
---@field option? string
---@field legacyOption? string
---@field spellId? number|string
---@field spellName? string
---@field customName? string
---@field text string
---@field icon number|string
---@field voiceVersion? number
---@field voiceFile? VPSound
---@field countIndex? integer
---@field combinedtext? string[]
local warning = private:GetPrototype("DBMWarning")
local mt = {__index = warning}

-- LuaLS-Config binds the appropriate signature to locals initialized with a literal type.
---@class DBMWarningSimple: DBMWarning
---@field Show fun(self: DBMWarningSimple)
---@class DBMWarningCount: DBMWarning
---@field Show fun(self: DBMWarningCount, count: number|string)
---@class DBMWarningTarget: DBMWarning
---@field Show fun(self: DBMWarningTarget, target: string)
---@class DBMWarningSourceTarget: DBMWarning
---@field Show fun(self: DBMWarningSourceTarget, source: string, target: string)
---@class DBMWarningCountTarget: DBMWarning
---@field Show fun(self: DBMWarningCountTarget, count: number|string, target: string)
---@class DBMWarningTargetCount: DBMWarning
---@field Show fun(self: DBMWarningTargetCount, target: string, count: number|string)
---@class DBMWarningStack: DBMWarning
---@field Show fun(self: DBMWarningStack, target: string, stacks: number)
---@class DBMWarningNumber: DBMWarning
---@field Show fun(self: DBMWarningNumber, quantity: number)
---@class DBMWarningStage: DBMWarning
---@field Show fun(self: DBMWarningStage, stage: number|string)
---@class DBMWarningGTFO: DBMWarning
---@field Show fun(self: DBMWarningGTFO, ability: string?)
---@class DBMWarningMoveTo: DBMWarning
---@field Show fun(self: DBMWarningMoveTo, destination: string?)
---@class DBMWarningBlizzTarget: DBMWarning
---@field Show fun(self: DBMWarningBlizzTarget, count: number|string, voice: VPSound?, expireOverride: number?)
---@class DBMWarningBlizzYou: DBMWarning
---@field Show fun(self: DBMWarningBlizzYou, count: number|string?, voice: VPSound?, expireOverride: number?, matchSeverity: number?)

---@param mode? number 0 = Auto, 1 = Regular, 2 = Special
---@return boolean
function warning:IsSpecial(mode)
	if mode == nil and self.option then
		mode = self.mod.Options[self.option .. "Special"]
	end
	if mode == 1 then return false end
	if mode == 2 then return true end
	return self.special
end

---@param color DBMWarningColor
function warning:UpdateColor(color)
	self.color = color
	if self.defaultSound ~= "None" then self.defaultSound = math.max(1, color) end
end

---@param mode? number
---@return number, number, number
function warning:GetDefaultColor(mode)
	if self:IsSpecial(mode) then
		local color = DBM.Options.SpecialWarningFontCol
		return color[1], color[2], color[3]
	end
	local color = DBM.Options.WarningColors[math.min(self.color + 1, 4)]
	return color.r, color.g, color.b
end

---@return number, number, number
function warning:GetColor()
	local color = self.option and self.mod.Options[self.option .. "Color"]
	if type(color) ~= "table" then color = DBM.Options.WarningColors[color] end
	if color then return color.r, color.g, color.b end
	return self:GetDefaultColor()
end

local function useShortText(special)
	if special then return DBM.Options.SpecialWarningShortText end
	return DBM.Options.WarningShortText
end

---@param customName? string
function warning:SetText(customName)
	local kind, id = self.type, self.spellId
	local original = DBM:ParseSpellName(id, kind)
	local name = customName or (kind == "gtfo" and "GTFO") or original or CL.UNKNOWN
	self.customName = customName
	self.shortText = useShortText(self:IsSpecial())
	self.renameRevision = DBM:GetSpellRenameRevision()
	if id and self.shortText then
		name = DBM:GetRename(id, name, original)
	end
	self.spellName = name
	if kind == "text" then return end
	local template = L.AUTO_WARNING_TEXTS[kind]
	if kind == "cast" then
		assert(id, "Warning: cast requires a spellId")
		local seconds = self.castTime
		if not seconds then
			local haste = select(4, DBM:GetSpellInfo(10059)) / 10000
			seconds = (select(4, DBM:GetSpellInfo(id)) or 1000) / haste / 1000
		end
		self.text = template:format(name, seconds)
	elseif kind == "prewarn" then
		self.text = template:format(name, L.SEC_FMT:format(tostring(self.preWarnTime or 5)))
	elseif kind == "stage" or kind == "prestage" then
		self.text = template:format(tostring(id))
	elseif kind == "stagechange" then
		self.text = template
	else
		self.text = template:format(name)
	end
end

---@param altSpellId number|string
function warning:UpdateIcon(altSpellId)
	self.icon = DBM:ParseSpellIcon(altSpellId, self.type, self.icon)
end

local function isStage(kind)
	return kind == "stage" or kind == "prestage" or kind == "stagechange"
end

---@param altSpellId number|string
function warning:UpdateKey(altSpellId)
	self.spellId = not isStage(self.type) and tonumber(altSpellId) or altSpellId
	self:UpdateIcon(self.spellId)
	self:SetText()
end

---@param args DBMWarningArgs
local function optionText(args)
	local kind, id = args.type, args.spellId
	local text = L.AUTO_WARNING_OPTIONS[kind]
	if kind == "stackyou" then
		text = text:format(args.stacks or 3, id)
	elseif kind == "prewarn" then
		text = text:format(args.preWarnTime or 5, id)
	elseif kind == "target" and args.noFilter then
		text = L.AUTO_WARNING_OPTIONS.targetNF:format(id)
	else
		text = text:format(id)
	end
	if args.difficulty == 3 then return CL.HEROIC_ICON .. text end
	if args.difficulty == 4 then return CL.MYTHIC_ICON .. text end
	return text
end

---@param args DBMWarningArgs
---@return DBMWarning
function bossModPrototype:Warning(args)
	local kind, id = args.type, args.spellId
	if kind == "text" then
		if not args.text then error("Warning: custom warnings require a text key", 2) end
	elseif not L.AUTO_WARNING_TEXTS[kind] or not L.AUTO_WARNING_OPTIONS[kind] then
		error("Warning: unknown warning type " .. tostring(kind), 2)
	elseif not id then
		error("Warning: " .. kind .. " requires a spellId", 2)
	end
	local color = args.color or 1
	if color < 0 or color > 4 or color % 1 ~= 0 then error("Warning: color must be an integer from 0 to 4", 2) end
	local silent = args.sound == false or (kind == "countdown" and args.sound == nil)
	local stage = isStage(kind)
	local spellId = not stage and tonumber(id) or id
	---@class DBMWarning
	local obj = setmetatable({
		objClass = "Warning",
		mod = self,
		type = kind,
		announceType = kind,
		color = color,
		special = args.special == true,
		noFilter = args.noFilter,
		spellId = kind == "gtfo" and 123456 or spellId,
		icon = args.iconOverride or DBM:ParseSpellIcon(args.icon or (stage and "136116") or spellId),
		voiceFile = args.voice,
		voiceVersion = args.voiceVersion or (args.voice and 1),
		defaultSound = silent and "None" or math.max(1, color),
		castTime = args.castTime,
		preWarnTime = args.preWarnTime,
		difficulty = args.difficulty,
		text = kind == "text" and self.localization.warnings[args.text] or "",
	}, mt)
	if kind == "interruptcount" then
		obj.countIndex = 2
	elseif kind:sub(-5) == "count" or kind == "blizztarget" or kind == "blizzyou" then
		obj.countIndex = 1
	end
	if args.optionName ~= false then
		local option = (args.optionName or (kind == "text" and args.text) or ("Warning" .. id .. kind)) .. (args.optionVersion or "")
		obj.option = option
		obj.legacyOption = args.legacyOption
		if not args.optionName and kind ~= "text" then
			self.localization.options[option] = optionText(args)
		end
		self:AddSpecialWarningOption(option, args.optionDefault, 0, "announce", obj.spellId, kind, args.waCustomName)
		self.Options.WarningSoundsMigrated = true
		self.DefaultOptions.WarningSoundsMigrated = true
		self.Options[option .. "Special"] = 0
		self.DefaultOptions[option .. "Special"] = 0
	end
	obj:SetText(kind == "text" and args.waCustomName or nil)
	self.warnings = self.warnings or {}
	table.insert(self.warnings, obj)
	return obj
end

---@param option string
---@return DBMWarning?
function bossModPrototype:GetWarningByOption(option)
	if not self.warnings then return end
	local legacyMatch
	for _, object in ipairs(self.warnings) do
		if object.option == option then return object end
		if object.legacyOption == option and self.DefaultOptions[option] == nil then
			if legacyMatch then return end
			legacyMatch = object
		end
	end
	return legacyMatch
end

local optionSuffixes = {"", "Color", "SWSound", "SWNote", "Special"}

---Run before missing options are filled or obsolete settings removed. Never infer the old key from the current presentation.
---@param options table
---@param fillDefaults? boolean Profile copies otherwise fill missing keys from the destination's overrides.
function bossModPrototype:MigrateWarningOptions(options, fillDefaults)
	local oldSoundDefaults = not options.WarningSoundsMigrated
	for _, object in ipairs(self.warnings) do
		local option, legacy = object.option, object.legacyOption
		if option then
			for _, suffix in ipairs(optionSuffixes) do
				local key = option .. suffix
				local missing = options[key] == nil
				if legacy then
					local oldKey = legacy .. suffix
					if self.DefaultOptions[oldKey] == nil and options[oldKey] ~= nil then
						if missing then options[key] = options[oldKey] end
						options[oldKey] = nil
					end
				end
				-- Old defaults were saved as SA tiers. Don't unpin a later explicit pick of that same tier.
				if suffix == "SWSound" and (oldSoundDefaults or missing) and type(object.defaultSound) == "number" and options[key] == object.defaultSound then
					options[key] = 0
				end
				if fillDefaults and options[key] == nil then
					local default = self.DefaultOptions[key]
					if type(default) == "table" then
						default = default.value
					elseif type(default) == "string" then
						default = self:GetRoleFlagValue(default)
					end
					options[key] = default
				end
			end
		end
	end
	options.WarningSoundsMigrated = self.DefaultOptions.WarningSoundsMigrated
end

---@param self DBMWarning
---@param special boolean
---@param audioOnly? boolean Voice packs remain available even when all special warning effects are disabled.
local function enabled(self, special, audioOnly)
	local options = DBM.Options
	if options.HideDBMWarnings or (self.option and not self.mod.Options[self.option]) then return false end
	if self.type == "taunt" and not self.mod:IsTank() then return false end
	if self.mod.isTrashMod and options.FilterTrashWarnings2 and (self.mod:IsEasyDungeon() or DBM:IsTrivial()) then return false end
	if special then
		return audioOnly or (not private.IsMovingSpecialWarning() and not (options.DontPlaySpecialWarningSound and options.DontShowSpecialWarningFlash and options.DontShowSpecialWarningText))
	end
	if options.DontShowBossAnnounces then return false end
	return not (options.DontShowTargetAnnouncements and not self.special and not self.noFilter and (self.type == "target" or self.type == "targetcount"))
end

local function builtin(sound)
	return type(sound) == "number" and sound >= 1 and sound <= 4
end

---A numbered override is dormant in Regular mode, not erased by a presentation change.
---@param special boolean
---@param sound? number|string Draft selection for previews and menus
---@return number|string
function warning:GetSoundOption(special, sound)
	sound = sound or self.option and self.mod.Options[self.option .. "SWSound"] or 0
	if not special and builtin(sound) then return 0 end
	return sound
end

---@param self DBMWarning
local function configuredSound(self, special, sound)
	local selected = self:GetSoundOption(special, sound)
	return selected == 0 and self.defaultSound or selected
end

local function canVoiceReplace(special, sound, version)
	if not version or not builtin(sound) or version > private.swFilterDisabled or private.voiceSessionDisabled or DBM:IsNoneValue(DBM.Options.ChosenVoicePack2) then return false end
	if special then return DBM.Options.VPReplacesSADefault end
	return DBM.Options.VPReplacesAnnounce
end

local function voicePath(name)
	return "Interface\\AddOns\\DBM-VP" .. DBM.Options.ChosenVoicePack2 .. "\\" .. name .. ".ogg"
end

---@param self DBMWarning
local function gtfoOverride(self, sound)
	if self.type == "gtfo" and builtin(sound) then
		local note = self.option and self.mod.Options[self.option .. "SWNote"]
		if DBM.Options.SWarnNameInNote and type(note) == "string" and note:find(private.playerName, 1, true) then return end
		return DBM:GetGTFOOverrideSound()
	end
end

local function soundFile(special, sound)
	if builtin(sound) then
		if not special then return DBM.Options.RaidWarningSound end
		return DBM.Options["SpecialWarningSound" .. (sound == 1 and "" or sound)]
	end
	if sound == 5 then return DBM.Options.SpecialWarningSound5 end
	return sound
end

---@param self DBMWarning
local function resolveMedia(self, special, sound, voice, version, preview)
	if DBM:IsNoneValue(sound) then return end
	local muted = not preview and special and DBM.Options.DontPlaySpecialWarningSound
	local override = not muted and gtfoOverride(self, sound)
	if override then return override end
	if voice and canVoiceReplace(special, sound, version) then return voicePath(voice) end
	if not muted then return soundFile(special, sound) end
end

---@param encounterEventId number|table
---@param voice VPSound
---@param voiceVersion number
---@param color warningColorType?
---@param overrideType number?
function warning:SetAlert(encounterEventId, voice, voiceVersion, color, overrideType)
	local special = self:IsSpecial()
	if not self.option or not enabled(self, special, true) then return end
	if not self.spellId then error("Warning:SetAlert requires a spellId", 2) end
	local media = resolveMedia(self, special, configuredSound(self, special), voice, voiceVersion, false)
	if not media then return end
	self.mod:EnableAlertOptions(self.spellId, encounterEventId, voice, voiceVersion, color, overrideType, self.option, not special, media)
end

---@param sound number|string
---@param mode number
function warning:PreviewSound(sound, mode)
	local special = self:IsSpecial(mode)
	local media = resolveMedia(self, special, configuredSound(self, special, sound), self.voiceFile, self.voiceVersion, true)
	if media then DBM:PlaySoundFile(media, nil, true) end
end

---@param self DBMWarning
local function playSound(self, special, emphasis, suppressTrivial, voiceVersion)
	if special and DBM.Options.DontPlaySpecialWarningSound then return end
	local sound = configuredSound(self, special)
	if DBM:IsNoneValue(sound) then return end
	if emphasis and builtin(sound) then sound = 5 end
	local override = gtfoOverride(self, sound)
	if not override and canVoiceReplace(special, sound, voiceVersion) then return end
	if suppressTrivial then
		DBM:PlaySoundFile(DBM.Options.RaidWarningSound, nil, true)
	else
		DBM:PlaySoundFile(override or soundFile(special, sound), nil, true)
	end
end

---@param name VPSound?
---@param customPath? string|number
function warning:Play(name, customPath)
	name = name or self.voiceFile
	if not name and not customPath then return end
	local special = self:IsSpecial()
	local sound = configuredSound(self, special)
	if not canVoiceReplace(special, sound, self.voiceVersion or 1) or not enabled(self, special, true) then return end
	if not (special and DBM.Options.DontPlaySpecialWarningSound) and gtfoOverride(self, sound) then return end
	if (name == "changemt" or name == "tauntboss") and not self.mod:IsTank() then return end
	DBM:PlaySoundFile(customPath or voicePath(name))
end

local function flash(tier, suppressTrivial)
	if UnitIsDeadOrGhost("player") then return end
	local options = DBM.Options
	if not suppressTrivial and not options.DontShowSpecialWarningFlash and options["SpecialWarningFlash" .. tier] then
		local color = options["SpecialWarningFlashCol" .. tier]
		local repeats = options["SpecialWarningFlashCount" .. tier] or 1
		DBM.Flash:Show(color[1], color[2], color[3], options["SpecialWarningFlashDura" .. tier], options["SpecialWarningFlashAlph" .. tier], repeats - 1)
	end
	if not options.DontDoSpecialWarningVibrate and options["SpecialWarningVibrate" .. tier] then
		DBM:VibrateController()
	end
end

---@param self DBMWarning
---@return number?, boolean
local function publicCount(self, ...)
	if not self.countIndex then return nil, false end
	local count = select(self.countIndex, ...)
	if DBM:issecretvalue(count) then return nil, true end
	if type(count) == "string" then count = tonumber(count) or tonumber(count:match("^(%d+)[/-]%d+$")) end
	return count, false
end

---@param self DBMWarning
local function noteFor(self, count)
	local note = self.option and self.mod.Options[self.option .. "SWNote"]
	if type(note) ~= "string" or note == "" then return end
	if count then note = ({string.split("/", note)})[count] end
	if not note or note == "" then return end
	local named = note:find(private.playerName, 1, true)
	if count and self.type == "interruptcount" and DBM.Options.FilterInterruptNoteName and not named then
		return nil, nil, true
	end
	return " (" .. note .. ")", DBM.Options.SWarnNameInNote and named
end

local function targetIndex(kind)
	return (kind == "targetcount" or kind == "targetsource" or kind == "youposcount" or kind == "blizztarget") and 2 or 1
end

---@param self DBMWarning
local function formatMessage(self, secret, ...)
	local first = ...
	if self.type == "blizzyou" and not DBM:issecretvalue(first) and first == nil then
		return L.AUTO_WARNING_TEXTS.you:format(self.spellName)
	end
	if self.type == "gtfo" and not DBM:issecretvalue(first) and type(first) ~= "string" then
		first = self.spellName or L.BAD
		if secret then return stringUtils.secretFormat(self.text, first, select(2, ...)) end
		return stringUtils.pformat(self.text, first, select(2, ...))
	end
	if secret then return stringUtils.secretFormat(self.text, ...) end
	return stringUtils.pformat(self.text, ...)
end

---@param self DBMWarning
local function show(self, forcedSecret, preview, voiceVersion, ...)
	local special = self:IsSpecial()
	if not enabled(self, special) then return end
	if self.type == "gtfo" and DBM:UnitBuff("player", 27827) then return end
	if self.renameRevision ~= DBM:GetSpellRenameRevision() or self.shortText ~= useShortText(special) then
		self:SetText(self.customName)
	end
	local secret = forcedSecret or DBM:hasanysecretvalues(...)
	local count, secretCount = publicCount(self, ...)
	local note, emphasis, filtered
	if not secretCount then note, emphasis, filtered = noteFor(self, count) end
	if filtered then return end
	local message = formatMessage(self, secret, ...)
	local options = DBM.Options
	local suppressTrivial = special and not preview and options.DontPlayTrivialSpecialWarningSound and DBM:IsTrivial()
	local r, g, b = self:GetColor()
	local color = ("|cff%.2x%.2x%.2x"):format(r * 255, g * 255, b * 255)
	local icon = self.icon and (" |T%s:12:12|t "):format(self.icon) or ""
	local text = ("%s%s"):format(message, note or "")
	if not secret and not self.type:find("switch") then
		text = text:gsub(">.-<", private.GetWarningClassColoringFunction(r, g, b))
	end
	if special then
		if options.SpecialWarningIcon then text = ("%s%s%s"):format(icon, text, icon) end
		if not options.DontShowSpecialWarningText then
			DBM:AddSpecialWarning(text, nil, self)
			if options.ShowSWarningsInChat then
				self.mod:AddMsg(("%s[%s] %s|r"):format(color, L.MOVE_SPECIAL_WARNING_TEXT, text))
			end
		end
		flash(emphasis and 5 or math.max(1, self.color), suppressTrivial)
	else
		local body = ("%s%s|r"):format(color, text)
		text = ("%s%s%s"):format(options.WarningIconLeft and icon or "", body, options.WarningIconRight and icon or "")
		DBM:AddWarning(text, nil, self)
		if options.ShowWarningsInChat then
			if options.WarningIconChat then self.mod:AddMsg(text) else self.mod:AddMsg(body) end
		end
	end
	local callbackText = message
	if special then callbackText = text end
	DBM:FireEvent("DBM_Announce", callbackText, self.icon, self.type, self.spellId, self.mod.id, special, count)
	if options.IgnoreBlizzAPI and self.spellId and self.spellName then
		DBM:Debug("|cff00ff00Showing hardcoded warning for |r spellID |cff69ccf0" .. self.spellId .. "|r spellName |cff69ccf0" .. self.spellName .. (count and " (" .. count .. ")" or "") .. "|r", 3, nil, nil, true, true)
	end
	playSound(self, special, emphasis, suppressTrivial, voiceVersion)
end

function warning:Show(...)
	-- Interception owns voice playback, even if the player changes presentation while queued.
	if self.type == "blizztarget" and not private.blizzTargetConsuming then
		local count, voice, expireOverride = ...
		return DBM:QueueBlizzTargetSpecialWarning(self, count, voice or self.voiceFile, expireOverride)
	elseif self.type == "blizzyou" and not private.blizzYouConsuming then
		local count, voice, expireOverride, matchSeverity = ...
		return DBM:QueueBlizzYouSpecialWarning(self, count, voice or self.voiceFile, expireOverride, matchSeverity)
	elseif self.type == "blizztarget" or self.type == "blizzyou" then
		local count, target, voice = ...
		show(self, true, false, voice and (self.voiceVersion or 1), count, target)
	else
		show(self, false, false, self.voiceVersion, ...)
	end
end

local function showPreview(self, ...)
	show(self, false, true, self.voiceFile and self.voiceVersion, ...)
	if self.voiceFile then self:Play() end
end

function warning:ShowPreview(...)
	local kind = self.type
	if select("#", ...) > 0 or kind == "gtfo" then
		showPreview(self, ...)
	elseif kind == "stack" or kind == "interruptcount" then
		showPreview(self, private.playerName, 1)
	elseif kind == "targetsource" then
		showPreview(self, self.spellName, private.playerName)
	elseif kind == "targetcount" or kind == "blizztarget" or kind == "youposcount" then
		showPreview(self, 1, private.playerName)
	elseif self.countIndex or kind == "stackyou" or kind == "countdown" or kind == "addsleft" or kind == "stagechange" then
		showPreview(self, 1)
	else
		showPreview(self, private.playerName)
	end
end

---@param self DBMWarning
local function secretTarget(self, className, target, ...)
	if not DBM:issecretvalue(target) and target == nil then target = CL.UNKNOWN end
	if className then
		local color = C_ClassColor.GetClassColor(className)
		if color then target = color:WrapTextInColorCode(target) end
	end
	if targetIndex(self.type) == 2 then
		local first = ...
		show(self, true, false, self.voiceVersion, first, target)
	else
		show(self, true, false, self.voiceVersion, target, ...)
	end
end

---@param playerGUID WOWGUID|false|nil
function warning:SecretShowByGUID(playerGUID, ...)
	local className
	if playerGUID then
		local _
		_, className = GetPlayerInfoByGUID(playerGUID)
	end
	secretTarget(self, className, ...)
end

---@param unit enemyUIDs|targetUIDs
function warning:SecretShowByUnit(unit, ...)
	secretTarget(self, UnitSpellTargetClass(unit), UnitSpellTargetName(unit), ...)
end

---@param delay number
---@param unit enemyUIDs|targetUIDs
function warning:ScheduleSecret(delay, unit, ...)
	return scheduler:Schedule(delay, self.SecretShowByUnit, self.mod, self, unit, ...)
end

-- A positional target can appear more than once. Split color wrappers only if every use has one.
local function targetSeparator(text, index)
	local nextArg, wrapped = 1, false
	for start, directive, after in text:gmatch("()%%([%d%$%-%+ #%.]*[cdeEfgGiouqsxX%%])()") do
		if directive ~= "%" then
			local position = directive:match("^(%d+)%$")
			if (tonumber(position) or nextArg) == index then
				if text:sub(start - 1, start - 1) ~= ">" or text:sub(after, after) ~= "<" then return ", " end
				wrapped = true
			end
			if not position then nextArg = nextArg + 1 end
		end
	end
	return wrapped and "<, >" or ", "
end

---@param self DBMWarning
local function showCombined(self, ...)
	local targets = self.combinedtext
	self.combinedtext = nil
	if not targets then return self:Show(...) end
	local special = self:IsSpecial()
	local limit = special and 6 or 7
	local extra = #targets - limit
	-- Keep every distinct name until dispatch, then sort only the visible recipients.
	for i = #targets, limit + 1, -1 do targets[i] = nil end
	if (special and DBM.Options.SWarningAlphabetical) or (not special and DBM.Options.WarningAlphabetical) then
		table.sort(targets)
	end
	local index = targetIndex(self.type)
	local joined = #targets == 1 and targets[1] or table.concat(targets, targetSeparator(self.text, index))
	if extra == 1 then
		joined = joined .. " " .. L.GENERIC_WARNING_OTHERS
	elseif extra > 1 then
		joined = joined .. " " .. L.GENERIC_WARNING_OTHERS2:format(extra)
	end
	local args = {...}
	args[index] = joined
	self:Show(unpack(args, 1, select("#", ...)))
end

---@param self DBMWarning
local function cancelShows(self, ...)
	local combined = false
	if select("#", ...) == 0 then
		self.combinedtext = nil
	elseif self.combinedtext then
		combined = scheduler:Unschedule(showCombined, self.mod, self, ...)
		if combined then self.combinedtext = nil end
	end
	local ordinary = scheduler:Unschedule(self.Show, self.mod, self, ...)
	return ordinary or combined
end

---@param self DBMWarning
local function aggregate(self, delay, maxTotal, ...)
	if DBM:hasanysecretvalues(...) then
		cancelShows(self)
		self:Show(...)
		return
	end
	local pending = scheduler:Unschedule(showCombined, self.mod, self)
	if not pending then self.combinedtext = nil end
	if not enabled(self, self:IsSpecial()) then
		self.combinedtext = nil
		return
	end
	local index = targetIndex(self.type)
	local target = select(index, ...)
	if index ~= self.countIndex and self.type ~= "blizztarget" and type(target) == "string" then
		local targets = self.combinedtext or {}
		self.combinedtext = targets
		if not checkEntry(targets, target) then
			targets[#targets + 1] = target
		end
		if maxTotal and (#targets >= maxTotal or #targets >= DBM:NumRealAlivePlayers()) then
			showCombined(self, ...)
			return
		end
	end
	scheduler:ScheduleWrapped(delay, self.Show, showCombined, self.mod, self, ...)
end

---@param delay number?
function warning:CombinedShow(delay, ...)
	aggregate(self, delay or 0.5, nil, ...)
end

---@param maxTotal number
function warning:PreciseShow(maxTotal, ...)
	aggregate(self, 1.2, maxTotal, ...)
end

---@param delay number?
function warning:DelayedShow(delay, ...)
	if DBM:hasanysecretvalues(...) then
		cancelShows(self)
	else
		cancelShows(self, ...)
	end
	return self:Schedule(delay or 0.5, ...)
end

---@param delay number
function warning:Schedule(delay, ...)
	return scheduler:Schedule(delay, self.Show, self.mod, self, ...)
end

---@param time number?
---@param numAnnounces number?
function warning:Countdown(time, numAnnounces, ...)
	scheduler:ScheduleCountdown(time, numAnnounces, self.Show, self.mod, self, ...)
end

---@param time number|table
---@param count number
function warning:Loop(time, count)
	scheduler:ScheduleLoop(time, self.Show, self.mod, self, count)
end

function warning:Cancel(...)
	local cancelled = cancelShows(self, ...)
	local secret = scheduler:Unschedule(self.SecretShowByUnit, self.mod, self, ...)
	return cancelled or secret
end

---@param delay number
---@param name VPSound?
---@param customPath? string|number
function warning:ScheduleVoice(delay, name, customPath)
	self:CancelVoice()
	return self:ScheduleVoiceOverLap(delay, name, customPath)
end

---@param delay number
---@param name VPSound?
---@param customPath? string|number
function warning:ScheduleVoiceOverLap(delay, name, customPath)
	if not (name or self.voiceFile or customPath) then return end
	local special = self:IsSpecial()
	if not canVoiceReplace(special, configuredSound(self, special), self.voiceVersion or 1) then return end
	return scheduler:Schedule(delay, self.Play, self.mod, self, name, customPath)
end

---@param time number|table
---@param count number
---@param name VPSound?
function warning:LoopVoice(time, count, name)
	name = name or self.voiceFile
	if not name then return end
	scheduler:ScheduleLoop(time, self.Play, self.mod, self, count, nil, name)
end

function warning:CancelVoice(...)
	return scheduler:Unschedule(self.Play, self.mod, self, ...)
end

local function clearInterceptions(queues, mod)
	local queue = queues[mod]
	if not queue then return end
	for i = #queue.ordered, 1, -1 do
		local entry = queue.ordered[i]
		if entry.specWarn.objClass == "Warning" then
			if private.debugReleaseDispatch then private.debugReleaseDispatch(entry) end
			table.remove(queue.ordered, i)
		end
	end
	if #queue.ordered == 0 then queues[mod] = nil end
end

-- Stop unschedules the callbacks; the public aggregation buffers and native interceptions live separately.
function bossModPrototype:ClearPendingWarnings()
	for _, object in ipairs(self.warnings) do
		object.combinedtext = nil
	end
	clearInterceptions(private.blizzTargetSpecialWarningQueue, self)
	clearInterceptions(private.blizzYouSpecialWarningQueue, self)
end
