--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.goods = {}
    for idx,go in pairs(uiElemsBinder.goods or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.goods[idx] = ele
    end
    self.awardEle           = CommonHelper.GetUIElemBinder(uiElemsBinder.awardTip)
    self.lobbyModel         = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.farewelGardenModel = GameModules.ModelMgr:GetModel(EModelType.FarewelGardenModel)
    self.activityModel      = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.skillMahjongModel  = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.bagpackModel       = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.is_rec_reward   = false
    self.show_award      = nil
    self.cache_game_data = nil
    self.game_cfg_data   = nil
    self.click_time = 0
end

function M:OnShow()
    CommonHelper.GameFlowLog("activity_4_5rd_game_start")
    self.lobbyModel:hideCardGameConfig()
    self.farewelGardenModel:dbhtGameInfo()
    self:RefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local awardEle = self.awardEle
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self,uiElemsBinder.matchingBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self,awardEle.goodsItem,self.OnClickGoodsTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickCurrencyBg)

    uiElemsBinder.rayCastMask.onPointEvent = function()
        if awardEle.go.activeSelf  then
            awardEle.go:SetActive(false)
        end
    end

    --物体goods
    for idx,ele in pairs(self.goods or {}) do
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickGoods,idx)
    end
    --网络事件
    Event.AddSelfListener(self, NetEvt.dbhtGameInfo, self.OnDbhtGameInfo)
    Event.AddSelfListener(self, NetEvt.dbhtReceiveGameProgress, self.OnDbhtReceiveGameProgress)
    --隐牌战
    Event.AddSelfListener(self,NetEvt.hideCardGameConfig,self.OnHideCardGameConfig)
    Event.AddSelfListener(self,NetEvt.hideCardGameSign,self.OnHideCardGameSign)
    Event.AddSelfListener(self,NetEvt.hideCardGameCancel,self.OnHideCardGameCancel)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.FarewelGardenCoin)
    self.uiElemsBinder.currencyNum.text = FormatUtil.FormatAmout7(currNum)
end


function M:OnClickTip()
    local datas = {
        title = i18NStr.Tiles_12_rule_title,
        tabs = {i18NStr.Tiles_12_rule_tab1,i18NStr.Tiles_12_rule_tab2},
        contents = {
            {
              {
                content = DateUtil.TransLocalTimeByStr(i18NStr.Tiles_12_rule_tab1_des)
              },
            },
            {
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Tiles_12_rule_tab2_des)
                },
            },
        }
    }
    UIHelper.ShowView(UIViewDef.HiddenWarDisplayRule,datas)

end

function M:OnClickHelp()
    CommonHelper.GameFlowLog("activity_4_5rd_info_display")
    UIHelper.ShowView(UIViewDef.HiddenWarGuide)
end

function M:OnClickClose()

    self:Close()
end

function M:OnClickStart()

    if self.game_cfg_data == nil then
        return
    end

    local one_data = self.game_cfg_data[1]
    if one_data == nil then
        return
    end

    if os.time() - self.click_time < 1 then
        return
    end

    local is_matching = false
    local status_info = self.lobbyModel:GetHiddenWarStatusById(one_data.id)
    if status_info and status_info.is_matching then
        is_matching = true
    end
    self.click_time = os.time()
    if is_matching then
        --取消匹配 
        if status_info.matchID then
            self.lobbyModel:hideCardGameCancel(status_info.matchID,status_info.id)
        end
    else
        self.lobbyModel:hideCardGameSign(one_data.id)
    end
end

function M:OnClickGoodsTip(go)
    if self.show_award then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.show_award, num = 1}, go.transform.position)
    end
end

function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.FarewelGardenCoin], pos)
end

