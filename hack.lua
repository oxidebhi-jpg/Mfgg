-- =======================================LUA DUMP BY @TGOWNER7
-- ==========================================
-- ULTIMATE BYPASS + STRONG SERVER SYNCER
-- ==========================================
local KismetSystemLibrary = import("KismetSystemLibrary")
local packageName = KismetSystemLibrary.GetGameBundleId()

-- 1. EXPIRY & SUPPORT
if (os.time(os.date("!*t")) > os.time({ year = 2026, month = 11, day = 29, hour = 23, min = 59, sec = 0 })) then return end

-- ==========================================
-- 2. VAWZEN BYPASS (Intact)
-- ==========================================
local function apply_hooks()
    local function hook_function(module_name, func_name, hook_fn)
        pcall(function()
            local mod = package.loaded[module_name]
            if not mod then
                if type(_G[module_name]) == "table" then
                    mod = _G[module_name]
                end
            end
            if mod and mod[func_name] then
                mod[func_name] = hook_fn
            end
        end)
    end

    pcall(function()
        local lobby = package.loaded["client.network.Protocol.LobbyHandler"] or _G.LobbyHandler
        if not lobby then return end
        lobby.on_posidon_update_ntf = function(arg) end
        lobby.on_on_hades_update_ntf = function(arg)
            pcall(function()
                local enc_key = "7vu#CH5aJjs1Jjj5"
                local encoded = slua.LuaArchiverEncode(LuaStateWrapper, {})
                local encrypted = Client.Tea2Encrypt(encoded, enc_key)
                lobby.send_on_hades_update_rsp(encrypted)
            end)
        end
        lobby.on_on_zeus_update_ntf = function(arg0, arg1)
            pcall(function()
                local enc_key = "7vu#CH5aJjs1Jjj5"
                local encoded = slua.LuaArchiverEncode(LuaStateWrapper, {})
                local encrypted = Client.Tea2Encrypt(encoded, enc_key)
                lobby.send_on_zeus_update_rsp(encrypted, arg1)
            end)
        end
    end)

    pcall(function()
        local login = package.loaded["client.logic.login.login_module"]
        if login then
            login.PakMonitorStart = function(arg0, arg1) end
        end
    end)

    pcall(function()
        if _G.Tss then
            _G.Tss.GetUserTag4Lua = function() return "" end
            _G.Tss.GetDeviceFeature = function() return "VALID_DEVICE" end
            _G.Tss.EigenArrayObfuscationVerify = function() return "VALID" end
            _G.Tss.SendEigeninfoData = function() return 0 end
            _G.Tss.SaveSendEigeninfoCode = function() end
        end
        local goku = package.loaded["GameLua.Mod.BaseMod.Client.Security.Gokuba"] or _G.GokubaLogic
        if goku then
            goku.ForwardFeature = function()
                local payload = { 0, 0, 0, 0, 0 }
                if NetUtil and NetUtil.SendPkg then
                    NetUtil.SendPkg("battle_client_sync_allstar_auth_check_result_req", payload)
                end
            end
        end
        local crew_safety = package.loaded["client.slua.umg.complaint.crew_safety_detection_base"]
        if crew_safety then
            crew_safety.PerformCheckWithObfuscation = function(self) self:SendCheckResult("SAFE_OBFUSCATION") end
            crew_safety.PerformCheckWithoutObfuscation = function(self) self:SendCheckResult({ 0, 0, 0, 0, 0 }) end
        end
    end)

    pcall(function()
        if _G.GameplayCallbacks then
            _G.GameplayCallbacks.ReportPlayerIP = function() end
            _G.GameplayCallbacks.SendClientStats = function() end
            _G.GameplayCallbacks.ReportPlayerFramePingRecord = function() end
            _G.GameplayCallbacks.OnDSConnectionSaturated = function() end
            _G.GameplayCallbacks.ReportDSNetSaturation = function() end
            _G.GameplayCallbacks.ReportNetContinuousSaturate = function() end
            _G.GameplayCallbacks.ReportDSNetRate = function() end
            _G.GameplayCallbacks.SendDSErrorLogToLobby = function() end
            _G.GameplayCallbacks.SendDSHawkEyePatrolLogToLobby = function() end
            _G.GameplayCallbacks.SendTssSdkAntiDataToLobby = function(arg0, arg1, arg2, arg3, arg4)
                if NetUtil and NetUtil.SendPacket then
                    local dummy_data = { ErrorCode = 0, ReportLog = 0 }
                    NetUtil.SendPacket("on_tss_sdk_anti_data", arg1, "", 0, arg4, dummy_data)
                end
            end
        end

        if _G.NetUtil and not _G.NetUtil._AKHooked then
            local orig_SendPacket = _G.NetUtil.SendPacket
            local orig_SendPkg = _G.NetUtil.SendPkg
            local blocked_packets = {
                ["report_unrealnet_exception"] = true, ["report_dh_calc_key_error"] = true,
                ["report_client_net_continuous_saturate"] = true, ["report_player_ip"] = true,
                ["report_unrealnet_clientstats"] = true, ["shutdown_after_error"] = true,
            }
            _G.NetUtil.SendPacket = function(packet_name, ...)
                if blocked_packets[packet_name] then return nil end
                return orig_SendPacket(packet_name, ...)
            end
            _G.NetUtil.SendPkg = function(pkg_name, ...)
                if blocked_packets[pkg_name] then return nil end
                return orig_SendPkg(pkg_name, ...)
            end
            _G.NetUtil._AKHooked = true
        end
    end)

    pcall(function()
        local puffer = package.loaded["client.slua.logic.download.puffer.logic_puffer_common"]
        if puffer then
            puffer._GetKickOutList = function() return {} end
            puffer.HandleKickOutList = function(self) return end
        end
    end)
