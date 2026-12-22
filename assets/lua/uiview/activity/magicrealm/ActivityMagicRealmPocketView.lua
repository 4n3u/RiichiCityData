--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 12:20:11
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0)

local MAX_ONECE_COUNT = 5
local TriggerType = {
    Enter = 1,
    SmallAward = 2,
    BigAward = 3,
    NewRound = 4
}

local bubble_msg = {
    [TriggerType.Enter] = "act_xmas2023_talk_003",
    [TriggerType.SmallAward] = "act_xmas2023_talk_004",
    [TriggerType.BigAward] = "act_xmas2023_talk_005",
    [TriggerType.NewRound] = "act_xmas2023_talk_006",
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.goods_eles = {}
    self.activity_id = nil
    self.buuble_done = true
    self.timerTable = nil
    self.count_down_timer = nil
    self.delay_timer = nil
    self.gray_material = nil
    if uiElemsBinder.grayImg then
        self.gray_material = uiElemsBinder.grayImg.material
    end
end

function M:OnShow(activityId)
    if activityId == nil then
        self:Close()
        return 
    end
    self.activity_id = activityId
    self.timerTable = TimerTable.new()
    self:OnXmasV2PocketInfo()
    self:OnXmasV2Info()
    self.magicRealmModel:xmasV2PocketInfo(self.activity_id,false)

    SoundManager.PlayWithPathByRole(EResType.Audios_minigame,"7011",SoundType.RoleAct,10023)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for idx,go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.goods_eles,ele)
        UITools.AddSelfClickHandle(self,go,self.OnClickGoodsItem,idx)
    end
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.locked,self.OnClickLock)
    UITools.AddSelfButtonClick(self,uiElemsBinder.exchangeOnceBtn,self.OnClickOneExchange)
    UITools.AddSelfButtonClick (self,uiElemsBinder.exchangeMoreBtn,self.OnClickMoreExchange)
    UITools.AddSelfClickHandle(self,uiElemsBinder.refreshBtn,self.OnClickRefresh)
    Event.AddSelfListener(self, InternalEvt.xmasV2PocketInfo, self.OnXmasV2PocketInfo)
    Event.AddSelfListener(self, InternalEvt.xmasV2Draw, self.OnXmasV2Draw)
    Event.AddSelfListener(self, InternalEvt.xmasV2Info, self.OnXmasV2Info)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer() 
    self:StopDelayTimer()
end

--界面销毁
function M:OnDestroy()
end

function M:StopCountDownTimer()
    
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:ShowBubble(trigger_type)
    if not self.buuble_done then
        return
    end
    local key = bubble_msg[trigger_type]
    local content = i18NStr[key]
    local uiElemsBinder = self.uiElemsBinder
    self:StopCountDownTimer()
    uiElemsBinder.bubble:SetActive(true)
    uiElemsBinder.bubbleContent.text = content
    self.buuble_done = false
    self.count_down_timer = self.timerTable:Append(function ()
        self.buuble_done = true
        uiElemsBinder.bubble:SetActive(false)
    end,5,1)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickHome()
    self.magicRealmModel:ComeHome()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityMagicRealmTip,3)
end

function M:OnClickLock()
    CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_012)
end

function M:OnClickOneExchange()
    local pocket_data = self.magicRealmModel:GetPocketData()
    if pocket_data == nil then
        return 
    end
    local cur_time = self:GetCurrentTime()
    local is_open = cur_time >= pocket_data.openAt
    --是否开启
    if not is_open then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_012)
        return
    end

    local less_count = self.magicRealmModel:GetPocketLessCount()
    if less_count <= 0 then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_015)
        return 
    end

    local cur_num = self.magicRealmModel:GetMagicCouponCount()
    local is_enough = cur_num >= pocket_data.drawCost
    if not is_enough then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_008)
        return 
    end
    self.magicRealmModel:xmasV2Draw(self.activity_id,1)
end

function M:OnClickMoreExchange()
    local pocket_data = self.magicRealmModel:GetPocketData()
    if pocket_data == nil then
        return
    end
    local cur_time = self:GetCurrentTime()
    local is_open = cur_time >= pocket_data.openAt
    --是否开启
    if not is_open then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_012)
        return
    end

    local less_count = self.magicRealmModel:GetPocketLessCount()
    if less_count <= 0 then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_015)
        return
    end

    local draw_count = math.min(less_count,MAX_ONECE_COUNT)
    local cur_num = self.magicRealmModel:GetMagicCouponCount()
    local is_enough = cur_num >= pocket_data.drawCost * draw_count 
    if not is_enough then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_008)
        return
    end
    self.magicRealmModel:xmasV2Draw(self.activity_id,draw_count)
