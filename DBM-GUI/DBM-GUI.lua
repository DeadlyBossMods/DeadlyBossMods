local L = DBM_GUI_L

---@class DBMGUI
local DBM_GUI = {
	tabs	= {},
	panels	= {}
}
_G.DBM_GUI = DBM_GUI

local next, type, pairs, strsplit, tonumber, tostring, ipairs, tinsert, tsort, mfloor, slower = next, type, pairs, strsplit, tonumber, tostring, ipairs, table.insert, table.sort, math.floor, string.lower
local CreateFrame, C_Timer, GameFontNormal, GameFontNormalSmall, GameFontHighlight, GameFontHighlightSmall, ChatFontNormal, UIParent = CreateFrame, C_Timer, GameFontNormal, GameFontNormalSmall, GameFontHighlight, GameFontHighlightSmall, ChatFontNormal, UIParent
local RAID_DIFFICULTY1, RAID_DIFFICULTY2, RAID_DIFFICULTY3, RAID_DIFFICULTY4, PLAYER_DIFFICULTY1, PLAYER_DIFFICULTY2, PLAYER_DIFFICULTY3, PLAYER_DIFFICULTY6, PLAYER_DIFFICULTY_TIMEWALKER, CHALLENGE_MODE, ALL, CLOSE, SPECIALIZATION = RAID_DIFFICULTY1, RAID_DIFFICULTY2, RAID_DIFFICULTY3, RAID_DIFFICULTY4, PLAYER_DIFFICULTY1, PLAYER_DIFFICULTY2, PLAYER_DIFFICULTY3, PLAYER_DIFFICULTY6, PLAYER_DIFFICULTY_TIMEWALKER, CHALLENGE_MODE, ALL, CLOSE, SPECIALIZATION
local DBM, DBM_OPTION_SPACER = DBM, DBM_OPTION_SPACER

StaticPopupDialogs["IMPORTPROFILE_ERROR"] = {
	text = "There are one or more errors importing this profile. Please see the chat for more information. Would you like to continue and reset found errors to default?",
	button1 = "Import and fix",
	button2 = "No",
	OnAccept = function(self)
		self.importFunc()
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
	preferredIndex = 3,
}

StaticPopupDialogs["DBM_IMPORT_INSTANCE_FROM_MOD"] = {
	text = L.ImportInstanceProfilePrompt,
	button1 = L.ImportInstanceProfileAll,
	button2 = L.ImportInstanceProfileBoss,
	OnAccept = function(self)
		self.importAllFunc()
	end,
	OnCancel = function(self, _, reason)
		if reason == "clicked" then
			self.importModFunc()
		end
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
	preferredIndex = 3,
}

-- DB2: [MapChallengeMode.ID] = MapChallengeMode.MapID, -- MapChallengeMode.Name_lang
local challengeModeIds = {
	[2] = 960, -- Temple of the Jade Serpent
	[56] = 961, -- Stormstout Brewery
	[57] = 962, -- Gate of the Setting Sun
	[58] = 959, -- Shado-Pan Monastery
	[59] = 1011, -- Siege of Niuzao Temple
	[60] = 994, -- Mogu'shan Palace
	[76] = 1007, -- Scholomance
	[77] = 1001, -- Scarlet Halls
	[78] = 1004, -- Scarlet Monastery
	[161] = 1209, -- Skyreach
	[163] = 1175, -- Bloodmaul Slag Mines
	[164] = 1182, -- Auchindoun
	[165] = 1176, -- Shadowmoon Burial Grounds
	[166] = 1208, -- Grimrail Depot
	[167] = 1358, -- Upper Blackrock Spire
	[168] = 1279, -- The Everbloom
	[169] = 1195, -- Iron Docks
	[197] = 1456, -- Eye of Azshara
	[198] = 1466, -- Darkheart Thicket
	[199] = 1501, -- Black Rook Hold
	[200] = 1477, -- Halls of Valor
	[206] = 1458, -- Neltharion's Lair
	[207] = 1493, -- Vault of the Wardens
	[208] = 1492, -- Maw of Souls
	[209] = 1516, -- The Arcway
	[210] = 1571, -- Court of Stars
	[227] = 1651, -- Return to Karazhan: Lower
	[233] = 1677, -- Cathedral of Eternal Night
	[234] = 1651, -- Return to Karazhan: Upper
	[239] = 1753, -- Seat of the Triumvirate
	[244] = 1763, -- Atal'Dazar
	[245] = 1754, -- Freehold
	[246] = 1771, -- Tol Dagor
	[247] = 1594, -- The MOTHERLODE!!
	[248] = 1862, -- Waycrest Manor
	[249] = 1762, -- Kings' Rest
	[250] = 1877, -- Temple of Sethraliss
	[251] = 1841, -- The Underrot
	[252] = 1864, -- Shrine of the Storm
	[353] = 1822, -- Siege of Boralus
	[369] = 2097, -- Operation: Mechagon - Junkyard
	[370] = 2097, -- Operation: Mechagon - Workshop
	[375] = 2290, -- Mists of Tirna Scithe
	[376] = 2286, -- The Necrotic Wake
	[377] = 2291, -- De Other Side
	[378] = 2287, -- Halls of Atonement
	[379] = 2289, -- Plaguefall
	[380] = 2284, -- Sanguine Depths
	[381] = 2285, -- Spires of Ascension
	[382] = 2293, -- Theater of Pain
	[391] = 2441, -- Tazavesh: Streets of Wonder
	[392] = 2441, -- Tazavesh: So'leah's Gambit
	[399] = 2521, -- Ruby Life Pools
	[400] = 2516, -- The Nokhud Offensive
	[401] = 2515, -- The Azure Vault
	[402] = 2526, -- Algeth'ar Academy
	[403] = 2451, -- Uldaman: Legacy of Tyr
	[404] = 2519, -- Neltharus
	[405] = 2520, -- Brackenhide Hollow
	[406] = 2527, -- Halls of Infusion
	[438] = 657, -- The Vortex Pinnacle
	[456] = 643, -- Throne of the Tides
	[463] = 2579, -- Dawn of the Infinite: Galakrond's Fall
	[464] = 2579, -- Dawn of the Infinite: Murozond's Rise
	[499] = 2649, -- Priory of the Sacred Flame
	[500] = 2648, -- The Rookery
	[501] = 2652, -- The Stonevault
	[502] = 2669, -- City of Threads
	[503] = 2660, -- Ara-Kara, City of Echoes
	[504] = 2651, -- Darkflame Cleft
	[505] = 2662, -- The Dawnbreaker
	[506] = 2661, -- Cinderbrew Meadery
	[507] = 670, -- Grim Batol
	[525] = 2773, -- Operation: Floodgate
	[541] = 725, -- The Stonecore
	[542] = 2830, -- Eco-Dome Al'dani
	[556] = 658, -- Pit of Saron
	[557] = 2805, -- Windrunner Spire
	[558] = 2811, -- Magisters' Terrace
	[559] = 2915, -- Nexus-Point Xenas
	[560] = 2874, -- Maisara Caverns
	[583] = 1753, -- Seat of the Triumvirate
	[584] = 2859, -- The Blinding Vale
	[585] = 2923, -- Voidscar Arena
	[586] = 2825, -- Den of Nalorakk
	[587] = 2813, -- Murder Row
	[588] = 2993, -- Altar of Fangs
	[592] = 644, -- Halls of Origination
	[593] = 3062, -- Thraegar's Stand
}

