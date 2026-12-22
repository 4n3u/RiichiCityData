
--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/8 16:21:06
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow(gameIdx)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.is_replay = game.game_type == EGameType.Replay
    self.gameIdx = gameIdx or 1
    self.record_to_round_datas = {}
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.replayModel = replayModel
    self.cur_room_data = self.replayModel:GetCurRoomData()
    self.gameCount = #self.cur_room_data.handRecord
    self:UpdateTitle()
    self:OnUpdateShaCode()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.RemoveSelfClickHandle(self,uiElemsBinder.shaHelp)
    UITools.RemoveSelfClickHandle(self,uiElemsBinder.copyBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.copyBtn,self.OnClickCopy)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shaHelp,self.OnClickTip)
    Event.AddSelfListener(self,InternalEvt.update_sha_code,self.OnUpdateShaCode)
    Event.AddSelfListener(self,InternalEvt.replay_change_round_idx,self.OnUpdateShaInfo)
    Event.AddSelfListener(self,InternalEvt.shacode_play_update,self.OnUpdateShaCode)
    

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickCopy()
    local content =  self.uiElemsBinder.shaContent.text 
    content = string.gsub(content,"<color=#%w+>","")
    content = string.gsub(content,"</color>","")
    csharp.NativeBridge.CopyTextToClipboard(content)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ShaCodeTip)
end

function M:OnUpdateShaInfo(gameIdx)
    self.gameIdx = gameIdx
    self:OnUpdateShaCode()
    self:UpdateTitle()
end

function M:OnUpdateShaCode()
    
    --获取数据
    local encodeStr = self.cur_room_data.handRecord[self.gameIdx].handCardEncode
    local paiShanList = self.cur_room_data.handRecord[self.gameIdx].paiShan
    local heapCardDesc = ""
    for k,v in pairs(paiShanList) do
        heapCardDesc = heapCardDesc..self:GetCardSimple(v)
    end

    if encodeStr == nil or encodeStr == "" then
        return
    end

    local len_code = #encodeStr 
    local len_desc = #heapCardDesc
    local bef = string.sub(encodeStr,1,len_code - len_desc)
    local after = string.sub(encodeStr,len_code - len_desc + 1,len_code)

    local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
    if gameReplay then
        local gametable = gameReplay:GetGameTable()
        if gametable then

            local card_list = gametable:GetHeapList()

            if card_list == nil then
                return 
            end

            --判断那些牌被拿走了
            local outcard = {}
            for k,v in pairs(paiShanList) do
                local has = false
                for _,card in pairs(card_list or {}) do
                    if card and card.netIdx == k and v == card.flag then
                        has = true
                        break
                    end
                end
                if has == false then
                    table.insert(outcard,k) 
                end
            end
            local endstr = ""
            --不在牌山的牌变色
            for k, v in pairs(paiShanList) do
                local is_out = false
                for _,idx in pairs(outcard) do
                    if idx == k then
                        is_out = true
                        break
                    end
                end
                local simple = self:GetCardSimple(v)
                if is_out then
                    endstr = endstr.. string.format("<color=#bcbcb5>%s</color>",simple)
                else
                    endstr = endstr.. string.format("<color=#62abca>%s</color>",simple)
                end
            end
           self.uiElemsBinder.shaContent.text = string.format("<color=#a4f74b>%s</color><color=#62abca>%s</color>",bef,endstr)
        end
    end
end

function M:UpdateTitle()

    local data = self.cur_room_data.handRecord[self.gameIdx]
    local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
    local benChangNum = data.benChangNum
    self.uiElemsBinder.winTitle.text = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx].."-"..benChangNum.."  "..i18NStr.GAME_COMMON_BENCHANG..i18NStr.PS_ENCODE
end

function M:GetCardSimple(flag)

    local flagToWord = {
        [0x00] = "p",-- "tong_",
        [0x10] = "s",--"tiao_",
        [0x20] = "m",--"wan_",
        [0x31] = "1z",--"east",
        [0x41] = "2z",--"south",
        [0x51] = "3z",--"west",
        [0x61] = "4z",--"north",
        [0x71] = "5z",--"white",
        [0x81] = "6z",--"fa",
        [0x91] = "7z",--"zhong",
    }

    local t = 0xF0 & flag
    local prefix = flagToWord[t]
    if prefix == nil then
        prefix = flagToWord[flag]
    end

    if prefix == "1z" or prefix == "2z" or prefix == "3z" or prefix == "4z" or prefix == "5z" or prefix == "6z" or prefix == "7z" then
        return prefix
    else
        local num = 0x0F & flag
        if GameHelper.IsChiBaoPai(flag) then
            return "0"..prefix
        else
            return  tostring(num)..prefix
        end      
    end
end

function M:UpdateLanguage()

  
    self.uiElemsBinder.sampleTxt.text = i18NStr.SHA_COLOR_TEMP

    if self.IsShow then
        self:UpdateTitle()
    end
end

return M
