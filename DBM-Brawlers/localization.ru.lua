if GetLocale() ~= "ruRU" then return end

local L

--------------
-- Brawlers --
--------------
L= DBM:GetModLocalization("BrawlersGeneral")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: Общее"
})

L:SetWarningLocalization({
	warnQueuePosition2	= "Позиция в очереди: %d",
	specWarnYourNext	= "Вы следующий!",
	specWarnYourTurn	= "Ваш выход!",
	specWarnRumble		= "Разборка!"
})

L:SetOptionLocalization({
	warnQueuePosition2	= "Предупреждение о Вашей позиции в очереди",
	specWarnYourNext	= "Спецпредупреждение, когда Вы следующий в очереди",
	specWarnYourTurn	= "Спецпредупреждение о начале Вашего боя",
	specWarnRumble		= "Спецпредупреждение о начале разборки",
	SpectatorMode		= "Предупреждения/таймеры в режиме зрителя<br/>(личные спецпредупреждения зрителям не показываются)",
	SpeakOutQueue		= "Голосовое объявление позиции в очереди",
	NormalizeVolume2	= "Выравнивать громкость канала DIALOG по каналу SFX в Бойцовской гильдии<br/>(чтобы крики не были слишком громкими)"
})

L:SetMiscLocalization({
	Bizmo			= "Бизмо",--Альянс
	Bazzelflange	= "Босси Кософланж",--Орда
	--Alliance pre berserk
	BizmoIgnored	= "У нас нет целой ночи. Поторопитесь уже!",
	BizmoIgnored2	= "Вы чувствуете запах дыма?",
	BizmoIgnored3	= "Я думаю, пришло время объявить этот бой.",
	BizmoIgnored4	= "Здесь становится жарко? Или это только у меня?",
	BizmoIgnored5	= "Приближается огонь!",
	BizmoIgnored6	= "Я думаю, что мы видели уже достаточно. Я прав?",
	BizmoIgnored7	= "Знаете, у нас есть целый список людей, которые хотят драться.",
	--Horde pre berserk
	BazzelIgnored	= "Ребята! Поторопитесь уже!",
	BazzelIgnored2	= "Ооо... Я чувствую запах дыма...",
	BazzelIgnored3	= "Время почти вышло!",
	BazzelIgnored4	= "Здесь становится жарко?",
	BazzelIgnored5	= "Огонь приближается!",
	BazzelIgnored6	= "Давайте продолжим движение!",
	BazzelIgnored7	= "Хорошо, хорошо. У нас тут очередь, знаете ли.",
	--I wish there was a better way to do this....so much localizing. :(
	Rank1			= "1-го ранга",
	Rank2			= "2-го ранга",
	Rank3			= "3-го ранга",
	Rank4			= "4-го ранга",
	Rank5			= "5-го ранга",
	Rank6			= "6-го ранга",
	Rank7			= "7-го ранга",
	Rank8			= "8-го ранга",
--	Rank9			= "9-го ранга",
--	Rank10			= "10-го ранга",
	Rumbler			= "Разборка",
	Proboskus		= "Ух ты!... Мне тебя жаль, но, похоже, тебе придется сразиться с Носатиком.",--Альянс
	Proboskus2		= "Ха-ха-ха! Какая у вас плохая удача! Это Носатик! Аххх ха-ха-ха! У меня есть двадцать пять золотых, в которых написано, что ты умрешь в огне!"--Орда
})

------------
-- Rank 1 --
------------
L= DBM:GetModLocalization("BrawlRank1")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 1 ранг"
})

------------
-- Rank 2 --
------------
L= DBM:GetModLocalization("BrawlRank2")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 2 ранг"
})

L:SetOptionLocalization({
	SetIconOnBlat	= "Метка (череп) на настоящего Блэта"
})

L:SetMiscLocalization({
	Sand			= "Песок"
})

------------
-- Rank 3 --
------------
L= DBM:GetModLocalization("BrawlRank3")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 3 ранг"
})

------------
-- Rank 4 --
------------
L= DBM:GetModLocalization("BrawlRank4")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 4 ранг"
})

------------
-- Rank 5 --
------------
L= DBM:GetModLocalization("BrawlRank5")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 5 ранг"
})

------------
-- Rank 6 --
------------
L= DBM:GetModLocalization("BrawlRank6")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 6 ранг"
})

------------
-- Rank 7 --
------------
L= DBM:GetModLocalization("BrawlRank7")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 7 ранг"
})

--[[
------------
-- Rank 8 --
------------
L= DBM:GetModLocalization("BrawlRank8")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 8 ранг"
})

------------
-- Rank 9 --
------------
L= DBM:GetModLocalization("BrawlRank9")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: 9 ранг"
})
--]]

-------------
-- Brawlers: Rumble --
-------------
L= DBM:GetModLocalization("BrawlRumble")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: Разборка"
})

-------------
-- Brawlers: Legacy --
-------------
L= DBM:GetModLocalization("BrawlLegacy")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: Вызовы 1"
})

L:SetOptionLocalization({
	SpeakOutStrikes		= "Голосовой отсчёт атак $spell:141190"
})

-------------
-- Brawlers: Challenges --
-------------
L= DBM:GetModLocalization("BrawlChallenges")

L:SetGeneralLocalization({
	name = "Бойцовская гильдия: Вызовы 2"
})

L:SetWarningLocalization({
	specWarnRPS			= "Используйте %s!"
})

L:SetOptionLocalization({
	ArrowOnBoxing	= "Стрелка DBM во время $spell:140868, $spell:140862 и $spell:140886",
	specWarnRPS		= "Спецпредупреждение, что использовать при $spell:141206"
})

L:SetMiscLocalization({
	rock			= "Камень",
	paper			= "Бумага",
	scissors		= "Ножницы"
})