do
	local soundsRegistered = false

	function DBM_GUI:MixinSharedMedia3(mediatype, mediatable)
		if not LibStub or not LibStub("LibSharedMedia-3.0", true) then
			return mediatable
		end
		if not soundsRegistered then
			local LSM = LibStub("LibSharedMedia-3.0")
			soundsRegistered = true
			-- Embedded Sound Clip media
			LSM:Register("sound", "AirHorn (DBM)", [[Interface\AddOns\DBM-Core\sounds\AirHorn.ogg]])
			LSM:Register("sound", "Jaina: Beware", [[Interface\AddOns\DBM-Core\sounds\SoundClips\beware.ogg]])
			LSM:Register("sound", "Jaina: Beware (reverb)", [[Interface\AddOns\DBM-Core\sounds\SoundClips\beware_with_reverb.ogg]])
			LSM:Register("sound", "Thrall: That's Incredible!", [[Interface\AddOns\DBM-Core\sounds\SoundClips\incredible.ogg]])
			LSM:Register("sound", "Saurfang: Don't Die", [[Interface\AddOns\DBM-Core\sounds\SoundClips\dontdie.ogg]])
			-- Blakbyrd
			LSM:Register("sound", "Blakbyrd Alert 1", [[Interface\AddOns\DBM-Core\sounds\BlakbyrdAlerts\Alert1.ogg]])
			LSM:Register("sound", "Blakbyrd Alert 2", [[Interface\AddOns\DBM-Core\sounds\BlakbyrdAlerts\Alert2.ogg]])
			LSM:Register("sound", "Blakbyrd Alert 3", [[Interface\AddOns\DBM-Core\sounds\BlakbyrdAlerts\Alert3.ogg]])
			-- User Media
			if DBM.Options.CustomSounds > 9 then
				DBM.Options.CustomSounds = 9
			end
			for i = 1, DBM.Options.CustomSounds do
				LSM:Register("sound", "DBM: Custom " .. i, "Interface\\AddOns\\DBM-CustomSounds\\Custom" .. i .. ".ogg")
			end
		end
		-- Sort LibSharedMedia keys alphabetically (case-insensitive)
		local hashtable = LibStub("LibSharedMedia-3.0", true):HashTable(mediatype)
		local keytable = {}
		for k in next, hashtable do
			tinsert(keytable, k)
		end
		tsort(keytable, function(a, b)
			return a:lower() < b:lower()
		end);
		-- DBM values (mediatable) first, LibSharedMedia values (sorted alphabetically) afterwards
		local result = mediatable
		for i = 1, #result do
			if mediatype == "statusbar" then
				result[i].texture = true
			elseif mediatype == "font" then
				result[i].font = true
			elseif mediatype == "sound" then
				result[i].sound = true
			end
		end
		for i = 1, #keytable do
			if mediatype ~= "sound" or (not DBM:IsNoneValue(keytable[i]) and keytable[i] ~= "NPCScan") then
				local v = hashtable[keytable[i]]
				-- Filter duplicates
				local insertme = true
				for _, v2 in next, result do
					if slower(v2.value) == slower(v) then
						insertme = false
						break
					end
				end
				if insertme then
					local ins = {
						text	= keytable[i],
						value	= v
					}
					if mediatype == "statusbar" then
						ins.texture = true
					elseif mediatype == "font" then
						ins.font = true
					elseif mediatype == "sound" then--and type(v) == "string" and v:lower():find("addons")
						ins.sound = true
					end
					if ins.texture or ins.font or ins.sound then
						tinsert(result, ins)
					end
				end
			end
		end
		return result
	end

	-- Building choices validates hundreds of files, so cache per voice pack/version (which also determine session-disabled state)
	local voiceChoiceCache, voiceChoiceCacheKey = {}, nil

	---@param useTokens boolean? Save voice tokens instead of fixed paths.
	function DBM_GUI:GetVoicePackSoundChoices(useTokens)
		local voice = DBM.Options.ChosenVoicePack2
		local cacheKey = tostring(voice) .. ":" .. tostring(DBM.VoiceVersions[voice])
		if cacheKey ~= voiceChoiceCacheKey then
			voiceChoiceCache, voiceChoiceCacheKey = {}, cacheKey
		end
		local cacheIndex = useTokens and "tokens" or "paths"
		if voiceChoiceCache[cacheIndex] then
			return voiceChoiceCache[cacheIndex]
		end
		local choices = {}
		for name in pairs(DBM:GetVoicePackSounds()) do
			local path = DBM:GetVoiceOverrideSound("voice", name)
			if path then
				choices[#choices + 1] = {
					text = name,
					value = useTokens and "voice:" .. name or path,
					sound = true,
					preview = path
				}
			end
		end
		tsort(choices, function(a, b) return a.text:lower() < b.text:lower() end)
		voiceChoiceCache[cacheIndex] = choices
		return choices
	end

	---@param useTokens boolean? Save voice tokens instead of fixed paths.
	function DBM_GUI:GetVoicePackSoundEntry(useTokens)
		local choices = self:GetVoicePackSoundChoices(useTokens)
		return {
			text = L.VoiceOverrideVoicePack,
			children = choices,
			disabledTooltip = #choices == 0 and L.VoiceOverrideNoVoicePack or nil
		}
	end
end

do
	-- Reference: Blizzard APIDocumentation (EncodingUtil enums)
	-- Base64Variant.Standard = 0
	-- CompressionMethod.Deflate = 0
	-- CompressionLevel.OptimizeForSize = 2
	local base64Variant = 0
	local compressionMethod = 0
	local compressionLevel = 2
	local popupFrame
	local profileTypeMismatchMessages = {
		Profile = function()
			return L.ImportProfileWrongTypeCore:format(L.Panel_Profile, L.Area_ImportExportProfile)
		end,
		AddonProfile = function()
			return L.ImportProfileWrongTypeInstance:format(L.Area_ImportExportProfile)
		end,
		ModProfile = function()
			return L.ImportProfileWrongTypeBoss
		end
	}

	local function encodeProfile(profileData)
		local serialized = C_EncodingUtil.SerializeCBOR(profileData)
		if not serialized then
			return nil
		end
		local compressed = C_EncodingUtil.CompressString(serialized, compressionMethod, compressionLevel)
		if not compressed then
			return nil
		end
		return C_EncodingUtil.EncodeBase64(compressed, base64Variant)
	end

	local function decodeProfile(importText)
		local ok, decoded = pcall(C_EncodingUtil.DecodeBase64, importText, base64Variant)
		if ok and decoded then
			ok, decoded = pcall(C_EncodingUtil.DecompressString, decoded, compressionMethod)
			if ok and decoded then
				local deserialized
				ok, deserialized = pcall(C_EncodingUtil.DeserializeCBOR, decoded)
				if ok and type(deserialized) == "table" then
					return deserialized
				end
			end
		end
	end

	local function createPopupFrame()
		---@class DBMPopupFrame: Frame, BackdropTemplate
		popupFrame = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
		popupFrame:SetFrameStrata("DIALOG")
		popupFrame:SetFrameLevel(_G["DBM_GUI_OptionsFrame"]:GetFrameLevel() + 10)
		popupFrame:SetSize(512, 512)
		popupFrame:SetPoint("CENTER")
		popupFrame.backdropInfo = {
			bgFile		= "Interface\\DialogFrame\\UI-DialogBox-Background", -- 131071
			edgeFile	= "Interface\\DialogFrame\\UI-DialogBox-Border", -- 131072
			tile		= true,
			tileSize	= 32,
			edgeSize	= 32,
			insets		= { left = 8, right = 8, top = 8, bottom = 8 }
		}
		popupFrame:ApplyBackdrop()
		popupFrame:SetMovable(true)
		popupFrame:EnableMouse(true)
		popupFrame:RegisterForDrag("LeftButton")
		popupFrame:SetScript("OnDragStart", popupFrame.StartMoving)
		popupFrame:SetScript("OnDragStop", popupFrame.StopMovingOrSizing)
		popupFrame:Hide()
		popupFrame.text = ""

		---@class DBMPopupFrameBackdrop: Frame, BackdropTemplate
		local backdrop = CreateFrame("Frame", nil, popupFrame, "BackdropTemplate")
		backdrop.backdropInfo = {
			bgFile		= "Interface\\ChatFrame\\ChatFrameBackground",
			edgeFile	= "Interface\\Tooltips\\UI-Tooltip-Border",
			tile		= true,
			tileSize	= 16,
			edgeSize	= 16,
			insets		= { left = 3, right = 3, top = 5, bottom = 3 }
		}
		backdrop:ApplyBackdrop()
		backdrop:SetBackdropColor(0.1, 0.1, 0.1, 0.6)
		backdrop:SetBackdropBorderColor(0.4, 0.4, 0.4)
		backdrop:SetPoint("TOPLEFT", 15, -15)
		backdrop:SetPoint("BOTTOMRIGHT", -40, 40)

		---@class DBMPopupFrameScrollFrame: ScrollFrame
		local scrollFrame = CreateFrame("ScrollFrame", nil, popupFrame, "UIPanelScrollFrameTemplate")
		scrollFrame:SetPoint("TOPLEFT", 15, -22)
		scrollFrame:SetPoint("BOTTOMRIGHT", -40, 45)

		local footer = popupFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		footer:SetPoint("BOTTOMLEFT", 25, 38)
		footer:SetPoint("BOTTOMRIGHT", -50, 38)
		footer:SetHeight(30)
		footer:SetJustifyH("CENTER")
		footer:SetJustifyV("MIDDLE")
		footer:Hide()

		local input = CreateFrame("EditBox", nil, scrollFrame)
		input:SetTextInsets(7, 7, 3, 3)
		input:SetFontObject(ChatFontNormal)
		input:SetMultiLine(true)
		input:EnableMouse(true)
		input:SetAutoFocus(false)
		input:SetMaxBytes(0)
		input:SetScript("OnMouseUp", function(self)
			self:HighlightText()
		end)
		input:SetScript("OnEscapePressed", function(self)
			self:ClearFocus()
		end)
		input:HighlightText()
		input:SetFocus()
		scrollFrame:SetScrollChild(input)
		input:ClearAllPoints()
		input:SetPoint("TOPLEFT", scrollFrame, "TOPLEFT")
		input:SetPoint("BOTTOMRIGHT", scrollFrame, "BOTTOMRIGHT")
		input:SetWidth(452)

		---@class DBMPopupFrameImportButton: Button
		local import = CreateFrame("Button", nil, popupFrame, "UIPanelButtonTemplate")
		import:SetPoint("BOTTOMRIGHT", -120, 13)
		import:SetFrameLevel(import:GetFrameLevel() + 1)
		import:SetSize(100, 20)
		import:SetText(L.Import)
		import:SetScript("OnClick", function()
			if popupFrame:VerifyImport(input:GetText()) then
				input:ClearFocus()
				popupFrame:Hide()
			end
		end)
		popupFrame.import = import

		local close = CreateFrame("Button", nil, popupFrame, "UIPanelButtonTemplate")
		close:SetPoint("LEFT", import, "RIGHT", 5, 0)
		close:SetFrameLevel(close:GetFrameLevel() + 1)
		close:SetSize(100, 20)
		close:SetText(CLOSE)
		close:SetScript("OnClick", function()
			input:ClearFocus()
			popupFrame:Hide()
		end)

		input:SetScript("OnChar", function()
			if not import:IsShown() then
				input:SetText(popupFrame.text)
				input:HighlightText()
			end
		end)

		function popupFrame:SetText(text)
			input:SetText(text)
			self.text = text
		end

		function popupFrame:SetFooterText(text)
			if text then
				footer:SetText(text)
				footer:Show()
				scrollFrame:SetPoint("BOTTOMRIGHT", -40, 73)
				backdrop:SetPoint("BOTTOMRIGHT", -40, 68)
			else
				footer:Hide()
				scrollFrame:SetPoint("BOTTOMRIGHT", -40, 45)
				backdrop:SetPoint("BOTTOMRIGHT", -40, 40)
			end
		end
	end

	function DBM_GUI:CreateExportProfile(export, exportFailureMessage, footerText)
		if not popupFrame then
			createPopupFrame()
		end
		popupFrame.import:Hide()
		local encoded = encodeProfile(export)
		if not encoded then
			DBM:AddMsg(exportFailureMessage or "Failed to export profile")
			return
		end
		popupFrame:SetText(encoded)
		popupFrame:SetFooterText(footerText)
		popupFrame:Show()
	end

	function DBM_GUI:CreateImportProfile(importFunc, expectedPayloadType, expectedPayloadVersion, importFailureMessage, payloadTypeFailureMessage, payloadVersionFailureMessage, footerText)
		if not popupFrame then
			createPopupFrame()
		end
		local failureMessage = importFailureMessage or L.ImportProfileFailed
		local typeMismatchMessage = payloadTypeFailureMessage or failureMessage
		local versionMismatchMessage = payloadVersionFailureMessage or failureMessage
		function popupFrame:VerifyImport(import)
			local function reportImportFailure()
				DBM:AddMsg(failureMessage)
			end
			local deserialized = decodeProfile(import)
			if type(deserialized) ~= "table" then
				reportImportFailure()
				-- LibDeflate's printable alphabet includes parentheses, which standard Base64 cannot contain.
				-- Old strings with only alphanumeric characters cannot be distinguished from corrupt modern strings.
				if type(import) == "string" and #import > 20 and import:match("^[%w()]+$") and import:find("[()]") then
					DBM:AddMsg(L.ImportLegacyProfileFailed, nil, true)
				else
					DBM:AddMsg(L.ImportProfileFreshExport, nil, true)
				end
				return false
			end
			local payloadType = deserialized.payloadType
			if expectedPayloadType then
				local payloadTypeMatches = payloadType == expectedPayloadType
				if type(expectedPayloadType) == "table" then
					payloadTypeMatches = expectedPayloadType[payloadType] == true
				end
				if not payloadTypeMatches then
					local profileTypeMismatchMessage = profileTypeMismatchMessages[payloadType]
					DBM:AddMsg(profileTypeMismatchMessage and profileTypeMismatchMessage() or typeMismatchMessage)
					return false
				end
				if expectedPayloadVersion and deserialized.payloadVersion ~= expectedPayloadVersion then
					DBM:AddMsg(versionMismatchMessage)
					return false
				end
			end
			local ok, accepted = xpcall(function()
				return importFunc(deserialized)
			end, function(err)
				return tostring(err)
			end)
			if not ok then
				reportImportFailure()
				DBM:Debug("Import callback failed: " .. (accepted or "unknown error"), 2)
				return false
			end
			if accepted == false then
				return false
			end
			return true
		end
		popupFrame.import:Show()
		popupFrame:SetText("")
		popupFrame:SetFooterText(footerText)
		popupFrame:Show()
	end

	function DBM_GUI:CreateExportSpellRenames(spellRenames)
		if type(spellRenames) ~= "table" then
			spellRenames = {}
		end
		self:CreateExportProfile({
			payloadType = "SpellRenames",
			payloadVersion = 1,
			SpellRenames = spellRenames
		}, L.ExportSpellRenamesFailed)
	end

	function DBM_GUI:CreateImportSpellRenames(importFunc)
		self:CreateImportProfile(function(importTable)
			if type(importTable) ~= "table" then
				DBM:AddMsg(L.ImportSpellRenamesFailed)
				return false
			end
			if type(importTable.SpellRenames) ~= "table" then
				DBM:AddMsg(L.ImportSpellRenamesFailed)
				return false
			end
			if importFunc then
				local accepted = importFunc(importTable.SpellRenames, importTable)
				if accepted == false then
					return false
				end
			end
			return true
		end, "SpellRenames", 1, L.ImportSpellRenamesFailed, L.ImportSpellRenamesWrongType, L.ImportSpellRenamesUnsupportedVersion)
	end
