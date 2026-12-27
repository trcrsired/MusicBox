-- Embedded localization tables for World of Warcraft.
-- English is the fallback; only existing translations from this addon are embedded.
local LOCALE = GetLocale()

local enUS = {
	["Clear"] = "Clear",
	["Database"] = "Database",
	["Failed to import PWA Player playlist: %s"] = "Failed to import PWA Player playlist: %s",
	["Icon"] = "Icon",
	["Import Lua Playlist"] = "Import Lua Playlist",
	["Imported %d song(s) into playlist \"%s\"."] = "Imported %d song(s) into playlist \"%s\".",
	["In PWA Player, use 'Export as -> WoW MusicBox' in a playlist or external storage folder menu, then paste the Lua table below."] = "In PWA Player, use 'Export as -> WoW MusicBox' in a playlist or external storage folder menu, then paste the Lua table below.",
	["Inns and major cities"] = "Inns and major cities",
	["Length(sec)"] = "Length(sec)",
	["Lua Playlist Table"] = "Lua Playlist Table",
	["Mainline_desc"] = "Retail WoW (well, Blizzard calls it mainline wow internally) provides much more music than classic wow. If you have extracted the music with CascView from the Retail Version of WoW, you can enable this toggle to play game music for Retail. Currently, we only provide music for the main cities.",
	["Open PWA Player"] = "Open PWA Player",
	["Open PWA Store"] = "Open PWA Store",
	["PWA Player"] = "PWA Player",
	["PWA Player URL"] = "PWA Player URL",
	["PWA Store URL"] = "PWA Store URL",
	["Paste the Lua table exported by PWA Player here."] = "Paste the Lua table exported by PWA Player here.",
	["Path"] = "Path",
	["Play Game Music With Path"] = "Play Game Music With Path",
	["Play Game Music from Retail WoW"] = "Play Game Music from Retail WoW",
	["Play Game Music with Playlist"] = "Play Game Music with Playlist",
	["Play game music alongside the selected playlist when game music data is available for the current zone; otherwise play the playlist alone."] = "Play game music alongside the selected playlist when game music data is available for the current zone; otherwise play the playlist alone.",
	["Playgamemusicpath_desc"] = "PlayMusic API plays in-game music with their path's Jenkins hash. However, if the music file does not exist, you may want to use a path instead. This toggle switches music playing with the path instead of the hash value. This toggle needs a reloading of addon.",
	["Playlist"] = "Playlist",
	["Playlist Name"] = "Playlist Name",
	["Playlist name cannot be empty."] = "Playlist name cannot be empty.",
	["Select All"] = "Select All",
	["Song"] = "Song",
}

local deDE = {
	["Inns and major cities"] = "Gasthäuser und Hauptstädte",
	["Length(sec)"] = "Länge(Sek.)",
	["Path"] = "Pfad",
	["Playlist"] = "Wiedergabeliste",
	["Song"] = "Lied",
}

local koKR = {
	["Database"] = "데이터베이스",
	["Inns and major cities"] = "여관 및 주요 도시",
	["Length(sec)"] = "길이(초)",
	["Path"] = "경로",
	["Playlist"] = "재생 목록",
	["Select All"] = "모두 선택",
	["Song"] = "노래",
}

