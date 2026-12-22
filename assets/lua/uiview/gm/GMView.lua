--[[
--]]
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class GMView
---@field changeCard UnityEngine.GameObject
---@field btnClose UnityEngine.GameObject
---@field btnDo UnityEngine.GameObject
---@field inputField UnityEngine.UI.InputField
---@field scriptInput UnityEngine.UI.InputField
---@field resultTxt UnityEngine.UI.Text
---@field modifyCards UnityEngine.GameObject
---@field keyInput UnityEngine.UI.InputField
---@field deleteKeyBtn UnityEngine.GameObject
---@field cC UnityEngine.RectTransform
---@field reviewBtn UnityEngine.GameObject
---@field varibleInputField UnityEngine.UI.InputField
---@field tableField UnityEngine.UI.InputField
---@field varibleCertainBtn UnityEngine.GameObject
---@field tableCertainBtn UnityEngine.GameObject
---@field guoShiBtn UnityEngine.GameObject
---@field playStoryBtn UnityEngine.GameObject
local M = class(UIViewBase)
local vibrationIndex = 1
function M:ctor()
    -- self.ObjName = "GMPanel";
    -- self.ViewLayer = UILAYER.NOTICE
end

function M:OnInit(obj)
    
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeCard, self.OnClickChangeCard)
    UITools.AddSelfClickHandle(self, uiElemsBinder.modifyCards, self.OnClickModifyCards)
    UITools.AddSelfClickHandle(self, uiElemsBinder.btnClose, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.varibleCertainBtn, self.OnVaribleCertainBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tableCertainBtn, self.OnTableCertainBtn)

    UITools.AddSelfClickHandle(self,uiElemsBinder.deleteKeyBtn,self.OnClickDeleteKey)
    UITools.AddSelfClickHandle(self,uiElemsBinder.reviewBtn,self.OnClickReview)
    UITools.AddSelfClickHandle(self,uiElemsBinder.guoShiBtn,self.OnClickGuoShiWuSuang)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playStoryBtn,self.OnClickPlayStory)

    for _, btn in ipairs(uiElemsBinder.btns) do
        UITools.AddSelfClickHandle(self, btn, self.OnClickBtns, _)        
    end

    UITools.AddSelfClickHandle(self, uiElemsBinder.btnDo, self.OnClickDo)
    Event.AddSelfListener(self, NetEvt.rsp_get_pai_shan, self.OnRspGetPaiShan)
    Event.AddSelfListener(self, NetEvt.readPaiPuList, self.OnReadPaiPuList)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
end

function M:OnVaribleCertainBtn( ... )
    if string.len(self.uiElemsBinder.varibleInputField.text) > 0 then
        GM.varibleType = math.ceil(tonumber(self.uiElemsBinder.varibleInputField.text));
    end
end

function M:OnTableCertainBtn( ... )
    if string.len(self.uiElemsBinder.tableField.text) > 0 then
        GM.tableType = math.ceil(tonumber(self.uiElemsBinder.tableField.text));
    end
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
    UITools.RemoveSelfClickHandle(self)
end

function M:ReqChangeCards()
end