end

do
	local framecount = 0

	function DBM_GUI:GetNewID()
		framecount = framecount + 1
		return framecount
	end

	function DBM_GUI:GetCurrentID()
		return framecount
	end
end

local UpdateCurrentSeason
local firstLoad = true
function DBM_GUI:ShowHide(forceshow)
	local optionsFrame = _G["DBM_GUI_OptionsFrame"]
	local wantsToShow = forceshow == true or (forceshow ~= false and not optionsFrame:IsShown())
	if InCombatLockdown() then
		if wantsToShow then
			DBM:AddMsg(DBM_CORE_L.LOAD_GUI_COMBAT, nil, true)
			return
		end
	end
	if firstLoad and wantsToShow then
		UpdateCurrentSeason()
		firstLoad = false
	end
	if forceshow == true then
		self:UpdateModList()
		optionsFrame:Show()
	elseif forceshow == false then
		optionsFrame:Hide()
	else
		if optionsFrame:IsShown() then
			optionsFrame:Hide()
		else
			self:UpdateModList()
			optionsFrame:Show()
		end
	end
end

local catbutton, lastButton, addSpacer
local function addOptions(mod, catpanel, v)
	if v == DBM_OPTION_SPACER then
		addSpacer = true
	else
		lastButton = catbutton
		if v.line then
			catbutton = catpanel:CreateLine(v.text)
		elseif type(mod.Options[v]) == "boolean" then
			if mod.Options[v .. "TColor"] then
				catbutton = catpanel:CreateCheckButton(mod.localization.options[v], true, nil, nil, nil, mod, v, nil, true)
			elseif mod.Options[v .. "SWSound"] or mod.Options[v .. "Color"] ~= nil then
				catbutton = catpanel:CreateCheckButton(mod.localization.options[v], true, nil, nil, nil, mod, v)
			else
				catbutton = catpanel:CreateCheckButton(mod.localization.options[v], true)
			end
			catbutton:SetScript("OnShow", function(self)
				self:SetChecked(mod.Options[v])
			end)
			catbutton:SetScript("OnClick", function()
				mod.Options[v] = not mod.Options[v]
				if mod.optionFuncs and mod.optionFuncs[v] then
					mod.optionFuncs[v]()
				end
			end)
		elseif mod.dropdowns and mod.dropdowns[v] then
			local dropdownOptions = {}
			for _, val in ipairs(mod.dropdowns[v]) do
				tinsert(dropdownOptions, {
					text	= mod.localization.options[val],
					value	= val
				})
			end
			--title, values, vartype, var, callfunc, width, height, parent
			catbutton = catpanel:CreateDropdown(mod.localization.options[v], dropdownOptions, mod, v, function(value)
				mod.Options[v] = value
				if mod.optionFuncs and mod.optionFuncs[v] then
					mod.optionFuncs[v]()
				end
			end, nil, 40)
			if not addSpacer then
				if lastButton then
					catbutton:SetPoint("TOPLEFT", lastButton, "BOTTOMLEFT", 0, -12)
				else
					catbutton:SetPoint("TOPLEFT", catpanel:GetLastObj(), "BOTTOMLEFT", -14, -18)
				end
			end
		end
		if addSpacer then
			catbutton:SetPoint("TOPLEFT", lastButton, "BOTTOMLEFT", 0, -6)
			addSpacer = false
		end
	end
end

local function isGTFOAbilityGroup(options)
	if type(options) ~= "table" then
		return false
	end
	for _, optionName in ipairs(options) do
		if type(optionName) == "string" and optionName:lower():find("gtfo", 1, true) then
			return true
		end
	end
	return false
end

local function getGTFOAbilityIcon(options, groupedSpellId)
	if type(groupedSpellId) == "number" and groupedSpellId > 5 and groupedSpellId ~= 123456 then
		return DBM:GetSpellTexture(groupedSpellId)
	end
	if type(options) ~= "table" then
		return nil
	end
	for _, optionName in ipairs(options) do
		if type(optionName) == "string" then
			local originalSpellId = tonumber(optionName:match("^SpecWarn(%-?%d+)gtfo"))
			if originalSpellId and originalSpellId > 5 and originalSpellId ~= 123456 then
				return DBM:GetSpellTexture(originalSpellId)
			end
		end
	end
	return nil
end

local modProfileVersion = 1

local function normalizeModOptions(mod, importedOptions)
	if type(importedOptions) ~= "table" or type(mod.DefaultOptions) ~= "table" then
		return nil
	end
	local normalizedOptions = {}
	local importedOptionCount = 0
	for optionName, defaultValue in pairs(mod.DefaultOptions) do
		if type(defaultValue) == "table" then
			defaultValue = defaultValue.value
		elseif type(defaultValue) == "string" then
			defaultValue = mod:GetRoleFlagValue(defaultValue)
		end
		local importedValue = importedOptions[optionName]
		if importedValue == nil then
			normalizedOptions[optionName] = defaultValue
		else
			local ending = type(optionName) == "string" and optionName:sub(-6):lower()
			local isSoundOption = ending == "cvoice" or ending == "wsound"
			local isColorOption = type(defaultValue) == "number" and type(optionName) == "string" and optionName:sub(-5) == "Color"
			if isColorOption then
				if type(importedValue) == "table" then
					local colors = {importedValue}
					if importedValue.endColor ~= nil then
						if optionName:sub(-6) ~= "TColor" or type(importedValue.endColor) ~= "table" then return nil end
						colors[2] = importedValue.endColor
					end
					for _, color in ipairs(colors) do
						for _, component in ipairs({"r", "g", "b"}) do
							local value = color[component]
							if type(value) ~= "number" or not (value >= 0 and value <= 1) then return nil end
						end
					end
				elseif type(importedValue) ~= "number" or importedValue % 1 ~= 0 or importedValue < 0 or importedValue > (optionName:sub(-6) == "TColor" and 8 or 4) then
					return nil
				end
			elseif (isSoundOption and type(importedValue) ~= "string" and type(importedValue) ~= "number") or (not isSoundOption and type(importedValue) ~= type(defaultValue)) then
				return nil
			end
			normalizedOptions[optionName] = importedValue
			importedOptionCount = importedOptionCount + 1
		end
	end
	for optionName, importedValue in pairs(importedOptions) do
		if type(optionName) == "string" and mod.DefaultOptions[optionName] == nil and (optionName:find("talent") or optionName:find("FastestClear") or optionName:find("CVAR") or optionName:find("RestoreSetting") or optionName:find("MoviesSeen")) then
			local currentValue = mod.Options[optionName]
			if currentValue ~= nil and type(importedValue) == type(currentValue) then
				normalizedOptions[optionName] = importedValue
			end
		end
	end
	if importedOptionCount == 0 then
		return nil
	end
	return normalizedOptions
