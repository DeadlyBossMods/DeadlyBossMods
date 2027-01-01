if GetLocale() ~= "ruRU" then return end
if not DBM_CORE_L then DBM_CORE_L = {} end

local L = DBM_CORE_L
L.LOGS_NEEDED = "Этот модуль ещё не завершён. Дополнительные логи этого боя помогут нам его улучшить. Вы можете внести свой вклад, отправив логи по этой инструкции: |Haddon:DBM:logsneeded|h|cff3588ff[Узнать, как помочь]|r|h"
L.DEBUG_LOG_AUTO_CAPTURE = "Автоматические снимки"
L.DEBUG_LOG_HC_YES = "HC Да"
L.DEBUG_LOG_HC_NO = "HC Нет"
L.DEBUG_LOG_FALLBACK = "Резервный режим"
L.DEBUG_LOG_NO_OUTPUT = "нет вывода"
L.DEBUG_LOG_PENDING = "ожидание"
L.DEBUG_LOG_CLEAR_ALL = "Очистить всё"
L.DEBUG_LOG_CLEAR_PULL = "Очистить попытку"
L.DEBUG_LOG_CLEAR_SEGMENT = "Очистить сегмент"
L.DEBUG_LOG_GENERAL = "Общее"
L.DEBUG_LOG_PULL = "Попытка %d (сложность %d)"
L.DEBUG_LOG_SEGMENT = "Сегмент %d"
L.DEBUG_LOG_LIMIT_COUNT = "Хранить до %d сегментов"
L.DEBUG_LOG_OPEN_AUTO = "При открытии: Авто"
L.DEBUG_LOG_OPEN_PULL = "При открытии: последняя попытка"
L.DEBUG_LOG_OPEN_ANY = "При открытии: последний сегмент"
L.DEBUG_LOG_LIMIT_UNLIMITED = "Без ограничения хранения"
L.DEBUG_LOG_LEVEL = "Фильтр журнала: уровень %d"
L.CONSUMABLES_SHAMAN_IMBUES = {"Неистовство ветра", "Язык пламени", "Жизнь Земли"}
L.CONSUMABLES_PALADIN_IMBUES = {"Обряд освящения", "Обряд клятвы"}
L.AURA_FONT_RESET = "Некорректные настройки шрифта ауры сброшены на стандартные."

L.DEADLY_BOSS_MODS						= "Deadly Boss Mods"
L.DBM									= "DBM"

local dateTable = date("*t")
if dateTable.day and dateTable.month and dateTable.day == 1 and dateTable.month == 4 then
	L.DEADLY_BOSS_MODS					= "Harmless Minion Mods"
	L.DBM								= "HMM"
end

L.HOW_TO_USE_MOD					= "Добро пожаловать в Deadly Boss Mods. /dbm help — список команд, /dbm — настройки. Загружайте зоны вручную, чтобы настроить боссов под себя. DBM установит настройки по умолчанию для Вашей специализации, но их можно донастроить."
L.SILENT_REMINDER					= "Напоминание: DBM всё ещё в тихом режиме."
L.NEWS_UPDATE						= "|h|c11ff1111Новости|r|h: DBM обновлён: добавлено переименование способностей. Введите /dbm, выберите категорию модулей (рейды, подземелья и т.д.) и откройте нужный модуль."
L.NEWS_UPDATE_REPEAT				= "|h|c11ff1111Новости|r|h: Структура модов изменилась: Классика и Актуальная версии теперь используют единые модули. Рейдовые модули Vanilla (включая Сезон открытий), TBC, Wrath и Cata нужно ставить отдельно — теми же пакетами, что и Актуальные. Сейчас Вы в рейде без модуля: оповещений не будет, пока не установите его."

L.COPY_URL_DIALOG_NEWS				= "Чтобы прочитать последние новости, перейдите по ссылке ниже"

L.LOAD_MOD_ERROR					= "Ошибка при загрузке Босс-мода для %s: %s"
L.LOAD_MOD_SUCCESS					= "Модуль '%s' загружен. Настройки: /dbm, справка: /dbm help."
L.LOAD_MOD_COMBAT					= "Загрузка '%s' отложена до выхода из боя"
L.LOAD_GUI_ERROR					= "Не удалось загрузить графический интерфейс: %s"
L.LOAD_GUI_COMBAT					= "Графический интерфейс недоступен во время боя. Попробуйте снова после выхода из боя."
L.BAD_LOAD							= "DBM не смог полностью загрузить модуль подземелья из-за боя. Выйдите из боя и как можно скорее перезагрузите интерфейс."
L.LOAD_MOD_VER_MISMATCH				= "%s не может быть загружен, потому что Ваш DBM-Core не соответствует требованиям. Обновите DBM."
L.LOAD_MOD_EXP_MISMATCH				= "%s не может быть загружен, потому что он создан для контента WoW, который сейчас недоступен. Модуль заработает автоматически, когда выйдет патч."
L.LOAD_MOD_TOC_MISMATCH				= "%s не может быть загружен, потому что он для патча WoW (%s), который сейчас недоступен. Модуль заработает автоматически, когда выйдет патч."
L.LOAD_MOD_DISABLED					= "%s установлен, но отключён. Модуль не загрузится, пока Вы его не включите."
L.LOAD_MOD_DISABLED_PLURAL			= "%s установлены, но отключены. Модули не загрузятся, пока Вы их не включите."

L.COPY_URL_DIALOG					= "Копировать ссылку"
L.COPY_WA_DIALOG					= "Копировать ID заклинания"

--Post Patch 7.1
L.TEXT_ONLY_RANGE					= "Радар ограничен текстом — Blizzard отключила функцию в этой зоне."
L.NO_RANGE							= "Радар недоступен — Blizzard отключила часть функций в этой зоне."
L.NO_ARROW							= "Стрелка недоступна в подземельях"
L.HUDMAP_NOT_INSTALLED				= "DBM-HudMap не установлен или не включён."
L.NO_COMMS							= "Обмен данными между аддонами недоступен в бою и в активных M+. Используйте эту команду снова после окончания сражения или подземелья."

L.DYNAMIC_DIFFICULTY_CLUMP			= "DBM отключил динамическую проверку дистанции: нет точных данных о числе игроков в скоплении для рейда Вашего размера."
L.DYNAMIC_ADD_COUNT					= "DBM отключил предупреждения об аддах: нет точных данных о их количестве для рейда Вашего размера."
L.DYNAMIC_MULTIPLE					= "DBM отключил часть функций: нет точных данных о механиках для рейда Вашего размера."

L.LOOT_SPEC_REMINDER				= "Ваша специализация — %s, а добыча выбрана для %s."

L.BIGWIGS_ICON_CONFLICT				= "DBM обнаружил, что у Вас одновременно включены метки в BigWigs и DBM. Отключите метки в одном из аддонов во избежание конфликтов."

L.MOD_AVAILABLE						= "Для этого контента есть модуль %s, но он не установлен. Скачать: Curse, Wago, WoWI или GitHub."
L.MOD_MISSING						= "Модуль рейдов отсутствует"
L.NOT_INSTALLED						= "Не установлено"

L.COMBAT_STARTED					= "%s вступает в бой. Удачи!"
L.COMBAT_STARTED_IN_PROGRESS		= "%s вступает в бой (уже в процессе). Удачи!"
L.GUILD_COMBAT_STARTED				= "%s вступает в бой с группой гильдии %s"
L.SCENARIO_STARTED					= "%s начат. Удачи!"
L.SCENARIO_STARTED_IN_PROGRESS		= "Вы зашли в сценарий %s (уже в процессе). Удачи!"
L.BOSS_DOWN							= "%s погибает спустя %s!"
L.BOSS_DOWN_I						= "%s погибает! Всего побед у Вас: %d."
L.BOSS_DOWN_L						= "%s погибает спустя %s! Последний бой: %s, лучший: %s. Всего побед: %d."
L.BOSS_DOWN_NR						= "%s погибает спустя %s! Новый рекорд! Предыдущий: %s. Всего побед: %d."
L.RAID_DOWN							= "%s пройден за %s!"
L.RAID_DOWN_L						= "%s пройден за %s! Текущий рекорд: %s."
L.RAID_DOWN_NR						= "%s пройден за %s! Новый рекорд! Предыдущий: %s."
L.GUILD_BOSS_DOWN					= "%s повержен группой гильдии %s спустя %s!"
L.SCENARIO_COMPLETE					= "%s завершён спустя %s!"
L.SCENARIO_COMPLETE_I				= "%s завершён! Всего прохождений у Вас: %d."
L.SCENARIO_COMPLETE_L				= "%s завершён спустя %s! Последнее прохождение: %s, лучшее: %s. Всего прохождений: %d."
L.SCENARIO_COMPLETE_NR				= "%s завершён спустя %s! Новый рекорд! Предыдущий: %s. Всего прохождений: %d."
L.COMBAT_ENDED_AT					= "Бой против %s (%s) завершился спустя %s."--Здоровье (HP) включено
L.COMBAT_ENDED						= "Бой против %s завершился спустя %s."--Нет здоровья (HP) (дополнение 'Полночь')
L.COMBAT_ENDED_AT_LONG				= "Бой против %s (%s) завершился спустя %s. На этой сложности у Вас уже %d вайпов."--Здоровье (HP) включено
L.COMBAT_ENDED_LONG					= "Бой против %s завершился спустя %s. На этой сложности у Вас уже %d вайпов."--Нет здоровья (HP) (дополнение 'Полночь')
L.GUILD_COMBAT_ENDED_AT				= "Группа гильдии %s вайпнулась на %s (%s) спустя %s."--Здоровье (HP) включено
L.GUILD_COMBAT_ENDED				= "Группа гильдии %s вайпнулась на %s спустя %s."--Нет здоровья (HP) (дополнение 'Полночь')
L.SCENARIO_ENDED_AT					= "%s закончился спустя %s."
L.SCENARIO_ENDED_AT_LONG			= "%s закончился спустя %s. На этой сложности сценарий не завершён уже %d раз."
L.COMBAT_STATE_RECOVERED			= "%s был атакован %s назад, восстанавливаю таймеры..."
L.TRANSCRIPTOR_LOG_START			= "Логирование с помощью Transcriptor начато."
L.TRANSCRIPTOR_LOG_END				= "Логирование с помощью Transcriptor окончено."

L.MOVIE_SKIPPED						= "DBM автоматически попытался пропустить ролик."
L.MOVIE_NOTSKIPPED					= "DBM обнаружил ролик, который можно пропустить, но НЕ пропустил его из-за ошибки Blizzard. Когда эта ошибка будет исправлена, пропуск ролика будет снова включен."
L.BONUS_SKIPPED						= "DBM автоматически закрыл окно бонусного броска. Если Вам нужно вернуть это окно, введите /dbmbonusroll в течение 3-х мин."

L.AFK_WARNING						= "Вы АФК и в бою (осталось %d процентов здоровья), срабатывает звуковой сигнал. Если Вы не АФК, отключите режим АФК или эту опцию в 'Дополнительные возможности'."
L.LOWHEALTH_WARNING					= "Низкое здоровье (осталось %d процентов здоровья), срабатывает звуковой сигнал. Вы можете отключить эту опцию в 'Дополнительные возможности'."
L.ENTERING_COMBAT					= "Вступление в бой"
L.LEAVING_COMBAT					= "Выход из боя"

L.RAID_DIFFICULTY_CHANGED			= "Сложность рейда: %s."
L.DUNGEON_DIFFICULTY_CHANGED		= "Сложность подземелья: %s."