local ruRU = {
	["Database"] = "База данных",
	["Failed to import PWA Player playlist: %s"] = "Не удалось импортировать плейлист PWA Player: %s",
	["Icon"] = "Значок",
	["Import Lua Playlist"] = "Импортировать Lua-плейлист",
	["In PWA Player, use 'Export as -> WoW MusicBox' in a playlist or external storage folder menu, then paste the Lua table below."] = "В PWA Player выберите «Экспорт как -> WoW MusicBox» в меню плейлиста или папки внешнего хранилища, затем вставьте Lua-таблицу ниже.",
	["Inns and major cities"] = "Таверны и крупные города",
	["Length(sec)"] = "Длина (сек)",
	["Lua Playlist Table"] = "Lua-таблица плейлиста",
	["Mainline_desc"] = "Актуальный WoW (разработчики из Blizzard называет его mainline wow) содержит гораздо больше музыки, чем классическая версия. Если вы извлекли музыку с помощью CascView из актуальной версии WoW, вы можете включить этот переключатель, чтобы воспроизводить игровую музыку в актуальной версии в игре. В настоящее время мы предоставляем музыку только для основных городов.",
	["Open PWA Player"] = "Открыть PWA Player",
	["Open PWA Store"] = "Открыть PWA Store",
	["PWA Player"] = "PWA Player",
	["PWA Player URL"] = "URL PWA Player",
	["PWA Store URL"] = "URL PWA Store",
	["Paste the Lua table exported by PWA Player here."] = "Вставьте сюда Lua-таблицу, экспортированную из PWA Player.",
	["Path"] = "Патч",
	["Play Game Music With Path"] = "Воспроизведение игровой музыки с помощью пути",
	["Play Game Music from Retail WoW"] = "Воспроизведение игровой музыки из актуальной версии WoW",
	["Playgamemusicpath_desc"] = "PlayMusic API воспроизводит внутриигровую музыку с помощью Хеш-функции Дженкинса. Однако, если музыкальный файл не существует, вы можете использовать вместо него путь. Этот переключатель переключает воспроизводимую музыку с помощью пути вместо хеш-значения. Этот переключатель требует перезагрузки аддона.",
	["Playlist"] = "Список воспроизведения",
	["Playlist Name"] = "Название плейлиста",
	["Playlist name cannot be empty."] = "Название плейлиста не может быть пустым.",
	["Select All"] = "Выбрать все",
	["Song"] = "Песня",
}

local zhCN = {
	["Database"] = "数据库",
	["Failed to import PWA Player playlist: %s"] = "导入 PWA Player 播放列表失败：%s",
	["Icon"] = "图标",
	["Import Lua Playlist"] = "导入 Lua 播放列表",
	["In PWA Player, use 'Export as -> WoW MusicBox' in a playlist or external storage folder menu, then paste the Lua table below."] = "在 PWA Player 中，通过播放列表或外部存储文件夹菜单选择“导出为 -> WoW MusicBox”，然后将下方的 Lua 表粘贴到这里。",
	["Inns and major cities"] = "旅店和主城",
	["Length(sec)"] = "长度(秒)",
	["Lua Playlist Table"] = "Lua 播放列表数据表",
	["Mainline_desc"] = "正式服的魔兽世界（嗯，暴雪内部称之为主线魔兽世界）提供了比经典怀旧服的魔兽世界更多的音乐。如果您已经使用CascView从正式服版本的魔兽世界中提取了音乐，则可以启用此开关以播放零售版的游戏音乐。目前，我们仅为主城提供音乐。",
	["Open PWA Player"] = "打开 PWA Player",
	["Open PWA Store"] = "打开 PWA Store",
	["PWA Player"] = "PWA Player",
	["PWA Player URL"] = "PWA Player URL",
	["PWA Store URL"] = "PWA Store URL",
	["Paste the Lua table exported by PWA Player here."] = "在此粘贴由 PWA Player 导出的 Lua 表。",
	["Path"] = "路径",
	["Play Game Music With Path"] = "用路径播放游戏音乐",
	["Play Game Music from Retail WoW"] = "播放正式服的游戏音乐",
	["Playgamemusicpath_desc"] = "PlayMusic API使用其路径的Jenkins哈希播放游戏音乐。但是，如果音乐文件不存在，您可能希望使用路径。该选项切换以路径而不是哈希值播放音乐。需要重新加载插件。",
	["Playlist"] = "播放列表",
	["Playlist Name"] = "播放列表名称",
	["Playlist name cannot be empty."] = "播放列表名称不能为空。",
	["Select All"] = "选中全部",
	["Song"] = "歌曲",
}

local tables = {
	enUS = enUS, enGB = enUS,
	deDE = deDE,
	koKR = koKR,
	ruRU = ruRU,
	zhCN = zhCN,
}
setmetatable(enUS, { __index = function(_, key) return key end })
local L = tables[LOCALE] or enUS
if L ~= enUS then
	setmetatable(L, { __index = enUS })
end
MusicBox_Options_Locale = L
