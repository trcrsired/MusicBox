local MusicBox = LibStub("AceAddon-3.0"):GetAddon("MusicBox")
local PlayMusic = PlayMusic
local StopMusic = StopMusic
local type = type
local format = string.format
local random = math.random
local wipe = wipe

local C_AddOns = C_AddOns
if C_AddOns == nil then
	C_AddOns = _G
end
local LoadAddOn = C_AddOns.LoadAddOn

local C_CVar = C_CVar
local GetCVar = (C_CVar and C_CVar.GetCVar) or GetCVar
local SetCVar = (C_CVar and C_CVar.SetCVar) or SetCVar

local saved_enable_music
local function enableMusicChannel()
	if not GetCVar or not SetCVar then
		return
	end
	local current = GetCVar("Sound_EnableMusic")
	if saved_enable_music == nil then
		saved_enable_music = current or "1"
	end
	if current ~= "1" then
		SetCVar("Sound_EnableMusic", "1")
	end
end

local function restoreMusicChannel()
	if saved_enable_music ~= nil and GetCVar and SetCVar then
		if GetCVar("Sound_EnableMusic") ~= saved_enable_music then
			SetCVar("Sound_EnableMusic", saved_enable_music)
		end
	end
	saved_enable_music = nil
end

function MusicBox:PlayMusic(music)
	if self.db.profile.playing == true and music then
		if self.timer then
			self:CancelTimer(self.timer)
			self.timer = nil
		end
		enableMusicChannel()
		local length = 0.1
		local toplay
		if type(music) == "table" then
			length = tonumber(music[2]) or 0.1
			toplay = music[1]
		elseif type(music) == "number" then
			local listfile_music = self.listfile_music
			if listfile_music == nil then
				LoadAddOn("MusicBox_GameMusic")
				listfile_music = self.listfile_music
			end
			local musicinfo = listfile_music and listfile_music[music]
			if not musicinfo then
				self.timer = self:ScheduleTimer("TimerFeedBack", 0.1)
				return
			end
			length = tonumber(musicinfo[3]) or 0.1
			if WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
				toplay = music
			else
				toplay = format("%s/%s", self.listfile_music_prefix[musicinfo[1]], musicinfo[2])
			end
		end
		if not toplay then
			self.timer = self:ScheduleTimer("TimerFeedBack", 0.1)
			return
		end
		if 2 < length then
			self.now_playing = music
			self.playing_sound = toplay
			PlayMusic(toplay)
			self.timer = self:ScheduleTimer("TimerFeedBack", length - 2)
		else
			self.now_playing = nil
			self.playing_sound = nil
			StopMusic()
			self.timer = self:ScheduleTimer("TimerFeedBack", 0.1)
		end
	end
end

function MusicBox:StopMusic()
	local active = self.timer ~= nil or self.playing_sound ~= nil
	if self.timer then
		self:CancelTimer(self.timer)
		self.timer = nil
	end
	self.now_playing = nil
	self.playing_sound = nil
	if active then
		StopMusic()
	end
end

local shuffle_order = {}
local order_pos = 0
local function shuffle_order_playlist(pl)
	wipe(shuffle_order)
	order_pos = 0
	for i = 1, #pl do
		shuffle_order[i] = i
	end
	for i = #shuffle_order, 2, -1 do
		local r = random(1, i)
		local t = shuffle_order[r]
		shuffle_order[r] = shuffle_order[i]
		shuffle_order[i] = t
	end
end

local current_playlist
local await_playlist

function MusicBox:NextMusic()
	if self.db.profile.playing and current_playlist then
		if self.timer then
			self:CancelTimer(self.timer)
			self.timer = nil
			self.now_playing = nil
			self.playing_sound = nil
		end
		self:TimerFeedBack()
	end
end

function MusicBox:TimerFeedBack()
	if await_playlist then
		current_playlist = await_playlist
		await_playlist = nil
		shuffle_order_playlist(current_playlist)
	end
	if current_playlist == nil or #current_playlist == 0 then
		self:StopMusic()
		return
	end
	if #current_playlist ~= #shuffle_order or order_pos == #shuffle_order then
		shuffle_order_playlist(current_playlist)
	end
	order_pos = order_pos + 1
	self:PlayMusic(current_playlist[shuffle_order[order_pos]])
end

function MusicBox:Stop()
	self:StopMusic()
	current_playlist = nil
	restoreMusicChannel()
end

function MusicBox:GetCurrentPlayList()
	return current_playlist
end

function MusicBox:PlayPlaylist(pl)
	if current_playlist ~= pl then
		current_playlist = pl
		if self.timer then
			self:CancelTimer(self.timer)
			self.timer = nil
			self.now_playing = nil
			self.playing_sound = nil
			shuffle_order_playlist(current_playlist)
			self:TimerFeedBack()
		elseif self.db.profile.playing then
			enableMusicChannel()
			shuffle_order_playlist(current_playlist)
			self:TimerFeedBack()
		end
	end
end

function MusicBox:SetAwaitPlayList(pl)
	if current_playlist == pl then
		return
	end
	if current_playlist == nil then
		self:PlayPlaylist(pl)
		await_playlist = nil
	else
		await_playlist = pl
	end
end

function MusicBox:Start()
	if self.db.profile.playing == true and current_playlist then
		enableMusicChannel()
		shuffle_order_playlist(current_playlist)
		self:TimerFeedBack()
	else
		self:StopMusic()
		if self.db.profile.playing ~= true then
			restoreMusicChannel()
		end
	end
end

function MusicBox:HookPlayMusic(music)
	if self.db.profile.playing == true and current_playlist and self.timer and self.playing_sound then
		-- Keep MusicBox's playlist in control if built-in music tries to take over.
		PlayMusic(self.playing_sound)
		return
	end
	if self.timer then
		self:CancelTimer(self.timer)
		self.timer = nil
		self.now_playing = nil
		self.playing_sound = nil
	end
end

function MusicBox:HookStopMusic()
	self:Start()
end

function MusicBox:PLAYER_LOGOUT()
	self:Stop()
end
