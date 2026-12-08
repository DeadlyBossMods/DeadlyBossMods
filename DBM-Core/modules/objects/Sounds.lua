local private = select(2, ...)

local tinsert, unpack = table.insert, unpack

local CL = DBM_COMMON_L

---@class DBM
local DBM = DBM

do
	local counts = {
		{	text	= "Corsica",value 	= "Corsica", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Corsica\\", max = 10},
		{	text	= "Koltrane",value 	= "Kolt", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Kolt\\", max = 10},
		{	text	= "Smooth",value 	= "Smooth", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Smooth\\", max = 10},
		{	text	= "Smooth (Reverb)",value 	= "SmoothR", path = "Interface\\AddOns\\DBM-Core\\Sounds\\SmoothReverb\\", max = 10},
		{	text	= "Pewsey",value 	= "Pewsey", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Pewsey\\", max = 10},
		{	text	= "Bear (Child)",value = "Bear", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Bear\\", max = 10},
		{	text	= "Moshne",	value 	= "Mosh", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Mosh\\", max = 5},
		{	text	= "Karl (deDE)",value = "Karl", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Karl\\", max = 10},
		{	text	= "Franziska (deDE)",value = "Franziska", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Franziska\\", max = 10},
		{	text	= "Mateo (esES)",value = "Mateo", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Mateo\\", max = 10},
		{	text	= "Fernanda (esES)",value = "Fernanda", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Fernanda\\", max = 10},
		{	text	= "Juan (esMX)",value = "Juan", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Juan\\", max = 10},
		{	text	= "Isabel (esMX)",value = "Isabel", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Isabel\\", max = 10},
		{	text	= "Jérémy (frFR)",value = "Jeremy", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Jeremy\\", max = 10},
		{	text	= "Élise (frFR)",value = "Elise", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Elise\\", max = 10},
		{	text	= "도현원 (koKR)",value = "Dohyunwon", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Dohyunwon\\", max = 10},
		{	text	= "하민지 (koKR)",value = "Haminji", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Haminji\\", max = 10},
		{	text	= "Александр (ruRU)",value = "Alexander", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Alexander\\", max = 10},
		{	text	= "Надежда (ruRU)",value = "Nadezhda", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Nadezhda\\", max = 10},
		{	text	= "瑞辰 (zhCN)",value = "Ruichen", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Ruichen\\", max = 10},
		{	text	= "纯如 (zhCN)",value = "Chunru", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Chunru\\", max = 10},
		{	text	= "浩 (zhTW)",value = "Hao", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Hao\\", max = 10},
		{	text	= "玲 (zhTW)",value = "Ling", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Ling\\", max = 10},
		{	text	= "Anshlun (ptBR)",value = "Anshlun", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Anshlun\\", max = 10},
		{	text	= "Neryssa (ptBR)",value = "Neryssa", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Neryssa\\", max = 10},
	}
	--Countdown audio that's been specifically edited to be a single 5/3 second count file
	local midnightCounts = {
		{	text	= "Corsica",value 	= "Corsica", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Corsica\\", max = 10},
		{	text	= "Koltrane",value 	= "Kolt", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Kolt\\", max = 10},
		{	text	= "Smooth",value 	= "Smooth", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Smooth\\", max = 10},
		{	text	= "Smooth (Reverb)",value 	= "SmoothR", path = "Interface\\AddOns\\DBM-Core\\Sounds\\SmoothReverb\\", max = 10},
	}
	local hasCached = false
	local cachedTable
	---@deprecated Use new utility functions. Midnight sounds cannot be added injectinginto DBM.Counts at all!
	DBM.Counts = counts

	function DBM:GetCountSounds()
		if not hasCached then
			cachedTable = {unpack((private.isRetail or private.isForever) and midnightCounts or counts)}
		end
		return cachedTable
	end

	---comment
	---@param text string
	---@param value string
	---@param path string
	---@param max number? Max count value 1-10 for classic and 1-5 for midnight
	---@param isMidnightCompatible boolean? Pass this ONLY if your count pack supports "fivecount.ogg" or "threecount.ogg"
	function DBM:AddCountSound(text, value, path, max, isMidnightCompatible)
		if isMidnightCompatible and (private.isRetail or private.isForever) then
			tinsert(midnightCounts, {
				text	= text,
				value	= value or text,
				path	= path,
				max		= max or 10
			})
		else
			tinsert(counts, {
				text	= text,
				value	= value or text,
				path	= path,
				max		= max or 10
			})
		end
		hasCached = false
	end
end

do
	local victory = {
		{text = CL.NONE,value  = "None"},
		{text = CL.RANDOM,value  = "Random"},
		{text = "Blakbyrd: FF Fanfare",value = "Interface\\AddOns\\DBM-Core\\sounds\\Victory\\bbvictory.ogg", length=4},
		{text = "SMG: FF Fanfare",value = "Interface\\AddOns\\DBM-Core\\sounds\\Victory\\SmoothMcGroove_Fanfare.ogg", length=4},
	}
	local hasCached = false
	local cachedTable
	---@deprecated Use new utility functions
	DBM.Victory = victory

	function DBM:GetVictorySounds()
		if not hasCached then
			cachedTable = {unpack(victory)}
		end
		return cachedTable
	end

	function DBM:AddVictorySound(text, value, length)
		tinsert(victory, {
			text	= text,
			value	= value,
			length	= length
		})
		hasCached = false
	end
end

do
	local defeat

	if private.isRetail then
		defeat = {
			{text = CL.NONE,value  = "None"},
			{text = CL.RANDOM,value  = "Random"},
			{text = "Alizabal: Incompetent Raiders",value = 572130, length=4},--"Sound\\Creature\\ALIZABAL\\VO_BH_ALIZABAL_RESET_01.ogg"
			{text = "Bwonsamdi: Over Your Head",value = 2016732, length=4},--"Sound\\Creature\\bwonsamdi\\vo_801_bwonsamdi_35_m.ogg"
			{text = "Bwonsamdi: Pour Little Thing",value = 2016734, length=4},--"Sound\\Creature\\bwonsamdi\\vo_801_bwonsamdi_37_m.ogg"
			{text = "Bwonsamdi: Impressive Death",value = 2016735, length=4},--"Sound\\Creature\\bwonsamdi\\vo_801_bwonsamdi_38_m.ogg"
			{text = "Bwonsamdi: All That Armor",value = 2016747, length=4},--"Sound\\Creature\\bwonsamdi\\vo_801_bwonsamdi_50_m.ogg"
			{text = "Kologarn: You Fail",value = 553345, length=4},--"Sound\\Creature\\Kologarn\\UR_Kologarn_Slay02.ogg"
			{text = "Hodir: Tragic",value = 552023, length=4},--"Sound\\Creature\\Hodir\\UR_Hodir_Slay01.ogg"
			{text = "Scrollsage Nola: Cycle",value = 2015891, length=4},--"sound/creature/scrollsage_nola/vo_801_scrollsage_nola_34_f.ogg"
			{text = "Thorim: Failures",value = 562111, length=4},--"Sound\\Creature\\Thorim\\UR_Thorim_P1Wipe01.ogg"
			{text = "Valithria: Failures",value = 563333, length=4},--"Sound\\Creature\\ValithriaDreamwalker\\IC_Valithria_Berserk01.ogg"
			{text = "Yogg-Saron: Laugh",value = 564859, length=4},--"Sound\\Creature\\YoggSaron\\UR_YoggSaron_Slay01.ogg"
		}
	elseif private.isCata or private.isMop then
		defeat = {
			{text = CL.NONE,value  = "None"},
			{text = CL.RANDOM,value  = "Random"},
			{text = "Alizabal: Incompetent Raiders",value = 572130, length=4},--"Sound\\Creature\\ALIZABAL\\VO_BH_ALIZABAL_RESET_01.ogg"
			{text = "Kologarn: You Fail",value = 553345, length=4},--"Sound\\Creature\\Kologarn\\UR_Kologarn_Slay02.ogg"
			{text = "Hodir: Tragic",value = 552023, length=4},--"Sound\\Creature\\Hodir\\UR_Hodir_Slay01.ogg"
			{text = "Thorim: Failures",value = 562111, length=4},--"Sound\\Creature\\Thorim\\UR_Thorim_P1Wipe01.ogg"
			{text = "Valithria: Failures",value = 563333, length=4},--"Sound\\Creature\\ValithriaDreamwalker\\IC_Valithria_Berserk01.ogg"
			{text = "Yogg-Saron: Laugh",value = 564859, length=4},--"Sound\\Creature\\YoggSaron\\UR_YoggSaron_Slay01.ogg"
		}
	elseif private.isWrath then
		defeat = {
			{text = CL.NONE,value  = "None"},
			{text = CL.RANDOM,value  = "Random"},
			{text = "Kologarn: You Fail",value = 553345, length=4},--"Sound\\Creature\\Kologarn\\UR_Kologarn_Slay02.ogg"
			{text = "Hodir: Tragic",value = 552023, length=4},--"Sound\\Creature\\Hodir\\UR_Hodir_Slay01.ogg"
			{text = "Thorim: Failures",value = 562111, length=4},--"Sound\\Creature\\Thorim\\UR_Thorim_P1Wipe01.ogg"
			{text = "Valithria: Failures",value = 563333, length=4},--"Sound\\Creature\\ValithriaDreamwalker\\IC_Valithria_Berserk01.ogg"
			{text = "Yogg-Saron: Laugh",value = 564859, length=4},--"Sound\\Creature\\YoggSaron\\UR_YoggSaron_Slay01.ogg"
		}
	else
		defeat = {
			{text = CL.NONE,value  = "None"},
			{text = CL.RANDOM,value  = "Random"},
		}
	end

	local hasCached = false
	local cachedTable
	---@deprecated Use new utility functions
	DBM.Defeat = defeat

	function DBM:GetDefeatSounds()
		if not hasCached then
			cachedTable = {unpack(defeat)}
		end
		return cachedTable
	end

	function DBM:AddDefeatSound(text, value, length)
		tinsert(defeat, {
			text	= text,
			value	= value,
			length	= length
		})
		hasCached = false
	end
end

do
	-- Filtered list of media assigned to dungeon/raid background music catagory
	local dungeonMusic = {
		{text = CL.NONE,value  = "None"},
		{text = CL.RANDOM,value  = "Random"},
	}

	local hasCached = false
	local cachedTable
	---@deprecated Use new utility functions
	DBM.DungeonMusic = dungeonMusic

	function DBM:GetDungeonMusic()
		if not hasCached then
			cachedTable = {unpack(dungeonMusic)}
		end
		return cachedTable
	end

	function DBM:AddDungeonMusic(text, value, length)
		tinsert(dungeonMusic, {
			text	= text,
			value	= value,
			length	= length
		})
		hasCached = false
	end
end

do
	-- Filtered list of media assigned to boss/encounter background music catagory
	local battleMusic = {
		{text = CL.NONE,value  = "None"},
		{text = CL.RANDOM,value  = "Random"},
	}

	local hasCached = false
	local cachedTable
	---@deprecated Use new utility functions
	DBM.BattleMusic = battleMusic

	function DBM:GetBattleMusic()
		if not hasCached then
			cachedTable = {unpack(battleMusic)}
		end
		return cachedTable
	end

	function DBM:AddBattleMusic(text, value, length)
		tinsert(battleMusic, {
			text	= text,
			value	= value,
			length	= length
		})
		hasCached = false
	end
end

do
	-- Contains all music media, period
	local music = {
		{text = CL.NONE,value  = "None"},
		{text = CL.RANDOM,value  = "Random"},
	}
	local hasCached = false
	local cachedTable
	---@deprecated Use new utility functions
	DBM.Music = music

	function DBM:GetMusic()
		if not hasCached then
			cachedTable = {unpack(music)}
		end
		return cachedTable
	end

	function DBM:AddMusic(text, value, length)
		tinsert(music, {
			text	= text,
			value	= value,
			length	= length
		})
		hasCached = false
	end
end

do
	local rotationPending, rotationDungeon = false, nil
	local playlist, playlistCombined
	local advanceMusic

	---@param dungeon boolean? Cancel only this music context when specified.
	function DBM:CancelEventMusicRotation(dungeon)
		if dungeon == nil or dungeon == rotationDungeon then
			if rotationPending then self:Unschedule(advanceMusic) end
			rotationPending = false
			rotationDungeon = nil
			playlist, playlistCombined = nil, nil
		end
	end

	---@param value string|number
	---@param dungeon boolean
	---@param previous string|number?
	---@return string|number? path
	function DBM:PlayEventMusic(value, dungeon, previous)
		if not previous then self:CancelEventMusicRotation() end
		local path, length
		if value == "Random" then
			if self.Options.EventMusicRandomNext then
				if not playlist or #playlist == 0 or playlistCombined ~= self.Options.EventSoundMusicCombined then
					local list = self.Options.EventSoundMusicCombined and self:GetMusic() or (dungeon and self:GetDungeonMusic() or self:GetBattleMusic())
					playlist = {}
					playlistCombined = self.Options.EventSoundMusicCombined
					for i = 3, #list do
						local track = list[i]
						if type(track.length) == "number" and track.length > 0 and track.length < math.huge then
							playlist[#playlist + 1] = track
						end
					end
					for i = #playlist, 2, -1 do
						local j = fastrandom(1, i)
						playlist[i], playlist[j] = playlist[j], playlist[i]
					end
					-- Avoid repeating the last song at the boundary between shuffled cycles.
					if #playlist > 1 and playlist[#playlist].value == previous then
						local j = fastrandom(1, #playlist - 1)
						playlist[#playlist], playlist[j] = playlist[j], playlist[#playlist]
					end
				end
				local track = table.remove(playlist)
				if track then
					path, length = track.value, track.length
				else
					self:CancelEventMusicRotation()
					self:Debug("No random music tracks with a valid length", 2)
					if self.Options.musicPlaying then
						StopMusic()
						self.Options.musicPlaying = nil
					end
				end
			else
				local list = self.Options.EventSoundMusicCombined and self:GetMusic() or (dungeon and self:GetDungeonMusic() or self:GetBattleMusic())
				if #list >= 3 then path = list[fastrandom(3, #list)].value end
			end
		else
			path = value
		end
		if path and path ~= "MISSING" then
			PlayMusic(path)
			self.Options.musicPlaying = true
			self:Debug((dungeon and "Starting Dungeon music with file: " or "Starting combat music with file: ") .. path)
			if length then
				rotationPending = true
				rotationDungeon = dungeon
				self:Schedule(length, advanceMusic, dungeon, path)
			end
		end
		if path ~= "MISSING" then return path end
	end

	advanceMusic = function(dungeon, previous)
		rotationPending = false
		local option = dungeon and DBM.Options.EventSoundDungeonBGM or DBM.Options.EventSoundMusic
		if DBM.Options.EventMusicRandomNext and DBM.Options.musicPlaying and option == "Random" then
			DBM:PlayEventMusic(option, dungeon, previous)
		else
			DBM:CancelEventMusicRotation()
		end
	end
end