function M:OnClickBtns(go, idx)
    if idx == 1 then
        --SoundManager.UpdateVolumeToggle(SoundCtrlType.BgMusic, false)
        --SoundManager.UpdateVolumeToggle(SoundCtrlType.Audio, false)
        local audioSource = csharp.UIUtility.GetOrAddComponent(self.ViewGo.transform, typeof("UnityEngine.AudioSource"))
        self.audioSource = audioSource
        local Microphone = csharp.Microphone
        local len = Microphone.devices.Length
        if len <= 0 then
            CommonHelper.ShowTips("need a Microphone device~")
            return
        end
        for i = 1, len do
            log("device = %s", Microphone.devices[i - 1])
        end
        local minFreq, maxFreq = Microphone.GetDeviceCaps(Microphone.devices[0], 0, 44100)
        log("minFreq:%s,maxFreq:%s", minFreq, maxFreq)
        --maxFreq = 6000
        if minFreq == 0 and maxFreq == 0 then
            maxFreq = 44100
        end
        if Microphone.IsRecording(nil) then
            CommonHelper.ShowTips("is recording..")
            return
        end
        self.audioSource:Stop()
        self.audioSource.clip = Microphone.Start(Microphone.devices[0], false, 60, maxFreq)
        --self.audioSource:Play()
    elseif idx == 2 then
        --SoundManager.UpdateVolumeToggle(SoundCtrlType.BgMusic, true)
        --SoundManager.UpdateVolumeToggle(SoundCtrlType.Audio, true)
        local Microphone = csharp.Microphone
        if not Microphone.IsRecording(Microphone.devices[0]) then
            CommonHelper.ShowTips("NOT RECORD!")
            return
        end
        local pos = Microphone.GetPosition(Microphone.devices[0])
        log("pos ======== %s", pos)
        if pos <= 0 then
            pos = 10
        end

        Microphone.End(Microphone.devices[0])
        
        local AudioHelper = csharp.AudioHelper
        local save_file_name = string.format("riichicity_record-%s.wav", DateUtil.PrintCurDate())
        local file_path = csharp.Application.persistentDataPath .. "/" .. save_file_name
        --AudioHelper.SaveAudio(self.audioSource.clip, file_path, pos)
        AudioHelper.FromAudioClip(self.audioSource.clip, pos, true, file_path)
        log("save path =%s", file_path)
    elseif idx == 3 then
        --隐藏牌桌
        --LocalizationUtil.ChangeLanguage(LanguageType.Japanese)
        --self.audioSource:Play()
        local BlazingSoulGame = require "BlazingSoul.BlazingSoulGame"
        local game = BlazingSoulGame.new()
        game:Init()
        local unit = game:CreateUnit(1, "blazingsoul_npc", self.uiElemsBinder.cC)
        unit:SetAnimSuffix("6suo")
        unit:PlayAnim("idle")
        self.unit = unit
    elseif idx == 4 then
        --LocalizationUtil.ChangeLanguage(LanguageType.ChineseTraditional)
       
        --self.audioSource.clip = self.audioClip
        --self.audioSource:Stop()
        if self.unit ~= nil then
            self.unit:PlayAnim("atk")
        end
        local vibrations = {
            MoreMountains.NiceVibrations.HapticTypes.Selection,
            MoreMountains.NiceVibrations.HapticTypes.Success,
            MoreMountains.NiceVibrations.HapticTypes.Warning,
            MoreMountains.NiceVibrations.HapticTypes.Failure,
            MoreMountains.NiceVibrations.HapticTypes.LightImpact,
            MoreMountains.NiceVibrations.HapticTypes.MediumImpact,
            MoreMountains.NiceVibrations.HapticTypes.HeavyImpact,
        }
        CommonHelper.VibrateHaptic(vibrations[vibrationIndex])
        if vibrationIndex > #vibrations then
            vibrationIndex = 1;
        else
            vibrationIndex = vibrationIndex + 1;
        end
    end
end

-- GM 
function M:OnClickChangeCard()
    local inputField = self.uiElemsBinder.inputField
    local inputStr = inputField.text
    if inputStr ~= nil or Trim(inputStr) ~= "" then
        local card = tonumber(inputStr)
        log("card = %s", card)
        MessageManager.SendPlayingData("req_game_action", {action = EMjActionType.ActionNextInCard, card = card})
        --GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqOutCard(nil, )
    end
end

function M:OnClickModifyCards()
    local inputs = self.uiElemsBinder.CardInputs
    local users_hand_cards = {}
    for i = 1, 4 do
        local inputStr = FormatUtil.Trim(inputs[i].text)
        log("inputs[i].text %s", inputStr)
        if inputStr == nil or inputStr == "" then
            table.insert(users_hand_cards, {0x11})
        else
            local hands = Json.decode(inputStr)
            table.insert(users_hand_cards, hands)
        end
        
        -- if #hands < 13 then
        --     logError("hands less 13")
        -- end
    end
    local inputStr = FormatUtil.Trim(inputs[5].text)
    local pai_shan_cards
    if inputStr ~= nil and inputStr ~= "" then
        pai_shan_cards = Json.decode(inputStr)
    else
        pai_shan_cards = {0x12}
    end
    --local pai_shan_num = (134 - 13 * 4 -1)
    -- if #pai_shan_cards < pai_shan_num then
    --     logError("pai_shan_cards %s < %s", #pai_shan_cards, pai_shan_num)
    -- end
    local data = {
        users_hand_cards = users_hand_cards,
        pai_shan_cards = pai_shan_cards
    }
    log("data = %s", Json.encode(data))
    MessageManager.SendPlayingData("req_change_cards", data)
    --local jsonStr = Json.encode(data)
end

function M:OnRspGetPaiShan(data)
    local cardStr = ""
    for _, card in ipairs(data.cards) do
        cardStr = cardStr .. "," .. string.format("%02X,", card)   
    end
    self.uiElemsBinder.resultTxt.text = cardStr
end

function M:ShowGMRsp(data)
    local str_callback = tostring(data.result)

    if data.result == nil then
        str_callback = self.uiElemsBinder.inputField.text .. "  Success!"
    end

    if data.help ~= nil then
        --self.tx_content.text = data.help
        str_callback = str_callback .. data.help
    end

    local ttable = DateUtil.FormatUnixTime2Date(GameModules.ModelMgr:GetModel(EModelType.SrvTime):GetCurrentTime())
    local timestr = "[" .. ttable.hour .. ":" .. ttable.minute .. ":" .. ttable.second .. "]"
    self.gm_rsp.text = timestr .. "  " .. tostring(str_callback) .. "\n" .. self.gm_rsp.text
end

function M:OnReadPaiPuList()
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local paipu_list_data = replayModel:GetPaiPuListData()
    if paipu_list_data ~= nil and #paipu_list_data > 0 then
        replayModel:getRoomData(false, paipu_list_data[1].paiPuId)
    end
end

function M:OnGetRoomData(data, req_data)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    if req_data.isObserve then
        --观战
        logError("OnGetRoomData req_data = %s", TableUtil.ToString(req_data))
    else
        --牌谱
        replayModel:SetIsWatching(false)
        local cur_room_data = replayModel:GetCurRoomData()
        if cur_room_data.options == nil then
            local options = {}
            options.stage_type = cur_room_data.stageType
            options.round = cur_room_data.round
            options.player_count = cur_room_data.playerCount
            options.init_points = cur_room_data.initPoints
            options.game_play = cur_room_data.gamePlay
            cur_room_data.options = options
        end
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options)
    end