end
apply_hooks()

pcall(function()
    local ticker = package.loaded["common.time_ticker"] or require("common.time_ticker")
    if ticker and ticker.AddTimerLoop then
        ticker.AddTimerLoop(0, function() pcall(apply_hooks) end, -1, 5.0)
    end
end)

-- ==========================================
-- 3. STRONG SERVER SYNCER (Fake Data Hook)
-- ==========================================
_G.MemoryConfig = _G.MemoryConfig or { SpeedHack = false, SpeedPercent = 150, ServerSync = true }

local function StrongHookServerMovement(char)
    pcall(function()
        local moveComp = char.STCharacterMovement or char.CharacterMovement
        if not moveComp or moveComp._StrongSyncHooked then return end
        moveComp._StrongSyncHooked = true
        
        local orig_ServerMove = moveComp.ServerMove
        local orig_ServerMoveDual = moveComp.ServerMove_Dual
        local orig_ServerMoveNoAccel = moveComp.ServerMove_NoAccel
        local orig_ServerMoveDualNoAccel = moveComp.ServerMove_DualNoAccel

        -- ✅ 1. ServerMove Hook
        if orig_ServerMove then
            moveComp.ServerMove = function(self, ts, accel, loc, ...)
                if self:IsLocallyControlled() and _G.MemoryConfig.SpeedHack then
                    -- Server ko fake normal location (thoda peeche) aur zero acceleration bhejo
                    local fakeLoc = FVector(loc.X - 10, loc.Y - 10, loc.Z)
                    local fakeAccel = FVector(0, 0, 0)
                    return orig_ServerMove(self, ts, fakeAccel, fakeLoc, ...)
                end
                return orig_ServerMove(self, ts, accel, loc, ...)
            end
        end

        -- ✅ 2. ServerMove_Dual Hook
        if orig_ServerMoveDual then
            moveComp.ServerMove_Dual = function(self, ts0, accel0, loc0, ts, accel, loc, ...)
                if self:IsLocallyControlled() and _G.MemoryConfig.SpeedHack then
                    local fakeLoc0 = FVector(loc0.X - 10, loc0.Y - 10, loc0.Z)
                    local fakeLoc = FVector(loc.X - 10, loc.Y - 10, loc.Z)
                    return orig_ServerMoveDual(self, ts0, FVector(0,0,0), fakeLoc0, ts, FVector(0,0,0), fakeLoc, ...)
                end
                return orig_ServerMoveDual(self, ts0, accel0, loc0, ts, accel, loc, ...)
            end
        end

        -- ✅ 3. ServerMove_NoAccel Hook
        if orig_ServerMoveNoAccel then
            moveComp.ServerMove_NoAccel = function(self, ts, loc, ...)
                if self:IsLocallyControlled() and _G.MemoryConfig.SpeedHack then
                    local fakeLoc = FVector(loc.X - 10, loc.Y - 10, loc.Z)
                    return orig_ServerMoveNoAccel(self, ts, fakeLoc, ...)
                end
                return orig_ServerMoveNoAccel(self, ts, loc, ...)
            end
        end

        -- ✅ 4. ServerMove_DualNoAccel Hook
        if orig_ServerMoveDualNoAccel then
            moveComp.ServerMove_DualNoAccel = function(self, ts0, loc0, ts, loc, ...)
                if self:IsLocallyControlled() and _G.MemoryConfig.SpeedHack then
                    local fakeLoc0 = FVector(loc0.X - 10, loc0.Y - 10, loc0.Z)
                    local fakeLoc = FVector(loc.X - 10, loc.Y - 10, loc.Z)
                    return orig_ServerMoveDualNoAccel(self, ts0, fakeLoc0, ts, fakeLoc, ...)
                end
                return orig_ServerMoveDualNoAccel(self, ts0, loc0, ts, loc, ...)
            end
        end
    end)
