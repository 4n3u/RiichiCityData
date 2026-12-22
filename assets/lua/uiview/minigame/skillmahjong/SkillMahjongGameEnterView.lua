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
    self.awardEle          = CommonHelper.GetUIElemBinder(uiElemsBinder.awardTip)
    self.anniversary4Model = GameModules.ModelMgr:GetModel(EModelType.Anniversary4Model)
    self.activityModel     = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.skillMahjongModel = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.activity_id       = 401001
    self.is_rec_reward     = false
    self.show_award        = nil
    self.cache_game_data   = nil

end

function M:OnShow(activity_id)
    self.activity_id = activity_id or self.activity_id
    self.skillMahjongModel:balatroGetGame()
    self.skillMahjongModel:anniversary4GameInfo(self.activity_id)
    self.anniversary4Model:PlayActBgMusic()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local awardEle = self.awardEle
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.bookBtn,self.OnClickBook)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankBtn,self.OnClickRank)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.refreshBtn,self.OnClickRefresh)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickRtip)
    UITools.AddSelfClickHandle(self,awardEle.goodsItem,self.OnClickGoodsTip)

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
    Event.AddSelfListener(self,NetEvt.balatroDelGame,self.OnBalatroDelGame)
    Event.AddSelfListener(self,NetEvt.balatroGetGame,self.OnBalatroGetGame)
    Event.AddSelfListener(self,NetEvt.balatroCreateGame,self.OnBalatroCreateGame)
    Event.AddSelfListener(self, NetEvt.balatroGetRoomInfo, self.OnBalatroGetRoomInfo)
    Event.AddSelfListener(self, NetEvt.anniversary4GameInfo, self.OnAnniversary4GameInfo)
    Event.AddSelfListener(self, NetEvt.anniversary4ReceiveTasks, self.OnAnniversary4ReceiveTasks)
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTip()
    CommonHelper.GameFlowLog("activity_4rd_info_display")
    UIHelper.ShowView(UIViewDef.SkillMahjongGuide)
end

function M:OnClickHelp()

end

function M:OnClickClose()

    self:Close()
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.SkillMahjongRank,self.activity_id)
end

function M:OnClickBook()
    UIHelper.ShowView(UIViewDef.SkillMahjongBook)
end

function M:OnClickStart()
    if self.cache_game_data == nil then
        self.skillMahjongModel:balatroCreateGame()
        return
    end
    
    if self.cache_game_data.currentRoomId ~= "" then
        self.skillMahjongModel:balatroGetRoomInfo(self.cache_game_data.currentRoomId)
        return
    end
    CommonHelper.GameFlowLog("activity_4rd_game_start")
    UIHelper.ShowView(UIViewDef.SkillMahjongMap,true)
end

function M:OnClickShop()

end

function M:OnClickRefresh()

    local tip = i18NStr.act_4anniv_game_btn_023
    UIHelper.ShowView(UIViewDef.SkillMahjongConfirm,tip,function ()
        CommonHelper.GameFlowLog("activity_4rd_game_start_re")
        local saveId = self.skillMahjongModel:GetSaveId()
        self.skillMahjongModel:balatroDelGame(saveId)
    end)
end

function M:OnClickGoodsTip(go)
    if self.show_award then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.show_award, num = 1}, go.transform.position)
    end
end

function M:OnClickRtip(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_4anniv_game_propst_001, pos)
end

function M:OnClickGoods(go,idx)
    local game_data = self.skillMahjongModel:GetGameEnterData()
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
        self.anniversary4Model:anniversary4ReceiveTasks(award_data.id,3,awards)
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


function M:OnGameCanteenUserItemInfo()
    local uiElemsBinder = self.uiElemsBinder
    local shop_data = self.sushiGameModel:GetShopData()
    if shop_data == nil then
        return
    end
    local game_data = self.sushiGameModel:GetGameInfoData()
    if game_data == nil then
        return
    end
    local redPoint = false
    local curreny = game_data.coins
    for k,v in pairs(shop_data.itemList or {}) do
        if v.itemId ~= 101 and v.level < v.maxLevel and curreny >= v.nextUpgradeNeed then
            redPoint = true
            break
        end
    end
    uiElemsBinder.redPoint:SetActive(redPoint)
end

function M:OnAnniversary4GameInfo(data,req_data)

    local game_data = self.skillMahjongModel:GetGameEnterData()
    if game_data == nil then
        return
    end
    local levelList = game_data.levelList
    local uiElemsBinder = self.uiElemsBinder
    local progressList = game_data.progressList
    uiElemsBinder.score.text = game_data.score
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

function M:OnBalatroDelGame()
    self.cache_game_data = nil
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currecnyNum.text =  0
end

function M:OnBalatroGetGame(data,req_data)
    self.cache_game_data =  data
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currecnyNum.text = self.skillMahjongModel:GetCoinCount() or 0
end

function M:OnBalatroCreateGame(data,req_data)
    CommonHelper.GameFlowLog("activity_4rd_game_start")
    UIHelper.ShowView(UIViewDef.SkillMahjongMap,false)
end

function M:OnBalatroGetRoomInfo(data,req_data)
    UIHelper.ShowView(UIViewDef.SkillMahjongRoom,true)
    self:Close()
end

function M:OnAnniversary4ReceiveTasks(data,req_data)
    --刷新数据
    if req_data.awards then
        -- CommonHelper.ShowReward(req_data.awards)
        self.skillMahjongModel:anniversary4GameInfo(self.activity_id)
    end
end

function M:PlayActBgm()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.startTxt.text = i18NStr.act_4anniv_game_btn_003
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