L.PROFILE_NOT_FOUND					= "<DBM> Текущий профиль повреждён. DBM загрузит профиль '%s'."
L.PROFILE_CREATED					= "Профиль '%s' создан."
L.PROFILE_CREATE_ERROR				= "Не удалось создать профиль. Некорректное название профиля."
L.PROFILE_CREATE_ERROR_D			= "Не удалось создать профиль. Профиль '%s' уже существует."
L.PROFILE_APPLIED					= "Профиль '%s' применён."
L.PROFILE_APPLY_ERROR				= "Не удалось применить профиль. Профиль '%s' не существует."
L.PROFILE_COPIED					= "Профиль '%s' скопирован."
L.PROFILE_COPY_ERROR				= "Не удалось скопировать профиль. Профиль '%s' не существует."
L.PROFILE_COPY_ERROR_SELF			= "Невозможно скопировать профиль себе."
L.PROFILE_DELETED					= "Профиль '%s' удалён. Будет применён профиль '%s'."
L.PROFILE_DELETE_ERROR				= "Не удалось удалить профиль. Профиль '%s' не существует."
L.PROFILE_CANNOT_DELETE				= "Невозможно удалить профиль '%s'."
L.MPROFILE_COPY_SUCCESS				= "Настройки модуля от %s (спек %d) скопированы."
L.MPROFILE_COPY_SELF_ERROR			= "Невозможно скопировать настройки персонажа сами в себя."
L.MPROFILE_COPY_S_ERROR				= "Источник повреждён. Настройки не скопированы (или скопированы частично)."
L.MPROFILE_COPYS_SUCCESS			= "Звуковые настройки модуля от %s (спек %d) скопированы."
L.MPROFILE_COPYS_SELF_ERROR			= "Невозможно скопировать звуковые настройки персонажа сами в себя."
L.MPROFILE_COPYS_S_ERROR			= "Источник повреждён. Звуковые настройки не скопированы (или частично)."
L.MPROFILE_DELETE_SUCCESS			= "Настройки модуля от %s (спек %d) удалены."
L.MPROFILE_DELETE_SELF_ERROR		= "Невозможно удалить настройки модуля, используемого в данный момент."
L.MPROFILE_DELETE_S_ERROR			= "Источник повреждён. Настройки не удалены (или частично)."

L.NOTE_SHARE_SUCCESS				= "%s поделился заметкой для %s"
L.NOTE_SHARE_LINK					= "Нажмите здесь, чтобы открыть заметку"
L.NOTE_SHARE_FAIL					= "%s пытался поделиться с вами заметкой для %s, но модуль этой способности не установлен или не загружен. Если заметка нужна — загрузите модуль и попросите поделиться ещё раз."

L.NOTEHEADER						= "Вставьте текст заметки для %s. Имя игрока между >< окрасится в цвет класса. Для предупреждений с несколькими заметками разделите их с помощью '/'"
L.NOTEFOOTER						= "ОК — применить, Отмена — отменить."
L.NOTESHAREDHEADER					= "%s поделился заметкой для %s. Принятие перезапишет Вашу текущую заметку."
L.NOTESHARED						= "Ваша заметка была отправлена группе"
L.NOTESHAREERRORSOLO				= "Нельзя делиться заметкой с самим собой"
L.NOTESHAREERRORBLANK				= "Нельзя делиться пустой заметкой"
L.NOTESHAREERRORGROUPFINDER			= "Нельзя делиться заметкой на БГ, в поиске рейда или подземелья"
L.NOTESHAREERRORALREADYOPEN			= "Нельзя открыть ссылку, пока открыт редактор заметок — чтобы не потерять редактируемое."

L.ALLMOD_DEFAULT_LOADED				= "Настройки 'По умолчанию' для всех модулей в этом подземелье были загружены."
L.ALLMOD_STATS_RESETED				= "Вся статистика модуля была сброшена."
L.MOD_DEFAULT_LOADED				= "Настройки 'По умолчанию' для этого боя были загружены."

L.WORLDBOSS_ENGAGED					= "В Вашем игровом мире, возможно, начался бой с %s с %s процентов здоровья (отправил %s)."
L.WORLDBOSS_DEFEATED				= "В Вашем игровом мире, возможно, был побеждён %s (отправил %s)."
L.WORLDBUFF_STARTED         		= "В Вашем игровом мире начался мировой бафф %s для фракции %s (отправил %s)."

L.TIMER_FORMAT_SECS					= "%.2f |4секунда:секунды:секунд;"
L.TIMER_FORMAT_MINS					= "%d |4минута:минуты:минут;"
L.TIMER_FORMAT						= "%d |4минута:минуты:минут; и %.2f |4секунда:секунды:секунд;"

L.MIN								= "мин."
L.MIN_FMT							= "%d мин."
L.SEC								= "сек."
L.SEC_FMT							= "%s сек."

L.GENERIC_WARNING_OTHERS			= "и ещё один"
L.GENERIC_WARNING_OTHERS2			= "и %d других"
L.GENERIC_TRASH_TARGET				= "%s: %s"
L.GENERIC_WARNING_BERSERK			= "Берсерк через %s %s"
L.GENERIC_TIMER_BERSERK				= "Берсерк"
L.OPTION_TIMER_BERSERK				= "Отсчёт времени до $spell:26662"
L.BAD								= "Лужа"

L.OPTION_CATEGORY_TIMERS			= "Индикаторы"
--Sub cats for "announce" object
L.OPTION_CATEGORY_WARNINGS			= "Общие предупреждения"
L.OPTION_CATEGORY_WARNINGS_YOU		= "Персональные предупреждения"
L.OPTION_CATEGORY_WARNINGS_OTHER	= "Предупреждения для цели"
L.OPTION_CATEGORY_WARNINGS_ROLE		= "Предупреждения для роли"
L.OPTION_CATEGORY_SPECWARNINGS		= "Специальные предупреждения"

L.OPTION_CATEGORY_SOUNDS			= "Звуки"
--Misc object broken down into sub cats
L.OPTION_CATEGORY_DROPDOWNS			= "Выпадающие списки"
L.OPTION_CATEGORY_YELLS				= "Крики"
L.OPTION_CATEGORY_NAMEPLATES		= "Неймплейты"
L.OPTION_CATEGORY_ICONS				= "Метки"
L.OPTION_CATEGORY_PAURAS			= "Приватные Ауры"

L.AUTO_RESPONDED					= "Автоответ."
L.STATUS_WHISPER					= "%s: %s, живых: %d/%d"
--Bosses
L.AUTO_RESPOND_WHISPER				= "%s сейчас сражается с %s (%s, живых: %d/%d)"
L.WHISPER_COMBAT_END_KILL			= "%s победил %s!"
L.WHISPER_COMBAT_END_KILL_STATS		= "%s победил %s! Всего побед: %d."
L.WHISPER_COMBAT_END_WIPE_AT		= "%s вайпнулся на %s (%s)"
L.WHISPER_COMBAT_END_WIPE_STATS_AT	= "Персонаж %s потерпел поражение от %s на %s. Всего вайпов на этой сложности: %d."
--Scenarios (no percents. words like "fighting" or "wipe" changed to better fit scenarios)
L.AUTO_RESPOND_WHISPER_SCENARIO		= "%s проходит сценарий %s (живых: %d/%d)"
L.WHISPER_SCENARIO_END_KILL			= "%s завершил %s!"
L.WHISPER_SCENARIO_END_KILL_STATS	= "%s завершил %s! Всего побед: %d."
L.WHISPER_SCENARIO_END_WIPE			= "%s не завершил %s"
L.WHISPER_SCENARIO_END_WIPE_STATS	= "%s не завершил %s. Незавершённых этапов на этой сложности: %d."

L.DUNGEONS							= "Подземелья: "--префикс для проверки версии подземелий
L.VERSIONCHECK_HEADER				= "Босс-мод — версии"
L.VERSIONCHECK_ENTRY				= "%s: %s (%s) %s"
L.VERSIONCHECK_ENTRY_TWO			= "%s: %s (%s) & %s (%s)"
L.VERSIONCHECK_ENTRY_NO_DBM			= "%s: Босс-мод не установлен"
L.VERSIONCHECK_FOOTER				= "DBM: %d игроков, BigWigs: %d"
L.VERSIONCHECK_OUTDATED				= "Устаревшая версия у %d игроков: %s"
L.YOUR_VERSION_OUTDATED      		= "Версия Deadly Boss Mods устарела. Загрузите последнюю версию с Curse, Wago, WoWI или с GitHub."
L.VOICE_PACK_OUTDATED				= "В голосовом пакете DBM нет звуков, нужных этой версии DBM. Фильтр звуков спецпредупреждений отключён. Скачайте обновлённый пакет или попросите автора добавить недостающие файлы."
L.VOICE_MISSING						= "Выбранный голосовой пакет DBM не найден. Проверьте, что он установлен и включён в списке модификаций."
L.VOICE_DISABLED					= "У Вас есть голосовые пакеты DBM, но ни один не включён. Если Вы собираетесь использовать голосовой пакет, убедитесь, что он выбран в 'Голосовых оповещениях' или удалите неиспользуемые, чтобы убрать это сообщение."
L.VOICE_COUNT_MISSING				= "Голос отсчёта %d использует голосовой пакет, который не найден или не поддерживается. Сброшено на: %s."
L.BIG_WIGS							= "BigWigs"
L.WEAKAURA_KEY						= " (|cff308530ID:|r %s)"
L.RENAME							= " (|cff359030Переименование:|r |cff71d5ff%s|r)"

L.UPDATEREMINDER_HEADER				= "Версия Deadly Boss Mods устарела.\nВерсия %s (%s) доступна для загрузки через Curse, Wago, WoWI или с GitHub."
L.UPDATEREMINDER_HEADER_SUBMODULE	= "Модуль %s устарел.\nВерсию %s можно загрузить через Curse, Wago, WoWI или с GitHub."
L.UPDATEREMINDER_FOOTER				= "Нажмите " .. (IsMacClient() and "Cmd-C" or "Ctrl-C")  ..  ", чтобы скопировать ссылку для скачивания в буфер обмена."
L.UPDATEREMINDER_FOOTER_GENERIC		= "Нажмите " .. (IsMacClient() and "Cmd-C" or "Ctrl-C")  ..  ", чтобы скопировать в буфер обмена."
L.UPDATEREMINDER_DISABLE			= "ПРЕДУПРЕЖДЕНИЕ: Deadly Boss Mods устарел и несовместим с текущей версией игры (или новее), поэтому принудительно отключён. Обновите его — иначе он не заработает. Это защищает Вас и группу от несовместимого кода."
L.UPDATEREMINDER_DISABLETEST		= "ПРЕДУПРЕЖДЕНИЕ: Deadly Boss Mods устарел, а это тестовый/бета игровой мир — аддон принудительно отключён до обновления, чтобы устаревший код не влиял на отзывы о тестировании."
L.UPDATEREMINDER_HOTFIX				= "Версия DBM будет иметь некорректные таймеры или предупреждения во время этого сражения. Это исправлено в новой версии."
L.UPDATEREMINDER_HOTFIX_ALPHA		= "Версия DBM будет иметь некорректные таймеры или предупреждения во время этого сражения. Это исправлено в следующей версии (или альфа-версии)."
L.UPDATEREMINDER_MAJORPATCH			= "ПРЕДУПРЕЖДЕНИЕ: Из-за того, что Deadly Boss Mods устарел и отключён до обновления — это крупный патч. Старый код не должен ухудшать игру Вам и группе. Скачайте новую версию с Curse, Wago, WoWI или GitHub."
L.VEM								= "ПРЕДУПРЕЖДЕНИЕ: Вы используете Deadly Boss Mods и Voice Encounter Mods одновременно. DBM не был загружен, т.к. эти два аддона не могут работать вместе."
L.OUTDATEDPROFILES					= "ПРЕДУПРЕЖДЕНИЕ: DBM-Profiles несовместим с этой версией DBM. Он должен быть удалён, прежде чем DBM сможет продолжить, чтобы избежать конфликтов."
L.OUTDATEDSPELLTIMERS				= "ПРЕДУПРЕЖДЕНИЕ: DBM-SpellTimers несовместим с DBM и должен быть выключен для корректной работы DBM."
L.OUTDATEDRLT						= "ПРЕДУПРЕЖДЕНИЕ: DBM-RaidLeadTools несовместим с DBM. DBM-RaidLeadTools больше не поддерживается и должен быть удалён для корректной работы DBM."
L.VICTORYSOUND						= "ПРЕДУПРЕЖДЕНИЕ: DBM-VictorySound несовместим с этой версией DBM. Он должен быть удалён, чтобы DBM мог продолжить работу без конфликтов."
L.DPMCORE							= "ПРЕДУПРЕЖДЕНИЕ: Deadly PvP mods несовместимы с этой версией DBM. Чтобы избежать конфликтов, удалите их."
L.DBMLDB							= "ПРЕДУПРЕЖДЕНИЕ: DBM-LDB теперь встроен в DBM-Core. Удалите 'DBM-LDB' из папки аддонов."
L.DBMLOOTREMINDER					= "ПРЕДУПРЕЖДЕНИЕ: Обнаружен установленный DBM-LootReminder. Этот аддон больше не совместим с клиентом WoW Retail и ломает таймеры атаки DBM. Удалите этот аддон."
L.UPDATE_REQUIRES_RELAUNCH			= "ПРЕДУПРЕЖДЕНИЕ: Это обновление DBM будет работать некорректно, если Вы полностью не перезапустите WoW. Обновление содержит новые файлы или изменения в .toc, которые не загружаются через /reload. Без полного перезапуска WoW возможны ошибки."
L.OUT_OF_DATE_NAG					= "Версия DBM устарела. В новой версии есть новые функции или исправления для этого босса. Обновите версию DBM, чтобы улучшить игровой процесс."
L.PLATER_NP_AURAS_MSG				= "DBM умеет показывать кулдауны противника иконками на неймплейтах. По умолчанию включено у большинства, но у пользователей Plater отключено в настройках Plater. Для максимальной пользы включите в Plater раздел 'Специальные баффы'. Чтобы скрыть сообщение — отключите 'Иконки кулдаунов на неймплейтах' в глобальных отключениях или в настройках неймплейтов DBM."
L.HARDCODED_FALLBACK				= "DBM обнаружил проблему в модуле с жёстко заданной логикой — для этого боя используются таймеры и предупреждения Blizzard."