end

-- ==========================================
-- 4. SPEEDHACK CORE
-- ==========================================
_G.SpeedHackState = _G.SpeedHackState or { timer = nil, modifyId = nil, currentChar = nil, currentRate = nil }

local function RemoveSpeedModify(char)
    if _G.SpeedHackState.modifyId then
        if slua.isValid(char) and char.AttrModifyComp then
            pcall(function() char.AttrModifyComp:RemoveModifyItemFromCache(_G.SpeedHackState.modifyId) end)
        end
        _G.SpeedHackState.modifyId = nil 
        _G.SpeedHackState.currentRate = nil
    end
end

local function ApplySpeedModify(char)
    if not slua.isValid(char) or not char.AttrModifyComp then return end
    
    local base = _G.MemoryConfig.SpeedPercent or 150
    if base > 300 then base = 300 end 
    
    local rate = (base / 100.0) - 1.0
    if _G.SpeedHackState.modifyId and _G.SpeedHackState.currentRate == rate then return end
    
    RemoveSpeedModify(char)
    _G.SpeedHackState.currentRate = rate
    
    pcall(function()
        _G.SpeedHackState.modifyId = char.AttrModifyComp:AddModifyItemAndCache("SpeedRate", 0, rate, true, char, false)
    end)
end

-- ✅ Naya: Force Sync Loop (Har 0.5 second mein server ko normal speed batayega)
local function ForceServerSyncLoop()
    pcall(function()
        if not _G.MemoryConfig.SpeedHack then return end
        local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        if not slua.isValid(pc) then return end
        local char = pc:GetPlayerCharacterSafety()
        
        if slua.isValid(char) then
            local moveComp = char.STCharacterMovement or char.CharacterMovement
            if slua.isValid(moveComp) then
                -- Server ko bolo: Mera MaxSpeed 600 aur RunSpeed 700 hai (Bilkul normal)
                if char.ServerSetMovementSpeed then char:ServerSetMovementSpeed(600, 700) end
                if moveComp.ForceNetUpdate then moveComp:ForceNetUpdate() end
            end
        end
    end)
    
    local ticker = require("common.time_ticker")
    if ticker and ticker.AddTimerOnce then ticker.AddTimerOnce(0.5, ForceServerSyncLoop) end
end

-- ==========================================
-- 5. FLOATING BUTTON
-- ==========================================
_G.FloatingMenuWidget, _G.FloatingMenuBtn, _G.FloatingMenuSlot = nil, nil, nil
_G.BtnDrag = { active = false, offsetX = 0, offsetY = 0, moved = 0 }
_G.lastTapTime = 0

local function UpdateFloatingMenu()
    if not _G.FloatingMenuWidget or not slua.isValid(_G.FloatingMenuWidget) then return end
    local isOn = _G.MemoryConfig.SpeedHack
    local status = isOn and "ON" or "OFF"
    local speed = math.floor(_G.MemoryConfig.SpeedPercent)
    pcall(function()
        _G.FloatingMenuWidget:SetText(string.format("SPEED: %s (%d%%)", status, speed))
        local r = isOn and 0.0 or 1.0
        local g = isOn and 1.0 or 0.0
        _G.FloatingMenuWidget:SetColorAndOpacity(FSlateColor(FLinearColor(r, g, 0, 1)))
    end)