end

local function collectMissingModSounds(importTable, modIds)
	local errors = {}
	for _, id in ipairs(modIds) do
		local modOptions = importTable[id]
		if type(modOptions) == "table" then
			for settingName, settingValue in pairs(modOptions) do
				if type(settingName) == "string" then
					local ending = settingName:sub(-6):lower()
					if (ending == "cvoice" or ending == "wsound") and type(settingValue) == "string" and not DBM:IsNoneValue(settingValue) and not DBM:ValidateSound(settingValue, true, true) then
						local mod = DBM:GetModByName(id)
						DBM:AddMsg(L.ImportErrorOn:format((mod and mod.localization.options[settingName]) or settingName))
						tinsert(errors, {
							modId = id,
							modOptions = modOptions,
							settingName = settingName
						})
					end
				end
			end
		end
	end
	return errors
end

local function importAfterSoundValidation(importTable, modIds, importFunc)
	local errors = collectMissingModSounds(importTable, modIds)
	if #errors == 0 then
		return importFunc()
	end
	local popup = StaticPopup_Show("IMPORTPROFILE_ERROR")
	if not popup then
		return false
	end
	popup.importFunc = function()
		for _, importError in ipairs(errors) do
			local mod = DBM:GetModByName(importError.modId)
			if mod and mod.DefaultOptions then
				importError.modOptions[importError.settingName] = mod.DefaultOptions[importError.settingName]
			end
		end
		importFunc()
	end
	return true
end

local function importSingleModProfile(mod, importTable)
	local normalizedOptions = normalizeModOptions(mod, importTable[mod.id])
	if not normalizedOptions then
		DBM:AddMsg(L.ModImportFailed:format(mod.localization.general.name))
		return false
	end
	importTable[mod.id] = normalizedOptions
	return importAfterSoundValidation(importTable, {mod.id}, function()
		local fullname, profileNum = DBM:GetProfileID()
		local savedVars = _G[mod.addon.modId:gsub("-", "") .. "_AllSavedVars"]
		if type(savedVars) ~= "table" or type(savedVars[fullname]) ~= "table" or type(savedVars[fullname][mod.id]) ~= "table" then
			DBM:AddMsg(L.ModImportFailed:format(mod.localization.general.name))
			return false
		end
		savedVars[fullname][mod.id][profileNum] = importTable[mod.id]
		mod.Options = importTable[mod.id]
		DBM:AddMsg(L.ModImportSuccess:format(mod.localization.general.name))
		return true
	end)
end

