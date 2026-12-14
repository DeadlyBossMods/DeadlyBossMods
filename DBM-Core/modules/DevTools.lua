---@class DBMCoreNamespace
local private = select(2, ...)

local isRetail = private.isRetail

---@class DevToolsModule: DBMModule
local module = private:NewModule("DevToolsModule")

---@class DBM
local DBM = private:GetPrototype("DBM")

local appendToDebugLog, showDebugLog, hideDebugLog
local debugLogFightStartTime

function module:OnModuleLoad()
	self:OnDebugToggle()
end

local mfloor, mmax = math.floor, math.max
local sformat = string.format

do
	local debugLogFrame, debugLogViewport, clearAllButton, clearSegmentButton, binaryFontButton, binaryFontHeader, autoScreenshotCheck
	local bossButton, pullButton, limitButton, levelButton, captureButton, openingButton, legacyBossMenu, legacyPullMenu, legacyLimitMenu, legacyLevelMenu, legacyOpeningMenu
	local appliedBinaryFont, appliedBinaryScale, appliedLogFilterLevel
	local debugLogLineFrames = {
		human = {},
		binary = {},
	}
	local categories, categoryOrder, segmentOrder = {}, {}, {}
	local currentSegment, selectedSegment, activeSegment
	local nextSegmentID = 0
	local lineHeight = 14
	local bottomSafetyLines = 1
	local debugLogTopVisibleLine = 1
	local pageNextIndex
	local ensureLineFrame, updateDebugLogFont, updateSelection
	local captureLog, captureIndices, captureLineCount, screenshotFrame
	local captureActive, screenshotPending, capturePageSize, captureAuto
	local previousScreenshotFormat, previousScreenshotQuality, captureScreenshotQuality
	local cancelCapture, takeCaptureScreenshot, captureTimeout, startCapture
	local binaryFont = "Interface\\AddOns\\DBM-Core\\fonts\\DBMBinary.ttf"
	local binaryFontObject

	local function openingLabel(mode)
		if mode == "pull" then return DBM_CORE_L.DEBUG_LOG_OPEN_PULL end
		if mode == "any" then return DBM_CORE_L.DEBUG_LOG_OPEN_ANY end
		return DBM_CORE_L.DEBUG_LOG_OPEN_AUTO
	end

	local function getSelectedIndices()
		return selectedSegment and selectedSegment.indices[DBM.Options.LogFilterLevel2]
	end

	local function getVisibleLineCount()
		if not debugLogViewport then return 1 end
		-- Only count fully visible rows and reserve one blank row at the bottom so
		-- sequential screenshots cannot lose their final line to clipping or cropping.
		return mmax(1, mfloor(debugLogViewport:GetHeight() / lineHeight) - bottomSafetyLines)
	end

	local function getMaxTopVisibleLine()
		if captureLog then return mmax(1, captureLineCount) end
		local indices = getSelectedIndices()
		local count = indices and #indices or 0
		return mmax(1, count)
	end

	local function getBottomTopVisibleLine()
		return mmax(1, getMaxTopVisibleLine() - getVisibleLineCount() + 1)
	end

	local function clampTopVisibleLine()
		if debugLogTopVisibleLine < 1 then
			debugLogTopVisibleLine = 1
		end
		local maxTop = getMaxTopVisibleLine()
		if debugLogTopVisibleLine > maxTop then
			debugLogTopVisibleLine = maxTop
		end
	end

	local function updateVisibleLines()
		if not debugLogViewport or not debugLogFrame:IsShown() then return end
		local lineFrames = DBM.Options.DebugLogBinaryFont and debugLogLineFrames.binary or debugLogLineFrames.human
		local visibleLineCount = getVisibleLineCount()
		local pageLineCount = pageNextIndex and math.min(visibleLineCount, pageNextIndex - debugLogTopVisibleLine) or visibleLineCount
		local lines = captureLog or selectedSegment and selectedSegment.lines
		local indices = captureIndices or getSelectedIndices()
		local count = captureLog and captureLineCount or indices and #indices or 0
		for i = 1, visibleLineCount do
			local line = ensureLineFrame(i)
			if not line then
				updateDebugLogFont()
				return
			end
			local index = debugLogTopVisibleLine + i - 1
			if i <= pageLineCount and index <= count then
				if DBM.Options.DebugLogBinaryFont then
					line:SetText(sformat("~DBM1~%s~END~", lines[indices[index]]))
				else
					line:SetText(lines[indices[index]])
				end
				line:Show()
			else
				line:SetText("")
				line:Hide()
			end
		end
		if #lineFrames > visibleLineCount then
			for i = visibleLineCount + 1, #lineFrames do
				lineFrames[i]:SetText("")
				lineFrames[i]:Hide()
			end
		end
		if binaryFontHeader and DBM.Options.DebugLogBinaryFont then
			local rows = math.min(pageLineCount, mmax(0, count - debugLogTopVisibleLine + 1))
			binaryFontHeader:SetText(sformat("~DBM1~#DBMP1:%d~END~", rows))
		end
	end

	local function refreshDebugLog(scrollToBottom)
		if not debugLogViewport or not debugLogFrame:IsShown() then return end
		if appliedBinaryFont ~= DBM.Options.DebugLogBinaryFont or (DBM.Options.DebugLogBinaryFont and appliedBinaryScale ~= debugLogFrame:GetEffectiveScale()) then
			updateDebugLogFont()
		end
		if scrollToBottom then
			pageNextIndex = nil
			debugLogTopVisibleLine = getBottomTopVisibleLine()
		end
		clampTopVisibleLine()
		updateVisibleLines()
	end

	local function scrollDebugLogByLines(lineDelta)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		pageNextIndex = nil
		debugLogTopVisibleLine = math.min(mmax(getBottomTopVisibleLine(), debugLogTopVisibleLine), debugLogTopVisibleLine + lineDelta)
		refreshDebugLog(false)
	end

	local function scrollDebugLogByPage(pageDelta)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		local pageSize = getVisibleLineCount()
		if pageDelta > 0 then
			local nextIndex = pageNextIndex or debugLogTopVisibleLine + pageSize
			if nextIndex <= getMaxTopVisibleLine() then
				debugLogTopVisibleLine, pageNextIndex = nextIndex, nil
			end
		elseif debugLogTopVisibleLine > 1 then
			local previousIndex = debugLogTopVisibleLine - pageSize
			-- A partial first page must end where the next page begins.
			pageNextIndex = previousIndex < 1 and debugLogTopVisibleLine or nil
			debugLogTopVisibleLine = mmax(1, previousIndex)
		end
		refreshDebugLog(false)
	end

	ensureLineFrame = function(index)
		local binary = DBM.Options.DebugLogBinaryFont
		local lineFrames = binary and debugLogLineFrames.binary or debugLogLineFrames.human
		if lineFrames[index] then return lineFrames[index] end
		local line = debugLogViewport:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		line:SetJustifyH("LEFT")
		line:SetJustifyV("TOP")
		line:SetWordWrap(false)
		line:SetMaxLines(1)
		if binary then
			line:SetFontObject(binaryFontObject)
			if not line:SetFont(binaryFontObject:GetFont()) then
				line:Hide()
				DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_FONT_ERROR)
				DBM.Options.DebugLogBinaryFont = false
				return nil
			end
		else
			line:SetFontObject(GameFontHighlightSmall)
			line:SetFont(GameFontHighlightSmall:GetFont())
		end
		line:SetPoint("TOPLEFT", debugLogViewport, "TOPLEFT", 0, -((index - 1) * lineHeight))
		line:SetPoint("RIGHT", debugLogViewport, "RIGHT", 0, 0)
		lineFrames[index] = line
		return line
	end

	updateDebugLogFont = function()
		if not debugLogFrame then return end
		local wasAtBottom = debugLogTopVisibleLine >= getBottomTopVisibleLine()
		pageNextIndex = nil
		local binary = DBM.Options.DebugLogBinaryFont
		local scale = binary and debugLogFrame:GetEffectiveScale() or 1
		lineHeight = binary and math.ceil(14 / scale) or 14
		if binary then
			if not binaryFontObject then
				binaryFontObject = CreateFont("DBMDebugLogBinaryFont")
			end
			binaryFontObject:SetFont(binaryFont, 12 / scale, "")
		end
		local inactiveLineFrames = binary and debugLogLineFrames.human or debugLogLineFrames.binary
		for i = 1, #inactiveLineFrames do
			inactiveLineFrames[i]:Hide()
		end
		if binaryFontHeader then
			if binary then
				binaryFontHeader:Show()
			else
				binaryFontHeader:Hide()
			end
		end
		ensureLineFrame(1)
		if binary and not debugLogLineFrames.binary[1] then
			updateDebugLogFont()
			return
		end
		local activeLineFrames = binary and debugLogLineFrames.binary or debugLogLineFrames.human
		for i = 1, #activeLineFrames do
			activeLineFrames[i]:SetPoint("TOPLEFT", debugLogViewport, "TOPLEFT", 0, -((i - 1) * lineHeight))
		end
		if binary then
			if not binaryFontHeader then
				binaryFontHeader = debugLogFrame:CreateFontString(nil, "ARTWORK")
				binaryFontHeader:SetPoint("TOPLEFT", debugLogFrame, "TOPLEFT", 12, -68)
				binaryFontHeader:SetTextColor(1, 1, 1)
				binaryFontHeader:SetFontObject(binaryFontObject)
				if not binaryFontHeader:SetFont(binaryFontObject:GetFont()) then
					binaryFontHeader:Hide()
					DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_FONT_ERROR)
					DBM.Options.DebugLogBinaryFont = false
					updateDebugLogFont()
					return
				end
			end
			binaryFontHeader:Show()
		elseif binaryFontHeader then
			binaryFontHeader:Hide()
		end
		appliedBinaryFont = binary
		appliedBinaryScale = scale
		debugLogViewport:SetPoint("TOPLEFT", debugLogFrame, "TOPLEFT", 12, binary and -68 - math.ceil(16 / scale) or -68)
		binaryFontButton:SetText(binary and DBM_CORE_L.DEBUG_LOG_TEXT or DBM_CORE_L.DEBUG_LOG_BINARY)
		refreshDebugLog(wasAtBottom)
	end

	updateSelection = function()
		if not bossButton or not debugLogFrame:IsShown() then return end
		local category = selectedSegment and selectedSegment.category
		bossButton:SetText(category and category.name or DBM_CORE_L.DEBUG_LOG_GENERAL)
		pullButton:SetText(selectedSegment and selectedSegment.label or DBM_CORE_L.DEBUG_LOG_SEGMENT:format(1))
		if limitButton then
			local limit = DBM.Options.DebugLogMaxSegments
			limitButton:SetText(limit == 0 and DBM_CORE_L.DEBUG_LOG_LIMIT_UNLIMITED or DBM_CORE_L.DEBUG_LOG_LIMIT_COUNT:format(limit))
		end
		if levelButton then levelButton:SetText(DBM_CORE_L.DEBUG_LOG_LEVEL:format(DBM.Options.LogFilterLevel2)) end
		if openingButton then openingButton:SetText(openingLabel(DBM.Options.DebugLogOpenMode)) end
		if captureButton then
			local indices = getSelectedIndices()
			captureButton:SetEnabled(indices and #indices > 0 or false)
		end
		if clearSegmentButton then
			clearSegmentButton:SetText(selectedSegment and selectedSegment.encounterID and DBM_CORE_L.DEBUG_LOG_CLEAR_PULL or DBM_CORE_L.DEBUG_LOG_CLEAR_SEGMENT)
			clearSegmentButton:SetEnabled(selectedSegment ~= nil)
		end
	end

	local function selectSegment(segment)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		selectedSegment = segment
		debugLogTopVisibleLine = 1
		pageNextIndex = nil
		updateSelection()
		refreshDebugLog(false)
	end

	local function selectCategory(key)
		local category = categories[key]
		if category then selectSegment(category.segments[#category.segments]) end
	end

	local function selectSegmentID(id)
		for _, segment in ipairs(segmentOrder) do
			if segment.id == id then
				selectSegment(segment)
				return
			end
		end
	end

	local function removeSegment(segment)
		local category = segment.category
		for i, entry in ipairs(segmentOrder) do
			if entry == segment then
				table.remove(segmentOrder, i)
				break
			end
		end
		for i, entry in ipairs(category.segments) do
			if entry == segment then
				table.remove(category.segments, i)
				if selectedSegment == segment then
					selectedSegment = category.segments[math.min(i, #category.segments)]
				end
				break
			end
		end
		if currentSegment == segment then currentSegment = nil end
		if #category.segments == 0 then
			categories[category.key] = nil
			for i, entry in ipairs(categoryOrder) do
				if entry == category then
					table.remove(categoryOrder, i)
					break
				end
			end
		end
		if not selectedSegment then selectedSegment = currentSegment or segmentOrder[#segmentOrder] end
	end

	local function pruneSegments()
		local limit = DBM.Options.DebugLogMaxSegments
		if limit == 0 then return end
		local removed = false
		local i = 1
		while #segmentOrder > limit and i <= #segmentOrder do
			local segment = segmentOrder[i]
			if segment == currentSegment or segment == activeSegment or segment.lines == captureLog then
				i = i + 1
			else
				if selectedSegment == segment then
					debugLogTopVisibleLine, pageNextIndex = 1, nil
				end
				removeSegment(segment)
				removed = true
			end
		end
		if removed then
			updateSelection()
			refreshDebugLog(false)
		end
	end

	local function newSegment(key, name, difficulty, startTime)
		local category = categories[key]
		if not category then
			category = {key = key, name = name, segments = {}, nextNumber = 0}
			categories[key] = category
			categoryOrder[#categoryOrder + 1] = category
		end
		local number = category.nextNumber + 1
		category.nextNumber = number
		local label = difficulty and DBM_CORE_L.DEBUG_LOG_PULL:format(number, difficulty) or DBM_CORE_L.DEBUG_LOG_SEGMENT:format(number)
		nextSegmentID = nextSegmentID + 1
		local segment = {id = nextSegmentID, category = category, label = label, lines = {}, indices = {{}, {}, {}}, encounterID = difficulty and key, difficulty = difficulty, startTime = startTime}
		category.segments[#category.segments + 1] = segment
		segmentOrder[#segmentOrder + 1] = segment
		if not captureActive and (not selectedSegment or selectedSegment == currentSegment) then
			selectedSegment = segment
			debugLogTopVisibleLine = 1
			pageNextIndex = nil
			updateSelection()
		end
		currentSegment = segment
		pruneSegments()
		return segment
	end

	local function openLevelMenu(owner)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		local function selectLevel(level)
			DBM.Options.LogFilterLevel2 = level
			module:OnLogFilterLevelChanged()
		end
		if private.isWrath or private.isBCC then
			local dropdown = LibStub:GetLibrary("LibDropDownMenu")
			if not legacyLevelMenu then
				legacyLevelMenu = dropdown.Create_DropDownMenu("DBMDebugLogLevelMenu", owner)
			end
			dropdown.UIDropDownMenu_Initialize(legacyLevelMenu, function(_, menuLevel)
				for level = 1, 3 do
					dropdown.UIDropDownMenu_AddButton({text = DBM_CORE_L.DEBUG_LOG_LEVEL:format(level), notCheckable = true, func = function() selectLevel(level) end}, menuLevel)
				end
			end, nil, 1)
			dropdown.ToggleDropDownMenu(1, nil, legacyLevelMenu, "cursor", 0, 0)
		else
			MenuUtil.CreateContextMenu(owner, function(_, root)
				for level = 1, 3 do
					root:CreateButton(DBM_CORE_L.DEBUG_LOG_LEVEL:format(level), function() selectLevel(level) end)
				end
			end)
		end
	end

	local function openOpeningMenu(owner)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		local modes = {"auto", "pull", "any"}
		local function selectMode(mode)
			DBM.Options.DebugLogOpenMode = mode
			updateSelection()
		end
		if private.isWrath or private.isBCC then
			local dropdown = LibStub:GetLibrary("LibDropDownMenu")
			if not legacyOpeningMenu then
				legacyOpeningMenu = dropdown.Create_DropDownMenu("DBMDebugLogOpeningMenu", owner)
			end
			dropdown.UIDropDownMenu_Initialize(legacyOpeningMenu, function(_, level)
				for _, mode in ipairs(modes) do
					dropdown.UIDropDownMenu_AddButton({text = openingLabel(mode), notCheckable = true, func = function() selectMode(mode) end}, level)
				end
			end, nil, 1)
			dropdown.ToggleDropDownMenu(1, nil, legacyOpeningMenu, "cursor", 0, 0)
		else
			MenuUtil.CreateContextMenu(owner, function(_, root)
				for _, mode in ipairs(modes) do
					root:CreateButton(openingLabel(mode), function() selectMode(mode) end)
				end
			end)
		end
	end

	local function openSelectionMenu(owner, isBoss)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		local function populate(_, root)
			root:SetScrollMode(400)
			if isBoss then
				for _, category in ipairs(categoryOrder) do
					local key = category.key
					root:CreateButton(category.name, function() selectCategory(key) end)
				end
			elseif selectedSegment then
				for _, segment in ipairs(selectedSegment.category.segments) do
					local id = segment.id
					root:CreateButton(segment.label, function() selectSegmentID(id) end)
				end
			end
		end
		if private.isWrath or private.isBCC then
			local dropdown = LibStub:GetLibrary("LibDropDownMenu")
			if isBoss and not legacyBossMenu then
				legacyBossMenu = dropdown.Create_DropDownMenu("DBMDebugLogBossMenu", owner)
			elseif not isBoss and not legacyPullMenu then
				legacyPullMenu = dropdown.Create_DropDownMenu("DBMDebugLogPullMenu", owner)
			end
			local menu = isBoss and legacyBossMenu or legacyPullMenu
			dropdown.UIDropDownMenu_Initialize(menu, function(_, level, range)
				local items = isBoss and categoryOrder or selectedSegment and selectedSegment.category.segments
				if not items then return end
				local first, last = 1, #items
				if range then first, last = range[1], range[2] end
				if last - first + 1 > 20 then
					local step = 20
					while math.ceil((last - first + 1) / step) > 20 do step = step * 20 end
					for startIndex = first, last, step do
						local endIndex = math.min(startIndex + step - 1, last)
						dropdown.UIDropDownMenu_AddButton({text = sformat("%d - %d", startIndex, endIndex), notCheckable = true, hasArrow = true, menuList = {startIndex, endIndex}}, level)
					end
				else
					for i = first, last do
						local item = items[i]
						local text = isBoss and item.name or item.label
						local id = isBoss and item.key or item.id
						dropdown.UIDropDownMenu_AddButton({text = text, notCheckable = true, func = function()
							if isBoss then selectCategory(id) else selectSegmentID(id) end
						end}, level)
					end
				end
			end, nil, 1)
			dropdown.ToggleDropDownMenu(1, nil, menu, "cursor", 0, 0)
		else
			MenuUtil.CreateContextMenu(owner, populate)
		end
	end

	local function openLimitMenu(owner)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		local function selectLimit(limit)
			DBM.Options.DebugLogMaxSegments = limit
			pruneSegments()
			updateSelection()
		end
		local limits = {5, 10, 20, 0}
		local function label(limit)
			return limit == 0 and DBM_CORE_L.DEBUG_LOG_LIMIT_UNLIMITED or DBM_CORE_L.DEBUG_LOG_LIMIT_COUNT:format(limit)
		end
		if private.isWrath or private.isBCC then
			local dropdown = LibStub:GetLibrary("LibDropDownMenu")
			if not legacyLimitMenu then
				legacyLimitMenu = dropdown.Create_DropDownMenu("DBMDebugLogLimitMenu", owner)
			end
			dropdown.UIDropDownMenu_Initialize(legacyLimitMenu, function(_, level)
				for _, limit in ipairs(limits) do
					dropdown.UIDropDownMenu_AddButton({text = label(limit), notCheckable = true, func = function() selectLimit(limit) end}, level)
				end
			end, nil, 1)
			dropdown.ToggleDropDownMenu(1, nil, legacyLimitMenu, "cursor", 0, 0)
		else
			MenuUtil.CreateContextMenu(owner, function(_, root)
				for _, limit in ipairs(limits) do
					root:CreateButton(label(limit), function() selectLimit(limit) end)
				end
			end)
		end
	end

	local function clearAllLines(preserveActive)
		local activeID = preserveActive and activeSegment and activeSegment.encounterID
		local activeName = preserveActive and activeSegment and activeSegment.category.name
		local activeDifficulty = preserveActive and activeSegment and activeSegment.difficulty
		local activeStartTime = preserveActive and activeSegment and activeSegment.startTime
		categories, categoryOrder, segmentOrder = {}, {}, {}
		currentSegment, selectedSegment, activeSegment = nil, nil, nil
		if activeID then activeSegment = newSegment(activeID, activeName, activeDifficulty, activeStartTime) end
		debugLogTopVisibleLine = 1
		pageNextIndex = nil
		updateSelection()
		for i = 1, #debugLogLineFrames.human do
			debugLogLineFrames.human[i]:SetText("")
			debugLogLineFrames.human[i]:Hide()
		end
		for i = 1, #debugLogLineFrames.binary do
			debugLogLineFrames.binary[i]:SetText("")
			debugLogLineFrames.binary[i]:Hide()
		end
		if binaryFontHeader then binaryFontHeader:SetText("") end
	end

	local function clearSelectedSegment()
		local segment = selectedSegment
		if segment == activeSegment or (segment == currentSegment and not segment.encounterID) then
			segment.lines = {}
			segment.indices = {{}, {}, {}}
		else
			removeSegment(segment)
		end
		debugLogTopVisibleLine, pageNextIndex = 1, nil
		updateSelection()
		refreshDebugLog(false)
	end

	local function createDebugLogFrame()
		---@class DBMDebugLogFrame: Frame, BackdropTemplate
		debugLogFrame = CreateFrame("Frame", "DBMDebugLogFrame", UIParent, "BackdropTemplate")
		debugLogFrame:Hide()
		debugLogFrame:SetFrameStrata("DIALOG")
		debugLogFrame.backdropInfo = {
			bgFile		= "Interface\\BUTTONS\\WHITE8X8",
			tile		= true,
			tileSize	= 16
		}
		debugLogFrame:ApplyBackdrop()
		debugLogFrame:SetPoint("CENTER")
		debugLogFrame:SetSize(1200, 808)
		debugLogFrame:SetBackdropColor(0, 0, 0, 1)
		debugLogFrame:SetClampedToScreen(false)
		debugLogFrame:SetMovable(true)
		debugLogFrame:SetToplevel(true)
		debugLogFrame:EnableMouse(true)
		debugLogFrame:RegisterForDrag("LeftButton")
		debugLogFrame:SetScript("OnDragStart", function(self)
			if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
			self:StartMoving()
		end)
		debugLogFrame:SetScript("OnDragStop", function(self)
			self:StopMovingOrSizing()
		end)

		local title = debugLogFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
		title:SetPoint("TOP", debugLogFrame, "TOP", 0, -12)
		title:SetText("DBM Debug Log")

		local closeButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelCloseButton")
		closeButton:SetPoint("TOPRIGHT", debugLogFrame, "TOPRIGHT", -5, -5)
		closeButton:SetScript("OnClick", function()
			hideDebugLog()
		end)

		bossButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		bossButton:SetPoint("TOPLEFT", debugLogFrame, "TOPLEFT", 12, -38)
		bossButton:SetSize(250, 22)
		bossButton:SetScript("OnClick", function(self) openSelectionMenu(self, true) end)
		pullButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		pullButton:SetPoint("LEFT", bossButton, "RIGHT", 8, 0)
		pullButton:SetSize(250, 22)
		pullButton:SetScript("OnClick", function(self) openSelectionMenu(self, false) end)
		limitButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		limitButton:SetPoint("LEFT", pullButton, "RIGHT", 8, 0)
		limitButton:SetSize(260, 22)
		limitButton:SetScript("OnClick", openLimitMenu)
		levelButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		levelButton:SetPoint("LEFT", limitButton, "RIGHT", 8, 0)
		levelButton:SetSize(200, 22)
		levelButton:SetScript("OnClick", openLevelMenu)
		updateSelection()

		clearAllButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		clearAllButton:SetPoint("BOTTOMRIGHT", debugLogFrame, "BOTTOMRIGHT", -12, 12)
		clearAllButton:SetSize(120, 22)
		clearAllButton:SetText(DBM_CORE_L.DEBUG_LOG_CLEAR_ALL)
		clearAllButton:SetScript("OnClick", function()
			if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
			clearAllLines(true)
			refreshDebugLog()
		end)

		clearSegmentButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		clearSegmentButton:SetPoint("RIGHT", clearAllButton, "LEFT", -8, 0)
		clearSegmentButton:SetSize(150, 22)
		clearSegmentButton:SetScript("OnClick", function()
			if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
			if selectedSegment then clearSelectedSegment() end
		end)

		binaryFontButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		binaryFontButton:SetPoint("BOTTOMLEFT", debugLogFrame, "BOTTOMLEFT", 12, 12)
		binaryFontButton:SetSize(200, 22)
		binaryFontButton:SetScript("OnClick", function()
			if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
			DBM.Options.DebugLogBinaryFont = not DBM.Options.DebugLogBinaryFont
			updateDebugLogFont()
		end)

		autoScreenshotCheck = CreateFrame("CheckButton", nil, debugLogFrame, "OptionsBaseCheckButtonTemplate")
		autoScreenshotCheck:SetPoint("LEFT", binaryFontButton, "RIGHT", 8, 0)
		autoScreenshotCheck:SetSize(24, 24)
		autoScreenshotCheck:SetChecked(DBM.Options.DebugLogAutoScreenshot)
		local autoScreenshotLabel = autoScreenshotCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		autoScreenshotLabel:SetPoint("LEFT", autoScreenshotCheck, "RIGHT", 2, 0)
		autoScreenshotLabel:SetText(DBM_CORE_L.DEBUG_LOG_AUTO_CAPTURE)
		autoScreenshotCheck:SetScript("OnClick", function(self)
			DBM.Options.DebugLogAutoScreenshot = self:GetChecked() and true or false
			if not DBM.Options.DebugLogAutoScreenshot then
				if captureActive and captureAuto then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
			end
		end)

		captureButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		captureButton:SetPoint("RIGHT", clearSegmentButton, "LEFT", -8, 0)
		captureButton:SetSize(120, 22)
		captureButton:SetText(DBM_CORE_L.DEBUG_LOG_CAPTURE)
		captureButton:SetScript("OnClick", function()
			if selectedSegment and #selectedSegment.lines > 0 then startCapture(selectedSegment, false) end
		end)

		openingButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		openingButton:SetPoint("RIGHT", captureButton, "LEFT", -8, 0)
		openingButton:SetSize(200, 22)
		openingButton:SetScript("OnClick", openOpeningMenu)

		debugLogViewport = CreateFrame("Frame", nil, debugLogFrame)
		debugLogViewport:SetPoint("TOPLEFT", debugLogFrame, "TOPLEFT", 12, -68)
		debugLogViewport:SetPoint("BOTTOMRIGHT", debugLogFrame, "BOTTOMRIGHT", -52, 42)
		debugLogViewport:SetClipsChildren(true)
		debugLogViewport:EnableMouseWheel(true)
		debugLogViewport:SetScript("OnMouseWheel", function(_, delta)
			if delta > 0 then
				scrollDebugLogByLines(-3)
			else
				scrollDebugLogByLines(3)
			end
		end)
		debugLogViewport:SetScript("OnSizeChanged", function()
			if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
			pageNextIndex = nil
			refreshDebugLog(false)
		end)

		local scrollUpButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		scrollUpButton:SetPoint("TOPRIGHT", debugLogFrame, "TOPRIGHT", -12, -70)
		scrollUpButton:SetSize(28, 20)
		scrollUpButton:SetText("^")
		scrollUpButton:SetScript("OnClick", function()
			scrollDebugLogByLines(-1)
		end)

		local scrollDownButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		scrollDownButton:SetPoint("TOPRIGHT", scrollUpButton, "BOTTOMRIGHT", 0, -4)
		scrollDownButton:SetSize(28, 20)
		scrollDownButton:SetText("v")
		scrollDownButton:SetScript("OnClick", function()
			scrollDebugLogByLines(1)
		end)

		local pageUpButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		pageUpButton:SetPoint("TOPRIGHT", scrollDownButton, "BOTTOMRIGHT", 0, -8)
		pageUpButton:SetSize(28, 20)
		pageUpButton:SetText("^^")
		pageUpButton:SetScript("OnClick", function()
			scrollDebugLogByPage(-1)
		end)

		local pageDownButton = CreateFrame("Button", nil, debugLogFrame, "UIPanelButtonTemplate")
		pageDownButton:SetPoint("TOPRIGHT", pageUpButton, "BOTTOMRIGHT", 0, -4)
		pageDownButton:SetSize(28, 20)
		pageDownButton:SetText("vv")
		pageDownButton:SetScript("OnClick", function()
			scrollDebugLogByPage(1)
		end)

		updateDebugLogFont()
		refreshDebugLog(true)
	end

	--Debug Mode
	local function getFightTime()
		if not debugLogFightStartTime then return nil end
		return mfloor((GetTime() - debugLogFightStartTime) * 100 + 0.5) / 100
	end

	cancelCapture = function(message)
		if not captureActive then return end
		captureActive, screenshotPending = false, false
		DBM:Unschedule(takeCaptureScreenshot)
		DBM:Unschedule(captureTimeout)
		screenshotFrame:UnregisterEvent("SCREENSHOT_SUCCEEDED")
		screenshotFrame:UnregisterEvent("SCREENSHOT_FAILED")
		screenshotFrame:UnregisterEvent("PLAYER_LOGOUT")
		if previousScreenshotQuality then
			local currentQuality = GetCVar("screenshotQuality")
			if not currentQuality or not captureScreenshotQuality then
				DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_CAPTURE_QUALITY_RESTORE_ERROR)
			elseif currentQuality == captureScreenshotQuality and currentQuality ~= previousScreenshotQuality then
				SetCVar("screenshotQuality", previousScreenshotQuality)
				if GetCVar("screenshotQuality") ~= previousScreenshotQuality then
					DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_CAPTURE_QUALITY_RESTORE_ERROR)
				end
			end
			previousScreenshotQuality, captureScreenshotQuality = nil, nil
		end
		if previousScreenshotFormat then
			local currentFormat = GetCVar("screenshotFormat")
			if not currentFormat then
				DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_CAPTURE_RESTORE_ERROR)
			elseif currentFormat == "png" and previousScreenshotFormat ~= "png" then
				SetCVar("screenshotFormat", previousScreenshotFormat)
				if GetCVar("screenshotFormat") ~= previousScreenshotFormat then
					DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_CAPTURE_RESTORE_ERROR)
				end
			end
			previousScreenshotFormat = nil
		end
		captureLog, captureIndices, captureLineCount, captureAuto = nil, nil, nil, nil
		if message then DBM:AddMsg(message) end
		pruneSegments()
		refreshDebugLog(false)
	end

	captureTimeout = function()
		cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_FAILED)
	end

	takeCaptureScreenshot = function()
		if not captureActive then return end
		if getVisibleLineCount() ~= capturePageSize then
			cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED)
			return
		end
		if GetCVar("screenshotFormat") ~= "png" then
			cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_FORMAT_ERROR)
			return
		end
		debugLogFrame:Raise()
		screenshotPending = true
		screenshotFrame:RegisterEvent("SCREENSHOT_SUCCEEDED")
		screenshotFrame:RegisterEvent("SCREENSHOT_FAILED")
		DBM:Schedule(15, captureTimeout)
		Screenshot()
	end

	local function onScreenshotEvent(_, event)
		if event == "PLAYER_LOGOUT" then
			cancelCapture()
			return
		end
		if not captureActive or not screenshotPending then return end
		screenshotPending = false
		DBM:Unschedule(captureTimeout)
		screenshotFrame:UnregisterEvent("SCREENSHOT_SUCCEEDED")
		screenshotFrame:UnregisterEvent("SCREENSHOT_FAILED")
		if event == "SCREENSHOT_FAILED" then
			cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_FAILED)
		elseif debugLogTopVisibleLine + capturePageSize - 1 >= captureLineCount then
			local auto = captureAuto
			cancelCapture()
			if auto then hideDebugLog() end
		else
			debugLogTopVisibleLine = debugLogTopVisibleLine + capturePageSize
			refreshDebugLog(false)
			debugLogFrame:Raise()
			DBM:Schedule(0.2, takeCaptureScreenshot)
		end
	end

	startCapture = function(segment, automatic)
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		local indices = segment.indices[DBM.Options.LogFilterLevel2]
		if #indices == 0 then return end
		selectedSegment = segment
		showDebugLog()
		debugLogFrame:Raise()
		debugLogTopVisibleLine = 1
		pageNextIndex = nil
		captureLog, captureIndices, captureLineCount, captureAuto = segment.lines, indices, #indices, automatic
		updateSelection()
		refreshDebugLog(false)
		if not screenshotFrame then
			screenshotFrame = CreateFrame("Frame")
			screenshotFrame:SetScript("OnEvent", onScreenshotEvent)
		end
		capturePageSize = getVisibleLineCount()
		captureActive = true
		screenshotFrame:RegisterEvent("PLAYER_LOGOUT")
		previousScreenshotFormat = GetCVar("screenshotFormat")
		if not previousScreenshotFormat then
			cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_FORMAT_ERROR)
			return
		end
		if previousScreenshotFormat ~= "png" then
			SetCVar("screenshotFormat", "png")
		end
		if GetCVar("screenshotFormat") ~= "png" then
			cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_FORMAT_ERROR)
			return
		end
		previousScreenshotQuality = GetCVar("screenshotQuality")
		if previousScreenshotQuality then
			if tonumber(previousScreenshotQuality) ~= 10 then
				SetCVar("screenshotQuality", "10")
			end
			captureScreenshotQuality = GetCVar("screenshotQuality")
		end
		if not captureScreenshotQuality or tonumber(captureScreenshotQuality) ~= 10 then
			DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_CAPTURE_QUALITY_ERROR)
		end
		DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_CAPTURE_MOVE_CURSOR, nil, true)
		DBM:Schedule(automatic and 4 or 2, takeCaptureScreenshot)
	end

	function private:StartDebugLogFight(encounterID, name, difficulty)
		if captureActive then
			cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED)
			hideDebugLog()
		end
		debugLogFightStartTime = GetTime()
		if DBM.Options and DBM.Options.DebugMode then
			activeSegment = newSegment(encounterID, name, difficulty, debugLogFightStartTime)
			refreshDebugLog(false)
		end
	end

	function private:EndDebugLogFight(encounterID)
		debugLogFightStartTime = nil
		if not activeSegment or activeSegment.encounterID ~= encounterID then return end
		local finished = activeSegment
		activeSegment = nil
		finished.endTime = GetTime()
		local duration = mfloor(finished.endTime - finished.startTime)
		finished.label = finished.label .. sformat(" - %d:%02d", mfloor(duration / 60), duration % 60)
		updateSelection()
		if DBM.Options.DebugMode and DBM.Options.DebugLogAutoScreenshot and #finished.lines > 0 then
			startCapture(finished, true)
		end
	end

	function appendToDebugLog(text, logLevel)
		if not currentSegment or (currentSegment.encounterID and not activeSegment) then
			newSegment("general", DBM_CORE_L.DEBUG_LOG_GENERAL)
		end
		local wasAtBottom = debugLogTopVisibleLine >= getBottomTopVisibleLine()
		local time = getFightTime()
		if time then
			text = sformat("%.2f: %s", time, text)
		end
		local lines = currentSegment.lines
		lines[#lines + 1] = text
		for level = logLevel or 1, 3 do
			local indices = currentSegment.indices[level]
			indices[#indices + 1] = #lines
		end
		if debugLogFrame and debugLogFrame:IsShown() and selectedSegment == currentSegment and not captureLog and (logLevel or 1) <= DBM.Options.LogFilterLevel2 then
			if #getSelectedIndices() == 1 then updateSelection() end
			refreshDebugLog(wasAtBottom)
		end
	end

	function showDebugLog()
		if not DBM.Options or not DBM.Options.DebugMode then return end
		if not debugLogFrame then
			createDebugLogFrame()
		end
		debugLogFrame:Show()
		updateSelection()
		refreshDebugLog(true)
	end

	function hideDebugLog()
		if not debugLogFrame then return end
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		debugLogFrame:Hide()
	end

	function DBM:ToggleDebugLog()
		if DBM.Options and not DBM.Options.DebugMode then return end
		if not debugLogFrame or not debugLogFrame:IsShown() then
			selectedSegment = segmentOrder[#segmentOrder]
			local mode = DBM.Options.DebugLogOpenMode
			if mode ~= "any" then
				for i = #segmentOrder, 1, -1 do
					local segment = segmentOrder[i]
					if segment.encounterID then
						if mode == "pull" or segment == activeSegment or (segment.endTime and GetTime() - segment.endTime <= 60) then
							selectedSegment = segment
						end
						break
					end
				end
			end
			showDebugLog()
		else
			hideDebugLog()
		end
	end

	function module:OnLogFilterLevelChanged()
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		appliedLogFilterLevel = DBM.Options.LogFilterLevel2
		debugLogTopVisibleLine, pageNextIndex = 1, nil
		updateSelection()
		refreshDebugLog(false)
	end

	function module:UpdateDebugLogStateFromDebugMode()
		if not DBM.Options then return end
		if captureActive then cancelCapture(DBM_CORE_L.DEBUG_LOG_CAPTURE_INTERRUPTED) end
		if DBM.Options.DebugMode then
			pruneSegments()
			if appliedLogFilterLevel ~= DBM.Options.LogFilterLevel2 then self:OnLogFilterLevelChanged() end
			if debugLogFrame then
				autoScreenshotCheck:SetChecked(DBM.Options.DebugLogAutoScreenshot)
				updateSelection()
				if appliedBinaryFont ~= DBM.Options.DebugLogBinaryFont then
					refreshDebugLog(false)
				end
			end
		else
			clearAllLines(false)
			if debugLogFrame then
				debugLogFrame:Hide()
			end
		end
	end
end

do
	local eventsRegistered = false
	local UnitName, UnitGUID, UnitExists, UnitIsVisible, UnitCanAttack, UnitIsFriend, UnitIsUnit = UnitName, UnitGUID, UnitExists, UnitIsVisible, UnitCanAttack, UnitIsFriend, UnitIsUnit
	local bossUnits = {
		"boss1", "boss2", "boss3", "boss4", "boss5",
		"boss6", "boss7", "boss8", "boss9", "boss10",
		"arena1", "arena2", "arena3", "arena4", "arena5",
	}
	local function isDuplicateTarget(uId)
		return uId == "target" and (UnitIsUnit("target", "boss1") or UnitIsUnit("target", "boss2") or UnitIsUnit("target", "boss3") or UnitIsUnit("target", "boss4") or UnitIsUnit("target", "boss5"))
	end

	local function isDuplicateFocus(uId)
		return C_Secrets.CanCompareUnitTokens(uId, "focus") and not C_Secrets.ShouldUnitComparisonBeSecret(uId, "focus") and UnitIsUnit(uId, "focus")
	end

	local function unitDetails(uId)
		local details = " [Level:"..(UnitLevel(uId) or "?").."] [Classification:"..(UnitClassification(uId) or "?").." CanAttack:"..tostring(UnitCanAttack("player", uId)).." Dead:"..tostring(UnitIsDead(uId)).."]"
		local inCombat = private.getInCombat()
		if #inCombat > 0 then
			if C_RestrictedActions and C_RestrictedActions.IsAddOnRestrictionActive and Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionType.PvPMatch and C_RestrictedActions.IsAddOnRestrictionActive(Enum.AddOnRestrictionType.PvPMatch) then
				return details.." [PowerType:restricted]"
			end
			local powerType, powerToken = UnitPowerType(uId)
			return details.." [PowerType:"..(powerType or "?").."/"..(powerToken or "?").."]"
		end
		return details
	end

	function module:UNIT_TARGETABLE_CHANGED(uId)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		DBM:Debug("|c00D8B4FEUTC|r fired for "..uId..": "..(UnitName(uId) or "?").." [IsFriend:"..tostring(UnitIsFriend("player", uId)).." Exists:"..tostring(UnitExists(uId)).." IsVisible:"..tostring(UnitIsVisible(uId)).."]"..unitDetails(uId), 3, nil, nil, true, true)
	end

	function module:UNIT_FLAGS(uId)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		if private.isForever and uId == "focus" and UnitIsUnit("focus", "target") then return end
		DBM:Debug("|c00D8B4FEUF|r fired for "..uId..": "..(UnitName(uId) or "?").." [IsFriend:"..tostring(UnitIsFriend("player", uId)).." Exists:"..tostring(UnitExists(uId)).." IsVisible:"..tostring(UnitIsVisible(uId)).."]"..unitDetails(uId), 3, nil, nil, true, true)
	end

	function module:UNIT_COMBAT(uId, action, flagText, amount, schoolMask)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		if private.isForever and uId == "focus" and UnitIsUnit("focus", "target") then return end
		DBM:Debug(string.format("|c00D8B4FEUNIT_COMBAT|r fired for %s: %s [Action:%s FlagText:%s Amount:%s SchoolMask:%s]%s", uId, UnitName(uId) or "?", action, flagText, amount, schoolMask, unitDetails(uId)), 3, nil, nil, true, true, 3)
	end

	function module:INSTANCE_ENCOUNTER_ENGAGE_UNIT()
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		local hasBossUnits = false
		for i = 1, #bossUnits do
			local unit = bossUnits[i]
			if UnitExists(unit) then
				hasBossUnits = true
				DBM:Debug("|c00D8B4FEIEEU|r fired for "..unit..": "..(UnitName(unit) or "?").." ("..(UnitGUID(unit) or "?")..") [IsFriend:"..tostring(UnitIsFriend("player", unit)).." Exists:"..tostring(UnitExists(unit)).." IsVisible:"..tostring(UnitIsVisible(unit)).."]"..unitDetails(unit), 3, nil, nil, true, true)
			end
		end
		if not hasBossUnits then
			DBM:Debug("|c00D8B4FEIEEU|r: no boss units found", 3, nil, nil, true, true)
		end
	end

	function module:UNIT_SPELLCAST_START(uId, _, spellId)
		if isDuplicateTarget(uId) then return end
		local spellName = DBM:GetSpellName(spellId) or "?"
		DBM:Debug("|c0069CCF0UNIT_SPELLCAST_START|r fired for "..uId..": "..(UnitName(uId) or "?").."'s "..spellName.." ("..spellId..")"..unitDetails(uId), 4, nil, nil, true, true, 2)
	end
	function module:UNIT_SPELLCAST_STOP(uId, _, spellId)
		if isDuplicateTarget(uId) then return end
		local spellName = DBM:GetSpellName(spellId) or "?"
		DBM:Debug("|c0069CCF0UNIT_SPELLCAST_STOP|r fired for "..uId..": "..(UnitName(uId) or "?").."'s "..spellName.." ("..spellId..")"..unitDetails(uId), 4, nil, nil, true, true, 2)
	end

	function module:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if isDuplicateTarget(uId) then return end
		if private.isForever and uId == "focus" and UnitIsUnit("focus", "target") then return end
		local spellName = DBM:GetSpellName(spellId) or "?"
		DBM:Debug("|c0069CCF0UNIT_SPELLCAST_SUCCEEDED|r fired for "..uId..": "..(UnitName(uId) or "?").."'s "..spellName.." ("..spellId..")"..unitDetails(uId), 4, nil, nil, true, true, 2)
	end

	function module:UNIT_SPELLCAST_CHANNEL_START(uId, _, spellId)
		if isDuplicateTarget(uId) then return end
		local spellName = DBM:GetSpellName(spellId) or "?"
		DBM:Debug("|c0069CCF0UNIT_SPELLCAST_CHANNEL_START|r fired for "..uId..": "..(UnitName(uId) or "?").."'s "..spellName.." ("..spellId..")"..unitDetails(uId), 3, nil, nil, true, true, uId == "target" and 2 or 1)
	end

	function module:UNIT_SPELLCAST_CHANNEL_STOP(uId, _, spellId)
		if isDuplicateTarget(uId) then return end
		local spellName = DBM:GetSpellName(spellId) or "?"
		DBM:Debug("|c0069CCF0UNIT_SPELLCAST_CHANNEL_STOP|r fired for "..uId..": "..(UnitName(uId) or "?").."'s "..spellName.." ("..spellId..")"..unitDetails(uId), 3, nil, nil, true, true, uId == "target" and 2 or 1)
	end

	local function logInterruptibility(event, uId)
		if isDuplicateTarget(uId) then return end
		if private.isForever and uId == "focus" and UnitIsUnit("focus", "target") then return end
		DBM:Debug("|c0069CCF0"..event.."|r fired for "..uId..": "..(UnitName(uId) or "?")..unitDetails(uId), 3, nil, nil, true, true, 2)
	end

	function module:UNIT_SPELLCAST_INTERRUPTIBLE(uId)
		logInterruptibility("UNIT_SPELLCAST_INTERRUPTIBLE", uId)
	end

	function module:UNIT_SPELLCAST_NOT_INTERRUPTIBLE(uId)
		logInterruptibility("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", uId)
	end

	function module:UNIT_FACTION(uId)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		if isDuplicateTarget(uId) then return end
		DBM:Debug("|c00D8B4FEUNIT_FACTION|r fired for "..uId..": "..(UnitName(uId) or "?").." ("..(UnitGUID(uId) or "?")..") [IsFriend:"..tostring(UnitIsFriend("player", uId)).." Exists:"..tostring(UnitExists(uId)).." IsVisible:"..tostring(UnitIsVisible(uId)).."]"..unitDetails(uId), 2, nil, nil, true, true, 2)
	end

	function module:UNIT_MODEL_CHANGED(uId)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		if isDuplicateTarget(uId) then return end
		DBM:Debug("|c00D8B4FEUNIT_MODEL_CHANGED|r fired for "..uId..": "..(UnitName(uId) or "?").." ("..(UnitGUID(uId) or "?")..") [Exists:"..tostring(UnitExists(uId)).." IsVisible:"..tostring(UnitIsVisible(uId)).."]"..unitDetails(uId), 2, nil, nil, true, true, 2)
	end

	function module:UNIT_DISPLAYPOWER(uId)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		if isDuplicateTarget(uId) then return end
		DBM:Debug("|c00D8B4FEUNIT_DISPLAYPOWER|r fired for "..uId..": "..(UnitName(uId) or "?")..unitDetails(uId), 2, nil, nil, true, true, 2)
	end

	local function logPowerBar(event, uId)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		if isDuplicateTarget(uId) then return end
		DBM:Debug("|c00D8B4FE"..event.."|r fired for "..uId..": "..(UnitName(uId) or "?").." ("..(UnitGUID(uId) or "?")..") [BarID:"..UnitPowerBarID(uId).." AltPower:"..UnitPower(uId, 10).."/"..UnitPowerMax(uId, 10).."]", 3, nil, nil, true, true, 2)
	end

	function module:UNIT_POWER_BAR_SHOW(uId)
		logPowerBar("UNIT_POWER_BAR_SHOW", uId)
	end

	function module:UNIT_POWER_BAR_HIDE(uId)
		logPowerBar("UNIT_POWER_BAR_HIDE", uId)
	end

	local nameplateFrame, targetCastFrame, activeNameplates, nameplateCastEvents, nameplateUnitEvents, targetCastEventsRegistered

	local function logObservedCast(event, uId, _, spellId, sentSpellId)
		local isChannelBoundary = event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_CHANNEL_STOP"
		if event == "UNIT_SPELLCAST_INTERRUPTIBLE" or event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" then
			DBM:Debug("|c0069CCF0"..event.."|r fired for "..uId..": "..(UnitName(uId) or "?")..unitDetails(uId), 4, nil, nil, true, true, 2)
		else
			if event == "UNIT_SPELLCAST_SENT" then spellId = sentSpellId end
			local spellName = DBM:GetSpellName(spellId) or "?"
			DBM:Debug("|c0069CCF0"..event.."|r fired for "..uId..": "..(UnitName(uId) or "?").."'s "..spellName.." ("..spellId..")"..unitDetails(uId), isChannelBoundary and 3 or 4, nil, nil, true, true, isChannelBoundary and 1 or 2)
		end
	end

	local function logTargetCast(_, event, uId, ...)
		if UnitLevel(uId) ~= -1 or not UnitCanAttack("player", uId) then return end
		logObservedCast(event, uId, ...)
	end

	local function logNameplateEvent(_, event, uId, ...)
		if not activeNameplates[uId] or UnitLevel(uId) ~= -1 or not UnitCanAttack("player", uId) then return end
		if nameplateUnitEvents[event] then
			if UnitIsUnit(uId, "target") or isDuplicateFocus(uId) then return end
			module[event](module, uId, ...)
			return
		end
		if targetCastEventsRegistered[event] and UnitIsUnit(uId, "target") then return end
		if (event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_SPELLCAST_INTERRUPTIBLE" or event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE") and isDuplicateFocus(uId) then return end
		logObservedCast(event, uId, ...)
	end

	local function logNameplateChange(event, uId)
		local inCombat = private.getInCombat()
		if #inCombat == 0 then return end
		local details = UnitExists(uId) and (": "..(UnitName(uId) or "?")..unitDetails(uId)) or ": unit unavailable"
		DBM:Debug("|c00D8B4FE"..event.."|r fired for "..uId..details, 3, nil, nil, true, true, 3)
	end

	function module:NAME_PLATE_UNIT_ADDED(uId, initializing)
		if not initializing then logNameplateChange("NAME_PLATE_UNIT_ADDED", uId) end
		if not private.isForever then return end
		activeNameplates[uId] = true
	end

	function module:NAME_PLATE_UNIT_REMOVED(uId)
		logNameplateChange("NAME_PLATE_UNIT_REMOVED", uId)
		if activeNameplates then activeNameplates[uId] = nil end
	end

	--Spammy events that core doesn't otherwise need are now dynamically registered/unregistered based on whether or not user is actually debugging
	function module:OnDebugToggle()
		if DBM.Options.DebugMode then
			if eventsRegistered then
				self:UnregisterShortTermEvents()
				if nameplateFrame then
					nameplateFrame:UnregisterAllEvents()
					targetCastFrame:UnregisterAllEvents()
				end
				eventsRegistered = false
			end
			if isRetail then
				self:RegisterShortTermEvents(
					"UNIT_SPELLCAST_START boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_SPELLCAST_STOP boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_SPELLCAST_SUCCEEDED boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_SPELLCAST_CHANNEL_START boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_SPELLCAST_CHANNEL_STOP boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_SPELLCAST_INTERRUPTIBLE boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_SPELLCAST_NOT_INTERRUPTIBLE boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_FACTION boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_MODEL_CHANGED boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_DISPLAYPOWER boss1 boss2 boss3 boss4 boss5 target",
					"UNIT_POWER_BAR_SHOW boss1 boss2 boss3 boss4 boss5 target player",
					"UNIT_POWER_BAR_HIDE boss1 boss2 boss3 boss4 boss5 target player",
					"INSTANCE_ENCOUNTER_ENGAGE_UNIT",
					"NAME_PLATE_UNIT_ADDED",
					"NAME_PLATE_UNIT_REMOVED",
					"UNIT_TARGETABLE_CHANGED",
					"UNIT_FLAGS boss1 boss2 boss3 boss4 boss5",
					"UNIT_COMBAT boss1 boss2 boss3 boss4 boss5"
				)
			else--No Boss unit Ids in classic, register backups
				self:RegisterShortTermEvents(
					"UNIT_SPELLCAST_SUCCEEDED target focus",
					"UNIT_SPELLCAST_INTERRUPTIBLE target focus",
					"UNIT_SPELLCAST_NOT_INTERRUPTIBLE target focus",
					"UNIT_FACTION target focus",
					"UNIT_MODEL_CHANGED target focus",
					"UNIT_DISPLAYPOWER target focus",
					"UNIT_POWER_BAR_SHOW target focus player",
					"UNIT_POWER_BAR_HIDE target focus player",
					"UNIT_TARGETABLE_CHANGED"
				)
				if private.isForever then
					if not nameplateFrame then
						nameplateFrame = CreateFrame("Frame")
						nameplateFrame:SetScript("OnEvent", logNameplateEvent)
						targetCastFrame = CreateFrame("Frame")
						targetCastFrame:SetScript("OnEvent", logTargetCast)
					end
					activeNameplates = {}
					targetCastEventsRegistered = {
						UNIT_SPELLCAST_SUCCEEDED = true,
						UNIT_SPELLCAST_INTERRUPTIBLE = true,
						UNIT_SPELLCAST_NOT_INTERRUPTIBLE = true,
					}
					nameplateCastEvents = nameplateCastEvents or {
						"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_SUCCEEDED",
						"UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE",
						"UNIT_SPELLCAST_DELAYED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET",
						"UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
						"UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP", "UNIT_SPELLCAST_EMPOWER_UPDATE",
						"UNIT_SPELLCAST_RETICLE_CLEAR", "UNIT_SPELLCAST_RETICLE_TARGET", "UNIT_SPELLCAST_SENT",
					}
					for i = 1, #nameplateCastEvents do
						local event = nameplateCastEvents[i]
						if not nameplateFrame:RegisterEvent(event) then
							DBM:Debug("Failed to register "..event.." for nameplates", 1, nil, nil, true, true)
						end
						if not targetCastEventsRegistered[event] then
							if targetCastFrame:RegisterUnitEvent(event, "target") then
								targetCastEventsRegistered[event] = true
							else
								DBM:Debug("Failed to register "..event.." for target", 1, nil, nil, true, true)
							end
						end
					end
					nameplateUnitEvents = nameplateUnitEvents or {
						UNIT_FLAGS = true,
						UNIT_COMBAT = true,
						UNIT_FACTION = true,
						UNIT_MODEL_CHANGED = true,
						UNIT_DISPLAYPOWER = true,
						UNIT_POWER_BAR_SHOW = true,
						UNIT_POWER_BAR_HIDE = true,
					}
					for event in pairs(nameplateUnitEvents) do
						if not nameplateFrame:RegisterEvent(event) then
							DBM:Debug("Failed to register "..event.." for nameplates", 1, nil, nil, true, true)
						end
					end
					self:RegisterShortTermEvents("UNIT_FLAGS target focus", "UNIT_COMBAT target focus", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED")
					for i = 1, 40 do
						local uId = "nameplate"..i
						if UnitExists(uId) then self:NAME_PLATE_UNIT_ADDED(uId, true) end
					end
				end
			end
			eventsRegistered = true
		elseif eventsRegistered then
			eventsRegistered = false
			self:UnregisterShortTermEvents()
			if nameplateFrame then
				nameplateFrame:UnregisterAllEvents()
				targetCastFrame:UnregisterAllEvents()
				activeNameplates = nil
				targetCastEventsRegistered = nil
			end
		end
		self:UpdateDebugLogStateFromDebugMode()
	end

	---Utility function for debugging DBM and blizzard events
	---@param text string|number
	---@param level number? Level 1: non spammy events. Level 2: mildly spammy events. Level 3: very spammy events.
	---@param useSound boolean? Play 'ding' sound when displaying message
	---@param alwaysFireEvent boolean? Used specifically for transcriptor logging
	---@param isLogged boolean? Used specifically for events we want logged in the DBM Debug Log frame
	---@param combatFiltered boolean? Used specifically for events we want filtered by combat state
	---@param logLevel integer? Minimum viewer filter level, independent of chat verbosity.
	function DBM:Debug(text, level, useSound, alwaysFireEvent, isLogged, combatFiltered, logLevel)
		if isLogged and DBM.Options and DBM.Options.DebugMode then
			appendToDebugLog(text, logLevel)
		end
		--Still fire debug callbacks for transcriptor even if user level debug is not enabled
		--Cap debug level to 2 for transcriptor unless user specifically specifies 3
		if (DBM.Options and DBM.Options.DebugLevel == 3) or (level or 1) < 3 or alwaysFireEvent then
			DBM:FireEvent("DBM_Debug", text, level)
		end
		if not DBM.Options or not DBM.Options.DebugMode then return end
		if combatFiltered and (InCombatLockdown() or #private.getInCombat() > 0) then return end
		if (level or 1) <= DBM.Options.DebugLevel then
			local frame = _G[tostring(DBM.Options.ChatFrame)]
			frame = frame and frame:IsShown() and frame or DEFAULT_CHAT_FRAME
			frame:AddMessage("|cffff7d0aDBM Debug:|r "..text, 1, 1, 1)
		end
		if DBM.Options.DebugSound and useSound then
			DBM:PlaySoundFile(567458)--"Ding"
		end
	end
end

do
	local EJ_SetDifficulty, EJ_GetEncounterInfoByIndex = EJ_SetDifficulty, EJ_GetEncounterInfoByIndex
	---Used to scan a range of instance IDs to find right one.
	---<br>Returns GetRealZoneText for entire range
	---@param low number?
	---@param peak number?
	---@param contains string?
	function DBM:FindDungeonMapIDs(low, peak, contains)
		local start = low or 1
		local range = peak or 4000
		DBM:AddMsg("-----------------")
		for i = start, range do
			local dungeon = GetRealZoneText(i)
			if dungeon and dungeon ~= "" then
				if not contains or contains and dungeon:find(contains) then
					DBM:AddMsg(i..": "..dungeon)
				end
			end
		end
	end

	---Used to scan a range of journal IDs to find right one.
	---<br>Returns EJ_GetInstanceInfo for entire range
	---@param low number?
	---@param peak number?
	---@param contains string?
	function DBM:FindInstanceIDs(low, peak, contains)
		local start = low or 1
		local range = peak or 3000
		DBM:AddMsg("-----------------")
		for i = start, range do
			local instance = EJ_GetInstanceInfo(i)
			if instance then
				if not contains or contains and instance:find(contains) then
					DBM:AddMsg(i..": "..instance)
				end
			end
		end
	end

	---Used to scan a range of instance queue IDs to find right one.
	---<br>Returns GetDungeonInfo for entire range
	---@param low number?
	---@param peak number?
	---@param contains string?
	function DBM:FindScenarioIDs(low, peak, contains)
		local start = low or 1
		local range = peak or 3000
		DBM:AddMsg("-----------------")
		for i = start, range do
			local instance = DBM:GetDungeonInfo(i)
			if instance and (not contains or contains and instance:find(contains)) then
				DBM:AddMsg(i..": "..instance)
			end
		end
	end

	--/run DBM:FindEncounterIDs(1192)--Shadowlands
	--/run DBM:FindEncounterIDs(1178, 23)--Dungeon Template (mythic difficulty)
	--/run DBM:FindEncounterIDs(237, 1)--Classic Dungeons need diff 1 specified
	--/run DBM:FindDungeonMapIDs(1, 500)--Find Classic Dungeon Map IDs
	--/run DBM:FindInstanceIDs(1, 300)--Find Classic Dungeon Journal IDs
	function DBM:FindEncounterIDs(instanceID, diff)
		if not instanceID then
			DBM:AddMsg("Error: Function requires instanceID be provided")
		end
		if not isRetail then
			DBM:AddMsg("Error: There is no Dungeon Journal in classic")
		end
		if not diff then diff = 14 end--Default to "normal" in 6.0+ if diff arg not given.
		EJ_SetDifficulty(diff)--Make sure it's set to right difficulty or it'll ignore mobs (ie ra-den if it's not set to heroic). Use user specified one as primary, with curernt zone difficulty as fallback
		DBM:AddMsg("-----------------")
		for i=1, 25 do
			local name, _, encounterID = EJ_GetEncounterInfoByIndex(i, instanceID)
			if name then
				DBM:AddMsg(encounterID..": "..name)
			end
		end
	end
end

-- Item range diagnostics are deliberately independent of the production range frame.
do
	local L = DBM_CORE_L
	local candidates, ranges, itemIDs
	local testFrame, activeTest, lastExport, lastContext
	local lastCandidates, distanceFrame, activeDistanceTest, lastDistanceExport
	local finishDistanceTest
	local cacheTimeout, requestBatchSize = 10, 40
	local distanceInterval, distanceTolerance = 0.1, 0.5

	-- Nominal ranges from LibRangeCheck-3.0 v38 FriendItems (MIT).
	-- Authors: mitch0, WoWUIDev Community. Preserve client-specific ranges and ordering.
	-- Tables are constructed only when the diagnostic is first invoked.
	local function getFriendItems()
		if private.isClassic or private.isForever then
			return {
				[5] = {1970, 8149, 15826, 16308, 16991, 17117, 20403, 22259, 208855, 209027, 209057, 213036, 221199, 225943},
				[10] = {17626, 17689, 21267, 23164, 226207, 226208, 226209, 226210, 226211, 226212, 226213, 226214},
				[15] = {1251, 2581, 3530, 3531, 6450, 6451, 8544, 8545, 14529, 14530, 19066, 19067, 19068, 19307, 20065, 20066, 20067, 20232, 20234, 20235, 20237, 20243, 20244, 23684, 232433},
				[20] = {
					12450, 12451, 12455, 12457, 12458, 12460, 17757, 21519, 219963, 219965, 219983, 219984, 219985, 219986, 219987, 219988, 219989, 219990, 219991, 219992,
					219993, 219994, 219995, 219996, 219997, 219998, 220053, 220054, 220055, 220056, 220057, 220058, 220059, 220060, 220061, 220062, 220063, 220064, 220065, 220066,
					220067, 220068, 220069, 220070, 220071, 220072, 220073, 220074, 220075, 220076, 220077, 220078, 220079, 220080, 220081, 220082, 220083, 220084, 220085, 220086,
					220087, 220088, 220089, 220090, 220091, 220092, 220093, 220094, 220095, 220096, 220097, 220098, 220099, 220100, 220101, 220102, 220103, 220104, 220105, 220106,
					220792, 223168, 223171, 224806, 224893, 231298, 231836, 232344
				},
				[25] = {13289},
				[30] = {
					954, 955, 1180, 1181, 1477, 1478, 1711, 1712, 1851, 1912, 2289, 2290, 2948, 3012, 3013, 4381, 4419, 4421, 4422, 4424, 4425, 4426, 4444, 5232, 5613, 6452,
					6453, 10305, 10306, 10307, 10308, 10309, 10310, 11563, 11564, 11567, 16892, 16893, 16895, 16896, 17202, 17310, 18637, 19440, 20908, 21038, 21713, 22200, 22206, 22218
				},
				[35] = {18904},
				[40] = {1713, 5205, 5323, 8346, 11562, 18640, 18662, 213349, 216500, 216503, 216517, 216607, 230280},
				[45] = {221316},
				[50] = {221315},
				[100] = {5418, 17162, 23715, 23718, 23719, 23721, 23722, 227685},
			}
		elseif private.isCata then
			return {
				[3] = {42732},
				[5] = {
					1970, 8149, 15826, 16991, 17117, 20403, 22259, 23485, 23659, 33310, 33342, 33563, 34954, 34973, 35116, 35401, 35736, 36771, 36786, 36956, 37187, 37202, 37568, 37576,
					38330, 38467, 38627, 38676, 38731, 40587, 45001, 45080, 49743, 49948, 50471, 50742, 50746, 52014, 52271, 52712, 53120, 56837, 58502, 58885, 58955, 58965, 61302, 63150,
					63427, 65667, 67232, 71978, 72110
				},
				[7] = {61323, 62899, 63350},
				[8] = {29052, 33278, 34368, 35943, 37932, 56821, 68678},
				[10] = {
					17626, 17689, 21267, 22896, 22962, 23164, 30656, 32321, 33418, 34083, 34250, 35293, 36859, 37307, 38697, 40551, 41988, 42164, 43059, 44576, 47033, 50131, 52709, 52819,
					53009, 54215, 54462, 54463, 56012, 56222, 58167, 58200, 58203, 60382, 60870, 62057, 62326, 62541, 64312, 67249, 68677, 68679, 68682, 69240
				},
				[15] = {
					1251, 2581, 3530, 3531, 6450, 6451, 8544, 8545, 14529, 14530, 19066, 19067, 19068, 19307, 20065, 20066, 20067, 20232, 20234, 20235, 20237, 20243, 20244, 21990, 21991,
					30651, 30652, 30653, 30654, 31129, 32907, 33621, 34721, 34722, 36764, 38573, 38640, 38641, 38643, 39268, 44646, 44959, 46722, 52481, 53049, 53050, 53051, 53101, 53104,
					53105, 54851, 56180, 56184, 58169, 58966, 58967, 63391, 64995
				},
				[20] = {
					17757, 21519, 22473, 23394, 23693, 29817, 29818, 30175, 32424, 33088, 34127, 34257, 34711, 34869, 36796, 36827, 36835, 36847, 37708, 39157, 39206, 39238, 39577, 39651,
					39664, 40397, 42624, 42894, 43206, 43315, 44817, 44975, 46363, 48104, 49202, 50053, 52044, 52073, 52484, 52566, 53107, 55141, 55158, 55230, 56798, 57920, 58177, 63079,
					63426, 67241, 68606, 68607, 71085
				},
				[25] = {13289, 31463, 32966, 34979, 46885, 56247},
				[30] = {
					954, 955, 1180, 1181, 1477, 1478, 1711, 1712, 1912, 2289, 2290, 3012, 3013, 4381, 4419, 4421, 4422, 4424, 4425, 4426, 4444, 5613, 6452, 6453, 10305, 10306, 10307,
					10308, 10309, 10310, 11567, 17202, 17310, 18637, 19440, 20908, 21713, 22200, 22206, 22218, 23337, 27498, 27499, 27500, 27501, 27502, 27503, 31437, 31828, 32680, 32960,
					33108, 33457, 33458, 33459, 33460, 33461, 33462, 33865, 34068, 34191, 34598, 34684, 35557, 36732, 37091, 37092, 37093, 37094, 37097, 37098, 38515, 40686, 40917, 42774,
					43463, 43464, 43465, 43466, 43467, 43468, 44414, 44653, 44731, 44915, 45073, 49138, 49199, 49219, 49882, 50163, 52710, 52715, 56069, 56227, 57172, 58935, 60861, 63303,
					63304, 63305, 63306, 63307, 63308, 64637, 69825
				},
				[35] = {16103, 18904, 24501, 35121, 41505, 44890, 49028, 56576},
				[40] = {
					1713, 5323, 8346, 11562, 18640, 18662, 24541, 31088, 33081, 33581, 34255, 34471, 34494, 37438, 38266, 38308, 38332, 39305, 39615, 40532, 44114, 44222, 44228, 44804,
					44812, 44832, 50354, 50430, 50726, 52490, 53794, 55165, 56136, 56169, 56463, 60490, 60808, 65162, 71627
				},
				[45] = {28369, 32698, 34691, 49647, 52059, 52833, 62794},
				[60] = {32825, 34111, 34121, 37877, 37887, 50851},
				[70] = {41265},
				[80] = {28131, 35278, 35506, 42769, 50031, 62775, 63092, 63104, 63393},
				[100] = {17162, 23715, 23718, 23719, 23721, 23722, 28025, 29877, 34151, 34152, 34153, 34154, 34155, 41058, 44212},
				[150] = {46954},
			}
		else -- Reference's shared Retail/TBC/Wrath/Mists list: cache availability is NOT assumed.
			return {
				[2] = {168948, 194718},
				[3] = {42732, 200469},
				[4] = {129055},
				[5] = {
					1970, 8149, 15826, 16991, 17117, 20403, 22259, 23485, 23659, 33310, 33342, 33563, 34954, 34973, 35116, 35401, 35736, 36771, 36786, 36956, 37187, 37202, 37568, 37576,
					38330, 38467, 38627, 38676, 38731, 40587, 45001, 45080, 49948, 50471, 50742, 50746, 52014, 52271, 52712, 53120, 56837, 58502, 58885, 58955, 58965, 61302, 63150, 63427,
					65667, 67232, 71978, 72110, 79021, 79057, 79102, 79819, 79932, 80302, 80590, 80591, 80592, 80593, 80594, 80595, 85215, 85216, 85217, 85219, 85267, 85268, 85269, 89197,
					89202, 89233, 89326, 89328, 89329, 89880, 91806, 114835, 120293, 133065, 136605, 137299, 139463, 142065, 142262, 143597, 143773, 150759, 151563, 151570, 151624, 152472,
					152630, 152971, 152995, 153049, 153112, 153496, 153513, 156518, 156532, 157771, 158678, 159470, 159782, 160045, 160429, 160433, 160559, 160561, 160571, 160585, 161247,
					162450, 162589, 163607, 163720, 163740, 166972, 166973, 167041, 168410, 169653, 172020, 173013, 173148, 174197, 174326, 177817, 180613, 181364, 183689, 183698, 183797,
					184622, 186445, 186448, 186695, 187504, 192467, 192795, 194052, 194434, 197805, 202874, 203731, 208124, 208738, 208985, 213539, 215145, 216687, 217159, 219385, 224799
				},
				[6] = {164766, 219525},
				[7] = {61323, 62899, 63350, 88589, 153249},
				[8] = {33278, 34368, 35943, 37932, 56821, 82311, 82787, 84242, 128776, 152730},
				[10] = {
					17626, 17689, 21267, 22962, 30656, 32321, 33418, 34083, 35293, 36859, 37307, 38697, 40551, 41988, 42164, 43059, 44576, 47033, 50131, 52709, 52819, 53009, 54215, 54462,
					54463, 56012, 56222, 58167, 58200, 58203, 60382, 60870, 62057, 62326, 62541, 64312, 67249, 68679, 69240, 78947, 79884, 80220, 81177, 82381, 90067, 106958, 106987, 107656,
					112321, 118418, 119440, 124100, 129190, 132877, 136386, 140314, 152278, 153537, 153565, 156549, 158190, 158907, 158908, 166701, 166784, 166785, 168053, 168811, 168891,
					169860, 169943, 169944, 170161, 172955, 173870, 174323, 175063, 184292, 184314, 187943, 191375, 191376, 191377, 193917, 202096, 202112, 202271, 202714, 205045, 207632,
					219469, 223322
				},
				[12] = {208068},
				[15] = {
					1251, 2581, 3530, 3531, 6450, 6451, 8544, 8545, 14529, 14530, 19066, 19067, 19068, 19307, 20065, 20066, 20067, 20232, 20234, 20235, 20237, 20243, 20244, 21990, 21991,
					30651, 30652, 30653, 30654, 31129, 32907, 33621, 34721, 34722, 36764, 38573, 39268, 44646, 44959, 46722, 52481, 53049, 53050, 53051, 53101, 53104, 53105, 54851, 56184,
					58169, 58966, 58967, 63391, 64995, 72985, 72986, 79027, 82829, 111603, 115475, 115497, 115533, 133940, 133942, 136653, 143636, 144228, 146971, 147445, 152395, 152613,
					158381, 158382, 158935, 161333, 165762, 165815, 173191, 173192, 173691, 179359, 179921, 179978, 179983, 186102, 186569, 189384, 193064, 194048, 194049, 194050, 197928,
					211943, 215133, 219322, 219323, 219324, 224194, 224440, 224441, 224442
				},
				[20] = {
					17757, 21519, 22473, 23394, 23693, 29817, 29818, 30175, 33088, 34127, 34257, 34711, 34869, 36796, 36827, 36835, 36847, 37708, 39157, 39206, 39238, 39577, 39651, 39664,
					40397, 42624, 42894, 43206, 43315, 44817, 44975, 46363, 48104, 49202, 52044, 52073, 52484, 52566, 53107, 55141, 55158, 55230, 56798, 57920, 58177, 63079, 63426, 67241,
					68606, 71085, 77475, 85884, 87558, 87763, 88487, 88587, 91902, 93180, 93751, 103786, 103789, 103795, 103797, 110508, 114967, 116172, 116810, 116811, 116812, 118414,
					118415, 118511, 124506, 127707, 128634, 128650, 130260, 134119, 134824, 134860, 142260, 142494, 142495, 142496, 142497, 143865, 147886, 151135, 151763, 151912, 152590,
					158174, 162140, 162631, 163172, 163516, 163517, 163518, 163520, 163521, 167071, 167091, 168122, 168525, 173534, 174749, 183105, 184505, 184506, 186094, 187708, 187816,
					187839, 188002, 188697, 189449, 189479, 189561, 189572, 189573, 191408, 191682, 191854, 191865, 192477, 192743, 194447, 202310, 202875, 203706, 205980, 208884, 211535,
					223312, 223316, 229413
				},
				[25] = {13289, 31463, 34979, 46885, 56247, 74771, 117013, 152983, 153012, 169308, 170540, 185775, 198088, 198478, 204274, 204808, 208846, 209349, 210010, 210011, 210199, 210881, 228996},
				[30] = {
					954, 955, 1180, 1181, 1477, 1478, 1711, 1712, 2289, 2290, 3012, 3013, 4381, 4419, 4421, 4422, 4424, 4425, 4426, 4444, 5613, 6452, 6453, 10305, 10306, 10307, 10308,
					10309, 10310, 11567, 17202, 17310, 18637, 19440, 21713, 22200, 22218, 23337, 27498, 27499, 27500, 27501, 27502, 27503, 31437, 31828, 32680, 32960, 33108, 33457, 33458,
					33459, 33460, 33461, 33462, 33865, 34068, 34191, 34598, 34684, 35557, 36732, 37091, 37092, 37093, 37094, 37097, 37098, 38515, 40686, 40917, 42774, 43463, 43464, 43465,
					43466, 43467, 43468, 44653, 44915, 45073, 49138, 49199, 49882, 50163, 52710, 52715, 56069, 56227, 57172, 58935, 60861, 63303, 63304, 63305, 63306, 63307, 63308, 64637,
					69825, 80337, 85231, 86589, 88580, 92019, 110490, 110492, 116648, 116651, 118179, 118181, 118182, 118183, 118184, 118185, 118283, 118284, 118285, 118286, 118287, 118288,
					118643, 119083, 128632, 128648, 136339, 138026, 138733, 139427, 143863, 147420, 153219, 156665, 156831, 158332, 160307, 160525, 166230, 166797, 168407, 168947, 169209,
					169446, 169673, 169674, 169675, 173358, 173693, 173888, 178873, 183944, 188692, 188693, 189454, 192471, 193736, 193757, 193892, 194122, 194712, 194731, 194733, 194734,
					194735, 194736, 194738, 194818, 200120, 202270, 204473, 205688, 206160, 210755, 210764, 210766, 210767, 212602, 215142, 215158, 218124, 223220, 224026, 225887
				},
				[35] = {18904, 24501, 35121, 41505, 44890, 49028, 56576, 151363, 180899, 193212},
				[38] = {140786},
				[40] = {
					1713, 5232, 5323, 8346, 11562, 18640, 18662, 31088, 33081, 33581, 34255, 34471, 34494, 37438, 38266, 38308, 38332, 39305, 39615, 40532, 44114, 44222, 44228, 44812,
					50354, 50430, 50726, 52490, 53794, 55165, 56136, 56169, 56463, 60490, 60808, 65162, 71627, 74612, 82468, 90883, 90888, 92965, 92980, 93668, 94525, 95763, 96135, 96507,
					96879, 104323, 104324, 110426, 110506, 114926, 116400, 116759, 118190, 118236, 119159, 128505, 128506, 128772, 132511, 133305, 133462, 133706, 133928, 133998, 133999,
					136927, 137462, 138884, 139333, 139882, 141005, 141306, 141411, 147882, 147883, 152574, 152996, 153182, 153483, 153571, 153675, 155567, 155569, 156528, 156649, 156868,
					158320, 159882, 160649, 163741, 165702, 167863, 167865, 168012, 169152, 169305, 169311, 169490, 173379, 174007, 174927, 175733, 178495, 178496, 178530, 180953, 181360,
					182653, 183599, 183808, 184017, 184313, 184841, 185720, 186421, 186474, 188761, 191044, 193678, 193826, 193856, 198047, 198081, 201815, 203714, 204343, 204388, 204714,
					207390, 211000, 217929, 219306, 225656
				},
				[45] = {28369, 32698, 34691, 49647, 52059, 52833, 62794, 88377, 207057, 207083},
				[46] = {219320},
				[50] = {110009, 116139, 147006, 147007, 151957, 151958, 160443, 160557, 161452, 165578, 182451, 184020, 184029, 207084, 212175},
				[55] = {74637},
				[60] = {32825, 34111, 34121, 37877, 37887, 50851, 127030, 153679, 156928, 169279},
				[70] = {41265, 202642},
				[80] = {35278, 35506, 42769, 50031, 62775, 63092, 63104, 63393, 152572, 152610, 159761, 168253, 185742, 194891},
				[90] = {133925},
				[100] = {41058, 44212, 83134, 109082, 160739, 161422, 200549, 202020, 210223, 222976},
				[120] = {160988, 168430, 169681, 211963},
				[150] = {46954, 153204, 192750},
				[200] = {75208, 86546, 89163, 152657},
			}
		end
	end

	local function initializeCandidates()
		if candidates then return end
		local nominalItems = getFriendItems()
		candidates, ranges, itemIDs = {}, {}, {}
		for nominal in pairs(nominalItems) do
			ranges[#ranges + 1] = nominal + 3 -- DBM player-hitbox convention, applied exactly once.
		end
		table.sort(ranges)
		local allSeen = {}
		for _, range in ipairs(ranges) do
			local list, seen = {}, {}
			for _, itemID in ipairs(nominalItems[range - 3]) do
				if not seen[itemID] then
					seen[itemID] = true
					list[#list + 1] = itemID
				end
				if not allSeen[itemID] then
					allSeen[itemID] = true
					itemIDs[#itemIDs + 1] = itemID
				end
			end
			candidates[range] = list
		end
	end

	local function unitContext(unit)
		if InCombatLockdown() or not UnitExists(unit) or not UnitIsVisible(unit) or UnitIsDeadOrGhost(unit) then return end
		if UnitIsUnit(unit, "player") then return "self" end
		local reaction = UnitCanAttack("player", unit) and "hostile" or UnitIsFriend("player", unit) and "friendly"
		if reaction then
			return reaction .. (UnitIsPlayer(unit) and "-player" or "-npc")
		end
	end

	local function stopTest()
		activeTest = nil
		if testFrame then
			testFrame:SetScript("OnUpdate", nil)
			testFrame:SetScript("OnEvent", nil)
			testFrame:UnregisterAllEvents()
		end
	end

	---Copy the latest completed diagnostic, without rerunning its checks.
	function DBM:ShowRangeTestResults()
		if not lastExport then
			self:AddMsg(L.RANGE_TEST_NODATA)
			return
		end
		self:ShowUpdateReminder(nil, nil, L.RANGE_TEST_HEADER:format(lastContext), lastExport, 200)
		return lastExport
	end

	local function finishTest(test)
		-- Select by candidate order, NEVER by the order item data arrived.
		local entries, passed, failed, incomplete = {}, 0, 0, 0
		local selected = {}
		for _, range in ipairs(ranges) do
			local nilCount, cacheFailures = 0, 0
			local winner, inRange
			for _, itemID in ipairs(candidates[range]) do
				if test.cache[itemID] == "cached" then
					local result = test.check(itemID, test.unit)
					-- Legacy global APIs can return 1/0; never mistake false/0 for failure.
					if result == true or result == false or result == 1 or result == 0 then
						winner, inRange = itemID, result == true or result == 1
						break
					end
					nilCount = nilCount + 1
				else
					cacheFailures = cacheFailures + 1
				end
			end
			if winner then
				passed = passed + 1
				local name = test.itemInfo(winner) or "?"
				selected[#selected + 1] = {range = range, itemID = winner, name = name, partial = cacheFailures > 0}
				DBM:AddMsg(L.RANGE_TEST_PASS:format(range, winner, name, tostring(inRange), cacheFailures > 0 and L.RANGE_TEST_PARTIAL or ""))
				entries[#entries + 1] = sformat("%d=%d,%s,%d,%d", range, winner, inRange and "T" or "F", nilCount, cacheFailures)
			elseif cacheFailures > 0 then
				incomplete = incomplete + 1
				DBM:AddMsg(L.RANGE_TEST_INCOMPLETE:format(range, nilCount, cacheFailures))
				entries[#entries + 1] = sformat("%d=INCOMPLETE,%d,%d", range, nilCount, cacheFailures)
			else
				failed = failed + 1
				DBM:AddMsg(L.RANGE_TEST_FAIL:format(range, nilCount, cacheFailures))
				entries[#entries + 1] = sformat("%d=FAIL,%d,0", range, nilCount)
			end
		end
		-- Schema v2 uses ^ for headers to avoid WoW pipe escapes in the copy dialog.
		-- adjustedRange=itemID,T/F,precedingNil,precedingCacheFailure;
		-- or adjustedRange=FAIL/INCOMPLETE,nilCount,cacheFailureCount. No unit identity.
		local version, build, _, interface = GetBuildInfo()
		lastContext = test.context
		lastCandidates = {context = test.context, items = selected}
		lastExport = sformat("DBMRangeTest:2^data=LRC38^version=%s^build=%s^toc=%s^project=%s^season=%s^context=%s^offset=3^%s",
			version, build, tostring(interface), tostring(WOW_PROJECT_ID), tostring(private.currentSeason or 0), test.context, table.concat(entries, ";"))
		stopTest()
		DBM:AddMsg(L.RANGE_TEST_DONE:format(passed, failed, incomplete))
		if test.export then DBM:ShowRangeTestResults() end
	end

	local function updateTest()
		local test = activeTest
		if not test then return end
		-- Combat guard runs before identity inspection; this is an out-of-combat diagnostic.
		if unitContext(test.unit) ~= test.context or UnitGUID(test.unit) ~= test.guid then
			stopTest()
			DBM:AddMsg(L.RANGE_TEST_ABORTED)
			return
		end
		local now = GetTime()
		local batchEnd = math.min(test.nextRequest + requestBatchSize - 1, #test.queue)
		for index = test.nextRequest, batchEnd do
			local itemID = test.queue[index]
			-- Set state BEFORE requesting: load events can be dispatched synchronously.
			test.cache[itemID] = now
			test.request(itemID)
		end
		test.nextRequest = batchEnd + 1
		local pending = test.nextRequest <= #test.queue
		for _, itemID in ipairs(itemIDs) do
			local requestedAt = test.cache[itemID]
			if type(requestedAt) == "number" then
				if test.cached(itemID) then
					test.cache[itemID] = "cached"
				elseif now - requestedAt >= cacheTimeout then
					test.cache[itemID] = "timeout"
				else
					pending = true
				end
			end
		end
		if not pending then finishTest(test) end
	end

	---Find the first usable item at every nominal+3 range on the selected unit.
	---Both in-range and out-of-range results PASS; cached nil does not.
	---/run DBM:TestRanges("target", true) -- print and copy; repeat on friendly/hostile units.
	---@param unit string? Defaults to target; no implicit self fallback.
	---@param export boolean? Open the copy dialog on completion.
	function DBM:TestRanges(unit, export)
		if activeDistanceTest then finishDistanceTest(true) end
		stopTest() -- A new call supersedes the previous run, even if the new unit is invalid.
		unit = unit or "target"
		local context = type(unit) == "string" and unitContext(unit)
		local guid = context and UnitGUID(unit)
		if not context or not guid then
			self:AddMsg(L.RANGE_TEST_INVALID)
			return
		end
		local check = C_Item and C_Item.IsItemInRange or IsItemInRange
		local itemInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
		local cached = C_Item and C_Item.IsItemDataCachedByID
		local request = C_Item and C_Item.RequestLoadItemDataByID
		local cacheEvent = "ITEM_DATA_LOAD_RESULT"
		if not cached or not request then
			-- GetItemInfo requests uncached data on legacy clients; poll for its name.
			cached = itemInfo and function(itemID) return itemInfo(itemID) ~= nil end
			request = itemInfo
			cacheEvent = "GET_ITEM_INFO_RECEIVED"
		end
		if not check or not itemInfo or not cached or not request then
			self:AddMsg(L.RANGE_TEST_UNSUPPORTED)
			return
		end
		initializeCandidates()
		local test = {
			unit = unit, guid = guid, context = context, export = export,
			check = check, itemInfo = itemInfo, cached = cached, request = request,
			cache = {}, queue = {}, nextRequest = 1, elapsed = 0,
		}
		for _, itemID in ipairs(itemIDs) do
			if cached(itemID) then
				test.cache[itemID] = "cached"
			else
				test.cache[itemID] = "queued"
				test.queue[#test.queue + 1] = itemID
			end
		end
		activeTest = test
		if context == "self" then self:AddMsg(L.RANGE_TEST_SELF) end
		self:AddMsg(L.RANGE_TEST_READY:format(context, #test.queue))
		if not testFrame then testFrame = CreateFrame("Frame") end
		testFrame:SetScript("OnEvent", function(_, event, itemID, success)
			if not activeTest then return end
			if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_ENTERING_WORLD" then
				stopTest()
				DBM:AddMsg(L.RANGE_TEST_ABORTED)
			elseif type(activeTest.cache[itemID]) == "number" and success == false then
				-- A failed load isn't evidence that the item's range check returns nil.
				activeTest.cache[itemID] = activeTest.cached(itemID) and "cached" or "failed"
			end
		end)
		testFrame:RegisterEvent(cacheEvent)
		testFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
		testFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
		testFrame:SetScript("OnUpdate", function(_, elapsed)
			if not activeTest then return end
			activeTest.elapsed = activeTest.elapsed + elapsed
			if activeTest.elapsed >= 0.1 then
				activeTest.elapsed = 0
				updateTest()
			end
		end)
		updateTest() -- Warm caches complete immediately; cold caches start a bounded batch.
	end

	local function measuredDistance(unit)
		if not UnitDistanceSquared then return end
		local squared, checked = UnitDistanceSquared(unit)
		-- Never compare or calculate with protected/unavailable API payloads.
		if issecretvalue and (issecretvalue(squared) or issecretvalue(checked)) then return end
		if (checked ~= true and checked ~= 1) or type(squared) ~= "number" or squared ~= squared or squared < 0 or squared == math.huge then return end
		return squared ^ 0.5 -- Convert to yards; expected ranges already include +3.
	end

	local function distanceText(value)
		return value and sformat("%.2f", value) or "?"
	end

	---Copy the latest stopped calibration without rerunning it.
	function DBM:ShowRangeDistanceResults()
		if not lastDistanceExport then
			self:AddMsg(L.RANGE_DISTANCE_NODATA)
			return
		end
		self:ShowUpdateReminder(nil, nil, L.RANGE_DISTANCE_HEADER, lastDistanceExport, 200)
		return lastDistanceExport
	end

	finishDistanceTest = function(aborted)
		local test = activeDistanceTest
		if not test then return end
		activeDistanceTest = nil
		distanceFrame:SetScript("OnUpdate", nil)
		distanceFrame:SetScript("OnEvent", nil)
		distanceFrame:UnregisterAllEvents()
		if aborted then DBM:AddMsg(L.RANGE_DISTANCE_ABORTED) end
		local entries, passed, failed, incomplete = {}, 0, 0, 0
		for _, item in ipairs(test.items) do
			local lower, upper = item.range - distanceTolerance, item.range + distanceTolerance
			local contradictory = item.maxTrue and item.minFalse and item.maxTrue > item.minFalse
			local status
			if item.mismatches > 0 then
				status = "FAIL"
				failed = failed + 1
			elseif not aborted and item.missing == 0 and not contradictory and item.maxTrue and item.minFalse
				and item.maxTrue >= lower and item.maxTrue <= upper and item.minFalse >= lower and item.minFalse <= upper then
				status = "PASS"
				passed = passed + 1
			else
				status = "INCOMPLETE"
				incomplete = incomplete + 1
			end
			DBM:AddMsg(L.RANGE_DISTANCE_ROW:format(item.range, item.itemID, item.name, L["RANGE_DISTANCE_" .. status],
				distanceText(item.maxTrue), distanceText(item.minFalse), item.trueCount, item.falseCount, item.mismatches, item.missing,
				item.partial and L.RANGE_TEST_PARTIAL or ""))
			-- range=itemID,status,maxTrue,minFalse,trueCount,falseCount,mismatchCount,
			-- missingCount,worstDistance,worstResult,contradictory,partialDiscovery.
			entries[#entries + 1] = sformat("%d=%d,%s,%s,%s,%d,%d,%d,%d,%s,%s,%d,%d", item.range, item.itemID, status,
				distanceText(item.maxTrue), distanceText(item.minFalse), item.trueCount, item.falseCount, item.mismatches, item.missing,
				distanceText(item.worstDistance), item.worstResult or "?", contradictory and 1 or 0, item.partial and 1 or 0)
		end
		local version, build, _, interface = GetBuildInfo()
		lastDistanceExport = sformat("DBMRangeDistance:2^data=LRC38^version=%s^build=%s^toc=%s^project=%s^season=%s^discovery=%s^context=%s^offset=3^tolerance=0.5^interval=0.1^run=%s^%s",
			version, build, tostring(interface), tostring(WOW_PROJECT_ID), tostring(private.currentSeason or 0), test.discoveryContext, test.context,
			aborted and "ABORTED" or "STOPPED", table.concat(entries, ";"))
		DBM:AddMsg(L.RANGE_DISTANCE_DONE:format(passed, failed, incomplete))
	end

	local function sampleDistances()
		local test = activeDistanceTest
		if not test then return end
		-- Restrictions/combat are checked before identity inspection or distance arithmetic.
		if InCombatLockdown() or DBM:HasMapRestrictions() then
			finishDistanceTest(true)
			return
		end
		if not UnitExists(test.unit) then
			if not test.needsTarget then
				test.needsTarget = true
				DBM:AddMsg(L.RANGE_DISTANCE_REACQUIRE)
			end
			return
		end
		test.needsTarget = nil
		if unitContext(test.unit) ~= test.context or UnitGUID(test.unit) ~= test.guid then
			finishDistanceTest(true)
			return
		end
		local distance = measuredDistance(test.unit)
		if not distance then
			DBM:AddMsg(L.RANGE_DISTANCE_UNAVAILABLE)
			finishDistanceTest(true)
			return
		end
		for _, item in ipairs(test.items) do
			local result = test.check(item.itemID, test.unit)
			if not (issecretvalue and issecretvalue(result)) and (result == true or result == false or result == 1 or result == 0) then
				local inRange = result == true or result == 1
				if inRange then
					item.trueCount = item.trueCount + 1
					item.maxTrue = math.max(item.maxTrue or distance, distance)
				else
					item.falseCount = item.falseCount + 1
					item.minFalse = math.min(item.minFalse or distance, distance)
				end
				local errorDistance = inRange and distance - item.range or item.range - distance
				if errorDistance > distanceTolerance then
					item.mismatches = item.mismatches + 1
					if errorDistance > item.worstError then
						item.worstError, item.worstDistance, item.worstResult = errorDistance, distance, inRange and "T" or "F"
					end
				end
			else
				item.missing = item.missing + 1 -- Unavailable is never an out-of-range result.
			end
		end
	end

	---Continuously measure the latest TestRanges winners while moving around a stationary unit.
	---/run DBM:TestRangeDistances("target") -- outdoors with a party/raid player recommended.
	---@param unit string? Defaults to target; requires checked UnitDistanceSquared readings.
	function DBM:TestRangeDistances(unit)
		if activeDistanceTest then finishDistanceTest(true) end
		stopTest()
		if not lastCandidates or #lastCandidates.items == 0 then
			self:AddMsg(L.RANGE_DISTANCE_NOCANDIDATES)
			return
		end
		self:UpdateMapRestrictions()
		unit = unit or "target"
		local context = type(unit) == "string" and not self:HasMapRestrictions() and unitContext(unit)
		if not context or context == "self" then
			self:AddMsg(L.RANGE_DISTANCE_INVALID)
			return
		end
		local guid = UnitGUID(unit)
		local check = C_Item and C_Item.IsItemInRange or IsItemInRange
		if not guid or not check or not measuredDistance(unit) then
			self:AddMsg(L.RANGE_DISTANCE_UNAVAILABLE)
			return
		end
		local test = {unit = unit, guid = guid, context = context, discoveryContext = lastCandidates.context, check = check, items = {}, elapsed = 0}
		for _, selected in ipairs(lastCandidates.items) do
			test.items[#test.items + 1] = {
				range = selected.range, itemID = selected.itemID, name = selected.name, partial = selected.partial,
				trueCount = 0, falseCount = 0, mismatches = 0, missing = 0, worstError = 0,
			}
		end
		activeDistanceTest = test
		if not distanceFrame then distanceFrame = CreateFrame("Frame") end
		distanceFrame:SetScript("OnEvent", function()
			finishDistanceTest(true) -- Combat or world loading; keep explicitly partial evidence.
		end)
		distanceFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
		distanceFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
		distanceFrame:SetScript("OnUpdate", function(_, elapsed)
			if activeDistanceTest ~= test then return end
			test.elapsed = test.elapsed + elapsed
			if test.elapsed >= distanceInterval then
				test.elapsed = test.elapsed % distanceInterval
				sampleDistances()
			end
		end)
		self:AddMsg(L.RANGE_DISTANCE_READY:format(#test.items))
		sampleDistances()
	end

	---Stop sampling and copy collected evidence, even while waiting for the original target.
	---/run DBM:StopRangeDistances(true)
	---@param export boolean? Open the copy dialog after stopping.
	function DBM:StopRangeDistances(export)
		if activeDistanceTest then
			local test = activeDistanceTest
			local aborted = InCombatLockdown() or self:HasMapRestrictions()
				or (UnitExists(test.unit) and (unitContext(test.unit) ~= test.context or UnitGUID(test.unit) ~= test.guid or not measuredDistance(test.unit)))
			finishDistanceTest(aborted)
		end
		if export and not InCombatLockdown() then self:ShowRangeDistanceResults() end
	end
end

--Taint the script that disables /run /dump, etc
--ScriptsDisallowedForBeta = function() return false end

--/run for i = 1, 100 do DBM:Debug("|cffffff00FILLING LOG WITH TRASH" .. i, 2, nil, nil, true) end