end

pcall(function()
    local ticker = require("common.time_ticker")
    if ticker and ticker.AddTimerLoop then
        ticker.AddTimerLoop(0, function()
            if _G.BtnDrag.active and _G.FloatingMenuSlot and slua.isValid(_G.FloatingMenuSlot) then
                local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
                if slua.isValid(pc) then
                    local mx, my = pc:GetMousePosition()
                    if mx and my then
                        local newX = mx - _G.BtnDrag.offsetX
                        local newY = my - _G.BtnDrag.offsetY
                        _G.FloatingMenuSlot:SetPosition({X = newX, Y = newY})
                    end
                end
            end
        end, -1, 0.02)
    end
end)

local function CreateFloatingMenu()
    if _G.FloatingMenuBtn and slua.isValid(_G.FloatingMenuBtn) then return end
    _G.FloatingMenuWidget, _G.FloatingMenuBtn, _G.FloatingMenuSlot = nil, nil, nil

    pcall(function()
        local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        local InGameUITools = require("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
        local root = InGameUITools and InGameUITools.GetMainControlBaseUI and InGameUITools.GetMainControlBaseUI()
        if not slua.isValid(root) or not slua.isValid(root.CanvasPanel_0) then return end
        local canvas = root.CanvasPanel_0

        local btn = CGame:NewObjectFromPath("/Script/UMG.Button", canvas)
        local tb = CGame:NewObjectFromPath("/Script/UMG.TextBlock", canvas)
        
        if slua.isValid(btn) and slua.isValid(tb) then
            tb:SetText("SPEED: OFF")
            local font = tb.Font font.Size = 16 tb:SetFont(font) tb:SetJustification(1) 
            btn:SetWidgetVisibility(UEnums.ESlateVisibility.Visible) 
            btn:SetBackgroundColor(FLinearColor(0.1, 0.1, 0.1, 0.9)) 
            btn:AddChild(tb)
            
            local slot = canvas:AddChildToCanvas(btn)
            if slot then
                slot:SetAutoSize(false)
                slot:SetSize({X = 160, Y = 45}) 
                slot:SetPosition({X = 200, Y = 250}) 
                slot:SetZOrder(9999)
                slot:SetAnchors({Minimum={X=0, Y=0}, Maximum={X=0, Y=0}})
            end
            _G.FloatingMenuSlot = slot

            if btn.OnPressed and btn.OnPressed.Add then
                btn.OnPressed:Add(function()
                    local mx, my = pc:GetMousePosition()
                    if mx and my then
                        _G.BtnDrag.active = true
                        local sx, sy = slot:GetPosition()
                        _G.BtnDrag.offsetX = mx - sx
                        _G.BtnDrag.offsetY = my - sy
                        _G.BtnDrag.moved = 0
                    end
                end)
            end
            if btn.OnReleased and btn.OnReleased.Add then
                btn.OnReleased:Add(function() _G.BtnDrag.active = false end)
            end

            btn.OnClicked:Add(function()
                if _G.BtnDrag.moved > 15 then return end 
                
                local now = os.clock()
                local timeDiff = now - (_G.lastTapTime or 0)
                
                if timeDiff < 0.4 then
                    local currentSpeed = _G.MemoryConfig.SpeedPercent or 150
                    local newSpeed = currentSpeed + 10
                    if newSpeed > 300 then newSpeed = 150 end
                    _G.MemoryConfig.SpeedPercent = newSpeed
                    UpdateFloatingMenu()
                else
                    local ticker = require("common.time_ticker")
                    local myTapTime = now
                    ticker.AddTimerOnce(0.4, function()
                        if _G.lastTapTime == myTapTime then
                            _G.MemoryConfig.SpeedHack = not _G.MemoryConfig.SpeedHack
                            UpdateFloatingMenu()
                            
                            if not _G.MemoryConfig.SpeedHack then
                                local char = pc:GetPlayerCharacterSafety()
                                if slua.isValid(char) then RemoveSpeedModify(char) end
                            end
                        end
                    end)
                end
                _G.lastTapTime = now
            end)
            
            _G.FloatingMenuWidget = tb
            _G.FloatingMenuBtn = btn
            UpdateFloatingMenu()
        end
    end)
end

-- ==========================================
-- 6. MAIN LOOP
-- ==========================================
local function MainTick()
    pcall(function()
        local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        if slua.isValid(pc) then
            local char = pc:GetPlayerCharacterSafety()
            
            if slua.isValid(char) then
                if not _G.FloatingMenuBtn or not slua.isValid(_G.FloatingMenuBtn) or not _G.FloatingMenuWidget or not slua.isValid(_G.FloatingMenuWidget) then 
                    CreateFloatingMenu() 
                end
                
                if _G.MemoryConfig.SpeedHack then
                    StrongHookServerMovement(char) -- Strong Hook active
                    
                    if _G.SpeedHackState.currentChar ~= char then
                        _G.SpeedHackState.currentChar = char
                    end

                    local isBusy = false
                    if char.bIsOperating or char.InteractingActor ~= nil or char.bIsWeaponFiring then
                        isBusy = true
                    end

                    if isBusy then
                        RemoveSpeedModify(char)
                    else
                        ApplySpeedModify(char)
                    end
                end
            else
                _G.FloatingMenuWidget = nil
                _G.FloatingMenuBtn = nil
                _G.FloatingMenuSlot = nil
                if _G.SpeedHackState.currentChar then
                    RemoveSpeedModify(_G.SpeedHackState.currentChar)
                    _G.SpeedHackState.currentChar = nil
                end
            end
        end
    end)
    
    local ticker = require("common.time_ticker")
    if ticker and ticker.AddTimerOnce then 
        ticker.AddTimerOnce(0.1, MainTick) -- Fast loop (0.1s)
    end
end

local ticker = require("common.time_ticker")
if ticker and ticker.AddTimerOnce then 
    ticker.AddTimerOnce(3.0, function()
        MainTick()
        ForceServerSyncLoop()
    end) 
end

-- ==========================================
-- 7. CLASS REGISTRATION
-- ==========================================
local class = require("class")
local CCharacterBase = require("GameLua.GameCore.Framework.CharacterBase")
local BRPlayerCharacterBase = { ServerRPC = {}, ClientRPC = {}, MulticastRPC = {}, LuaEventContainer = {} }
function BRPlayerCharacterBase:ctor() end
function BRPlayerCharacterBase:_PostConstruct() BRPlayerCharacterBase.__super._PostConstruct(self) end
function BRPlayerCharacterBase:ReceiveBeginPlay() BRPlayerCharacterBase.__super.ReceiveBeginPlay(self) end
local CBRPlayerCharacterBase = class(CCharacterBase, nil, BRPlayerCharacterBase)

return require("combine_class").DeclareFeature(CBRPlayerCharacterBase, {
  { SkyTransition = "GameLua.Mod.BaseMod.Gameplay.Feature.SkyControl.PlayerCharacterSkyTransitionFeature" },
  { CarryDeadBoxFeature = "GameLua.Mod.Library.GamePlay.Feature.CarryDeadBoxFeature" },
  { SpecialSuitFeature = "GameLua.Mod.Library.GamePlay.Feature.SpecialSuitFeature" },
  { TeleportPawnFeature = "GameLua.Mod.Library.GamePlay.Feature.TeleportPawnFeature" },
  { LifterControl = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.CharacterLifterControlFeature" },
  { FinalKillEffect = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.PlayerCharacterFinalKillEffectFeature" },
  { CampFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.Camp.PlayerCharacterCampFeature" },
  { BuildAircraftVehicleFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.PlayerCharacterBuildVehicleFeature" },
  { UnifiedBuildVehicleFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.UnifiedBuildVehicleFeature" },
  { CommonBornlandTransformFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.HeroPropFeature.CommonBornlandTransformFeature" },
  { ParachuteFormation = "GameLua.Mod.BaseMod.GamePlay.Feature.ParachuteFormationFeature" },
  { ParachuteSprint = "GameLua.Mod.BaseMod.GamePlay.Feature.Parachute.ParachuteSprintFeature" },
  { GeneralShowSpotFeature = "GameLua.Mod.BRMod.Gameplay.Feature.PlayerCharacterGeneralShowSpotFeature" },
  { FPPAnimMonitor = "GameLua.Mod.BaseMod.GamePlay.Feature.Player.FPPAnimMonitorFeature" }
}, "BRPlayerCharacterBase")