end

function M:OnClickRefresh()
    local pocket_data = self.magicRealmModel:GetPocketData()
    if pocket_data == nil then
        return
    end
    local can_refresh = pocket_data.canUpdate
    if not can_refresh then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_tip_009)
        return
    end
    local tip = i18NStr.act_xmas2023_tip_011
    CommonHelper.ShowConfirm(tip,function ()
        --执行更新
        self.magicRealmModel:xmasV2PocketInfo(self.activity_id,true)
    end) 
end

function M:OnClickGoodsItem(go,idx)
    local pocket_data = self.magicRealmModel:GetPocketData()
    if pocket_data == nil then
        return
    end
    local list = pocket_data.drawAwardList
    local data = list[idx]
    if data == nil then
        return
    end
    local award = data.award
    if award == nil then
        return
    end
    local pos = go.transform.position
    
    if idx == 1 then
        pos.y = pos.y - 0.12
    end
    local id = award.itemId
     if award.category == 4 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, pos)
     else
        local num = award.count
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, pos)
     end
end

function M:OnXmasV2PocketInfo(data,req_data)
    local pocket_data = self.magicRealmModel:GetPocketData()
    if pocket_data == nil then
        return
    end
    --进入新的一轮
    if req_data and req_data.isUpdate then
        self:StopDelayTimer()
        self.uiElemsBinder.refreshFX:SetActive(false)
        self.uiElemsBinder.refreshFX:SetActive(true)
        SoundManager.PlayWithPath(EResType.Audios_minigame,"start",SoundType.UIBg)
        self.delay_timer = self.timerTable:Append(function ()
            self:RefreshInfo(pocket_data)
            self:ShowBubble(TriggerType.NewRound)
        end,1,1)
    else
        self.uiElemsBinder.refreshFX:SetActive(false)
        self:RefreshInfo(pocket_data)
    end

    if req_data and (req_data.isUpdate == false or req_data.isUpdate == nil) then
        self.timerTable:Append(function ()
            self:ShowBubble(TriggerType.Enter)
        end,1,1)
    end
end

function M:RefreshInfo(pocket_data)
    local uiElemsBinder = self.uiElemsBinder
    local cur_time = self:GetCurrentTime()
    local is_open = cur_time >= pocket_data.openAt
    local less_count = self.magicRealmModel:GetPocketLessCount()
    uiElemsBinder.onceCostNum.text = pocket_data.drawCost
    uiElemsBinder.curTimes.text = string.format(i18NStr.act_xmas2023_tip_005,pocket_data.curRound) 
    uiElemsBinder.leftTimes.text = string.format(i18NStr.act_xmas2023_tip_006,pocket_data.totalRound - pocket_data.curRound)
    local less_times = pocket_data.totalRound - pocket_data.curRound
    if pocket_data.canUpdate then
        if uiElemsBinder.refreshBg then
            uiElemsBinder.refreshBg.material = nil
        end
        uiElemsBinder.refreshTxt.material = nil
    else
        if uiElemsBinder.refreshBg then
            uiElemsBinder.refreshBg.material = self.gray_material
        end
        uiElemsBinder.refreshTxt.material = self.gray_material
    end

    --nonoe time
    if less_times > 0 then
        uiElemsBinder.refreshBtn:SetActive(true)
    else
        uiElemsBinder.refreshBtn:SetActive(false)
    end

    if is_open and less_count > 0 then
        uiElemsBinder.exchangeOnceBtn:SetState(EnumDefine.ButtonState.Normal)
        uiElemsBinder.exchangeMoreBtn:SetState(EnumDefine.ButtonState.Normal)
        uiElemsBinder.moreCostNum.text = pocket_data.drawCost * math.min(less_count,MAX_ONECE_COUNT)
        uiElemsBinder.exchangeMoreTxt.text = string.format(i18NStr.act_xmas2023_btn_006,math.min(less_count,MAX_ONECE_COUNT))
    else
        uiElemsBinder.exchangeOnceBtn:SetState(EnumDefine.ButtonState.Gray)
        uiElemsBinder.exchangeMoreBtn:SetState(EnumDefine.ButtonState.Gray)
        uiElemsBinder.moreCostNum.text = pocket_data.drawCost * 5
        uiElemsBinder.exchangeMoreTxt.text = string.format(i18NStr.act_xmas2023_btn_006,5)
    end
    uiElemsBinder.locked:SetActive(not is_open)
    uiElemsBinder.itemsNode:SetActive(is_open)
    if is_open then
        if uiElemsBinder.itemsNodeAnimator then
            uiElemsBinder.itemsNodeAnimator:Update(0)
        end
    end
    self:RefreshGoods(pocket_data.drawAwardList,pocket_data.bigAwardId)