L.MOVABLE_BAR						= "Перетащите!"
L.MOVABLE_FRAMES					= "Перемещаемые фреймы"

L.PIZZA_SYNC_INFO					= "|Hplayer:%1$s|h[%1$s]|h передаёт Вам таймер DBM: '%2$s'\n|Haddon:DBM:cancel:%2$s:nil|h|cff3588ff[Отменить этот таймер]|r|h  |Haddon:DBM:ignore:%2$s:%1$s|h|cff3588ff[Игнорировать таймеры от %1$s]|r|h"
--L.PIZZA_SYNC_INFO					= "|Hplayer:%1$s|h[%1$s]|h передаёт Вам таймер DBM"
L.PIZZA_CONFIRM_IGNORE				= "Игнорировать таймеры DBM от %s до конца сеанса?"
L.PIZZA_ERROR_USAGE					= "Использование: /dbm [broadcast] timer <время> <текст>. <время> должно быть 3 или больше."

--L.MINIMAP_TOOLTIP_HEADER (Same as English locales)
L.MINIMAP_TOOLTIP_FOOTER			= "[Shift+ЛКМ] — переместить значок DBM"

L.RANGE_TEST_READY					= "Проверка дистанции предметов (%s): запрос данных для %d предметов. Держите выбранную цель и оставайтесь вне боя."
L.RANGE_TEST_INVALID				= "Для проверки дистанции предметов нужна живая видимая цель (дружественная или враждебная). Тест должен выполняться вне боя."
L.RANGE_TEST_UNSUPPORTED			= "Тест дальности предметов: API дальности или кэша предметов недоступны в этом клиенте."
L.RANGE_TEST_ABORTED				= "Тест дальности предметов отменён: цель изменилась, стала недоступна или начался бой/загрузка."
L.RANGE_TEST_PASS					= "%d ярдов: предмет %d (%s), IsItemInRange=%s%s"
L.RANGE_TEST_FAIL					= "%d ярдов: нет подходящего предмета (nil при наличии данных в кэше: %d, ошибок/тайм-аутов кэша: %d)."
L.RANGE_TEST_INCOMPLETE				= "%d ярдов: не завершено (nil при наличии данных в кэше: %d, ошибок/тайм-аутов кэша: %d)."
L.RANGE_TEST_PARTIAL				= " (предыдущие кандидаты не удалось кэшировать)"
L.RANGE_TEST_HEADER					= "Результаты дальности предметов DBM (%s). Скопируйте эту строку; диапазоны включают +3 ярда."
L.RANGE_TEST_NODATA					= "Нет завершённого теста дальности предметов. Сначала выполните DBM:TestRanges."
L.RANGE_TEST_DONE					= "Тест дальности предметов завершён: успешно — %d, неудачно — %d, не завершено — %d. DBM:ShowRangeTestResults() - скопировать результаты."
L.RANGE_TEST_SELF					= "Проверка на себе не доказывает, что предметы работают на другом игроке."
L.RANGE_DISTANCE_NOCANDIDATES		= "Сначала запустите DBM:TestRanges и дождитесь подходящих предметов, затем измеряйте расстояния."
L.RANGE_DISTANCE_INVALID			= "Калибровка требует другой живой и видимой цели, вне боя и на карте без ограничений. Лучше игрок группы/рейда под открытым небом."
L.RANGE_DISTANCE_UNAVAILABLE		= "Калибровка: проверенные несекретные данные UnitDistanceSquared или API дальности предметов недоступны. Попробуйте игрока группы/рейда под открытым небом."
L.RANGE_DISTANCE_READY				= "Измерение %d предметов (допуск +/-0,5 ярда). Другой игрок должен стоять; медленно отходите и возвращайтесь через границы дальности. Остановка/экспорт: DBM:StopRangeDistances(true)."
L.RANGE_DISTANCE_REACQUIRE			= "Снова выберите исходную цель, чтобы продолжить калибровку дальности."
L.RANGE_DISTANCE_ABORTED			= "Калибровка прервана: изменились цель, бой, загрузка, ограничения или доступность расстояний. Частичные данные сохранены; успешных результатов нет."
L.RANGE_DISTANCE_NODATA				= "Нет остановленной калибровки. Запустите DBM:TestRangeDistances, затем DBM:StopRangeDistances."
L.RANGE_DISTANCE_HEADER				= "Калибровка расстояний DBM. Скопируйте строку; ожидаемые диапазоны включают +3 ярда, допуск +/-0,5 ярда."
L.RANGE_DISTANCE_ROW				= "%d ярдов: предмет %d (%s), %s; дальнее true=%s, ближнее false=%s; true/false=%d/%d, расхождений=%d, недоступно=%d%s"
L.RANGE_DISTANCE_PASS				= "УСПЕХ"
L.RANGE_DISTANCE_FAIL				= "ОШИБКА"
L.RANGE_DISTANCE_INCOMPLETE			= "НЕ ЗАВЕРШЕНО (граница недостаточно измерена, противоречивые данные, недоступные измерения или прерванный тест)"
L.RANGE_DISTANCE_DONE				= "Калибровка остановлена: успешно — %d, ошибки — %d, не завершено — %d. Используйте DBM:ShowRangeDistanceResults() для копирования результатов."

L.RANGECHECK_HEADER					= "Проверка дистанции (%dм)"
L.RANGECHECK_HEADERT				= "Проверка дистанции (%dм-%dP)"
L.RANGECHECK_RHEADER				= "R-Проверка дистанции (%dм)"
L.RANGECHECK_RHEADERT				= "R-Проверка дистанции (%dм-%dP)"
L.RANGECHECK_SETRANGE				= "Настройка дистанции"
L.RANGECHECK_SETTHRESHOLD			= "Настройка предела игроков"
L.RANGECHECK_SOUNDS					= "Звуки"
L.RANGECHECK_SOUND_OPTION_1			= "Звук, когда в радиусе один игрок"
L.RANGECHECK_SOUND_OPTION_2			= "Звук, когда в радиусе несколько игроков"
L.RANGECHECK_SOUND_0				= "Без звука"
L.RANGECHECK_SOUND_1				= "По умолчанию"
L.RANGECHECK_SOUND_2				= "Раздражающий звуковой сигнал"
L.RANGECHECK_SETRANGE_TO			= "%dм"
L.RANGECHECK_OPTION_FRAMES			= "Фреймы"
L.RANGECHECK_OPTION_RADAR			= "Показывать радар"
L.RANGECHECK_OPTION_TEXT			= "Показывать текст"
L.RANGECHECK_OPTION_BOTH			= "Показывать оба фрейма"
L.RANGERADAR_HEADER					= "Радар:%d Игроков:%d"
L.RANGERADAR_RHEADER				= "R-Радар:%d Игроков:%d"
L.RANGERADAR_IN_RANGE_TEXT			= "%d в радиусе (%0.1fм)"
L.RANGECHECK_IN_RANGE_TEXT			= "%d в радиусе"
L.RANGERADAR_IN_RANGE_TEXTONE		= "%s (%0.1fм)"

L.INFOFRAME_TITLE					= "Инфофрейм DBM"
L.INFOFRAME_BOSS_DISTANCE			= "Расстояние до боссов"
L.INFOFRAME_BOSS_DISTANCE_RANGE		= "%d–%dм"
L.INFOFRAME_BOSS_DISTANCE_OVER		= "> %dм"
L.INFOFRAME_SHOW_SELF				= "Всегда показывать свой ресурс"
L.INFOFRAME_SETLINES				= "Макс. строк"
L.INFOFRAME_SETCOLS					= "Макс. столбцов"
L.INFOFRAME_SETSTRATA				= "Слой окна"
L.INFOFRAME_LINESDEFAULT			= "По умолчанию"
L.INFOFRAME_LINES_TO				= "%d строк"
L.INFOFRAME_COLS_TO					= "%d столбцов"
L.INFOFRAME_POWER					= "Ресурс"
L.INFOFRAME_AGGRO					= "Угроза"
L.INFOFRAME_MAIN					= "Основной ресурс:"--Главная ресурс
L.INFOFRAME_ALT						= "Альтернативный ресурс:"--Альтернативный ресурс

L.LFG_INVITE						= "Приглашение в подземелье"