end

function M:OnClickDo()
    local script = self.uiElemsBinder.scriptInput.text
    if FormatUtil.Trim(script) ~= "" then
        local func = loadstring(script)
        local res, msg = pcall(func)
        if not res then
            logError(msg)
        end
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickDeleteKey()
    
    local key = self.uiElemsBinder.keyInput.text
    if key == "" then
        return
    end

    if key == "TestStage" then

        local data = {
            newLevel = 3,
            oldLevel = 2,
            playerCount = 3,
            oldPt = 100,
            newPt = 200,
            updatePt = 20,
            newUpgradePt = 400,
            oldUpgradePt= 200,
        }
        self:OnClickClose()
        UIHelper.ShowView(UIViewDef.StageUpgrade,data)
        return
    end

    
    if key == "TestStage2" then

        local data = {
            newLevel = 21,
            oldLevel = 2,
            playerCount = 3,
            oldPt = 100,
            newPt = 200,
            updatePt = 20,
            newUpgradePt = 1000,
            oldUpgradePt = 9000,
        }
        self:OnClickClose()
        UIHelper.ShowView(UIViewDef.StageUpgrade,data)
        return
    end

    if key == "TestStage3" then

        local data = {
            newLevel = 1,
            oldLevel = 3,
            playerCount = 3,
            oldPt = 300,
            newPt = 200,
            updatePt = -20,
            newUpgradePt = 300,
            oldUpgradePt = 600,
        }
        self:OnClickClose()
        UIHelper.ShowView(UIViewDef.StageUpgrade,data)
        return
    end

    if key == "FeelValue" then

        local data = {
            value = 535,
            updateValue = 600,
        }
        self:OnClickClose()
        GameModules.ModelMgr:GetModel(EModelType.Player):SetFeelValueData(data)
        UIHelper.ShowView(UIViewDef.Matching,false,4,true)
        return
    end


    if key == "tesk_unlock" then
        local model = GameModules.ModelMgr:GetModel(EModelType.Lobby)
        local list = model:GetLockStatus()
        list[4][3] = 100
        list[4][4] = 100
        model:SetLockStatus(list)
        return
    end


    local tb = {}
    if key == "clean_shop_new_tag" then

        tb = {

            "recommend_red",
            "fangCouponRecharge_red",
            "costumeCouponRecharge_red",
            "giftBag_red",
            "owlCoin_red",
            "skin_red",
            "fangCouponExchange_red",
            "owlCoinExchange_red",
            "stampExchange_red",
            "pointsShopExchange_red",
            "sundryExchange_red",
            "welfare_red"
        }
    elseif key == "clean_act_new_tag" then
        tb = {
            "act_sing_new",
            "act_game_new",
            "act_survey_new",
            "act_summerlive_new",
            "act_clubguess_new",
            "act_obon_new",
            "act_steam_new",
            "act_newerseventdays_new",
            "act_challenge_new",
            "act_drawpool_new",
            "act_joincommunity_new",
            "act_halloween_new",
            "act_sale_new"
        }
    elseif key == "clean_replay_set" then
        tb = {
            "replay_show_hand_setting",
            "replay_show_chong_cards_setting",
            "replay_show_heap_cards_setting",
            "replay_show_anim_setting",
            "replay_hide_name_setting",
        }
    else
        table.insert(tb,key)
    end

    for k,v in pairs(tb or {}) do
        csharp.PlayerPrefs.DeleteKey(v)
        csharp.CryptoPrefs.DeleteKey(v)
    end
  
    CommonHelper.ShowTips("删除key成功！")
end

function M:OnClickReview()
    local id = tonumber(self.uiElemsBinder.keyInput.text)
    CommonHelper.ShowEquiPreview(id,nil)
    self:OnClickClose()
end

function M:OnClickGuoShiWuSuang()
    self.uiElemsBinder.CardInputs[2].text = "[0x01,0x09,0x11,0x19,0x21,0x29,0x31,0x41,0x51,0x61,0x71,0x81,0x91,0x02]"
end

function M:OnClickOpenSet()
    UIHelper.ShowView(UIViewDef.GameSet)
end
function M:OnClickPlayStory()
    local stroyFileName=self.uiElemsBinder.keyInput.text
    if stroyFileName ==nil then
        return
    end
    CommonHelper.PlayStoryByFileName(stroyFileName);
end

return M
