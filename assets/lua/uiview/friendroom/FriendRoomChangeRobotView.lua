local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.roleListView = SimpleListView.new(uiElemsBinder.roleListView, uiElemsBinder.roleItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    self.skinListView = SimpleListView.new(uiElemsBinder.skinListView, uiElemsBinder.skinItem, self.OnInitSkinItem, self.OnUpdateSkinItem, self)

    self.data = nil
    self.matchId = nil
    self.player = nil
    self.curRoleId = nil
    self.curSkinId = nil
    self.is_mahjong_study = false
    self.robotUid = nil
end

function M:OnInitRoleItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnClickRoleItem, itemInfo)
end

function M:OnUpdateRoleItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.selectFlag:SetActive(self.curRoleId == data.roleId)
    elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(data.roleId, 0, 0, self.uiResLoaderCmptCache)
end

function M:OnClickRoleItem(go, itemInfo)
    local data = itemInfo.data
    if self.curRoleId == data.roleId then
        return
    end

    self.curRoleId = data.roleId
    self.curSkinId = data.skin.skinId

    self.roleListView:ReloadDatas()
    self.skinListView:UpdateListData(data.skins)
    self:RefreshCPUName()
end

function M:OnInitSkinItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnClickSkinItem, itemInfo)
end

function M:OnUpdateSkinItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.selectFlag:SetActive(self.curSkinId == data.skinId)
    elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId, data.model, self.uiResLoaderCmptCache)
end

function M:OnClickSkinItem(go, itemInfo)
    local data = itemInfo.data
    self.curSkinId = data.skinId
    self.skinListView:ReloadDatas()
end

function M:OnShow(matchId, player,is_mahjong_study,robotUid)
    self.matchId = matchId
    self.player = player
    self.robotUid = robotUid
    self.curRoleId = player.roleId
    self.curSkinId = player.skinId
    self.is_mahjong_study = is_mahjong_study
    if is_mahjong_study then
        self.mahjongStudyModel:cpuInfoCommon()
    else
        self.friendRoomModel:cpuFriends(matchId)
    end
    self:RefreshCPUName()
end

function M:RefreshCPUName()
    self.uiElemsBinder.roleNameText.text = CommonHelper.GetCPUName(self.curRoleId)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.okBtn, self.OnOkBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self,NetEvt.cpuFriends,self.OnCPUFriends)
    Event.AddSelfListener(self,NetEvt.cpuInfoCommon,self.OnCpuInfoCommon)
    
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnOkBtnClick()
    local hasSkin = false
    for i, v in ipairs(self.data) do
        if v.roleId == self.curRoleId then
            for j, skin in ipairs(v.skins) do
                if skin.skinId == self.curSkinId then
                    hasSkin = true
                    break
                end
            end
            break
        end
    end

    if self.is_mahjong_study then
        self.mahjongStudyModel:practiceCpuUpdate(self.robotUid,self.curRoleId,self.curSkinId,0)
    else
        self.friendRoomModel:cpuFriendUpdate(self.matchId, self.player.userID, self.curRoleId, self.curSkinId, 0)
    end

    self:Close()
end

function M:OnCPUFriends(data)
    table.sort(data, function(a, b)
        return a.roleId < b.roleId
    end)

    self.data = data
    local curRoleIndex = 1
    local curSkinIndex = 1
    for i, v in ipairs(data) do
        if v.roleId == self.curRoleId then
            curRoleIndex = i
            local hasSkin = false
            for j, skin in ipairs(v.skins) do
                if skin.skinId == self.curSkinId then
                    curSkinIndex = j
                    hasSkin = true
                    break
                end
            end
            if not hasSkin then
                self.curSkinId = v.skins[1].skinId
            end
            self.skinListView:UpdateListData(v.skins)
            break
        end
    end
    self.roleListView:UpdateListData(data)

    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.roleListView)
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.skinListView)

    self:ScrollTo(self.roleListView, 5, curRoleIndex)
    self:ScrollTo(self.skinListView, 3, curSkinIndex)
end

function M:OnCpuInfoCommon(data,req_data)
    self:OnCPUFriends(data)
end

function M:ScrollTo(listView, colCnt, index)
    local scrollRect = listView.scroll_rect
    if scrollRect == nil then
        return
    end

    local count = #listView.list_data
    local maxRowCnt = math.ceil(count / colCnt) - 1
    local rowCnt = math.ceil(index / colCnt) - 1

    if maxRowCnt > 0 then
        scrollRect.verticalNormalizedPosition = 1 - (rowCnt / maxRowCnt)
    else
        scrollRect.verticalNormalizedPosition = 1
    end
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M