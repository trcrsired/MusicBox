local LibStub = LibStub
local AceAddon = LibStub("AceAddon-3.0")
local AceLocale = LibStub("AceLocale-3.0")
local MusicBox = AceAddon:GetAddon("MusicBox")
local MusicBox_Options = AceAddon:GetAddon("MusicBox_Options")
local L = AceLocale:GetLocale("MusicBox_Options")

local PWA_PLAYER_URL = "https://pwa-player.pages.dev"
local PWA_STORE_URL = "https://pwa-store-7x5.pages.dev"

local lua_text = ""
local playlist_name = "PWA Player"

local function parse_lua_playlist(text)
    if type(text) ~= "string" then
        return nil, "no Lua table provided"
    end

    local pos = 1
    local len = #text
    if len == 0 or not string.find(text, "%S") then
        return nil, "no Lua table provided"
    end
    -- Skip a UTF-8 BOM if the table was pasted from a downloaded file.
    if string.byte(text, 1) == 239 and string.byte(text, 2) == 187 and string.byte(text, 3) == 191 then
        pos = 4
    end

    local function current()
        return string.sub(text, pos, pos)
    end

    local function skip_ws()
        while pos <= len do
            local c = string.byte(text, pos)
            if c == 32 or c == 9 or c == 10 or c == 13 then
                pos = pos + 1
            elseif c == 45 and string.byte(text, pos + 1) == 45 then
                pos = pos + 2
                local eq = string.match(text, "^%[(=*)%[", pos)
                if eq then
                    local close = "]" .. eq .. "]"
                    local found = string.find(text, close, pos + #eq + 2, true)
                    if found then
                        pos = found + #close
                    else
                        pos = len + 1
                    end
                else
                    local nl = string.find(text, "\n", pos, true)
                    if nl then
                        pos = nl + 1
                    else
                        pos = len + 1
                    end
                end
            else
                break
            end
        end
    end

    local function fail(msg)
        error({ msg = msg, pos = pos }, 0)
    end

    local function parse_string()
        skip_ws()
        local quote = string.byte(text, pos)
        if quote ~= 34 and quote ~= 39 then
            fail("expected a quoted string")
        end
        pos = pos + 1
        local out = {}
        local n = 0
        while pos <= len do
            local b = string.byte(text, pos)
            if b == quote then
                pos = pos + 1
                return table.concat(out)
            elseif b == 92 then
                pos = pos + 1
                local e = string.sub(text, pos, pos)
                if e == "" then
                    fail("unfinished escape sequence")
                elseif e == "a" then
                    n = n + 1; out[n] = "\a"; pos = pos + 1
                elseif e == "b" then
                    n = n + 1; out[n] = "\b"; pos = pos + 1
                elseif e == "f" then
                    n = n + 1; out[n] = "\f"; pos = pos + 1
                elseif e == "n" then
                    n = n + 1; out[n] = "\n"; pos = pos + 1
                elseif e == "r" then
                    n = n + 1; out[n] = "\r"; pos = pos + 1
                elseif e == "t" then
                    n = n + 1; out[n] = "\t"; pos = pos + 1
                elseif e == "v" then
                    n = n + 1; out[n] = "\v"; pos = pos + 1
                elseif e == "\\" or e == '"' or e == "'" then
                    n = n + 1; out[n] = e; pos = pos + 1
                elseif e == "\n" or e == "\r" then
                    if e == "\r" and string.sub(text, pos + 1, pos + 1) == "\n" then
                        pos = pos + 1
                    end
                    n = n + 1; out[n] = "\n"; pos = pos + 1
                elseif e == "z" then
                    pos = pos + 1
                    while pos <= len do
                        local c = string.byte(text, pos)
                        if c == 32 or c == 9 or c == 10 or c == 13 then
                            pos = pos + 1
                        else
                            break
                        end
                    end
                elseif e == "x" then
                    local hex = string.sub(text, pos + 1, pos + 2)
                    if not string.match(hex, "^[0-9a-fA-F][0-9a-fA-F]$") then
                        fail("invalid hex escape")
                    end
                    n = n + 1; out[n] = string.char(tonumber(hex, 16)); pos = pos + 3
                elseif string.match(e, "%d") then
                    local digits = string.match(text, "^%d%d?%d?", pos)
                    local v = tonumber(digits, 10)
                    if not v or v > 255 then
                        fail("invalid decimal escape")
                    end
                    n = n + 1; out[n] = string.char(v); pos = pos + #digits
                else
                    fail("unsupported escape \\" .. e)
                end
            else
                local start = pos
                while pos <= len do
                    local c = string.byte(text, pos)
                    if c == quote or c == 92 then
                        break
                    end
                    pos = pos + 1
                end
                if pos > len then
                    fail("unterminated string")
                end
                n = n + 1
                out[n] = string.sub(text, start, pos - 1)
            end
        end
        fail("unterminated string")
    end

    local function parse_number()
        skip_ws()
        local start = pos
        local c = current()
        if c == "-" or c == "+" then
            pos = pos + 1
        end
        local saw_digit = false
        while pos <= len do
            local b = string.byte(text, pos)
            if b >= 48 and b <= 57 then
                saw_digit = true
                pos = pos + 1
            else
                break
            end
        end
        if current() == "." then
            pos = pos + 1
            while pos <= len do
                local b = string.byte(text, pos)
                if b >= 48 and b <= 57 then
                    saw_digit = true
                    pos = pos + 1
                else
                    break
                end
            end
        end
        c = current()
        if c == "e" or c == "E" then
            local save = pos
            pos = pos + 1
            c = current()
            if c == "+" or c == "-" then
                pos = pos + 1
            end
            local exp_start = pos
            while pos <= len do
                local b = string.byte(text, pos)
                if b >= 48 and b <= 57 then
                    pos = pos + 1
                else
                    break
                end
            end
            if pos == exp_start then
                pos = save
            end
        end
        if not saw_digit then
            fail("expected a duration number")
        end
        local value = tonumber(string.sub(text, start, pos - 1))
        if not value then
            fail("invalid duration number")
        end
        return value
    end

    local function expect(ch)
        skip_ws()
        if current() ~= ch then
            fail("expected '" .. ch .. "'")
        end
        pos = pos + 1
    end

    local function parse_entry()
        expect("{")
        local path = parse_string()
        if path == "" then
            fail("song path cannot be empty")
        end
        skip_ws()
        local sep = current()
        if sep ~= "," and sep ~= ";" then
            fail("expected ',' between path and length")
        end
        pos = pos + 1
        local length = parse_number()
        if length <= 0 then
            fail("song length must be positive")
        end
        skip_ws()
        sep = current()
        if sep == "," or sep == ";" then
            pos = pos + 1
            skip_ws()
        end
        expect("}")
        return { path, length }
    end

    skip_ws()
    if string.sub(text, pos, pos + 5) == "return" then
        local after = string.sub(text, pos + 6, pos + 6)
        if not string.match(after, "[%w_]") then
            pos = pos + 6
        end
    end
    skip_ws()
    if current() ~= "{" then
        fail("expected '{' to start the playlist table")
    end
    pos = pos + 1
    skip_ws()
    local entries = {}
    if current() == "}" then
        pos = pos + 1
    else
        while true do
            entries[#entries + 1] = parse_entry()
            skip_ws()
            local ch = current()
            if ch == "," or ch == ";" then
                pos = pos + 1
                skip_ws()
                if current() == "}" then
                    pos = pos + 1
                    break
                end
            elseif ch == "}" then
                pos = pos + 1
                break
            else
                fail("expected ',' or '}'")
            end
        end
    end
    skip_ws()
    if pos <= len then
        fail("unexpected trailing text")
    end
    if #entries == 0 then
        fail("playlist table is empty")
    end
    return entries
end

local function parse_playlist_text(text)
    local ok, result = pcall(parse_lua_playlist, text)
    if ok then
        return result
    end
    if type(result) == "table" and result.msg then
        return nil, string.format("%s (at character %d)", result.msg, result.pos or 0)
    end
    return nil, tostring(result)
end

local function open_url(url)
    if type(LaunchURL) == "function" then
        local ok = pcall(LaunchURL, url)
        if ok then
            return
        end
    end
    MusicBox:Print(url)
end

local function refresh_options()
    local registry = LibStub("AceConfigRegistry-3.0", true)
    if registry and registry.NotifyChange then
        registry:NotifyChange("MusicBox")
    end
end

local function import_lua_playlist()
    local name = string.match(playlist_name or "", "^%s*(.-)%s*$")
    if not name or name == "" then
        MusicBox:Print(L["Playlist name cannot be empty."])
        return
    end
    local entries, err = parse_playlist_text(lua_text)
    if not entries then
        MusicBox:Print(string.format(L["Failed to import PWA Player playlist: %s"], tostring(err)))
        return
    end
    MusicBox:AddPlaylist(name, entries)
    refresh_options()
    MusicBox:Print(string.format(L["Imported %d song(s) into playlist \"%s\"."], #entries, name))
end

local order = 0
local function get_order()
    local temp = order
    order = order + 1
    return temp
end

MusicBox_Options:push("pwa", {
    name = L["PWA Player"],
    type = "group",
    args = {
        intro = {
            order = get_order(),
            name = L["In PWA Player, use 'Export as -> WoW MusicBox' in a playlist or external storage folder menu, then paste the Lua table below."],
            type = "description",
            width = "full",
        },
        open_player = {
            order = get_order(),
            name = L["Open PWA Player"],
            type = "execute",
            width = "full",
            func = function()
                open_url(PWA_PLAYER_URL)
            end,
        },
        player_url = {
            order = get_order(),
            name = L["PWA Player URL"],
            type = "input",
            width = "full",
            get = function()
                return PWA_PLAYER_URL
            end,
            set = function() end,
        },
        open_store = {
            order = get_order(),
            name = L["Open PWA Store"],
            type = "execute",
            width = "full",
            func = function()
                open_url(PWA_STORE_URL)
            end,
        },
        store_url = {
            order = get_order(),
            name = L["PWA Store URL"],
            type = "input",
            width = "full",
            get = function()
                return PWA_STORE_URL
            end,
            set = function() end,
        },
        import_name = {
            order = get_order(),
            name = L["Playlist Name"],
            type = "input",
            setOnChange = true,
            width = "full",
            get = function()
                return playlist_name
            end,
            set = function(_, val)
                playlist_name = val
            end,
        },
        lua_table = {
            order = get_order(),
            name = L["Lua Playlist Table"],
            desc = L["Paste the Lua table exported by PWA Player here."],
            type = "input",
            multiline = true,
            setOnChange = true,
            width = "full",
            get = function()
                return lua_text
            end,
            set = function(_, val)
                lua_text = val
            end,
        },
        import_button = {
            order = get_order(),
            name = L["Import Lua Playlist"],
            type = "execute",
            width = "full",
            func = import_lua_playlist,
        },
        clear_button = {
            order = get_order(),
            name = L["Clear"],
            type = "execute",
            width = "full",
            func = function()
                lua_text = ""
            end,
        },
    },
})
