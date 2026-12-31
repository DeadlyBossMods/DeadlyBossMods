---@class DBMCoreNamespace
local private = select(2, ...)

local isRetail = private.isRetail

---@class DevToolsModule: DBMModule
local module = private:NewModule("DevToolsModule")

---@class DBM
local DBM = private:GetPrototype("DBM")

local appendToDebugLog, showDebugLog, hideDebugLog
local debugLogFightStartTime
local startDispatchRecognition, stopDispatchRecognition

function module:OnModuleLoad()
	self:OnDebugToggle()
end

local mfloor = math.floor
local sformat = string.format

do
	-- The debug log is kept in segments (one per pull, and general ones between pulls) and shown, and exported as
	-- screenshots, by LibExfiltrator: a window with the selected segment's lines at the chosen filter level.
	local LibExfiltrator = LibStub and LibStub("LibExfiltrator", true)
	-- Drawn characters a line with secret values may take in an export (letters and digits take one, anything else up
	-- to nine). Longer lines are cut off in the screenshots, which the decoder reports.
	local SECRET_LINE_MAX = 1200
	local categories, categoryOrder, segmentOrder = {}, {}, {}
	local currentSegment, selectedSegment, activeSegment
	local nextSegmentID = 0
	local capture, captureSegment, captureLevel, captureRecords -- what the window shows
	local autoExport -- the capture an automatic export is writing
	local exportFinishedSegment, exportScheduled
	-- the lines' colours show in the window; its plain-text export is one row per line, as the old window had them
	local windowOptions = {atEnd = true, width = 1200, rows = 44, uiEscapes = true, plainText = {singleLine = true, columns = 1}}
	local controls

	local function logLine(segment, index)
		local text = segment.lines[index]
		local receipt = segment.dispatchLines[index]
		if not receipt then return text end
		local status
		if not receipt.hardcoded or receipt.fallback then
			status = "|cffff0000" .. DBM_CORE_L.DEBUG_LOG_FALLBACK .. "|r"
		elseif receipt.timerUpdated or #receipt.actions > 0 then
			status = "|cff00ff00" .. DBM_CORE_L.DEBUG_LOG_HC_YES .. "|r"
		else
			status = "|cffffff00" .. DBM_CORE_L.DEBUG_LOG_HC_NO .. "|r"
		end
		if receipt.bugged or receipt.entry.bugged then status = status .. " (bugged)" end
		if receipt.state == 3 then status = status .. " (canceled)" end
		return sformat("%s [%s]", text, status)
	end

	local function openingLabel(mode)
		if mode == "pull" then return DBM_CORE_L.DEBUG_LOG_OPEN_PULL end
		if mode == "any" then return DBM_CORE_L.DEBUG_LOG_OPEN_ANY end
		return DBM_CORE_L.DEBUG_LOG_OPEN_AUTO
	end

	local function limitLabel(limit)
		return limit == 0 and DBM_CORE_L.DEBUG_LOG_LIMIT_UNLIMITED or DBM_CORE_L.DEBUG_LOG_LIMIT_COUNT:format(limit)
	end

	-- Drawn characters of the part of an overlong public line that is kept (a record takes at most 7000)
	local PUBLIC_LINE_KEEP = 700

	local function addLine(target, text)
		if DBM:issecretvalue(text) then
			return target:Add(LibExfiltrator.Max(text, SECRET_LINE_MAX))
		end
		local number = target:Add(text)
		if not number then
			-- too long to export: its start, marked as cut off
			return target:Add(tostring(text):sub(1, PUBLIC_LINE_KEEP) .. DBM_CORE_L.DEBUG_LOG_LINE_CUT)
		end
		return number
	end

	local function replaceLine(target, number, text)
		if DBM:issecretvalue(text) then
			return target:Replace(number, LibExfiltrator.Max(text, SECRET_LINE_MAX))
		end
		local result = target:Replace(number, text)
		if result then return result end
		return target:Replace(number, tostring(text):sub(1, PUBLIC_LINE_KEEP) .. DBM_CORE_L.DEBUG_LOG_LINE_CUT)
	end

	local function headerFor(segment)
		local version, build = GetBuildInfo()
		local name = segment and segment.category.name or DBM_CORE_L.DEBUG_LOG_GENERAL
		local label = segment and segment.label or DBM_CORE_L.DEBUG_LOG_SEGMENT:format(1)
		return DBM_CORE_L.DEBUG_LOG_HEADER:format(name, label, DBM.DisplayVersion, version .. "." .. build)
	end

	local function onExport(ok, pages, problem)
		autoExport = nil
		if problem == "cancelled" then return end
		if ok then
			DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_EXPORTED:format(pages))
		else
			DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_EXPORT_FAILED:format(tostring(problem)))
		end
	end

	-- A capture of a segment's lines at a filter level
	local function buildCapture(segment, level)
		local new = LibExfiltrator:New("DBM-debug-log", {
			header = function() return headerFor(segment) end,
			settings = controls,
		})
		local records = {}
		if segment then
			for _, index in ipairs(segment.indices[level]) do
				records[index] = addLine(new, logLine(segment, index))
			end
		end
		return new, records
	end

	local function windowShown()
		return capture and capture:PreviewShown() or false
	end

	-- Draws the window again if it is open: with a new capture if the selection, the filter level or the selected
	-- segment's lines changed (rebuild)
	local function refreshWindow(rebuild)
		if not windowShown() then return end
		local level = DBM.Options.LogFilterLevel2
		if rebuild or captureSegment ~= selectedSegment or captureLevel ~= level then
			capture:HidePreview()
			capture, captureRecords = buildCapture(selectedSegment, level)
			captureSegment, captureLevel = selectedSegment, level
		end
		capture:Preview(windowOptions)
	end

	local function selectSegment(segment)
		selectedSegment = segment
		refreshWindow()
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
			if segment == currentSegment or segment == activeSegment then
				i = i + 1
			else
				removeSegment(segment)
				removed = true
			end
		end
		if removed then refreshWindow() end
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
		local segment = {id = nextSegmentID, category = category, label = label, lines = {}, indices = {{}, {}, {}}, dispatchLines = {}, dispatchTimelines = {}, dispatchGeneration = 0, encounterID = difficulty and key, difficulty = difficulty, startTime = startTime}
		category.segments[#category.segments + 1] = segment
		segmentOrder[#segmentOrder + 1] = segment
		-- a window that showed the newest segment moves on to this one
		local follow = not selectedSegment or selectedSegment == currentSegment
		currentSegment = segment
		if follow then
			selectSegment(segment)
		end
		pruneSegments()
		return segment
	end

	local function clearAll(preserveActive)
		local active = preserveActive and activeSegment
		categories, categoryOrder, segmentOrder = {}, {}, {}
		currentSegment, selectedSegment, activeSegment = nil, nil, nil
		if active then
			activeSegment = newSegment(active.encounterID, active.category.name, active.difficulty, active.startTime)
		end
		refreshWindow(true)
	end

	local function clearSelectedSegment()
		local segment = selectedSegment
		if not segment then return end
		if segment == activeSegment or (segment == currentSegment and not segment.encounterID) then
			segment.lines = {}
			segment.indices = {{}, {}, {}}
			segment.dispatchLines = {}
			segment.dispatchTimelines = {}
			segment.dispatchGeneration = segment.dispatchGeneration + 1
		else
			removeSegment(segment)
		end
		refreshWindow(true)
	end

	-- The window's controls, for every capture it shows. A choice without a current value (no segment yet, or after
	-- Clear All) shows its label.
	controls = {
		{kind = "choice", label = DBM_CORE_L.DEBUG_LOG_GENERAL, values = function()
			local values = {}
			for _, category in ipairs(categoryOrder) do
				values[#values + 1] = {value = category.key, text = category.name}
			end
			return values
		end, get = function() return selectedSegment and selectedSegment.category.key end, set = function(key)
			local category = categories[key]
			if category then selectSegment(category.segments[#category.segments]) end
		end},
		{kind = "choice", label = DBM_CORE_L.DEBUG_LOG_SEGMENT:format(1), values = function()
			local values = {}
			for _, segment in ipairs(selectedSegment and selectedSegment.category.segments or {}) do
				values[#values + 1] = {value = segment.id, text = segment.label}
			end
			return values
		end, get = function() return selectedSegment and selectedSegment.id end, set = function(id)
			for _, segment in ipairs(segmentOrder) do
				if segment.id == id then
					selectSegment(segment)
					return
				end
			end
		end},
		{kind = "choice", values = {{value = 5, text = limitLabel(5)}, {value = 10, text = limitLabel(10)}, {value = 20, text = limitLabel(20)}, {value = 0, text = limitLabel(0)}},
			get = function() return DBM.Options.DebugLogMaxSegments end, set = function(limit)
				DBM.Options.DebugLogMaxSegments = limit
				pruneSegments()
			end},
		{kind = "choice", values = {{value = 1, text = DBM_CORE_L.DEBUG_LOG_LEVEL:format(1)}, {value = 2, text = DBM_CORE_L.DEBUG_LOG_LEVEL:format(2)}, {value = 3, text = DBM_CORE_L.DEBUG_LOG_LEVEL:format(3)}},
			get = function() return DBM.Options.LogFilterLevel2 end, set = function(level)
				DBM.Options.LogFilterLevel2 = level
				module:OnLogFilterLevelChanged()
			end},
		{kind = "choice", values = {{value = "auto", text = openingLabel("auto")}, {value = "pull", text = openingLabel("pull")}, {value = "any", text = openingLabel("any")}},
			get = function() return DBM.Options.DebugLogOpenMode end, set = function(mode) DBM.Options.DebugLogOpenMode = mode end},
		{kind = "button", label = function()
			return selectedSegment and selectedSegment.encounterID and DBM_CORE_L.DEBUG_LOG_CLEAR_PULL or DBM_CORE_L.DEBUG_LOG_CLEAR_SEGMENT
		end, enabled = function() return selectedSegment ~= nil end, onClick = clearSelectedSegment},
		{kind = "button", label = DBM_CORE_L.DEBUG_LOG_CLEAR_ALL, onClick = function() clearAll(true) end},
		{label = DBM_CORE_L.DEBUG_LOG_AUTO_CAPTURE, get = function() return DBM.Options.DebugLogAutoScreenshot end,
			set = function(on)
				DBM.Options.DebugLogAutoScreenshot = on
				-- screenshots not taken yet aren't
				if not on then
					if exportScheduled then
						DBM:Unschedule(exportFinishedSegment)
						exportScheduled = false
					end
					if autoExport then autoExport:CancelWrite() end
				end
			end},
	}

	-- Attribution follows public event ownership, never spell metadata or same-frame proximity.
	do
		local context
		local refreshScheduled, dirtySegment, dirtyEntries

		local function valid(entry)
			return entry and entry.segment == activeSegment and entry.generation == activeSegment.dispatchGeneration
		end

		local function retained(entry)
			return entry and entry.generation == entry.segment.dispatchGeneration
		end

		local function callInContext(nextContext, func, ...)
			local previous = context
			context = nextContext
			local function finish(ok, ...)
				context = previous
				if not ok then error((...), 0) end
				return ...
			end
			return finish(pcall(func, ...))
		end

		local function refreshDispatchWindow()
			refreshScheduled = false
			if dirtySegment == selectedSegment and captureSegment == selectedSegment then
				if capture.Replace then
					for entry in pairs(dirtyEntries) do
						if retained(entry) then
							for _, index in ipairs(entry.lines) do
								local number = captureRecords[index]
								if number then
									local ok, problem = replaceLine(capture, number, logLine(selectedSegment, index))
									if not ok then error("Debug log record update failed: " .. problem) end
								end
							end
						end
					end
				else
					refreshWindow(true)
				end
			end
			dirtySegment, dirtyEntries = nil, nil
		end

		local function markDirty(entry)
			if entry.segment ~= selectedSegment or captureSegment ~= selectedSegment or not windowShown() then return end
			if dirtySegment ~= entry.segment then dirtyEntries = {} end
			dirtySegment = entry.segment
			dirtyEntries[entry] = true
			if not refreshScheduled then
				refreshScheduled = true
				callInContext(false, DBM.Schedule, DBM, 0, refreshDispatchWindow)
			end
		end

		local function newEntry(eventID)
			return {segment = activeSegment, generation = activeSegment.dispatchGeneration, eventID = eventID, kind = eventID and "timeline" or "warning",
				lines = {}}
		end

		local function newDelivery(entry, hardcoded, kind, state)
			return {entry = entry, hardcoded = hardcoded, kind = kind, state = state, actions = {}, seen = {}, pending = 0}
		end

		local function record(delivery, event, spellID, modID)
			if not delivery or not valid(delivery.entry) then return end
			-- These are module-owned callback identifiers, not Blizzard's secret spell identity.
			if DBM:issecretvalue(spellID) or DBM:issecretvalue(modID) then return end
			local action = sformat("%s spellID %s mod %s", event, tostring(spellID), tostring(modID))
			if not delivery.seen[action] then
				delivery.seen[action] = true
				delivery.actions[#delivery.actions + 1] = action
				markDirty(delivery.entry)
			end
		end

		local function invokeHandler(mod, event, ...)
			local handler = mod[event]
			if handler then handler(mod, ...) end
			if mod.OnEvent then mod:OnEvent(event, ...) end
		end

		function startDispatchRecognition()
			if not isRetail then return end

			function private.debugDispatchEvent(event, dispatch, isUnitEvent, ...)
				local entry, delivery
				if activeSegment then
					if event == "ENCOUNTER_WARNING" then
						entry = newEntry()
					elseif event == "ENCOUNTER_TIMELINE_EVENT_ADDED" or event == "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" then
						local arg1 = ...
						local eventID = event == "ENCOUNTER_TIMELINE_EVENT_ADDED" and arg1.id or arg1
						entry = activeSegment.dispatchTimelines[eventID]
						if not entry then
							entry = newEntry(eventID)
							activeSegment.dispatchTimelines[eventID] = entry
						end
						entry.state = C_EncounterTimeline.GetEventState(eventID)
						entry.bugged = private.buggedBlizzardTimers and private.buggedBlizzardTimers[eventID] or entry.bugged
					end
					if entry then
						local kind = event == "ENCOUNTER_TIMELINE_EVENT_ADDED" and "added" or event == "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" and "state" or "warning"
						delivery = newDelivery(entry, DBM.Options.IgnoreBlizzAPI == true, kind, entry.state)
						if kind == "added" then
							entry.addedDelivery = entry.addedDelivery or delivery
						elseif kind == "state" and (entry.state == 2 or entry.state == 3) then
							entry.finishedDelivery = delivery
						end
					end
				end
				local function finish(ok, err)
					if entry and entry.eventID and private.buggedBlizzardTimers and private.buggedBlizzardTimers[entry.eventID] and not entry.bugged then
						entry.bugged = true
						markDirty(entry)
					end
					if not ok then error(err, 0) end
				end
				-- Unrelated nested events clear attribution rather than borrowing their caller's ID.
				finish(pcall(callInContext, entry and {entry = entry, delivery = delivery} or false, dispatch, event, isUnitEvent, ...))
			end

			function private.debugDispatchHandler(mod, event, ...)
				local nextContext = context and {entry = context.entry, mod = mod, delivery = context.delivery} or false
				callInContext(nextContext, invokeHandler, mod, event, ...)
			end

			function private.debugDispatchLog()
				if context and valid(context.entry) and context.mod == DBM then
					local receipt = context.delivery
					receipt.bugged = context.entry.bugged
					local index = #currentSegment.lines
					currentSegment.dispatchLines[index] = receipt
					context.entry.lines[#context.entry.lines + 1] = index
					markDirty(context.entry)
				end
			end

			function private.debugDispatchFallback()
				if context and valid(context.entry) and context.mod == DBM then
					context.delivery.fallback = true
					markDirty(context.entry)
				end
			end

			function private.debugDispatchTimerUpdated()
				if context and valid(context.entry) and context.mod == DBM then
					context.delivery.timerUpdated = true
					markDirty(context.entry)
				end
			end

			function private.debugDispatchRecovery(eventInfo, remaining)
				local source = context and context.delivery
				if not activeSegment then
					return DBM:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo, remaining)
				end
				local entry = activeSegment.dispatchTimelines[eventInfo.id]
				if not entry then
					entry = newEntry(eventInfo.id)
					activeSegment.dispatchTimelines[eventInfo.id] = entry
				end
				entry.state = C_EncounterTimeline.GetEventState(eventInfo.id)
				local delivery = newDelivery(entry, false, "added", entry.state)
				local result = callInContext({entry = entry, mod = DBM, delivery = delivery}, DBM.ENCOUNTER_TIMELINE_EVENT_ADDED, DBM, eventInfo, remaining)
				if delivery.fallback and source and valid(source.entry) then
					source.fallback = true
					markDirty(source.entry)
				end
				return result
			end

			function private.debugSelectTimeline(eventID, mod, finish)
				if not context or context.mod ~= mod or not activeSegment then return end
				local entry = activeSegment.dispatchTimelines[eventID]
				if not entry then
					entry = newEntry(eventID)
					activeSegment.dispatchTimelines[eventID] = entry
				end
				local delivery = context.delivery
				if entry ~= context.entry then
					delivery = finish and entry.finishedDelivery or entry.addedDelivery
					delivery = delivery or entry.addedDelivery
				elseif delivery and delivery.kind == "added" then
					entry.addedDelivery = delivery
				end
				context = {entry = entry, mod = mod, delivery = delivery, warning = context.warning or (context.entry.kind == "warning" and context.delivery)}
			end

			function private.debugDispatchOutput(event, ...)
				if not context or not valid(context.entry) then return end
				local delivery = context.delivery
				if event == "DBM_TimerPause" or event == "DBM_TimerResume" then
					local timerID = ...
					if context.mod == DBM and delivery and delivery.kind == "state"
						and ((event == "DBM_TimerPause" and delivery.state == 1) or (event == "DBM_TimerResume" and delivery.state == 0))
						and not DBM:issecretvalue(timerID) and private.hardCodedTimerEvents
						and private.hardCodedTimerEvents[timerID] == context.entry.eventID then
						private.debugDispatchTimerUpdated()
					end
					return
				end
				local spellID, modID
				if event == "DBM_TimerBegin" then
					local timerID, _, _, _, _, spell, _, mod = ...
					spellID, modID = spell, mod
					if DBM:issecretvalue(timerID) then return end
					local eventID = private.hardCodedTimerEvents and private.hardCodedTimerEvents[timerID]
					if eventID then
						local entry = activeSegment.dispatchTimelines[eventID]
						if not valid(entry) then return end
						if entry ~= context.entry then delivery = entry.addedDelivery end
					end
				elseif event == "DBM_Announce" then
					local _, _, _, spell, mod = ...
					spellID, modID = spell, mod
				else
					return
				end
				if not context.mod or DBM:issecretvalue(modID) or modID ~= context.mod.id then return end
				record(delivery, event, spellID, modID)
				if context.warning and context.warning ~= delivery then record(context.warning, event, spellID, modID) end
			end

			function private.debugDispatchCallback(func, ...)
				callInContext(false, securecall, func, ...)
			end

			function private.debugCaptureDispatch(target, mod)
				if not context or not context.delivery or not valid(context.entry) or (mod and context.mod ~= mod) then return end
				target.debugDispatchContext = {entry = context.entry, mod = context.mod, delivery = context.delivery, warning = context.warning}
				context.delivery.pending = context.delivery.pending + 1
				markDirty(context.entry)
			end

			function private.debugReleaseDispatch(target)
				local captured = target.debugDispatchContext
				target.debugDispatchContext = nil
				if captured and retained(captured.entry) then
					captured.delivery.pending = captured.delivery.pending - 1
					markDirty(captured.entry)
				end
			end

			function private.debugDispatchTask(task)
				local captured = task.debugDispatchContext
				private.debugReleaseDispatch(task)
				local function finish(ok, err)
					if not ok then error(err, 0) end
				end
				finish(pcall(callInContext, captured and valid(captured.entry) and captured or false,
					task.func, unpack(task, 1, task.n)))
			end

			function private.debugDispatchQueued(captured, object, ...)
				local warning = context and context.entry.kind == "warning" and context.delivery
				local delivery = captured and valid(captured.entry) and captured.delivery or warning
				return callInContext(delivery and {entry = delivery.entry, delivery = delivery, warning = warning, mod = object.mod} or false,
					object.Show, object, ...)
			end
		end

		function stopDispatchRecognition()
			context = nil
			private.debugDispatchEvent = nil
			private.debugDispatchHandler = nil
			private.debugDispatchLog = nil
			private.debugDispatchFallback = nil
			private.debugDispatchTimerUpdated = nil
			private.debugDispatchRecovery = nil
			private.debugSelectTimeline = nil
			private.debugDispatchOutput = nil
			private.debugDispatchCallback = nil
			private.debugCaptureDispatch = nil
			private.debugReleaseDispatch = nil
			private.debugDispatchTask = nil
			private.debugDispatchQueued = nil
			if refreshScheduled then DBM:Unschedule(refreshDispatchWindow) end
			refreshScheduled, dirtySegment, dirtyEntries = false, nil, nil
		end
	end

	local function getFightTime()
		if not debugLogFightStartTime then return nil end
		return mfloor((GetTime() - debugLogFightStartTime) * 100 + 0.5) / 100
	end

	exportFinishedSegment = function(finished)
		exportScheduled = false
		if not DBM.Options.DebugMode or not DBM.Options.DebugLogAutoScreenshot then return end
		local ok, err = pcall(function()
			autoExport = buildCapture(finished, DBM.Options.LogFilterLevel2)
			autoExport:Write(onExport)
		end)
		if not ok then
			autoExport = nil
			DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_EXPORT_FAILED:format(tostring(err)))
		end
	end

	function private:StartDebugLogFight(encounterID, name, difficulty)
		-- the last pull's automatic export stops at the next pull
		if exportScheduled then
			DBM:Unschedule(exportFinishedSegment)
			exportScheduled = false
		end
		if autoExport then autoExport:CancelWrite() end
		debugLogFightStartTime = GetTime()
		if DBM.Options and DBM.Options.DebugMode then
			activeSegment = newSegment(encounterID, name, difficulty, debugLogFightStartTime)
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
		refreshWindow()
		if DBM.Options.DebugMode and DBM.Options.DebugLogAutoScreenshot and LibExfiltrator and #finished.indices[DBM.Options.LogFilterLevel2] > 0 then
			exportScheduled = true
			DBM:Schedule(0, exportFinishedSegment, finished)
		end
	end

	function appendToDebugLog(text, logLevel)
		if not currentSegment or (currentSegment.encounterID and not activeSegment) then
			newSegment("general", DBM_CORE_L.DEBUG_LOG_GENERAL)
		end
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
		-- an open window shows new lines of its segment; a closed one gets a new capture when it opens
		if captureSegment == currentSegment and (logLevel or 1) <= captureLevel and windowShown() then
			captureRecords[#lines] = addLine(capture, text)
		end
	end

	function showDebugLog()
		if not DBM.Options or not DBM.Options.DebugMode then return end
		if not LibExfiltrator then
			DBM:AddMsg(DBM_CORE_L.DEBUG_LOG_NO_LIBRARY)
			return
		end
		if windowShown() then
			refreshWindow()
			return
		end
		local level = DBM.Options.LogFilterLevel2
		capture, captureRecords = buildCapture(selectedSegment, level)
		captureSegment, captureLevel = selectedSegment, level
		capture:Preview(windowOptions)
	end

	function hideDebugLog()
		if capture then capture:HidePreview() end
	end

	function DBM:ToggleDebugLog()
		if DBM.Options and not DBM.Options.DebugMode then return end
		if not windowShown() then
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
		refreshWindow()
	end

	function module:UpdateDebugLogStateFromDebugMode()
		if not DBM.Options then return end
		if DBM.Options.DebugMode then
			startDispatchRecognition()
			pruneSegments()
			refreshWindow()
		else
			stopDispatchRecognition()
			if exportScheduled then
				DBM:Unschedule(exportFinishedSegment)
				exportScheduled = false
			end
			if autoExport then autoExport:CancelWrite() end
			if capture then capture:CancelWrite() end
			hideDebugLog()
			clearAll(false)
			capture, captureSegment, captureLevel, captureRecords = nil, nil, nil, nil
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

	function module:UNIT_DIED(unitGUID)
		if #private.getInCombat() == 0 then return end
		if not DBM:IsCreatureGUID(unitGUID) then return end
		DBM:Debug("|c00D8B4FEUNIT_DIED|r fired: "..unitGUID, 3, nil, nil, true, true, 2)
	end

	--function module:UNIT_COMBAT(uId, action, flagText, amount, schoolMask)
	--	local inCombat = private.getInCombat()
	--	if #inCombat == 0 then return end
	--	if private.isForever and uId == "focus" and UnitIsUnit("focus", "target") then return end
	--	DBM:Debug(string.format("|c00D8B4FEUNIT_COMBAT|r fired for %s: %s [Action:%s FlagText:%s Amount:%s SchoolMask:%s]%s", uId, UnitName(uId) or "?", action, flagText, amount, schoolMask, unitDetails(uId)), 3, nil, nil, true, true, 3)
	--end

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

	function module:UNIT_SPELLCAST_INTERRUPTED(uId, _, spellId)
		if isDuplicateTarget(uId) then return end
		local spellName = DBM:GetSpellName(spellId) or "?"
		DBM:Debug("|c0069CCF0UNIT_SPELLCAST_INTERRUPTED|r fired for "..uId..": "..(UnitName(uId) or "?").."'s "..spellName.." ("..spellId..")"..unitDetails(uId), 4, nil, nil, true, true, 2)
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
					"UNIT_SPELLCAST_INTERRUPTED boss1 boss2 boss3 boss4 boss5 target",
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
					"UNIT_FLAGS boss1 boss2 boss3 boss4 boss5"
					--"UNIT_COMBAT boss1 boss2 boss3 boss4 boss5"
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
						--UNIT_COMBAT = true,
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
					self:RegisterShortTermEvents("UNIT_FLAGS target focus", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED")
					for i = 1, 40 do
						local uId = "nameplate"..i
						if UnitExists(uId) then self:NAME_PLATE_UNIT_ADDED(uId, true) end
					end
				end
			end
			if isRetail or private.isForever then
				self:RegisterShortTermEvents("UNIT_DIED_UNFILTERED")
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
