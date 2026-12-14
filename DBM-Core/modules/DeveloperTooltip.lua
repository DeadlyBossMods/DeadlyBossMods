local DBM = DBM
local L = DBM_CORE_L

-- Use the full GUID from /dump UnitGUID("player") so the badge follows the exact character.
local developerCharacters = {
	["Player-5149-04564413"] = true,
	["Player-6921-071A59E1"] = true,
}

local badgeAdded

local function addDeveloperBadge(tooltip, guid)
	if tooltip ~= GameTooltip or tooltip:IsForbidden() or badgeAdded then return end
	if DBM:issecretvalue(guid) then return end

	if guid == nil then
		local _, unit = tooltip:GetUnit()
		if DBM:issecretvalue(unit) or type(unit) ~= "string" then return end

		-- UnitGUID can throw for compound unit tokens on clients with secret unit identities.
		local ok
		ok, guid = pcall(UnitGUID, unit)
		if not ok or DBM:issecretvalue(guid) then return end
	end

	if not developerCharacters[guid] then return end
	tooltip:AddLine([[|TInterface\AddOns\DBM-Core\textures\dbm_airhorn:0|t ]] .. L.DEVELOPER_TOOLTIP, 207 / 255, 159 / 255, 1)
	badgeAdded = true
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_ENTERING_WORLD")
loader:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	GameTooltip:HookScript("OnTooltipCleared", function()
		badgeAdded = nil
	end)

	-- Some Classic clients expose the processor but populate this tooltip through its script.
	if GameTooltip:HasScript("OnTooltipSetUnit") then
		GameTooltip:HookScript("OnTooltipSetUnit", addDeveloperBadge)
	elseif TooltipDataProcessor and Enum.TooltipDataType then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip, data)
			if DBM:issecretvalue(data) or type(data) ~= "table" or (issecrettable and issecrettable(data)) then return end
			addDeveloperBadge(tooltip, data.guid)
		end)
	end
end)