local function importAddonProfile(addon, importTable)
	local importedModIds = {}
	local expectedCount = #DBM.ModLists[addon.modId]
	for _, id in ipairs(DBM.ModLists[addon.modId]) do
		if importTable[id] ~= nil then
			local mod = DBM:GetModByName(id)
			local normalizedOptions = mod and normalizeModOptions(mod, importTable[id])
			if not normalizedOptions then
				DBM:AddMsg(L.ImportProfileFailed)
				return false
			end
			importTable[id] = normalizedOptions
			tinsert(importedModIds, id)
		end
	end
	if #importedModIds == 0 then
		DBM:AddMsg(L.ImportProfileFailed)
		return false
	end
	return importAfterSoundValidation(importTable, importedModIds, function()
		local fullname, profileNum = DBM:GetProfileID()
		local savedVars = _G[addon.modId:gsub("-", "") .. "_AllSavedVars"]
		if type(savedVars) ~= "table" or type(savedVars[fullname]) ~= "table" then
			DBM:AddMsg(L.ImportProfileFailed)
			return false
		end
		for _, id in ipairs(importedModIds) do
			if type(savedVars[fullname][id]) ~= "table" then
				DBM:AddMsg(L.ImportProfileFailed)
				return false
			end
		end
		for _, id in ipairs(importedModIds) do
			savedVars[fullname][id][profileNum] = importTable[id]
			---@diagnostic disable-next-line: inject-field
			DBM:GetModByName(id).Options = importTable[id]
		end
		if #importedModIds < expectedCount then
			DBM:AddMsg(L.PartialProfileImported:format(#importedModIds, expectedCount))
		else
			DBM:AddMsg(L.ProfileImported)
		end
		return true
	end)
end

---@param mod DBMMod
function DBM_GUI:CreateBossModPanel(mod)
	local panel = mod.panel
	if not panel then
		DBM:AddMsg("Couldn't create boss mod panel for " .. mod.localization.general.name)
		return false
	end

	if not DBM:IsRestricted() then
		local iconstat = panel.frame:CreateFontString("DBM_GUI_Mod_Icons" .. mod.localization.general.name, "ARTWORK")
		iconstat:SetPoint("TOP", panel.frame, 0, -10)
		iconstat:SetFontObject(GameFontNormal)
		iconstat:SetText(L.IconsInUse)
		for i = 1, 8 do
			local icon = panel.frame:CreateTexture()
			icon:SetTexture(137009) -- "Interface\\TargetingFrame\\UI-RaidTargetingIcons.blp"
			icon:SetPoint("TOP", panel.frame, 81 - (i * 18), -26)
			icon:SetSize(16, 16)
			if not mod.usedIcons or not mod.usedIcons[i] then
				icon:SetAlpha(0.25)
				icon:SetDesaturated(true)
			end
			if		i == 1 then		icon:SetTexCoord(0,		0.25,	0,		0.25)
			elseif	i == 2 then		icon:SetTexCoord(0.25,	0.5,	0,		0.25)
			elseif	i == 3 then		icon:SetTexCoord(0.5,	0.75,	0,		0.25)
			elseif	i == 4 then		icon:SetTexCoord(0.75,	1,		0,		0.25)
			elseif	i == 5 then		icon:SetTexCoord(0,		0.25,	0.25,	0.5)
			elseif	i == 6 then		icon:SetTexCoord(0.25,	0.5,	0.25,	0.5)
			elseif	i == 7 then		icon:SetTexCoord(0.5,	0.75,	0.25,	0.5)
			elseif	i == 8 then		icon:SetTexCoord(0.75,	1,		0.25,	0.5)
--			elseif	i == 9 then		icon:SetTexCoord(0,		0.25,	0.5,	0.75)
--			elseif	i == 10 then	icon:SetTexCoord(0.25,	0.5,	0.5,	0.75)
--			elseif	i == 11 then	icon:SetTexCoord(0.5,	0.75,	0.5,	0.75)
--			elseif	i == 12 then	icon:SetTexCoord(0.75,	1,		0.5,	0.75)
--			elseif	i == 13 then	icon:SetTexCoord(0,		0.25,	0.75,	1)
--			elseif	i == 14 then	icon:SetTexCoord(0.25,	0.5,	0.75,	1)
--			elseif	i == 15 then	icon:SetTexCoord(0.5,	0.75,	0.75,	1)
--			elseif	i == 16 then	icon:SetTexCoord(0.75,	1,		0.75,	1)
			end
		end
	end

	local reset = panel:CreateButton(L.Mod_Reset, 155, 28, nil, GameFontNormalSmall)
	reset.myheight = 40
	reset:SetPoint("TOPRIGHT", panel.frame, "TOPRIGHT", -24, -2)
	reset:SetScript("OnClick", function()
		DBM:LoadModDefaultOption(mod)
	end)
	local exportMod = panel:CreateButton(L.ButtonExportMod, 120, 20, nil, GameFontNormalSmall)
	exportMod.myheight = 24
	exportMod:SetPoint("TOPLEFT", panel.frame, "TOPLEFT", 8, -10)
	exportMod:SetScript("OnClick", function()
		local fullname, profileNum = DBM:GetProfileID()
		local savedVars = _G[mod.addon.modId:gsub("-", "") .. "_AllSavedVars"]
		if savedVars then
			local exportData = {payloadType = "ModProfile", payloadVersion = modProfileVersion}
			exportData[mod.id] = savedVars[fullname][mod.id][profileNum]
			DBM_GUI:CreateExportProfile(exportData, nil, L.ModProfileExportFooter)
		end
	end)
	local importMod = panel:CreateButton(L.ButtonImportMod, 120, 20, nil, GameFontNormalSmall)
	importMod.myheight = 0
	importMod:SetPoint("LEFT", exportMod, "RIGHT", 4, 0)
	importMod:SetScript("OnClick", function()
		DBM_GUI:CreateImportProfile(function(importTable)
			local isAddonProfile = importTable.payloadType == "AddonProfile"
			if isAddonProfile then
				local popup = StaticPopup_Show("DBM_IMPORT_INSTANCE_FROM_MOD", mod.localization.general.name)
				if not popup then
					DBM:AddMsg(L.ModImportFailed:format(mod.localization.general.name))
					return false
				end
				popup.importAllFunc = function()
					importAddonProfile(mod.addon, importTable)
				end
				popup.importModFunc = function()
					importSingleModProfile(mod, importTable)
				end
				return true
			end
			return importSingleModProfile(mod, importTable)
		end, {ModProfile = true, AddonProfile = true}, modProfileVersion, L.ModImportFailed:format(mod.localization.general.name), L.ImportProfileWrongType, L.ImportProfileUnsupportedVersion, L.ModProfileImportFooter)
	end)
	local modNameForHTML = mod.localization.general.name:gsub("&", "&amp;")
	-- Created before the Enable button: the first ability area anchors to the panel child created immediately before it
	local autoRelease
	if mod.Options.AutoRelease ~= nil and not mod.isTrashMod then
		autoRelease = panel:CreateCheckButton(L.Mod_AutoRelease:format("|n|cFFFFFFFF" .. L.Mod_AutoReleaseWipeOnly), false)
	end
	local button = panel:CreateCheckButton(L.Mod_Enabled:format("|n|cFFFFFFFF" .. modNameForHTML), true)
	button:SetChecked(mod.Options.Enabled)
	button:SetPoint("TOPLEFT", exportMod, "BOTTOMLEFT", 0, -8)
	button:SetScript("OnClick", function()
		mod:Toggle()
	end)
	if autoRelease then
		-- Enable label spans to the panel edge and captures the mouse; shrink it to its text so the new checkbox is clickable
		local measure = button:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		measure:SetText(L.Mod_Enabled:format(""))
		local labelWidth = measure:GetStringWidth()
		measure:SetText(mod.localization.general.name)
		labelWidth = math.max(labelWidth, measure:GetStringWidth())
		measure:Hide()
		autoRelease:SetPoint("LEFT", button, "RIGHT", labelWidth + 24, 0)
		autoRelease:SetChecked(mod.Options.AutoRelease)
		autoRelease:SetScript("OnShow", function(self)
			self:SetChecked(mod.Options.AutoRelease)
		end)
		autoRelease:SetScript("OnClick", function(self)
			mod.Options.AutoRelease = self:GetChecked() and true or false
		end)
		button.textObj:SetPoint("RIGHT", autoRelease, "LEFT", -4, 0)
	end

	if mod.addon then
		for spellID, options in getmetatable(mod.groupOptions).__pairs(mod.groupOptions) do
			if spellID:find("^line") then
				panel:CreateLine(options)
			else
				local isGTFOGroup = isGTFOAbilityGroup(options)
				local title, desc, _, icon
				local usedSpellID, hasPrivate
				local renameSpellId
				if mod.groupOptions[spellID] and mod.groupOptions[spellID].customKeys then
					usedSpellID = mod.groupOptions[spellID].customKeys--Color coding would be done in customKeys, not here
				end
				if mod.groupOptions[spellID] and mod.groupOptions[spellID].hasPrivate then
					hasPrivate = true
				end
				if mod.groupOptions[spellID].title then--Custom title, it's a bogus spellId, so we completely ignore it and bundle with localized custom title
					title, desc, icon = mod.groupOptions[spellID].title, L.CustomOptions, 136116
				elseif tonumber(spellID) then
					spellID = tonumber(spellID)
					if spellID then--Because LuaLS doesn't understand tonumber(spellID) as a nil check
						if spellID < 0 then
							title, desc, _, icon = DBM:EJ_GetSectionInfo(-spellID)
						else
							local _title = DBM:GetSpellName(spellID)
							if _title then
								title, desc, icon = _title, tonumber(spellID), DBM:GetSpellTexture(spellID or 0)
								renameSpellId = spellID
							end
						end
					end
				elseif spellID:find("^ej") then
					title, desc, _, icon = DBM:EJ_GetSectionInfo(spellID:gsub("ej", ""))
				elseif spellID:find("^at") then
					_, title, _, _, _, _, _, desc, _, icon = GetAchievementInfo(spellID:gsub("at", ""))
					if not title then--Core has debug for spell and EJ, but this calls WoW API directly
						DBM:Debug("|cffff0000Invalid call to GetAchievementInfo for achievementID: |r"..spellID:gsub("at", ""))
					end
				end
				if not title then--Spell/EJ section/achievement not found - typo/removed/ptr or beta mod on live
					title, desc, icon = spellID, L.NoDescription, 136116
				end
				if isGTFOGroup then
					local gtfoIcon = getGTFOAbilityIcon(options, spellID)
					title = L.GTFOAbilityTitle
					desc = L.GTFOAbilityDescription
					renameSpellId = 123456
					usedSpellID = "|Haddon:DBM:wacopy:123456|h|cff69ccf0123456|r|h"
					icon = gtfoIcon or icon or 136116
				end
				if not usedSpellID then
					usedSpellID = "|Haddon:DBM:wacopy:"..spellID.."|h|cff69ccf0"..spellID.."|r|h"
				end
				local catpanel = panel:CreateAbility(title, icon, usedSpellID, hasPrivate, renameSpellId, mod, spellID)
				catpanel:SetAbilityTestContext(mod, spellID, renameSpellId)
				if desc then
					catpanel:CreateSpellDesc(desc)
				end
				catbutton, lastButton, addSpacer = nil, nil, nil
				for _, v in ipairs(options) do
					addOptions(mod, catpanel, v)
				end
			end
		end
	end

	local scannedCategories = {}
	for _, catident in pairs(mod.categorySort) do
		local category = mod.optionCategories[catident]
		if not scannedCategories[catident] and category then
			scannedCategories[catident] = true
			local catpanel = panel:CreateArea(mod.localization.cats[catident])
			catbutton, lastButton, addSpacer = nil, nil, nil
			for _, v in ipairs(category) do
				addOptions(mod, catpanel, v)
			end
		end
	end

end

function DBM_GUI:CreateBossModTab(addon, panel, subtab)
	if not panel then
		error("Panel is nil", 2)
	end

	if panel.loadButton then
		panel.loadButton:Hide()
		panel.loadButton.headline:Hide()
	end

	local modProfileArea
	if not subtab then
		modProfileArea = panel:CreateArea(L.Area_ModProfile)
		modProfileArea.frame:SetPoint("TOPLEFT", 10, -25)
		local resetButton = modProfileArea:CreateButton(L.ModAllReset, 200, 20)
		resetButton:SetPoint("TOPLEFT", 10, -14)
		if not StaticPopupDialogs["DBM_CONFIRM_RESET_SETTINGS"] then
			StaticPopupDialogs["DBM_CONFIRM_RESET_SETTINGS"] = {
				text = L.ModAllResetConfirm or "Are you sure you want to reset all settings for %s?",
				button1 = YES,
				button2 = NO,
				OnAccept = function(_, data)
					DBM:LoadAllModDefaultOption(data)
				end,
				timeout = 0,
				whileDead = true,
				hideOnEscape = true,
				preferredIndex = 3,
			}
		end
		resetButton:SetScript("OnClick", function()
			StaticPopup_Show("DBM_CONFIRM_RESET_SETTINGS", addon.name, nil, addon.modId)
		end)
		local function getModProfileDropdown()
			local values = {}
			for charname, charTable in pairs(_G[addon.modId:gsub("-", "") .. "_AllSavedVars"] or {}) do
				for _, optionTable in pairs(charTable) do
					if type(optionTable) == "table" then
						for i = 0, 4 do
							if optionTable[i] then
								tinsert(values, {
									text	= (i == 0 and charname .. " (" .. ALL.. ")") or charname .. " (" .. SPECIALIZATION .. i .. "-" .. (charTable["talent" .. i] or "") .. ")",
									value	= charname .. "|" .. tostring(i)
								})
							end
						end
						break
					end
				end
			end
			return values
		end

		local resetStatButton = modProfileArea:CreateButton(L.ModAllStatReset, 200, 20)
		resetStatButton.myheight = 0
		resetStatButton:SetPoint("LEFT", resetButton, "RIGHT", 40, 0)
		if not StaticPopupDialogs["DBM_CONFIRM_RESET_STATS"] then
			StaticPopupDialogs["DBM_CONFIRM_RESET_STATS"] = {
				text = L.ModAllStatResetConfirm or "Are you sure you want to reset all stats for %s?",
				button1 = YES,
				button2 = NO,
				OnAccept = function(_, data)
					DBM:ClearAllStats(data)
				end,
				timeout = 0,
				whileDead = true,
				hideOnEscape = true,
				preferredIndex = 3,
			}
		end
		resetStatButton:SetScript("OnClick", function()
			StaticPopup_Show("DBM_CONFIRM_RESET_STATS", addon.name, nil, addon.modId)
		end)

		local refresh

		local copyModProfile = modProfileArea:CreateDropdown(L.SelectModProfileCopy, getModProfileDropdown, nil, nil, function(value)
			local name, profile = strsplit("|", value)
			DBM:CopyAllModOption(addon.modId, name, tonumber(profile))
			C_Timer.After(0.05, refresh)
		end, 100)
		local isNewDropdown = copyModProfile.mytype == "dropdown2"
		copyModProfile:SetPoint("TOPLEFT", isNewDropdown and 15 or -7, -54)
		copyModProfile:SetScript("OnShow", function()
			copyModProfile.value = nil
			copyModProfile.text = nil
			if not isNewDropdown then
				_G[copyModProfile:GetName() .. "Text"]:SetText("")
			end
		end)

		local copyModSoundProfile = modProfileArea:CreateDropdown(L.SelectModProfileCopySound, getModProfileDropdown, nil, nil, function(value)
			local name, profile = strsplit("|", value)
			DBM:CopyAllModTypeOption(addon.modId, name, tonumber(profile), "SWSound")
			C_Timer.After(0.05, refresh)
		end, 100)
		copyModSoundProfile.myheight = 0
		copyModSoundProfile:SetPoint("LEFT", copyModProfile, "RIGHT", 27, 0)
		copyModSoundProfile:SetScript("OnShow", function()
			copyModSoundProfile.value = nil
			copyModSoundProfile.text = nil
			if not isNewDropdown then
				_G[copyModSoundProfile:GetName() .. "Text"]:SetText("")
			end
		end)

		local copyModNoteProfile = modProfileArea:CreateDropdown(L.SelectModProfileCopyNote, getModProfileDropdown, nil, nil, function(value)
			local name, profile = strsplit("|", value)
			DBM:CopyAllModTypeOption(addon.modId, name, tonumber(profile), "SWNote")
			C_Timer.After(0.05, refresh)
		end, 100)
		copyModNoteProfile.myheight = 0
		copyModNoteProfile:SetPoint("LEFT", copyModSoundProfile, "RIGHT", 27, 0)
		copyModNoteProfile:SetScript("OnShow", function()
			copyModNoteProfile.value = nil
			copyModNoteProfile.text = nil
			if not isNewDropdown then
				_G[copyModNoteProfile:GetName() .. "Text"]:SetText("")
			end
		end)

		local deleteModProfile = modProfileArea:CreateDropdown(L.SelectModProfileDelete, getModProfileDropdown, nil, nil, function(value)
			local profileText = value
			for _, entry in ipairs(getModProfileDropdown()) do
				if entry.value == value then
					profileText = entry.text
					break
				end
			end
			local popupData = {
				modId = addon.modId,
				value = value,
				refreshFunc = refresh
			}
			if not StaticPopup_Show("DBM_CONFIRM_DELETE_MOD_PROFILE", profileText, nil, popupData) then
				refresh()
			end
		end, 100)
		deleteModProfile.myheight = 60
		deleteModProfile:SetPoint("TOPLEFT", copyModSoundProfile, "BOTTOMLEFT", 0, isNewDropdown and -15 or -10)
		deleteModProfile:SetScript("OnShow", function()
			deleteModProfile.value = nil
			deleteModProfile.text = nil
			if not isNewDropdown then
				_G[deleteModProfile:GetName() .. "Text"]:SetText("")
			end
		end)

		function refresh()
			for _, dropdown in ipairs({copyModProfile, copyModSoundProfile, copyModNoteProfile, deleteModProfile}) do
				dropdown.value = nil
				dropdown.text = nil
				dropdown:RefreshLazyValues()
				dropdown:GenerateMenu()
			end
		end

		if not StaticPopupDialogs["DBM_CONFIRM_DELETE_MOD_PROFILE"] then
			StaticPopupDialogs["DBM_CONFIRM_DELETE_MOD_PROFILE"] = {
				text = L.ModProfileDeleteConfirm,
				button1 = YES,
				button2 = NO,
				OnAccept = function(_, data)
					local name, profile = strsplit("|", data.value)
					DBM:DeleteAllModOption(data.modId, name, tonumber(profile))
					data.refreshFunc()
				end,
				OnCancel = function(_, data)
					data.refreshFunc()
				end,
				timeout = 0,
				whileDead = true,
				hideOnEscape = true,
				preferredIndex = 3,
			}
		end

		-- Start import/export
		local importExportProfilesArea = panel:CreateArea(L.Area_ImportExportProfile)
		local importExportText = importExportProfilesArea:CreateText(L.ImportExportInfo, nil, true)
		local exportProfile = importExportProfilesArea:CreateButton(L.ButtonExportProfile, 120, 20, function()
			local exportProfile = {payloadType = "AddonProfile", payloadVersion = modProfileVersion}
			local fullname, profileNum = DBM:GetProfileID()
			for _, id in ipairs(DBM.ModLists[addon.modId]) do
				exportProfile[id] = _G[addon.modId:gsub("-", "") .. "_AllSavedVars"][fullname][id][profileNum]
			end
			DBM_GUI:CreateExportProfile(exportProfile, nil, L.AddonProfileExportFooter)
		end)
		exportProfile:SetPoint("TOPLEFT", importExportText, "BOTTOMLEFT", 0, -12)
		local importProfile = importExportProfilesArea:CreateButton(L.ButtonImportProfile, 120, 20, function()
			DBM_GUI:CreateImportProfile(function(importTable)
				return importAddonProfile(addon, importTable)
			end, {AddonProfile = true, ModProfile = true}, modProfileVersion, L.ImportProfileFailed, L.ImportProfileWrongType, L.ImportProfileUnsupportedVersion, L.AddonProfileImportFooter)
		end)
		importProfile.myheight = 12
		importProfile:SetPoint("LEFT", exportProfile, "RIGHT", 2, 0)
	end

	if addon.noStatistics then
		return
	end

	local ptext = panel:CreateText(L.BossModLoaded:format(subtab and addon.subTabs[subtab] or addon.name), nil, nil, nil, "CENTER")
	ptext:SetPoint("TOPLEFT", panel.frame, "TOPLEFT", 10, modProfileArea and -255 or -10)

	local singleLine, doubleLine, noHeaderLine = 0, 0, 0
	local area = panel:CreateArea()
	area.frame.isStats = true
	area.frame:SetPoint("TOPLEFT", 10, modProfileArea and -270 or -25)

	local statOrder = {
		"follower", "story", "lfr", "normal", "normal25", "heroic", "heroic25", "mythic", "challenge", "timewalker", "duos"
	}

	-- Find mod with fastest clear time for this subtab and display it (only when viewing a specific raid subtab, not the overall root tab)
	local fastestClearOffset = 0
	for _, mod in ipairs(DBM.Mods) do
		if subtab and mod.modId == addon.modId and subtab == mod.subTab then
			for key, value in pairs(mod.Options) do
				if key:find("FastestClear") and type(value) == "number" then
					local fastestClearText = area:CreateText(L.Statistic_BestClear .. " " .. DBM:strFromTime(value))
					fastestClearText:SetPoint("TOPLEFT", area.frame, "TOPLEFT", 10, -10)
					fastestClearOffset = L.FontHeight * 2
					area.frame:SetHeight(area.frame:GetHeight() + fastestClearOffset)
					break
				end
			end
			if fastestClearOffset > 0 then
				break
			end
		end
	end

	for _, mod in ipairs(DBM.Mods) do
		if mod.modId == addon.modId and (not subtab or subtab == mod.subTab) and not mod.isTrashMod and not mod.noStatistics then
			if not mod.stats then
				local defaultStats = DBM:CreateDefaultModStats()
				mod.stats = defaultStats or {}
			end

			--Create Frames
			local statSplit, statCount = {}, 0
			for stat in (mod.statTypes or mod.addon.statTypes):gmatch("%s?([^%s,]+)%s?,?") do
				statSplit[stat] = true
				statCount = statCount + 1
			end

			if statCount == 0 then
				DBM:AddMsg("No statTypes available for " .. mod.modId)
				return -- No stats available for this? Possibly a bug
			end

			local Title			= area:CreateText(mod.localization.general.name, nil, nil, GameFontHighlight)

			local function CreateText(text, header)
				local frame = area:CreateText(text or "", nil, nil, header and GameFontHighlightSmall or GameFontNormalSmall)
				frame:Hide()
				return frame
			end

			local sections = {}
			for i = 1, 6 do
				local section = {}
				section.header	= CreateText(nil, true)
				section.text1	= CreateText(L.Statistic_Kills)
				section.text2	= CreateText(L.Statistic_Wipes)
				section.text3	= CreateText(L.Statistic_BestKill)
				section.value1	= CreateText()
				section.value2	= CreateText()
				section.value3	= CreateText()
				if i == 1 then
					section.header:SetPoint("TOPLEFT", Title, "BOTTOMLEFT", 20, -5)
				elseif i == 4 then
					section.header:SetPoint("TOPLEFT", sections[1].text3, "BOTTOMLEFT", -20, -5)
				else
					section.header:SetPoint("LEFT", sections[i - 1].header, "LEFT", 150, 0)
				end
				section.text1:SetPoint("TOPLEFT", section.header, "BOTTOMLEFT", 20, -5)
				section.text2:SetPoint("TOPLEFT", section.text1, "BOTTOMLEFT", 0, -5)
				section.text3:SetPoint("TOPLEFT", section.text2, "BOTTOMLEFT", 0, -5)
				section.value1:SetPoint("TOPLEFT", section.text1, "TOPLEFT", 80, 0)
				section.value2:SetPoint("TOPLEFT", section.text2, "TOPLEFT", 80, 0)
				section.value3:SetPoint("TOPLEFT", section.text3, "TOPLEFT", 80, 0)
				section.header.OldSetText = section.header.SetText
				section.header.SetText = function(self, text)
					self:OldSetText(text)
					self:Show()
					section.text1:Show()
					section.text2:Show()
					section.text3:Show()
					section.value1:Show()
					section.value2:Show()
					section.value3:Show()
				end
				sections[i] = section
			end

			local statTypes = {
				worldlair	= PLAYER_DIFFICULTY_WORLD_RAID,
				follower	= DBM_CORE_L.FOLLOWER,--no PLAYER_DIFFICULTY entry yet
				story		= DBM_CORE_L.STORY,--no PLAYER_DIFFICULTY entry yet
				lfr25		= PLAYER_DIFFICULTY3,
				normal		= mod.addon.minExpansion < 5 and not DBM:IsSeasonal("SeasonOfDiscovery") and RAID_DIFFICULTY1 or PLAYER_DIFFICULTY1,
				normal25	= RAID_DIFFICULTY2,
				heroic		= mod.addon.minExpansion < 5 and not DBM:IsSeasonal("SeasonOfDiscovery") and RAID_DIFFICULTY3 or PLAYER_DIFFICULTY2,
				heroic25	= RAID_DIFFICULTY4,
				mythic		= PLAYER_DIFFICULTY6,
				challenge	= (mod.addon.minExpansion < 6 and not mod.upgradedMPlus) and CHALLENGE_MODE or PLAYER_DIFFICULTY6 .. "+",
				timewalker	= PLAYER_DIFFICULTY_TIMEWALKER,
				duos		= DBM_CORE_L.DUOS
			}
			if (mod.addon.type == "PARTY" or mod.addon.type == "SCENARIO") or -- Fixes dungeons being labled incorrectly
				(mod.addon.type == "RAID" and statSplit["timewalker"]) or -- Fixes raids with timewalker being labled incorrectly
				(mod.instanceId == 369) then -- Fixes SoO being labled incorrectly
				statTypes.normal = PLAYER_DIFFICULTY1
				statTypes.heroic = PLAYER_DIFFICULTY2
			end

			local lastArea = 0

			for _, statType in ipairs(statOrder) do
				if statSplit[statType] then
					if statType == "lfr" then
						statType = "lfr25" -- Because Myst stores stats weird
					end
					if lastArea == 2 and statCount == 4 then -- Use top1, top2, bottom1, bottom2
						lastArea = 3
					end
					lastArea = lastArea + 1
					local section = sections[lastArea]
					section.header:SetText(statTypes[statType])
					local kills, pulls, bestRank, bestTime = mod.stats[statType .. "Kills"] or 0, mod.stats[statType .. "Pulls"] or 0, mod.stats[statType .. "BestRank"] or 0, mod.stats[statType .. "BestTime"]
					section.value1:SetText(kills)
					section.value2:SetText(pulls - kills)
					if bestRank > 0 then--Used by "challenge" and "normal" for M+, Delves, and SoD raids
						section.value3:SetText(bestTime and ("%d:%02d (%d)"):format(mfloor(bestTime / 60), bestTime % 60, bestRank) or "-")
					else
						section.value3:SetText(bestTime and ("%d:%02d"):format(mfloor(bestTime / 60), bestTime % 60) or "-")
					end
				end
			end
			Title:SetPoint("TOPLEFT", area.frame, "TOPLEFT", 10, -10 - fastestClearOffset - (L.FontHeight * 5 * noHeaderLine) - (L.FontHeight * 6 * singleLine) - (L.FontHeight * 10 * doubleLine))
			if statCount == 1 then
				sections[1].header:Hide()
				sections[1].text1:SetPoint("TOPLEFT", Title, "BOTTOMLEFT", 20, -5)
				noHeaderLine = noHeaderLine + 1
				area.frame:SetHeight(area.frame:GetHeight() + L.FontHeight * 5)
			elseif statCount < 4 then
				singleLine = singleLine + 1
				area.frame:SetHeight(area.frame:GetHeight() + L.FontHeight * 6)
			else
				doubleLine = doubleLine + 1
				area.frame:SetHeight(area.frame:GetHeight() + L.FontHeight * 10)
			end
		end
	end
end
do
	local subTabId = 0

	local currentSeasons = {}
	local seasonCategory, seasonCategoryTab, seasonProfileText
	local genericTrashCategory
	local expansions = {"CLASSIC", "BC", "WOTLK", "CATA", "MOP", "WOD", "LEG", "BFA", "SHADOWLANDS", "DRAGONFLIGHT", "WARWITHIN", "MIDNIGHT"}

	local function getAddonCategoryName(addon)
		if addon.category:upper() == "FOREVER" then
			return L.TabCategory_FOREVER
		end
		return _G["EXPANSION_NAME" .. (tIndexOf(expansions, addon.category:upper()) or 99) - 1] or addon.name or addon.modId
	end

	-- Forever addons whose instances get per-instance toggles, by content type.
	local genericTrashInstanceAddons = {
		Dungeon = {"DBM-Party-Forever", "DBM-Party-Vanilla"},
		Raid = {"DBM-Raids-Forever", "DBM-Raids-Vanilla"},
	}

	-- Per-instance toggles for Forever, one per sub tab of the given addons.
	-- Clicking stores an explicit choice; unset instances follow the .toc default. Greyed out while allKey is on;
	-- selections are kept. Returns refresh and reset-to-defaults functions.
	local function createGenericTrashInstanceArea(panel, modIds, isRaid, allKey)
		local addons = {}
		for _, addon in ipairs(DBM.AddOns) do
			if addon.subTabMapIds and tContains(modIds, addon.modId) then
				addons[#addons + 1] = addon
			end
		end
		if #addons == 0 then return end
		local area = panel:CreateArea(isRaid and L.GenericTrashForeverInstancesRaid or L.GenericTrashForeverInstancesDungeon)
		local buttons = {} -- button -> instance ID
		local seen = {}
		local function refreshButton(button)
			local all = DBM.Options[allKey]
			button:SetChecked((DBM:GetGenericTrashInstanceState(buttons[button])))
			button:SetEnabled(not all)
			button:SetAlpha(all and 0.5 or 1)
		end
		for _, addon in ipairs(addons) do
			local mapIds = addon.subTabMapIds
			for k, name in ipairs(addon.subTabs) do
				local mapId = mapIds[k]
				if mapId and not seen[mapId] then
					seen[mapId] = true
					local zoneName = GetRealZoneText(mapId)
					local button = area:CreateCheckButton(zoneName and zoneName ~= "" and zoneName or name, true)
					buttons[button] = mapId
					button:SetScript("OnShow", refreshButton)
					button:SetScript("OnClick", function(self)
						DBM.Options.GenericTrashForeverInstances = DBM.Options.GenericTrashForeverInstances or {}
						DBM.Options.GenericTrashForeverInstances[mapId] = self:GetChecked()
						DBM:UpdateGenericTrashOptions()
					end)
				end
			end
		end
		local function refresh()
			for button in pairs(buttons) do
				refreshButton(button)
			end
		end
		local function resetToDefaults()
			local instances = DBM.Options.GenericTrashForeverInstances
			if instances then
				for _, mapId in pairs(buttons) do
					instances[mapId] = nil
				end
			end
			refresh()
		end
		return refresh, resetToDefaults
	end

	local function createGenericTrashPanel(parent, contentType, displayName)
		local isForever = DBM:IsForever()
		local prefix = "GenericTrash" .. (isForever and "Forever" or "") .. contentType
		local isRaid = contentType == "Raid"
		local panel = parent:CreateNewPanel("GenericTrash" .. contentType, "option", false, displayName)
		local area = panel:CreateArea(L.GenericTrashTitle)
		area:CreateText(L[prefix .. "Description"] .. (isForever and " " .. L.GenericTrashBossTargetNote or ""), nil, true)
		local enabledLabel = isForever and (isRaid and L.GenericTrashForeverRaids or L.GenericTrashForeverEnabled) or isRaid and L.GenericTrashRaids or contentType == "Delve" and L.GenericTrashDelves or L.GenericTrashEnabled
		local refreshInstances, resetInstances
		area:CreateCheckButton(enabledLabel, true, nil, prefix .. "Enabled"):HookScript("OnClick", function()
			DBM:UpdateGenericTrashOptions()
			if refreshInstances then refreshInstances() end
		end)
		if contentType == "Dungeon" and not isForever then
			area:CreateCheckButton(L.GenericTrashAllDungeons, true, nil, prefix .. "AllDungeons"):HookScript("OnClick", function() DBM:UpdateGenericTrashOptions() end)
		end
		area:CreateCheckButton(isForever and L.GenericTrashStandardCast or isRaid and L.GenericTrashRaidCast or L.GenericTrashCast, true, nil, prefix .. "Cast"):HookScript("OnClick", function() DBM:UpdateGenericTrashOptions() end)
		if isForever then
			area:CreateCheckButton(L.GenericTrashElite, true, nil, prefix .. "Elite"):HookScript("OnClick", function() DBM:UpdateGenericTrashOptions() end)
		elseif not isRaid then
			area:CreateCheckButton(L.GenericTrashLieutenant, true, nil, prefix .. "Lieutenant"):HookScript("OnClick", function() DBM:UpdateGenericTrashOptions() end)
		end
		area:CreateCheckButton(L.GenericTrashChannel, true, nil, prefix .. "Channel"):HookScript("OnClick", function() DBM:UpdateGenericTrashOptions() end)
		area:CreateCheckButton(L.GenericTrashShowTargets, true, nil, prefix .. "ShowTargets")
		local filters = {
			{ text = L.GenericTrashFilterTarget, value = "target" },
			{ text = L.GenericTrashFilterSoundsTarget, value = "messagesAllSoundsTarget" },
			{ text = L.GenericTrashFilterAll, value = "all" }
		}
		local customization = panel:CreateArea(L.GenericTrashThrottleType)
		local function createDropdown(title, values, key, width, anchor)
			key = prefix .. key
			local dropdown = customization:CreateDropdown(title, values, "DBM", key, function(value)
				DBM.Options[key] = value
			end, width)
			dropdown.myheight = 60
			if anchor then
				dropdown:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -35)
			else
				dropdown:SetPoint("TOPLEFT", customization.frame, "TOPLEFT", 10, -30)
			end
			return dropdown
		end
		local standardFilters = isForever and {{ text = L.GenericTrashFilterOff, value = "off" }, filters[1], filters[2], filters[3]} or filters
		local lastFilter = createDropdown(isForever and L.GenericTrashStandardMobs or isRaid and L.GenericTrashRaidFilter or L.GenericTrashStandardFilter, standardFilters, "StandardFilter", 350)
		if isForever then
			lastFilter = createDropdown(L.GenericTrashEliteFilter, filters, "EliteFilter", 350, lastFilter)
		elseif not isRaid then
			lastFilter = createDropdown(L.GenericTrashLieutenantFilter, {filters[3], filters[2], filters[1]}, "LieutenantFilter", 350, lastFilter)
		end
		if not isForever then
			lastFilter = createDropdown(L.GenericTrashNonEliteFilter, {
				{ text = L.GenericTrashFilterOff, value = "off" },
				filters[1], filters[2], filters[3]
			}, "NonEliteFilter", 350, lastFilter)
		end
		local throttle = createDropdown(L.GenericTrashThrottleType, {
			{ text = L.GenericTrashThrottleBoth, value = "both" },
			{ text = L.GenericTrashThrottleSounds, value = "sounds" }
		}, "ThrottleType", 350, lastFilter)
		local durationKey = prefix .. "ThrottleDuration"
		local function normalizeDuration(value)
			if type(value) ~= "number" or value ~= value then
				value = DBM.DefaultOptions[durationKey]
			end
			return math.min(5, math.max(1, math.floor(value * 2 + 0.5) / 2))
		end
		local function updateDuration(slider, value)
			slider.value = value
			slider:SetValue(value)
			slider.editbox:SetText(value)
		end
		local duration
		duration = customization:CreateSlider(L.GenericTrashThrottleDuration, 1, 5, 0.5, 300, normalizeDuration(DBM.Options[durationKey]), function(value)
			value = normalizeDuration(value)
			DBM.Options[durationKey] = value
			updateDuration(duration, value)
		end)
		duration:SetPoint("TOPLEFT", throttle, "BOTTOMLEFT", 20, -35)
		duration:SetScript("OnShow", function(self)
			updateDuration(self, normalizeDuration(DBM.Options[durationKey]))
		end)
		local reset = customization:CreateButton(L.Reset, 120, 20, function()
			for key, value in pairs(DBM.DefaultOptions) do
				if key:find("^" .. prefix) then
					DBM.Options[key] = value
				end
			end
			DBM:UpdateGenericTrashOptions()
			for _, section in ipairs({area, customization}) do
				for _, control in ipairs({section.frame:GetChildren()}) do
					local onShow = control:GetScript("OnShow")
					if onShow then onShow(control) end
				end
			end
			if resetInstances then resetInstances() end
			DBM:UpdateGenericTrashOptions()
		end)
		reset.myheight = 35
		reset:SetPoint("TOPLEFT", duration, "BOTTOMLEFT", -20, -35)
		if isForever then
			refreshInstances, resetInstances = createGenericTrashInstanceArea(panel, genericTrashInstanceAddons[contentType], isRaid, prefix .. "Enabled")
		end
		panel.frame.isLoaded = true
		return panel
	end

	function UpdateCurrentSeason()
		if not C_ChallengeMode or not C_ChallengeMode.GetMapTable then
			return
		end
		if not seasonCategory then
			seasonCategory = DBM_GUI:CreateNewPanel(L.TabCategory_CURRENT_SEASON, "PARTY")
			seasonCategoryTab = DBM_GUI.tabs[DBM_GUI.Enums.Tabs.DUNGEONS].buttons[#DBM_GUI.tabs[DBM_GUI.Enums.Tabs.DUNGEONS].buttons]
			-- Give this grouping its own content instead of leaving the previous profile panel visible.
			local area = seasonCategory:CreateArea(L.TabCategory_CURRENT_SEASON)
			seasonProfileText = area:CreateText("", nil, true)
			---@diagnostic disable-next-line: inject-field
			seasonCategory.frame.isLoaded = true
		end
		local hasAnyMod = false
		local categoryNames, seenCategories = {}, {}
		for _, challengeMap in ipairs(C_ChallengeMode.GetMapTable()) do
			local challengeMode = challengeModeIds[challengeMap]
			local id = challengeMode
			--For handling zones like Warfront: Arathi - Alliance
			local mapName = strtrim(GetRealZoneText(id) or tostring(id))
			local splitName = mapName:match("^(.-)%s%-%s")
			if splitName and splitName ~= "" then
				mapName = splitName
			end
			local modId
			for _, addon in ipairs(DBM.AddOns) do
				if addon.modId ~= "DBM-Affixes" and addon.type == "PARTY" then
					for _, mapId in ipairs(addon.mapId) do
						if mapId == id then
							modId = addon.modId
							local categoryName = getAddonCategoryName(addon)
							if not seenCategories[categoryName] then
								seenCategories[categoryName] = true
								tinsert(categoryNames, categoryName)
							end
							break
						end
					end
				end
			end
			if not currentSeasons[mapName] then
				if modId then
					currentSeasons[mapName] = seasonCategory:CreateNewPanel(mapName, "PARTY", false, nil, true, modId, true)
					hasAnyMod = true
				end
			elseif currentSeasons[mapName] then
				hasAnyMod = true
			end
		end
		tsort(categoryNames)
		local profileInfo = L.CurrentSeasonProfileInfo:format(L.OTabDungeons)
		if #categoryNames > 0 then
			profileInfo = profileInfo .. "\n\n" .. L.CurrentSeasonProfileCategories .. "\n" .. table.concat(categoryNames, "\n")
		end
		if seasonProfileText:GetText() ~= profileInfo then
			seasonProfileText:SetText(profileInfo)
			_G["DBM_GUI_OptionsFrame"]:InvalidateSearchCache(seasonCategory.frame)
		end
		seasonCategoryTab.hidden = not hasAnyMod
	end

	function DBM_GUI:UpdateModList()
		if DBM:IsRestricted() and not genericTrashCategory then
			genericTrashCategory = DBM_GUI:CreateNewPanel(L.GenericTrashTitle, "option")
			local area = genericTrashCategory:CreateArea(L.GenericTrashTitle)
			area:CreateText(L.CurrentSeasonCoreProfileInfo:format(L.GenericTrashTitle, L.OTabOptions, L.Panel_Profile), nil, true)
			createGenericTrashPanel(genericTrashCategory, "Dungeon", L.OTabDungeons)
			createGenericTrashPanel(genericTrashCategory, "Raid", L.OTabRaids)
			if DBM:IsRetail() then
				createGenericTrashPanel(genericTrashCategory, "Delve", L.GenericTrashDelveTitle)
			end
		end
		for _, addon in ipairs(DBM.AddOns) do
			local addonLoaded = C_AddOns.IsAddOnLoaded(addon.modId)
			if not addon.panel then
				local customName
				--Auto truncate Raid, Dungeon, Lair, and World boss mods to only display expansion name in list
				if addon.type == "RAID" or addon.type == "PARTY" or addon.type == "WORLDBOSS" or addon.type == "LAIR" then
					customName = getAddonCategoryName(addon)
				end
				-- Create a Panel for "Naxxramas" "Eye of Eternity" ...
				addon.panel = DBM_GUI:CreateNewPanel(addon.name or "Error: No-modId", addon.type, false, customName, true, addon.modId)
				if not addonLoaded then
					local autoLoadFrame = CreateFrame("Frame", nil, addon.panel.frame)
					autoLoadFrame:SetScript("OnShow", function()
						if not addon.attemptedAutoLoad then
							addon.attemptedAutoLoad = true
							DBM:LoadMod(addon, true)
						end
					end)
					local button = addon.panel:CreateButton(L.Button_LoadMod, 200, 30)
					button.addon = addon
					button.headline = addon.panel:CreateText(L.BossModLoad_now, 350, nil, nil, "CENTER")
					button.headline:SetHeight(50)
					button.headline:SetPoint("CENTER", button, "CENTER", 0, 80)

					button:SetScript("OnClick", function(self)
						DBM:LoadMod(self.addon, true)
					end)
					button:SetPoint("CENTER", 0, -20)
					---@diagnostic disable-next-line: inject-field
					addon.panel.loadButton = button
				else
					DBM_GUI:CreateBossModTab(addon, addon.panel)
				end
			end

			if addon.panel and addon.subTabs and addonLoaded then
				if not addon.subPanels then
					addon.subPanels = {}
				end

				for k, v in pairs(addon.subTabs) do
					if not addon.subPanels[k] then
						subTabId = subTabId + 1
						addon.subPanels[k] = currentSeasons[v] or addon.panel:CreateNewPanel("SubTab" .. subTabId, addon.type, false, v, addon.modId)
						DBM_GUI:CreateBossModTab(addon, addon.subPanels[k], k)
					end
				end
			end

			local modList = DBM.ModLists[addon.modId]
			if modList then
				for _, modId in ipairs(modList) do
					---@class DBMMod
					local mod = DBM:GetModByName(modId)
					if mod and (not addon.subTabs or (addon.subPanels and (addon.subPanels[mod.subTab] or mod.subTab == 0))) then
						if addon.subTabs and addon.subPanels[mod.subTab] then
							mod.panel = mod.panel or addon.subPanels[mod.subTab]:CreateNewPanel(mod.id or "Error: DBM.Mods", addon.type, nil, mod.localization.general.name)
						else
							mod.panel = mod.panel or currentSeasons[mod.id] or addon.panel:CreateNewPanel(mod.id or "Error: DBM.Mods", addon.type, nil, mod.localization.general.name)
						end
					end
				end
			end
		end
		local optionsFrame = _G["DBM_GUI_OptionsFrame"]
		if optionsFrame:IsShown() then
			optionsFrame:Hide()
			optionsFrame:Show()
		end
	end
end
