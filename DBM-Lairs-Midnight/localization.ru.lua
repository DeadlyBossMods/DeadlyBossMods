if GetLocale() ~= "ruRU" then return end
local L

---------------------------
-- Kith'ix
---------------------------
L = DBM:GetModLocalization(2896)

L:SetOptionLocalization({
	warnAddCasts = "Общие предупреждения о заклинаниях и целях, пока активны большие адды"
})