end

function M:RefreshGoods(award_list,big_id)
    if award_list == nil then
        return
    end
    for idx,elemsBinder in pairs(self.goods_eles or {}) do
        local data = award_list[idx]
        if data then
            local leftNum = data.leftNum --剩余数量
            local award = data.award
            elemsBinder.bg1:SetActive(data.id ~= big_id)
            elemsBinder.bg2:SetActive(data.id == big_id)
            if award then
                if award.category == 4 then
                    --称号
                    elemsBinder.avatar:SetActive(false)
                    elemsBinder.other:SetActive(false)
                    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(award.itemId)
                    elemsBinder.icon:SetNativeSize()
                    elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8,0.8,0.8)
                else
                    local item_id = award.itemId
                    local item_cfg = Configuration.item_config[item_id]
                    if item_cfg then
                        if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                            elemsBinder.avatar:SetActive(true)
                            elemsBinder.icon.gameObject:SetActive(false)
                            elemsBinder.other:SetActive(false)
                            CommonHelper.SetAvatarFrame(item_id,elemsBinder.avatar.transform)
                        elseif item_cfg.type == EnumDefine.ItemType.SceneEffect or item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.LiZhiEffect then
                            elemsBinder.other:SetActive(true)
                            elemsBinder.avatar:SetActive(false)
                            elemsBinder.icon.gameObject:SetActive(false)
                            elemsBinder.icon2.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                        else
                            elemsBinder.other:SetActive(false)
                            elemsBinder.avatar:SetActive(false)
                            elemsBinder.icon.gameObject:SetActive(true)
                            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8,0.8,0.8)
                            elemsBinder.icon:SetNativeSize()
                        end
                    end
                end
                elemsBinder.num.text ="x"..award.count
            end
            elemsBinder.leftNum.text = string.format("%s",leftNum) 
        end
    end
end

function M:GetCurrentTime()
    local pocket_data = self.magicRealmModel:GetPocketData()
    if pocket_data == nil then
        return 0 
    end
    return pocket_data.curTime
end

function M:OnXmasV2Draw(data,req_data,rewards,has_big,to_next,idxs)
    --刷新获得动效
    local is_get_aim = false
    for k,idx in pairs(idxs or {}) do
        local ele = self.goods_eles[idx]
        if ele then
            ele.getEff:SetActive(false) 
            ele.getEff:SetActive(true)
            is_get_aim = true
        end
    end

    if is_get_aim then
        self:StopDelayTimer()
        self.delay_timer = self.timerTable:Append(function ()
            if rewards then
                CommonHelper.ShowReward(rewards)
            end
            if has_big then
                --有大奖
                self:ShowBubble(TriggerType.BigAward)
            else
                --没有大奖
               self:ShowBubble(TriggerType.SmallAward)
            end
            if to_next then
                self.magicRealmModel:xmasV2PocketInfo(self.activity_id,true) 
            else
                self:OnXmasV2PocketInfo()
            end
        end,0.6,1)
    else
        if rewards then
            CommonHelper.ShowReward(rewards)
        end
        if has_big then
            --有大奖
            self:ShowBubble(TriggerType.BigAward)
        else
            --没有大奖
           self:ShowBubble(TriggerType.SmallAward)
        end
        if to_next then
            self.magicRealmModel:xmasV2PocketInfo(self.activity_id,true) 
        else
            self:OnXmasV2PocketInfo()
        end
    end
    --刷新數據
    self.magicRealmModel:xmasV2Info(self.activity_id)
end

function M:OnXmasV2Info(data,req_data)
    local main_page_data = self.magicRealmModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = main_page_data.magicCoupon
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.openTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.act_xmas2023_tip_014)
    uiElemsBinder.refreshTxt.text = i18NStr.act_xmas2023_btn_007
    uiElemsBinder.exchangeOnceTxt.text = string.format(i18NStr.act_xmas2023_btn_006,1)
end

return M