function M:OnClickGoods(go,idx)
    local game_data = self.farewelGardenModel:GetGameInfoData()
    if game_data == nil then
        return
    end
    local progressList = game_data.progressList
    local award_data = progressList[idx]
    if award_data == nil then
        return 
    end
    --是否可以领取
    local status = award_data.status
    if status == EnumDefine.TaskStatus.Finish then
        local awards = {}
        for _, item in ipairs(award_data.awardList) do
            awards[_] = {itemID = item.itemId, num = item.count, category = item.category}
        end
        self.farewelGardenModel:dbhtReceiveGameProgress(award_data.id,3,awards)
        return
    end

    local award = award_data.awardList[1]
    if award == nil then
        return 
    end

    self.show_award = award.itemId
    local cfg = Configuration.item_config[award.itemId]
    if cfg then
        local awardEle = self.awardEle
        local pos =  go.transform.position
        pos.x = pos.x - 0.06
        awardEle.go.transform.position = pos
        awardEle.go:SetActive(true)
        local elemsBinder = CommonHelper.GetUIElemBinder(awardEle.goodsItem)
        if cfg.type == EnumDefine.ItemType.AvatarFrame then
            if elemsBinder.avatarFrame ~= nil then
                local scale = Vector3.New(0.7,0.7, 0.7)
                CommonHelper.SetAvatarFrame(award.itemId,elemsBinder.avatarFrame.transform,nil,scale)
            end
            elemsBinder.icon.gameObject:SetActive(false)
        else
            elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
            elemsBinder.icon:SetNativeSize()
        end
        elemsBinder.numTxt.text = award.count
        if cfg.frame == nil or cfg.frame == "" then
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
        else
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg.frame)
        end
        elemsBinder.maskFlag:SetActive(status >= EnumDefine.TaskStatus.Received)
    end
end

function M:OnClose()
    self.cache_game_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnDbhtGameInfo(data,req_data)

    local game_data = self.farewelGardenModel:GetGameInfoData()
    if game_data == nil then
        return
    end
    local levelList = game_data.levelList
    local uiElemsBinder = self.uiElemsBinder
    local progressList = game_data.progressList
    local max_time = progressList[#progressList].awardTimes
    local cur_time = game_data.allTimes
    local prcent = cur_time / max_time
    uiElemsBinder.fill.fillAmount = prcent
    uiElemsBinder.progress.text = math.floor(prcent * 100).."%"

    for idx,ele in pairs(self.goods or {}) do
        local item = progressList[idx]
        if item.status == EnumDefine.TaskStatus.Received then
            ele.normal:SetActive(false)
            ele.finish:SetActive(false)
            ele.rewarded:SetActive(true)
            ele.redPoint:SetActive(false)
            ele.spark_FX:SetActive(false)
        elseif item.status == EnumDefine.TaskStatus.Finish then
            ele.normal:SetActive(false)
            ele.finish:SetActive(true)
            ele.rewarded:SetActive(false)
            ele.redPoint:SetActive(true)
            ele.spark_FX:SetActive(true)
        else
            ele.normal:SetActive(true)
            ele.finish:SetActive(false)
            ele.rewarded:SetActive(false)
            ele.redPoint:SetActive(false)
            ele.spark_FX:SetActive(false)
        end
    end
end


function M:OnDbhtReceiveGameProgress(data,req_data)
    --刷新数据
    if req_data.awards then
        CommonHelper.ShowReward(req_data.awards)
        self.farewelGardenModel:dbhtGameInfo()
        self.farewelGardenModel:dbhtActivityInfo()
        self.activityModel:activityList()
    end
end

function M:PlayActBgm()

end

function M:OnHideCardGameConfig(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    self.game_cfg_data = data
    if self.game_cfg_data == nil then
        return
    end

    local one_data = self.game_cfg_data[1]
    if one_data == nil then
        return
    end
    local status_info = self.lobbyModel:GetHiddenWarStatusById(one_data.id)
    if status_info == nil or status_info.is_matching == false then
        uiElemsBinder.startBtn:SetActive(true)
        uiElemsBinder.matchingBtn:SetActive(false)
    else
        uiElemsBinder.startBtn:SetActive(false)
        uiElemsBinder.matchingBtn:SetActive(true)
    end
end

function M:OnHideCardGameSign(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
 
    uiElemsBinder.startBtn:SetActive(false)
    uiElemsBinder.matchingBtn:SetActive(true)

end

function M:OnHideCardGameCancel(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.startBtn:SetActive(true)
    uiElemsBinder.matchingBtn:SetActive(false)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder

    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
