local MusicBox = LibStub("AceAddon-3.0"):GetAddon("MusicBox")
local GetInstanceInfo = GetInstanceInfo
local IsResting = IsResting
local UnitIsGhost = UnitIsGhost
local C_AddOns = C_AddOns
if C_AddOns == nil then
	C_AddOns = _G
end
local LoadAddOn = C_AddOns.LoadAddOn
--------------------------------------------------------------------------------------

function MusicBox:PlayMainlineMusic(subzone)
	local profile = self.db.profile
	local mainline_music = profile.mainline_music
	if mainline_music == nil and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
		mainline_music = profile.game_music
	end
	if mainline_music then
		local mainlinefunction = MusicBox.mainlinefunction
		if mainlinefunction == nil then
			LoadAddOn("MusicBox_GameMusic")
			mainlinefunction = MusicBox.mainlinefunction
		end
		if mainlinefunction then
			if mainlinefunction(subzone) then
				return true
			end
		end
	end
end

function MusicBox:GetGameMusicPlaylist()
	local build = MusicBox.GetMainlinePlaylist
	if build == nil then
		LoadAddOn("MusicBox_GameMusic")
		build = MusicBox.GetMainlinePlaylist
	end
	if build then
		local ok, playlist = pcall(build)
		if ok and playlist and #playlist > 0 then
			return playlist
		end
	end
end

function MusicBox:UpdateWorld(pt,subzone)
	if InCinematic() then
		self:Stop()
	end
	local profile = self.db.profile
	local playlist_name = profile[pt]
	if playlist_name then
		local playlist = self:GetPlaylist(playlist_name)
		if profile["game_music_with_playlist_"..pt] then
			local gameplaylist = self:GetGameMusicPlaylist()
			if gameplaylist then
				local combined = {}
				if playlist then
					for i = 1, #playlist do
						combined[#combined + 1] = playlist[i]
					end
				end
				for i = 1, #gameplaylist do
					combined[#combined + 1] = gameplaylist[i]
				end
				if #combined > 0 then
					playlist = combined
				end
			end
		end
		if playlist then
			if subzone then
				self:SetAwaitPlayList(playlist)
			else
				self:PlayPlaylist(playlist)
			end
		else
			self:Stop()
		end
	else
		if not UnitIsGhost("player") then
			if self:PlayMainlineMusic(subzone) then
				return
			end
		end
		self:Stop()
	end
end

function MusicBox:PLAYER_UNGHOST()
	self:PlayMainlineMusic()
end

function MusicBox:ZONE_CHANGED_NEW_AREA()
	C_Timer.After(0.1,function() self:UpdateWorld(self:GetProfileType()) end)
end

function MusicBox:ZONE_CHANGED()
	C_Timer.After(0.1,function() self:UpdateWorld(self:GetProfileType(),true) end)
end

function MusicBox:OnEnable()
	if self.db.profile.game_music or self.db.profile.mainline_music then
		LoadAddOn("MusicBox_GameMusic")
	end
	self:Stop()
	self:UpdateWorld(self:GetProfileType())
	self:RegisterEvent("LOADING_SCREEN_DISABLED")
	self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
	self:RegisterEvent("ZONE_CHANGED")
	self:RegisterEvent("ZONE_CHANGED_INDOORS", "ZONE_CHANGED")
	self:RegisterEvent("PLAYER_UNGHOST","ZONE_CHANGED")
	self:RegisterEvent("PLAYER_LOGOUT")
--	C_Timer.After(2.0,function() MusicBox:PLAYER_UPDATE_RESTING() end)
end

function MusicBox:GetInstanceType()
	if IsResting() then
		return "rest"
	end
	local _,v = GetInstanceInfo()
	return v;
end

function MusicBox:GetProfileType()
	local profile = self.db.profile
	local instance = self:GetInstanceType()
	if instance ~= "none" and profile["enable_"..instance] then
		return instance;
	end
	return "none"
end
function MusicBox:SetPlaylistNameInstance(t,pname)
	self.db.profile[t] = pname
	if t == self:GetProfileType() then
		self:UpdateWorld(t)
	end
end
function MusicBox:GetPlaylistNameInstance(t)
	return self.db.profile[t]
end

function MusicBox:AddPlaylist(pname,pt)
	self.db.profile.playlists[pname] = pt
end
function MusicBox:AddTempPlaylist(pname,pt)
	self.temp_playlist[pname] = pt
end
function MusicBox:GetPlaylist(pname)
	local pl = self.db.profile.playlists[pname]
	if pl then
		return pl
	else
		return self.temp_playlist[pname]
	end
end
function MusicBox:RemovePlaylist(pname)
	self.db.profile.playlists[pname] = nil
end

function MusicBox:LOADING_SCREEN_DISABLED()
	self:Stop()
	self:UpdateWorld(self:GetProfileType())
end