--Common slash commands
L.SLASHCMD_HELP							= {
	"Доступные команды:",
	"-----------------",
	"/dbm unlock: Показать перемещаемый таймер в строке состояния (алиас: move).",
	"/dbm pull <sec>: Отправить таймер атаки на <sec> сек. в рейд (требуются права лидера. алиас: pull).",
	"/dbm break <min>: Отправить таймер перерыва на <min> мин. в рейд (требуются права лидера. алиас: break).",
	"/dbm midwizard: Снова показать мастер настройки 'Полночи' (только для актуальной версии).",
	"/dbm timer: Запустить пользовательский таймер DBM, подробности: /dbm timer.",
	"/dbm key: Проверка ключей M+ и рейтинга группы/гильдии, а также быстрые телепорты в подземелья. (алиасы: key, keys, keystone)",
	"/dbm lag: Проверка задержки всего рейда.",
	"/dbm durability: Проверка прочности всего рейда.",
	"/dbm brez: Показать окно таймера БР для позиционирования.",--AI translated (it's fine)
	"/dbm help2: Показать дополнительные команды"
}
L.SLASHCMD_HELP_CLASSIC							= {
	"Доступные команды:",
	"-----------------",
	"/dbm unlock: Показать перемещаемый таймер в строке состояния (алиас: move).",
	"/dbm pull <sec>: Отправить таймер атаки на <sec> сек. в рейд (требуются права лидера. алиас: pull).",
	"/dbm break <min>: Отправить таймер перерыва на <min> мин. в рейд (требуются права лидера. алиас: break).",
	"/dbm timer: Запустить пользовательский таймер DBM, подробности в разделе '/dbm timer'.",
	"/dbm lag: Выполнить проверку задержки для всего рейда.",
	"/dbm durability: Выполнить проверку прочности для всего рейда.",
	"/dbm help2: Показать дополнительные команды"
}
--Менее используемые команды
L.SLASHCMD_HELP2						= {
	"Доступные команды:",
	"-----------------",
	"/dbm version: Проверка версии Босс-мода (алиас: ver).",
	version2 = "/dbm version2: Выполнить проверку версии Босс-мода; шепчет игрокам, у которых устаревшая версия (алиас: ver2).",
	"/range <number> или /distance <number>: Показать фрейм диапазона. /rrange или /rdistance для изменения цветов.",
	"/dbm arrow: Показать стрелку DBM, подробности: /dbm arrow help.",
	"/dbm hud: Показать HUD DBM, подробности: /dbm hud.",
	"/dbm dbtdebug: Очищенная диагностика таймеров строки состояния для отчётов об ошибках."
}
L.DBT_DEBUG_HEADER					= "Диагностика DBT (очищено; без текста боя или секретного текста)"
L.DBT_DEBUG_EMPTY					= "С момента перезагрузки интерфейса обновлений стиля DBT не было."
L.DBT_DEBUG_DISABLED				= "Сбор данных отключён. Включите отладку DBM перед воспроизведением проблемы."
L.DBT_DEBUG_NOTICE					= "Приложите это сообщение в чате к отчёту об ошибке."
L.DBT_ANNOUNCE_IN_COMBAT			= "Таймеры нельзя отправить в чат во время боя."
L.TIMER_USAGE = {
	L.DBM .. " команды таймера:",
	"-----------------",
	"/dbm timer <сек> <текст>: Запустить таймер с указанным текстом.",
	"/dbm ltimer <сек> <текст>: Запустить таймер, который автоматически повторяется до отмены.",
	"Добавьте 'broadcast' перед 'timer' или 'ltimer', чтобы поделиться с рейдом (требуются права лидера или помощника).",
	"/dbm timer endloop: Остановить повторяющийся ltimer."
}

L.ERROR_NO_PERMISSION				= "Недостаточно прав для отправки таймера атаки/перерыва."
L.ERROR_NO_PERMISSION_COMBAT		= "Таймер атаки/перерыва не может быть отправлен во время боя."
L.PULL_TIME_TOO_SHORT				= "Таймер атаки должен быть больше 3-х сек."
L.PULL_TIME_TOO_LONG				= "Таймер атаки не может быть дольше 60 сек. Используйте /break"

L.BREAK_USAGE						= "Перерыв не может быть дольше 60 мин. Вводите время в минутах, а не секундах."
L.BREAK_START						= "Перерыв начался, у Вас %s! (отправил %s)"
L.BREAK_MIN							= "Перерыв закончится через %s мин.!"
L.BREAK_SEC							= "Перерыв закончится через %s сек.!"
L.TIMER_BREAK						= "Перерыв!"
L.ANNOUNCE_BREAK_OVER				= "Перерыв закончился в %s"

L.TIMER_PULL						= "Атака"
L.ANNOUNCE_PULL						= "Атака через %d сек. (отправил %s)"
L.ANNOUNCE_PULL_NOW					= "Атака!"
L.ANNOUNCE_PULL_TARGET				= "Атакуем %s через %d сек. (отправил %s)"
L.ANNOUNCE_PULL_NOW_TARGET			= "Атакуем %s!"
L.GEAR_WARNING						= "Внимание: проверка экипировки. Уровень надетых предметов на %d ниже максимального"
L.GEAR_WARNING_WEAPON				= "Внимание: проверьте, надето ли у Вас корректное оружие."
L.GEAR_FISHING_POLE					= "Удочка"

L.ACHIEVEMENT_TIMER_SPEED_KILL 		= "Достижение"

-- Auto-generated Warning Localizations
L.AUTO_ANNOUNCE_TEXTS.you 			= "%s на ТЕБЕ"
L.AUTO_ANNOUNCE_TEXTS.target 		= "%s на >%%s<"
L.AUTO_ANNOUNCE_TEXTS.targetsource  = ">%%s< применяет %s на >%%s<"
L.AUTO_ANNOUNCE_TEXTS.targetcount	= "%s (%%s) на >%%s<"
L.AUTO_ANNOUNCE_TEXTS.blizztarget	= "%s (%%s) на %%s"
L.AUTO_ANNOUNCE_TEXTS.spell 		= "%s"
L.AUTO_ANNOUNCE_TEXTS.spellsource 	= ">%%s< применяет %s"
L.AUTO_ANNOUNCE_TEXTS.incoming		= "%s получает дебафф"
L.AUTO_ANNOUNCE_TEXTS.incomingcount	= "%s получает дебафф (%%s)"
L.AUTO_ANNOUNCE_TEXTS.ends			= "%s заканчивается"
L.AUTO_ANNOUNCE_TEXTS.endtarget		= "%s заканчивается: >%%s<"
L.AUTO_ANNOUNCE_TEXTS.fades			= "%s спадает"
L.AUTO_ANNOUNCE_TEXTS.fadesoon		= "%s скоро спадёт"
L.AUTO_ANNOUNCE_TEXTS.addsleft		= "Осталось %s: %%d"
L.AUTO_ANNOUNCE_TEXTS.cast 			= "Каст %s: %.1f сек."
L.AUTO_ANNOUNCE_TEXTS.soon 			= "Скоро %s"
L.AUTO_ANNOUNCE_TEXTS.sooncount		= "Скоро %s (%%s)"
L.AUTO_ANNOUNCE_TEXTS.countdown		= "%s через %%ds"
L.AUTO_ANNOUNCE_TEXTS.prewarn		= "%s через %s"
L.AUTO_ANNOUNCE_TEXTS.bait			= "Скоро %s — байт"
L.AUTO_ANNOUNCE_TEXTS.stage			= "Фаза %s"
L.AUTO_ANNOUNCE_TEXTS.prestage		= "Скоро фаза %s"
L.AUTO_ANNOUNCE_TEXTS.count 		= "%s (%%s)"
L.AUTO_ANNOUNCE_TEXTS.stack 		= "%s на >%%s< (%%d)"
L.AUTO_ANNOUNCE_TEXTS.moveto 		= "%s — бегите к >%%s<"

local prewarnOption 					= "Заранее предупреждать о $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.you 			= "Объявлять, когда $spell:%s на Вас"
L.AUTO_ANNOUNCE_OPTIONS.target 			= "Объявлять о $spell:%s на целях"
L.AUTO_ANNOUNCE_OPTIONS.targetNF		= "Объявлять о $spell:%s на целях (игнорирует глобальные фильтры целей)"
L.AUTO_ANNOUNCE_OPTIONS.targetsource	= "Объявлять о $spell:%s на целях (с источником)"
L.AUTO_ANNOUNCE_OPTIONS.targetcount		= "Объявлять о $spell:%s на целях (со счётчиком)"
L.AUTO_ANNOUNCE_OPTIONS.blizztarget		= "Объявлять о $spell:%s на целях (со счётчиком)"
L.AUTO_ANNOUNCE_OPTIONS.spell 			= "Объявлять, когда будет произнесено заклинание $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.spellsource 	= "Объявлять, когда будет произнесено заклинание $spell:%s (с источником)"
L.AUTO_ANNOUNCE_OPTIONS.incoming		= "Объявлять, когда $spell:%s получает дебафф"
L.AUTO_ANNOUNCE_OPTIONS.incomingcount	= "Объявлять (со счётчиком), когда $spell:%s получает дебафф"
L.AUTO_ANNOUNCE_OPTIONS.ends			= "Предупреждать об окончании $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.endtarget		= "Предупреждать об окончании $spell:%s (с целью)"
L.AUTO_ANNOUNCE_OPTIONS.fades			= "Предупреждать о спадении $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.fadesoon		= "Заранее предупреждать, когда $spell:%s исчезнет"
L.AUTO_ANNOUNCE_OPTIONS.addsleft		= "Объявлять, сколько осталось $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.cast 			= "Предупреждать о касте $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.soon 			= prewarnOption
L.AUTO_ANNOUNCE_OPTIONS.sooncount		= "Заранее предупреждать о $spell:%s (со счётчиком)"
L.AUTO_ANNOUNCE_OPTIONS.countdown		= "Заранее спамить отсчёт для $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.prewarn 		= prewarnOption
L.AUTO_ANNOUNCE_OPTIONS.bait			= "Заранее предупреждать (для байта) для $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.stage 			= "Объявлять фазу %s"
L.AUTO_ANNOUNCE_OPTIONS.stagechange		= "Объявлять смены фаз"
L.AUTO_ANNOUNCE_OPTIONS.prestage 		= "Заранее предупреждать о фазе %s"
L.AUTO_ANNOUNCE_OPTIONS.count 			= "Объявлять, когда было произнесено $spell:%s (со счётчиком)"
L.AUTO_ANNOUNCE_OPTIONS.stack 			= "Объявлять количество стаков $spell:%s"
L.AUTO_ANNOUNCE_OPTIONS.moveto			= "Объявлять, когда нужно переместиться к кому-то или куда-то для $spell:%s"

L.AUTO_SPEC_WARN_TEXTS.spell			= "%s!"
L.AUTO_SPEC_WARN_TEXTS.ends				= "%s заканчивается"
L.AUTO_SPEC_WARN_TEXTS.endtarget		= "%s заканчивается: >%%s<"
L.AUTO_SPEC_WARN_TEXTS.fades			= "%s спадает"
L.AUTO_SPEC_WARN_TEXTS.soon				= "Скоро %s"
L.AUTO_SPEC_WARN_TEXTS.sooncount		= "Скоро %s (%%s)"
L.AUTO_SPEC_WARN_TEXTS.bait				= "Скоро %s — байт"
L.AUTO_SPEC_WARN_TEXTS.prewarn			= "%s через %s"
L.AUTO_SPEC_WARN_TEXTS.dispel 			= "%s на >%%s< — рассейте"
L.AUTO_SPEC_WARN_TEXTS.interrupt		= "%s — прервите >%%s<!"
L.AUTO_SPEC_WARN_TEXTS.interruptcount	= "%s — прервите >%%s<! (%%d)"
L.AUTO_SPEC_WARN_TEXTS.you 				= "%s на Вас"
L.AUTO_SPEC_WARN_TEXTS.youcount			= "%s (%%s) на Вас"
L.AUTO_SPEC_WARN_TEXTS.youpos			= "%s (Позиция: %%s) на Вас"
L.AUTO_SPEC_WARN_TEXTS.youposcount		= "%s (%%s) (Позиция: %%s) на Вас"
L.AUTO_SPEC_WARN_TEXTS.soakpos			= "%s (Позиция погл.: %%s)"
L.AUTO_SPEC_WARN_TEXTS.target 			= "%s на (>%%s<)"
L.AUTO_SPEC_WARN_TEXTS.targetcount		= "%s (%%s) на >%%s<"
L.AUTO_SPEC_WARN_TEXTS.blizztarget		= "%s (%%s) на >%%s<"
L.AUTO_SPEC_WARN_TEXTS.blizzyou			= "%s (%%s) на Вас"
L.AUTO_SPEC_WARN_TEXTS.link				= "%s связан с >%%s<"
L.AUTO_SPEC_WARN_TEXTS.defensive		= "%s — защититесь"
L.AUTO_SPEC_WARN_TEXTS.taunt			= "%s на >%%s< — затаунти"
L.AUTO_SPEC_WARN_TEXTS.close 			= "%s на >%%s< около Вас"
L.AUTO_SPEC_WARN_TEXTS.move 			= "%s — отбегите"
L.AUTO_SPEC_WARN_TEXTS.keepmove			= "%s — двигайтесь"
L.AUTO_SPEC_WARN_TEXTS.stopmove			= "%s — остановитесь"
L.AUTO_SPEC_WARN_TEXTS.dodge			= "%s — уклонитесь"
L.AUTO_SPEC_WARN_TEXTS.dodgecount		= "%s (%%s) — уклонитесь"
L.AUTO_SPEC_WARN_TEXTS.dodgeloc			= "%s — уклонитесь от %%s"
L.AUTO_SPEC_WARN_TEXTS.moveaway			= "%s — отбегите от остальных"
L.AUTO_SPEC_WARN_TEXTS.moveawaycount	= "%s (%%s) — отбегите от остальных"
L.AUTO_SPEC_WARN_TEXTS.moveawaytarget	= "%s — отбегите от %%s"
L.AUTO_SPEC_WARN_TEXTS.moveto			= "%s — бегите к >%%s<"
L.AUTO_SPEC_WARN_TEXTS.soak				= "%s — перекройте"
L.AUTO_SPEC_WARN_TEXTS.soakcount		= "%s — перекройте (%%s)"
L.AUTO_SPEC_WARN_TEXTS.jump				= "%s — прыгайте"
L.AUTO_SPEC_WARN_TEXTS.run 				= "%s — бегите"
L.AUTO_SPEC_WARN_TEXTS.runcount 		= "%s — бегите (%%s)"
L.AUTO_SPEC_WARN_TEXTS.cast 			= "%s — не кастуйте"
L.AUTO_SPEC_WARN_TEXTS.lookaway			= "%s на %%s — отвернитесь"
L.AUTO_SPEC_WARN_TEXTS.reflect 			= "%s на >%%s< — не атакуйте"
L.AUTO_SPEC_WARN_TEXTS.count 			= "%s! (%%s)"
L.AUTO_SPEC_WARN_TEXTS.stack 			= "На Вас %%d стаков от %s"
L.AUTO_SPEC_WARN_TEXTS.switch 			= "%s — смените цель"
L.AUTO_SPEC_WARN_TEXTS.switchcount 		= "%s — смените цель (%%s)"
L.AUTO_SPEC_WARN_TEXTS.switchcustom 	= "%s — смените цель (%%s)"
L.AUTO_SPEC_WARN_TEXTS.gtfo				= "Под Вами %%s — выбегите"
L.AUTO_SPEC_WARN_TEXTS.adds				= "Адды — смените цель"
L.AUTO_SPEC_WARN_TEXTS.addscount		= "Адды — смените цель (%%s)"
L.AUTO_SPEC_WARN_TEXTS.addscustom		= "Адды — %%s"
L.AUTO_SPEC_WARN_TEXTS.targetchange		= "Смена цели — переключитесь на %%s"

-- Auto-generated Special Warning Localizations
L.AUTO_SPEC_WARN_OPTIONS.spell 			= "Спецпредупреждение для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.ends 			= "Спецпредупреждение об окончании $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.endtarget		= "Спецпредупреждение об окончании $spell:%s (с целью)"
L.AUTO_SPEC_WARN_OPTIONS.fades 			= "Спецпредупреждение о спадении $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.soon 			= "Спецпредупреждение, что скоро $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.sooncount		= "Спецпредупреждение, что скоро $spell:%s (со счётчиком)"
L.AUTO_SPEC_WARN_OPTIONS.bait			= "Спецпредупреждение, что скоро $spell:%s (для байта)"
L.AUTO_SPEC_WARN_OPTIONS.prewarn 		= "Спецпредупреждение за %s сек. до $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.dispel 		= "Спецпредупреждение для рассеивания заклинания $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.interrupt		= "Спецпредупреждение о прерывании $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.interruptcount	= "Спецпредупреждение (со счётчиком) о прерывании $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.you 			= "Спецпредупреждение, когда на Вас $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.youcount		= "Спецпредупреждение (со счётчиком), когда на Вас $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.youpos			= "Спецпредупреждение (с позицией), когда на Вас $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.youposcount	= "Спецпредупреждение (с позицией и счётчиком), когда на Вас $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.soakpos		= "Спецпредупреждение (с позицией) для поглощения $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.target 		= "Спецпредупреждение, когда на ком-то $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.targetcount	= "Спецпредупреждение (со счётчиком), когда на ком-то $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.blizztarget	= "Спецпредупреждение (со счётчиком), когда на ком-то $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.blizzyou		= "Спецпредупреждение (со счётчиком), когда на Вас $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.link			= "Спецпредупреждение, когда Вы связаны с игроком через $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.defensive 		= "Спецпредупреждение об использовании защитных способностей от $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.taunt 			= "Спецпредупреждение \"затаунти\" (в спеке танка), когда $spell:%s на другом танке"
L.AUTO_SPEC_WARN_OPTIONS.close 			= "Спецпредупреждение, когда на ком-то рядом с Вами $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.move 			= "Спецпредупреждение \"отбегите\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.keepmove 		= "Спецпредупреждение \"двигайтесь\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.stopmove 		= "Спецпредупреждение \"остановитесь\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.dodge 			= "Спецпредупреждение \"уклонитесь\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.dodgecount		= "Спецпредупреждение \"уклонитесь\" (со счётчиком) для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.dodgeloc		= "Спецпредупреждение \"уклонитесь\" (с местом) для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.moveaway		= "Спецпредупреждение \"отбегите от остальных\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.moveawaycount	= "Спецпредупреждение \"отбегите от остальных\" (со счётчиком) для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.moveawaytarget	= "Спецпредупреждение \"отбегите от остальных\" (с целью) для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.moveto			= "Спецпредупреждение \"бегите к\", на ком $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.soak			= "Спецпредупреждение \"перекройте\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.soakcount		= "Спецпредупреждение \"перекройте\" (со счётчиком) для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.jump			= "Спецпредупреждение \"прыгайте\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.run 			= "Спецпредупреждение \"бегите\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.runcount 		= "Спецпредупреждение (со счётчиком) \"бегите\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.cast 			= "Спецпредупреждение \"не кастуйте\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.lookaway		= "Спецпредупреждение \"отвернитесь\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.reflect 		= "Спецпредупреждение \"не атакуйте\" для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.count 			= "Спецпредупреждение (со счётчиком) для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.stack 			= "Спецпредупреждение, когда на Вас >=%d стаков $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.switch			= "Спецпредупреждение о смене цели для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.switchcount 	= "Спецпредупреждение (со счётчиком) о смене цели для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.switchcustom 	= "Спецпредупреждение (с информацией) о смене цели для $spell:%s"
L.AUTO_SPEC_WARN_OPTIONS.gtfo 			= "Спецпредупреждение о выходе из лужи"
L.AUTO_SPEC_WARN_OPTIONS.adds			= "Спецпредупреждение о смене цели на аддов"
L.AUTO_SPEC_WARN_OPTIONS.addscount		= "Спецпредупреждение (со счётчиком) о смене цели на аддов"
L.AUTO_SPEC_WARN_OPTIONS.addscustom		= "Спецпредупреждение об аддах"
L.AUTO_SPEC_WARN_OPTIONS.targetchange	= "Спецпредупреждение о смене приоритетной цели"

L.AUTO_WARNING_TEXTS.spell					= "%s"
L.AUTO_WARNING_TEXTS.spellsource			= ">%%s< применяет %s"
L.AUTO_WARNING_TEXTS.begin					= "Начинается %s"
L.AUTO_WARNING_TEXTS.begincount				= "Начинается %s (%%s)"
L.AUTO_WARNING_TEXTS.count					= "%s (%%s)"
L.AUTO_WARNING_TEXTS.cast					= "Каст %s: %.1f сек."
L.AUTO_WARNING_TEXTS.stopcast				= "%s — не кастуйте"
L.AUTO_WARNING_TEXTS.ends					= "%s заканчивается"
L.AUTO_WARNING_TEXTS.endtarget				= "%s заканчивается: >%%s<"
L.AUTO_WARNING_TEXTS.fades					= "%s спадает"
L.AUTO_WARNING_TEXTS.fadesoon				= "%s скоро спадёт"
L.AUTO_WARNING_TEXTS.soon					= "Скоро %s"
L.AUTO_WARNING_TEXTS.sooncount				= "Скоро %s (%%s)"
L.AUTO_WARNING_TEXTS.prewarn				= "%s через %s"
L.AUTO_WARNING_TEXTS.countdown				= "%s через %%ds"
L.AUTO_WARNING_TEXTS.incoming				= "%s получает дебафф"
L.AUTO_WARNING_TEXTS.incomingcount			= "%s получает дебафф (%%s)"
L.AUTO_WARNING_TEXTS.bait					= "Скоро %s — байт"
L.AUTO_WARNING_TEXTS.target					= "%s на >%%s<"
L.AUTO_WARNING_TEXTS.targetsource			= ">%%s< применяет %s на >%%s<"
L.AUTO_WARNING_TEXTS.targetcount			= "%s (%%s) на >%%s<"
L.AUTO_WARNING_TEXTS.blizztarget			= "%s (%%s) на %%s"
L.AUTO_WARNING_TEXTS.blizzyou				= "%s (%%s) на Вас"
L.AUTO_WARNING_TEXTS.you					= "%s на ТЕБЕ"
L.AUTO_WARNING_TEXTS.youcount				= "%s (%%s) на Вас"
L.AUTO_WARNING_TEXTS.youpos					= "%s (Позиция: %%s) на Вас"
L.AUTO_WARNING_TEXTS.youposcount			= "%s (%%s) (Позиция: %%s) на Вас"
L.AUTO_WARNING_TEXTS.link					= "%s связан с >%%s<"
L.AUTO_WARNING_TEXTS.stack					= "%s на >%%s< (%%d)"
L.AUTO_WARNING_TEXTS.stackyou				= "На Вас %%d стаков от %s"
L.AUTO_WARNING_TEXTS.dispel					= "%s на >%%s< — рассейте"
L.AUTO_WARNING_TEXTS.interrupt				= "%s — прервите >%%s<!"
L.AUTO_WARNING_TEXTS.interruptcount			= "%s — прервите >%%s<! (%%s)"
L.AUTO_WARNING_TEXTS.defensive				= "%s — защититесь"
L.AUTO_WARNING_TEXTS.taunt					= "%s на >%%s< — затаунти"
L.AUTO_WARNING_TEXTS.close					= "%s на >%%s< около Вас"
L.AUTO_WARNING_TEXTS.move					= "%s — отбегите"
L.AUTO_WARNING_TEXTS.keepmove				= "%s — двигайтесь"
L.AUTO_WARNING_TEXTS.stopmove				= "%s — остановитесь"
L.AUTO_WARNING_TEXTS.dodge					= "%s — уклонитесь"
L.AUTO_WARNING_TEXTS.dodgecount				= "%s (%%s) — уклонитесь"
L.AUTO_WARNING_TEXTS.dodgeloc				= "%s — уклонитесь от %%s"
L.AUTO_WARNING_TEXTS.moveaway				= "%s — отбегите от остальных"
L.AUTO_WARNING_TEXTS.moveawaycount			= "%s (%%s) — отбегите от остальных"
L.AUTO_WARNING_TEXTS.moveawaytarget			= "%s — отбегите от %%s"
L.AUTO_WARNING_TEXTS.moveto					= "%s — бегите к >%%s<"
L.AUTO_WARNING_TEXTS.soak					= "%s — перекройте"
L.AUTO_WARNING_TEXTS.soakcount				= "%s — перекройте (%%s)"
L.AUTO_WARNING_TEXTS.soakpos				= "%s (Позиция погл.: %%s)"
L.AUTO_WARNING_TEXTS.jump					= "%s — прыгайте"
L.AUTO_WARNING_TEXTS.run					= "%s — бегите"
L.AUTO_WARNING_TEXTS.runcount				= "%s — бегите (%%s)"
L.AUTO_WARNING_TEXTS.lookaway				= "%s на %%s — отвернитесь"
L.AUTO_WARNING_TEXTS.reflect				= "%s на >%%s< — не атакуйте"
L.AUTO_WARNING_TEXTS.switch					= "%s — смените цель"
L.AUTO_WARNING_TEXTS.switchcount			= "%s — смените цель (%%s)"
L.AUTO_WARNING_TEXTS.switchcustom			= "%s — смените цель (%%s)"
L.AUTO_WARNING_TEXTS.gtfo					= "Под Вами %%s — выбегите"
L.AUTO_WARNING_TEXTS.adds					= "Адды — смените цель"
L.AUTO_WARNING_TEXTS.addsleft				= "Осталось %s: %%d"
L.AUTO_WARNING_TEXTS.addscount				= "Адды — смените цель (%%s)"
L.AUTO_WARNING_TEXTS.addscustom				= "Адды — %%s"
L.AUTO_WARNING_TEXTS.targetchange			= "Смена цели — переключитесь на %%s"
L.AUTO_WARNING_TEXTS.stage					= "Фаза %s"
L.AUTO_WARNING_TEXTS.prestage				= "Скоро фаза %s"
L.AUTO_WARNING_TEXTS.stagechange			= "%s"

L.AUTO_WARNING_OPTIONS.spell				= "Предупреждение для $spell:%s"
L.AUTO_WARNING_OPTIONS.spellsource			= "Объявлять, когда будет произнесено заклинание $spell:%s (с источником)"
L.AUTO_WARNING_OPTIONS.begin				= "Предупреждать о начале $spell:%s"
L.AUTO_WARNING_OPTIONS.begincount			= "Предупреждать о начале $spell:%s (со счётчиком)"
L.AUTO_WARNING_OPTIONS.count				= "Предупреждение (со счётчиком) для $spell:%s"
L.AUTO_WARNING_OPTIONS.cast					= "Предупреждать о касте $spell:%s"
L.AUTO_WARNING_OPTIONS.stopcast				= "Предупреждение \"не кастуйте\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.ends					= "Предупреждение об окончании $spell:%s"
L.AUTO_WARNING_OPTIONS.endtarget			= "Предупреждение об окончании $spell:%s (с целью)"
L.AUTO_WARNING_OPTIONS.fades				= "Предупреждение о спадении $spell:%s"
L.AUTO_WARNING_OPTIONS.fadesoon				= "Заранее предупреждать, когда $spell:%s исчезнет"
L.AUTO_WARNING_OPTIONS.soon					= "Предупреждение, что скоро $spell:%s"
L.AUTO_WARNING_OPTIONS.sooncount			= "Предупреждение, что скоро $spell:%s (со счётчиком)"
L.AUTO_WARNING_OPTIONS.prewarn				= "Предупреждение за %s сек. до $spell:%s"
L.AUTO_WARNING_OPTIONS.countdown			= "Заранее спамить отсчёт для $spell:%s"
L.AUTO_WARNING_OPTIONS.incoming				= "Объявлять, когда $spell:%s получает дебафф"
L.AUTO_WARNING_OPTIONS.incomingcount		= "Объявлять (со счётчиком), когда $spell:%s получает дебафф"
L.AUTO_WARNING_OPTIONS.bait					= "Предупреждение, что скоро $spell:%s (для байта)"
L.AUTO_WARNING_OPTIONS.target				= "Предупреждение, когда на ком-то $spell:%s"
L.AUTO_WARNING_OPTIONS.targetNF				= "Объявлять о $spell:%s на целях (игнорирует глобальные фильтры целей)"
L.AUTO_WARNING_OPTIONS.targetsource			= "Объявлять о $spell:%s на целях (с источником)"
L.AUTO_WARNING_OPTIONS.targetcount			= "Предупреждение (со счётчиком), когда на ком-то $spell:%s"
L.AUTO_WARNING_OPTIONS.blizztarget			= "Предупреждение (со счётчиком), когда на ком-то $spell:%s"
L.AUTO_WARNING_OPTIONS.blizzyou				= "Предупреждение (со счётчиком), когда на Вас $spell:%s"
L.AUTO_WARNING_OPTIONS.you					= "Предупреждение, когда на Вас $spell:%s"
L.AUTO_WARNING_OPTIONS.youcount				= "Предупреждение (со счётчиком), когда на Вас $spell:%s"
L.AUTO_WARNING_OPTIONS.youpos				= "Предупреждение (с позицией), когда на Вас $spell:%s"
L.AUTO_WARNING_OPTIONS.youposcount			= "Предупреждение (с позицией и счётчиком), когда на Вас $spell:%s"
L.AUTO_WARNING_OPTIONS.link					= "Предупреждение, когда Вы связаны с игроком через $spell:%s"
L.AUTO_WARNING_OPTIONS.stack				= "Объявлять количество стаков $spell:%s"
L.AUTO_WARNING_OPTIONS.stackyou				= "Предупреждение, когда на Вас >=%d стаков $spell:%s"
L.AUTO_WARNING_OPTIONS.dispel				= "Предупреждение для рассеивания заклинания $spell:%s"
L.AUTO_WARNING_OPTIONS.interrupt			= "Предупреждение о прерывании $spell:%s"
L.AUTO_WARNING_OPTIONS.interruptcount		= "Предупреждение (со счётчиком) о прерывании $spell:%s"
L.AUTO_WARNING_OPTIONS.defensive			= "Предупреждение об использовании защитных способностей от $spell:%s"
L.AUTO_WARNING_OPTIONS.taunt				= "Предупреждение \"затаунти\" (в спеке танка), когда $spell:%s на другом танке"
L.AUTO_WARNING_OPTIONS.close				= "Предупреждение, когда на ком-то рядом с Вами $spell:%s"
L.AUTO_WARNING_OPTIONS.move					= "Предупреждение \"отбегите\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.keepmove				= "Предупреждение \"двигайтесь\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.stopmove				= "Предупреждение \"остановитесь\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.dodge				= "Предупреждение \"уклонитесь\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.dodgecount			= "Предупреждение \"уклонитесь\" (со счётчиком) для $spell:%s"
L.AUTO_WARNING_OPTIONS.dodgeloc				= "Предупреждение \"уклонитесь\" (с местом) для $spell:%s"
L.AUTO_WARNING_OPTIONS.moveaway				= "Предупреждение \"отбегите от остальных\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.moveawaycount		= "Предупреждение \"отбегите от остальных\" (со счётчиком) для $spell:%s"
L.AUTO_WARNING_OPTIONS.moveawaytarget		= "Предупреждение \"отбегите от остальных\" (с целью) для $spell:%s"
L.AUTO_WARNING_OPTIONS.moveto				= "Предупреждение \"бегите к\", на ком $spell:%s"
L.AUTO_WARNING_OPTIONS.soak					= "Предупреждение \"перекройте\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.soakcount			= "Предупреждение \"перекройте\" (со счётчиком) для $spell:%s"
L.AUTO_WARNING_OPTIONS.soakpos				= "Предупреждение (с позицией) для поглощения $spell:%s"
L.AUTO_WARNING_OPTIONS.jump					= "Предупреждение \"прыгайте\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.run					= "Предупреждение \"бегите\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.runcount				= "Предупреждение (со счётчиком) \"бегите\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.lookaway				= "Предупреждение \"отвернитесь\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.reflect				= "Предупреждение \"не атакуйте\" для $spell:%s"
L.AUTO_WARNING_OPTIONS.switch				= "Предупреждение о смене цели для $spell:%s"
L.AUTO_WARNING_OPTIONS.switchcount			= "Предупреждение (со счётчиком) о смене цели для $spell:%s"
L.AUTO_WARNING_OPTIONS.switchcustom			= "Предупреждение (с информацией) о смене цели для $spell:%s"
L.AUTO_WARNING_OPTIONS.gtfo					= "Предупреждение о выходе из лужи"
L.AUTO_WARNING_OPTIONS.adds					= "Предупреждение о смене цели на аддов"
L.AUTO_WARNING_OPTIONS.addsleft				= "Объявлять, сколько осталось $spell:%s"
L.AUTO_WARNING_OPTIONS.addscount			= "Предупреждение (со счётчиком) о смене цели на аддов"
L.AUTO_WARNING_OPTIONS.addscustom			= "Предупреждение об аддах"
L.AUTO_WARNING_OPTIONS.targetchange			= "Предупреждение о смене приоритетной цели"
L.AUTO_WARNING_OPTIONS.stage				= "Объявлять фазу %s"
L.AUTO_WARNING_OPTIONS.prestage				= "Заранее предупреждать о фазе %s"
L.AUTO_WARNING_OPTIONS.stagechange			= "Объявлять смены фаз"

-- Auto-generated Timer Localizations
L.AUTO_TIMER_TEXTS.target 			= "%s: %%s"
L.AUTO_TIMER_TEXTS.targetcount 		= "%s (%%2$s): %%1$s"
L.AUTO_TIMER_TEXTS.cast 			= "%s"
L.AUTO_TIMER_TEXTS.castcount		= "%s (%%s)"
L.AUTO_TIMER_TEXTS.castsource		= "%s: %%s"
L.AUTO_TIMER_TEXTS.active			= "%s заканчивается"
L.AUTO_TIMER_TEXTS.fades			= "%s спадает"
L.AUTO_TIMER_TEXTS.ai				= "%s ИИ"

L.AUTO_TIMER_TEXTS.cd 				= "%s"
L.AUTO_TIMER_TEXTS.cdcount			= "%s (%%s)"
L.AUTO_TIMER_TEXTS.cdsource			= "%s: >%%s<"
L.AUTO_TIMER_TEXTS.cdspecial		= "Восст. Спецспособности"
L.AUTO_TIMER_TEXTS.cdcombo			= "%%1$s + %%2$s"

L.AUTO_TIMER_TEXTS.next 			= "%s"
L.AUTO_TIMER_TEXTS.nextcount		= "%s (%%s)"
L.AUTO_TIMER_TEXTS.nextsource		= "%s: >%%s<"
L.AUTO_TIMER_TEXTS.nextspecial		= "След. Спецспособность"
L.AUTO_TIMER_TEXTS.nextcombo		= "%%1$s + %%2$s"

L.AUTO_TIMER_TEXTS.var				= "%s"
L.AUTO_TIMER_TEXTS.varcount			= "%s (%%s)"
L.AUTO_TIMER_TEXTS.varsource		= "%s: >%%s<"
L.AUTO_TIMER_TEXTS.varspecial		= "Спецспособность"
L.AUTO_TIMER_TEXTS.varcombo			= "%%1$s + %%2$s"

L.AUTO_TIMER_TEXTS.achievement		= "%s"
L.AUTO_TIMER_TEXTS.stage			= "Фаза"
L.AUTO_TIMER_TEXTS.stagecount		= "Фаза %%s"
L.AUTO_TIMER_TEXTS.stagecountcycle	= "Фаза %%s (%%s)"
L.AUTO_TIMER_TEXTS.stagecontext		= "%s"
L.AUTO_TIMER_TEXTS.stagecontextcount	= "%s (%%s)"
L.AUTO_TIMER_TEXTS.intermission		= "Переходная фаза"
L.AUTO_TIMER_TEXTS.intermissioncount	= "Переходная фаза %%s"
L.AUTO_TIMER_TEXTS.adds				= "Адды"
L.AUTO_TIMER_TEXTS.addscount		= "Адды (%%s)"
L.AUTO_TIMER_TEXTS.addscustom		= "Адды (%%s)"
L.AUTO_TIMER_TEXTS.roleplay			= GUILD_INTEREST_RP or "Ролевая игра"
L.AUTO_TIMER_TEXTS.combat			= "Бой начинается"

--This basically clones np only bar option and display text from regular counterparts
L.AUTO_TIMER_TEXTS.cdnp					= L.AUTO_TIMER_TEXTS.cd -- OPTIONAL
L.AUTO_TIMER_TEXTS.nextnp				= L.AUTO_TIMER_TEXTS.next -- OPTIONAL
L.AUTO_TIMER_TEXTS.cdpnp				= L.AUTO_TIMER_TEXTS.cd -- OPTIONAL
L.AUTO_TIMER_TEXTS.nextpnp				= L.AUTO_TIMER_TEXTS.next -- OPTIONAL
L.AUTO_TIMER_TEXTS.castpnp				= L.AUTO_TIMER_TEXTS.cast -- OPTIONAL

L.AUTO_TIMER_OPTIONS.target 		= "Таймер дебаффа $spell:%s"
L.AUTO_TIMER_OPTIONS.targetcount 	= "Таймер дебаффа (со счётчиком) $spell:%s"
L.AUTO_TIMER_OPTIONS.cast 			= "Таймер каста $spell:%s"
L.AUTO_TIMER_OPTIONS.castpnp 		= "Приоритетный таймер каста $spell:%s (только индикаторы здоровья)"
L.AUTO_TIMER_OPTIONS.castcount		= "Таймер каста (со счётчиком) для $spell:%s"
L.AUTO_TIMER_OPTIONS.castsource		= "Таймер каста (с источником) для $spell:%s"
L.AUTO_TIMER_OPTIONS.active 		= "Таймер действия $spell:%s"
L.AUTO_TIMER_OPTIONS.fades			= "Таймер до спадения $spell:%s с игроков"
L.AUTO_TIMER_OPTIONS.ai				= "Таймер до кулдауна $spell:%s (ИИ)"

L.AUTO_TIMER_OPTIONS.cd 			= "Таймер до кулдауна $spell:%s"
L.AUTO_TIMER_OPTIONS.cdcount 		= "Таймер до кулдауна $spell:%s"
L.AUTO_TIMER_OPTIONS.cdnp 			= "Таймер до кулдауна $spell:%s (только индикаторы здоровья)"
L.AUTO_TIMER_OPTIONS.cdpnp			= "Приоритетный таймер до кулдауна $spell:%s (только индикаторы здоровья)"
L.AUTO_TIMER_OPTIONS.cdsource		= "Таймер до кулдауна $spell:%s (с источником)"
L.AUTO_TIMER_OPTIONS.cdspecial		= "Таймер до кулдауна спецспособности"
L.AUTO_TIMER_OPTIONS.cdcombo		= "Таймер до кулдауна комбо способности"--Используется для объединения двух способностей в один таймер

L.AUTO_TIMER_OPTIONS.next 			= "Таймер до следующего $spell:%s"
L.AUTO_TIMER_OPTIONS.nextcount 		= "Таймер до следующего $spell:%s"
L.AUTO_TIMER_OPTIONS.nextnp 		= "Таймер до следующего $spell:%s (только индикаторы здоровья)"
L.AUTO_TIMER_OPTIONS.nextpnp 		= "Приоритетный таймер до следующего $spell:%s (только индикаторы здоровья)"
L.AUTO_TIMER_OPTIONS.nextsource		= "Таймер до следующего $spell:%s (с источником)"
L.AUTO_TIMER_OPTIONS.nextspecial	= "Таймер до следующей спецспособности"
L.AUTO_TIMER_OPTIONS.nextcombo		= "Таймер до следующей комбо способности"--Используется для объединения двух способностей в один таймер

L.AUTO_TIMER_OPTIONS.var 			= "Таймер (с разницей) до кулдауна $spell:%s"
L.AUTO_TIMER_OPTIONS.varcount 		= "Таймер (с количеством и разницей) до кулдауна $spell:%s"
L.AUTO_TIMER_OPTIONS.varnp 			= "Только таймер на индикаторах здоровья (с разницей) до кулдауна $spell:%s"
L.AUTO_TIMER_OPTIONS.varpnp 		= "Только приоритетный таймер на индикаторах здоровья (с разницей) до кулдауна $spell:%s"
L.AUTO_TIMER_OPTIONS.varsource 		= "Таймер (с источником и разницей) до кулдауна $spell:%s"
L.AUTO_TIMER_OPTIONS.varspecial 	= "Таймер (с разницей) до кулдауна спецспособности"
L.AUTO_TIMER_OPTIONS.varcombo 		= "Таймер (с разницей) до кулдауна комбо-способностей"

L.AUTO_TIMER_OPTIONS.achievement 	= "Таймер для %s"
L.AUTO_TIMER_OPTIONS.stage			= "Таймер до следующей фазы"
L.AUTO_TIMER_OPTIONS.stagecount		= "Таймер (со счётчиком) до следующей фазы"
L.AUTO_TIMER_OPTIONS.stagecountcycle	= "Таймер (со счётчиком фаз и циклов) до следующей фазы"
L.AUTO_TIMER_OPTIONS.stagecontext		= "Таймер до следующего этапа $spell:%s"
L.AUTO_TIMER_OPTIONS.stagecontextcount	= "Таймер (со счётчиком) до следующего этапа $spell:%s"

L.AUTO_TIMER_OPTIONS.intermission	= "Таймер до следующей переходной фазы"
L.AUTO_TIMER_OPTIONS.intermissioncount	= "Таймер (со счётчиком) до следующей переходной фазы"
L.AUTO_TIMER_OPTIONS.adds			= "Таймер до появления аддов"
L.AUTO_TIMER_OPTIONS.addscount		= "Таймер (со счётчиком) до появления аддов"
L.AUTO_TIMER_OPTIONS.addscustom		= "Таймер до появления аддов"
L.AUTO_TIMER_OPTIONS.roleplay		= "Показывать таймер длительности ролевой игры"
L.AUTO_TIMER_OPTIONS.combat			= "Таймер до начала боя"

L.AUTO_ICONS_OPTION_TARGETS			= "Ставить метки на цели $spell:%s"
L.AUTO_ICONS_OPTION_TARGETS_TANK_A		= "Ставить метки на цели $spell:%s (приоритет: танк > ближний бой > дальний бой, затем по алфавиту)"
L.AUTO_ICONS_OPTION_TARGETS_TANK_R		= "Ставить метки на цели $spell:%s (приоритет: танк > ближний бой > дальний бой > состав рейда)"
L.AUTO_ICONS_OPTION_TARGETS_MELEE_A		= "Ставить метки на цели $spell:%s (приоритет: ближний бой, затем по алфавиту)"
L.AUTO_ICONS_OPTION_TARGETS_MELEE_R		= "Ставить метки на цели $spell:%s (приоритет: ближний бой > состав рейда)"
L.AUTO_ICONS_OPTION_TARGETS_RANGED_A	= "Ставить метки на цели $spell:%s (приоритет: дальний бой, затем по алфавиту)"
L.AUTO_ICONS_OPTION_TARGETS_RANGED_R	= "Ставить метки на цели $spell:%s (приоритет: дальний бой > состав рейда)"
L.AUTO_ICONS_OPTION_TARGETS_MRH			= "Ставить метки на цели $spell:%s (приоритет: ближний бой > дальний бой > целитель > состав рейда)"
L.AUTO_ICONS_OPTION_TARGETS_TOH			= "Ставить метки на цели $spell:%s (приоритет: танк > ближний бой > дальний бой > целитель > состав рейда)"
L.AUTO_ICONS_OPTION_TARGETS_ALPHA		= "Ставить метки на цели $spell:%s в алфавитном порядке"
L.AUTO_ICONS_OPTION_TARGETS_ROSTER		= "Ставить метки на цели $spell:%s с приоритетом рейдового состава"
L.AUTO_ICONS_OPTION_NPCS			= "Ставить метки на $spell:%s"
L.AUTO_ICONS_OPTION_CONFLICT		= " (Может конфликтовать с другими параметрами)"
L.AUTO_ARROW_OPTION_TEXT			= "Показывать стрелку DBM к цели, на которой $spell:%s"
L.AUTO_ARROW_OPTION_TEXT2			= "Показывать стрелку DBM от цели, на которой $spell:%s"
L.AUTO_ARROW_OPTION_TEXT3			= "Показывать стрелку DBM к точке для $spell:%s"

L.AUTO_YELL_OPTION_TEXT.shortyell	= "Кричать, когда на Вас $spell:%s"
L.AUTO_YELL_OPTION_TEXT.yell		= "Кричать (с именем игрока), когда на Вас $spell:%s"
L.AUTO_YELL_OPTION_TEXT.count		= "Кричать (со счётчиком), когда на Вас $spell:%s"
L.AUTO_YELL_OPTION_TEXT.fade		= "Кричать (с обратным отсчётом), когда $spell:%s спадает"
L.AUTO_YELL_OPTION_TEXT.shortfade	= "Кричать (с обратным отсчётом), когда $spell:%s спадает"
L.AUTO_YELL_OPTION_TEXT.iconfade	= "Кричать (с обратным отсчётом и меткой), когда $spell:%s спадает"
L.AUTO_YELL_OPTION_TEXT.position	= "Кричать (с позицией и именем игрока), когда на Вас $spell:%s"
L.AUTO_YELL_OPTION_TEXT.shortposition	= "Кричать (с позицией), когда на Вас $spell:%s"
L.AUTO_YELL_OPTION_TEXT.combo		= "Кричать (с пользовательским текстом), когда на Вас $spell:%s и другие заклинания"
L.AUTO_YELL_OPTION_TEXT.repeatplayer	= "Кричать повторно (с именем игрока), когда на Вас $spell:%s"
L.AUTO_YELL_OPTION_TEXT.repeaticon	= "Кричать повторно (с меткой), когда на Вас $spell:%s"
L.AUTO_YELL_OPTION_TEXT.icontarget	= "Кричать значками, когда на Вас $spell:%s, чтобы предупредить других"

L.AUTO_YELL_ANNOUNCE_TEXT.shortyell	= "%s"
L.AUTO_YELL_ANNOUNCE_TEXT.yell		= "%s на " .. UnitName("player")
L.AUTO_YELL_ANNOUNCE_TEXT.count		= "%s на " .. UnitName("player") .. " (%%d)"
L.AUTO_YELL_ANNOUNCE_TEXT.fade		= "%s спадает через %%d"
L.AUTO_YELL_ANNOUNCE_TEXT.shortfade	= "%%d"
L.AUTO_YELL_ANNOUNCE_TEXT.iconfade	= "{rt%%2$d}%%1$d"
L.AUTO_YELL_ANNOUNCE_TEXT.iconfadenoicon	= "%%1$d"
L.AUTO_YELL_ANNOUNCE_TEXT.position 	= "%s %%s на {rt%%d}"..UnitName("player").."{rt%%d}"
L.AUTO_YELL_ANNOUNCE_TEXT.positionnoIcon 	= "%s %%s на " ..UnitName("player")
L.AUTO_YELL_ANNOUNCE_TEXT.shortposition 	= "{rt%%1$d}%s"
L.AUTO_YELL_ANNOUNCE_TEXT.shortpositionnoicon 	= "%s"
L.AUTO_YELL_ANNOUNCE_TEXT.combo		= "%s и %%s"
L.AUTO_YELL_ANNOUNCE_TEXT.repeatplayer	= UnitName("player")
L.AUTO_YELL_ANNOUNCE_TEXT.repeaticon	= "{rt%%1$d}"
L.AUTO_YELL_ANNOUNCE_TEXT.icontarget	= "{rt%%1$d}{rt%%1$d}{rt%%1$d}"

L.AUTO_YELL_CUSTOM_POSITION				= "{rt%d}%s"--Перевод не требуется
L.AUTO_YELL_CUSTOM_FADE				= "%s спал"
L.AUTO_NAMEPLATE_OPTION_TEXT			= "Показывать ауры индикаторов для $spell:%s, используя совместимый аддон индикаторов или DBM"
L.AUTO_NAMEPLATE_OPTION_TEXT_FORCED		= "Показывать ауры индикаторов для $spell:%s, используя только DBM"
L.AUTO_RANGE_OPTION_TEXT			= "Показывать окно проверки дистанции (%s) для $spell:%s"
L.AUTO_RANGE_OPTION_TEXT_SHORT		= "Показывать окно проверки дистанции (%s)"
L.AUTO_RRANGE_OPTION_TEXT			= "Показывать окно обратной проверки дистанции (%s) для $spell:%s"
L.AUTO_RRANGE_OPTION_TEXT_SHORT		= "Показывать окно обратной проверки дистанции (%s)"
L.AUTO_INFO_FRAME_OPTION_TEXT		= "Показывать информационное окно для $spell:%s"
L.AUTO_INFO_FRAME_OPTION_TEXT2		= "Показывать информационное окно для обзора боя"
L.AUTO_INFO_FRAME_OPTION_TEXT3		= "Показывать информационный фрейм для $spell:%s (при достижении порога %%s)"
L.AUTO_READY_CHECK_OPTION_TEXT		= "Звук проверки готовности при пулле босса (даже если он не является целью)"
L.AUTO_SPEEDCLEAR_OPTION_TEXT		= "Таймер быстрого прохождения зоны"
L.AUTO_PRIVATEAURA_OPTION_TEXT			= "Звук оповещения ауры DBM для $spell:%s в этом бою."--Обычный (наиболее распространенный)
L.AUTO_AURASOUND_BOSS					= "Звук оповещения об ауре $spell:%s на любом боссе."
L.AUTO_AURASOUND_COTANK					= "Звук оповещения об ауре $spell:%s на настроенных вторых танках."
L.AUTO_AURASOUND_NAMEPLATE				= "Звук оповещения об ауре $spell:%s на индикаторах здоровья, включая дружественные."
L.AUTO_AURASOUND_UNIT					= "Звук оповещения об ауре $spell:%s на цели %s."
L.AUTO_PRIVATEAURA_OPTION_TARGET_TEXT	= "Звук оповещения ауры DBM, когда Вы являетесь целью $spell:%s."
L.AUTO_PRIVATEAURA_OPTION_GTFO_TEXT		= "Звук оповещения ауры DBM, когда нужно отойти от $spell:%s."
L.AUTO_PRIVATEAURA_OPTION_POST_TEXT		= "Звук оповещения о длительных эффектах $spell:%s в аурах DBM."
L.AUTO_CUSTOMTIMER_OPTION_TEXT		= "Показывать таймер для $spell:%s"
L.AUTO_CUSTOMALERT_OPTION_TEXT		= "Звук при применении $spell:%s"

L.AUTO_GOSSIP_BUFFS					= "Автовыбор диалога у NPC или профессий"
L.AUTO_GOSSIP_PERFORM_ACTION		= "Автовыбор диалога для действий (например, транспорт)"
L.AUTO_GOSSIP_START_ENCOUNTER		= "Автовыбор диалога для начала боя"--Это никогда не должно быть во множественном числе, поскольку оно не будет в трэш-моде, как два других
L.AUTO_GOSSIP_QUESTS				= "Автосдача предметов заданий (Shift — пропустить)"

-- New special warnings
L.MOVE_WARNING_BAR					= "Полоса предупреждения"
L.MOVE_WARNING_MESSAGE				= "Спасибо за использование Deadly Boss Mods"
L.MOVE_SPECIAL_WARNING_BAR			= "Полоса спецпредупреждения"
L.MOVE_SPECIAL_WARNING_TEXT			= "Спецпредупреждение"

L.MOVE_PRIVATE_AURA_TEXT			= "<секрет> нацелен на Вас заклинанием <секрет>"
L.MOVE_PRIVATE_AURA_DISABLED		= "Предпросмотр отключен, поскольку функция 'Приватные ауры' отключена глобально в настройках."

L.ARROW_MOVABLE						= "Стрелка"
L.ARROW_WAY_USAGE					= "/dway <x> <y>: создать стрелку на точку (координаты текущей зоны)"
L.ARROW_WAY_SUCCESS					= "Скрыть стрелку: /dbm arrow hide или дойдите до места"
L.ARROW_ERROR_USAGE	= {
	"Использование " .. L.DBM .. "-Arrow:",
	"-----------------",
	"/dbm arrow <x> <y>: создать стрелку, указывающую в определенную точку (используя координаты мира)",
	"/dbm arrow map <x> <y>: создать стрелку, указывающую в определенную точку (используя координаты зоны)",
	"/dbm arrow <player>: создать стрелку, указывающую на определенного игрока в Вашей группе или рейде (с учётом регистра!)",
	"/dbm arrow hide: скрыть стрелку",
	"/dbm arrow move: сделать стрелку подвижной"
}

L.SPEED_KILL_TIMER_TEXT				= "Рекордная победа"
L.SPEED_CLEAR_TIMER_TEXT			= "Лучшее прохождение"
L.TIMER_RESPAWN						= "Появление %s"

L.LAG_HEADER						= "DBM — результаты проверки задержки"
L.DUR_HEADER						= "DBM — результаты проверки прочности"
L.KEYSTONES_HEADER					= "DBM — ключи М+"
L.GEAR_HEADER						= "DBM — результаты проверки экипировки"
L.GEAR_MISSING_GEMS					= "Отсутствуют самоцветы"
L.GEAR_MISSING_ENCHANTS				= "Отсутствуют чары"
L.GEAR_DURABILITY					= "Прочность %"
L.GEAR_BROKEN						= "Сломан"
L.RAIDCHECKS_TAB_CONSUMABLES		= "Расходники"
L.RAIDCHECKS_TAB_GEAR				= "Экипировка"
L.RAIDCHECKS_TAB_LATENCY			= "Задержка"
L.CONSUMABLES_HEADER				= "DBM — проверка расходников"
L.CONSUMABLES_FLASK					= "Настои"
L.CONSUMABLES_FOOD					= "Еда"
L.CONSUMABLES_WEAPON				= "Оружие"
L.CONSUMABLES_HS					= "Камень здоровья"
L.CONSUMABLES_RUNE					= "Руна"
L.CONSUMABLES_NA					= "Н/Д"
L.BREZ_HEADER						= "Боевое воскрешение"

L.OVERRIDE_ACTIVATED				= "Лидер рейда включил перезапись конфигурации для этого боя."

--LDB
L.LDB_TOOLTIP_HELP1					= "[ЛКМ] — открыть DBM"
L.LDB_TOOLTIP_HELP2					= "[Alt+ПКМ] — переключить в беззвучный режим"
L.SILENTMODE_IS						= "Тихий режим: "

L.WORLD_BUFFS.hordeOny			= "Народы Орды, жители Оргриммара! Приходите, собирайтесь и поздравляйте героя Орды"
L.WORLD_BUFFS.allianceOny		= "Граждане и союзники Штормграда, в этот день вершилась история."
L.WORLD_BUFFS.hordeNef			= "НЕФАРИАН УБИТ! Жители Оргриммара"
L.WORLD_BUFFS.allianceNef		= "Граждане Альянса! Владыка Черной горы повержен!"
L.WORLD_BUFFS.zgHeart			= "Теперь остался лишь один шаг до избавления от Свежевателя Душ"
L.WORLD_BUFFS.zgHeartBooty		= "Кровавый Свежеватель Душ побежден! Теперь нам ничто не угрожает!"
L.WORLD_BUFFS.zgHeartYojamba	= "Начинайте ритуал, слуги мои. Мы должны отправить сердце Хаккара обратно в Пустоту!"
L.WORLD_BUFFS.rendHead			= "Самозванец Ренд Чернорук мертв!"
L.WORLD_BUFFS.blackfathomBoon	= "Дар Непроглядной Пучины"

-- Раздражающее всплывающее окно, особенно для классических игроков
L.DBM_INSTALL_REMINDER_HEADER	= "Обнаружена неполная установка DBM!"
L.DBM_INSTALL_REMINDER_EXPLAIN	= "Добро пожаловать в %s. DBM моды для боссов находятся в %s, которые у Вас не установлены. DBM не будет показывать таймеры или предупреждения в этой зоне, пока Вы не установите %s!"
L.DBM_INSTALL_REMINDER_DISABLE	= "Отключить все предупреждения и таймеры DBM в этой зоне." -- Используется, когда мы считаем, что мод не установлен по ошибке пользователя (т.е. текущие рейды)
L.DBM_INSTALL_REMINDER_DISABLE2 = "Больше не показывать для этого пакета." -- Используется для неважных модов, например, подземелий
L.DBM_INSTALL_REMINDER_DL_WAGO	= "Нажмите " .. (IsMacClient() and "Cmd-C" or "Ctrl-C")  ..  " — скопировать ссылку Wago.io"
L.DBM_INSTALL_REMINDER_DL_CURSE	= "Нажмите " .. (IsMacClient() and "Cmd-C" or "Ctrl-C")  ..  " — скопировать ссылку CurseForge"
L.DBM_INSTALL_PACKAGE_VANILLA	= "Модуль 'Классика и Сезон открытий'"
L.DBM_INSTALL_PACKAGE_BCC		= "Модуль 'Burning Crusade'"
L.DBM_INSTALL_PACKAGE_WRATH		= "Модуль 'Гнев Короля-лича'"
L.DBM_INSTALL_PACKAGE_CATA		= "Модуль 'Катаклизм'"
L.DBM_INSTALL_PACKAGE_MOP		= "Модуль 'Пандария'"
L.DBM_INSTALL_PACKAGE_DUNGEON	= "Модуль 'Подземелья, вылазки, испытания и события'"

-- Tests

-- Boss tooltip
L.TOOLTIP_DBM					= "Информация DBM"
L.TOOLTIP_ENRAGE_TIMER			= "Таймер берсерка"
L.TOOLTIP_KILLS					= "Убийства (%s)"
L.TOOLTIP_WIPES					= "Вайпы (%s)"
L.TOOLTIP_FASTEST				= "Быстрое убийство (%s)"

-- Difficulty info not found in normal globals, used by both GUI and tooltip
L.FOLLOWER					= "Союзник"
L.STORY					    = PLAYER_DIFFICULTY_STORY_RAID or "Сюжет"
L.DUOS						= "Дуо"

-- Keystone dungeon names (keep to a max of 6 characters)
-- See https://wago.tools/db2/MapChallengeMode for ID => Dungeon Names
L.KEYSTONE_NAMES[197] = 'ОА' -- Eye of Azshara
L.KEYSTONE_NAMES[198] = 'ЧТС' -- Darkheart Thicket
L.KEYSTONE_NAMES[199] = 'КЧЛ' -- Black Rook Hold
L.KEYSTONE_NAMES[200] = 'ЧД' -- Halls of Valor
L.KEYSTONE_NAMES[206] = 'ЛН' -- Neltharion's Lair
L.KEYSTONE_NAMES[207] = 'КС' -- Vault of the Wardens
L.KEYSTONE_NAMES[208] = 'УАП' -- Maw of Souls
L.KEYSTONE_NAMES[209] = 'КС' -- The Arcway
L.KEYSTONE_NAMES[210] = 'КЗ' -- Court of Stars
L.KEYSTONE_NAMES[227] = 'ВКН' -- Return to Karazhan: Lower
L.KEYSTONE_NAMES[233] = 'СВН' -- Cathedral of Eternal Night
L.KEYSTONE_NAMES[234] = 'ВКВ' -- Return to Karazhan: Upper
L.KEYSTONE_NAMES[239] = 'ПТ' -- Seat of the Triumvirate

L.KEYSTONE_NAMES[378] = 'ЧП' -- Halls of Atonement
L.KEYSTONE_NAMES[391] = 'РТУЧ' -- Tazavesh: Streets of Wonder
L.KEYSTONE_NAMES[392] = 'РТГС' -- Tazavesh: So'leah's Gambit
L.KEYSTONE_NAMES[499] = 'ПСП' -- Priority of the Sacred Flame
L.KEYSTONE_NAMES[503] = 'АКГО' -- Ara-Kara, City of Echoes
L.KEYSTONE_NAMES[505] = 'СР' -- The Dawnbreaker
L.KEYSTONE_NAMES[525] = 'ШЛЮЗ' -- Operation Floodgate
L.KEYSTONE_NAMES[542] = 'ЗА' -- Eco-Dome Al'dani

L.KEYSTONE_NAMES[161] = 'НП' -- Skyreach
L.KEYSTONE_NAMES[402] = 'АА' -- Algeth'ar Academy
L.KEYSTONE_NAMES[556] = 'ЯС' -- Pit of Saron
L.KEYSTONE_NAMES[557] = 'ШВ' -- Windrunner Spire
L.KEYSTONE_NAMES[558] = 'ТМ' -- Magister's Terrace (new)
L.KEYSTONE_NAMES[559] = 'УНЗ' -- Nexus-Point Xenas
L.KEYSTONE_NAMES[560] = 'ПМ' -- Miasara Caverns
L.KEYSTONE_NAMES[583] = 'ПТ' -- Hell (IE Seat of the Triumvirate)

L.KEYSTONE_NAMES[249] = 'ГК' -- King's Rest
L.KEYSTONE_NAMES[250] = 'ХС' -- Temple of Sethraliss
L.KEYSTONE_NAMES[399] = 'РОЖ' -- Ruby Life Pools
L.KEYSTONE_NAMES[584] = 'СД' -- The Blinding Vale
L.KEYSTONE_NAMES[585] = 'АШБ' -- Voidscar Arena
L.KEYSTONE_NAMES[586] = 'БН' -- Den of Nalorakk
L.KEYSTONE_NAMES[587] = 'ЗД' -- Murder Row
L.KEYSTONE_NAMES[588] = 'АК' -- Altar of Fangs

L.KEYSTONE_NAMES[169] = 'ЖД' -- Iron Docks
L.KEYSTONE_NAMES[251] = 'ПОДГН' -- The Underrot
L.KEYSTONE_NAMES[316] = 'КН' -- The Stonecore
L.KEYSTONE_NAMES[382] = 'КК' -- Sanguine Depths
L.KEYSTONE_NAMES[409] = 'УНТ' -- Uldaman: Legacy of Tyr
L.KEYSTONE_NAMES[593] = 'ЗТ' -- Thraegar's Stand

-- Midnight jazz
L.MN_TIMELINE_HEADER	= "Использовать временную шкалу Blizzard или полосы DBM?"
L.MN_BLIZZARD_TIMELINE	= "Временная шкала Blizzard"
L.MN_DBM_TIMELINE		= "Полосы DBM"
L.MN_WARNINGS_HEADER	= "Использовать боевые предупреждения Blizzard или предупреждения DBM?"
L.MN_BLIZZARD_WARNINGS	= "Предупреждения Blizzard"
L.MN_DBM_WARNINGS		= "Предупреждения DBM"
L.MN_TEXT_TIMERS_HEADER	= "Использовать текстовые таймеры?\n(Используются данные полос DBM, даже если полосы не отображаются)"
