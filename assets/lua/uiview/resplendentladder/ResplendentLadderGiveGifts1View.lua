---
--- 璀璨天梯打投礼物
---
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase);
local MAX_FAN_LEVEL = 30;

--连续送礼倒计时
local continuouSendGitCountTime=3
local sendGiftPressBeginTime=1
local sendGiftPressDeltaTime=0.2
function M:ctor( ... )

end

function M:OnInit(viewGo)
    ---@type
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ResplendentLadderModel
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if self.resplendentLadderModel.SendGiftItems == nil then
        self.resplendentLadderModel:AnalysisData()
    end
    self.curSelectTab = 1
    self.curSelectItemId = 0
    self.curSendPressAllTime=0
    self.curSendPressTime=0
    self.FeedAlertBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.fillAlert)
end

function M:OnShow(roleId, is_red)
    if roleId == nil then
        roleId = self.resplendentLadderModel.curCheckRoleId;
    end
    local openState=csharp.CryptoPrefs.GetInt("ShiningLadderGiveGifts_effect_state", 0)
    self.OpenEffect= openState==0
    self.effectToggleBinder=CommonHelper.GetUIElemBinder(self.uiElemsBinder.effectToggle)
    self.effectToggleBinder.open:SetActive(self.OpenEffect)
    self.effectToggleBinder.close:SetActive(not self.OpenEffect)
    self.uiElemsBinder.animator = self.ViewGo:GetComponentInChildren(typeof(UnityEngine.Animator));
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder;
    self.tab_list = MultiToggleComp.new(uiElemsBinder.toggleList, self.curSelectTab, nil, self.OnSelectTab, self)
    ---@type SimpleListView
    self.giftList = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.goods, self.OnInitGoodItem, self.OnUpdateGoodItem, self)
    ---@type SimpleListView
    self.feedList = SimpleListView.new(uiElemsBinder.feedContent, uiElemsBinder.feedGoods, self.OnInitGoodItem, self.OnUpdateGoodItem, self)
    self.curShowRoleID = roleId
    self.curViewlist = nil
    self.curFansLevel = nil;
    self:OnSelectTab(self.curSelectTab)
    self.resplendentLadderModel:dazzlingFansInfo(self.curShowRoleID);
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.selectToggle);
    self:RefreshRedPoint();
    self.showContinuousCountTime=false
    self.giftContinuousCount=0
    self.giftEffectList={}
    self.OnItemClickDown=false
    self.playBigEffect=false
    UpdateBeat:Add(self.OnUpdate, self)
    self:ShowRoleData(roleId, is_red)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.heartButton, self.OnHeartButton)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.heartPoint, self.OnHeartPoint)

    UITools.AddSelfClickHandle(self, self.FeedAlertBinder.voteButton, self.OnVoteButton)
    UITools.AddSelfClickHandle(self, self.FeedAlertBinder.maxButton, self.OnMaxButton)
    UITools.AddSelfClickHandle(self, self.FeedAlertBinder.tenButton, self.OnTenButton)
    UITools.AddSelfClickHandle(self, self.FeedAlertBinder.addButton, self.OnAddButton)
    UITools.AddSelfClickHandle(self, self.FeedAlertBinder.minusButton, self.OnMinusButton)
    UITools.AddSelfClickHandle(self, self.FeedAlertBinder.mask, self.OnCloseFeed)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.effectToggle,self.OnEffectToggleClick)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)


    Event.AddSelfListener(self, NetEvt.getCultivateInfo, self.OnGetCultivateInfo)
    Event.AddSelfListener(self, NetEvt.dazzlingFansItemGive, self.OnDazzlingFansItemGive)
    Event.AddSelfListener(self, NetEvt.dazzlingGiftGive, self.OnDazzlingGiftGive)
    Event.AddSelfListener(self, NetEvt.dazzlingFansInfo, self.OnDazzlingFansInfo)
    Event.AddSelfListener(self, NetEvt.dazzlingGiveXinJing, self.OnDazzlingGiveXinJing)
    Event.AddSelfListener(self, NetEvt.dazzlingAcceptFansAward, self.OnDazzlingAcceptFansAward)
    Event.AddSelfListener(self, InternalEvt.resplendent_ladder_refresh_levelreward_redpoint, self.RefreshRedPoint)
end

function M:OnVoteButton()
    local val = tonumber(self.FeedAlertBinder.value.text);
    if val > 0 then
        self.resplendentLadderModel:dazzlingGiveXinJing(self.curShowRoleID,val);
    else
        CommonHelper.ShowTips(i18NStr.SHINING_LADDER_INSUFFICIENT_HEARTS_TIP)
    end
end

function M:OnMaxButton()
    self.FeedAlertBinder.value.text = self.resplendentLadderModel.rolesRankDatas.xinjingCount;
end

function M:OnTenButton()
    local val = tonumber(self.FeedAlertBinder.value.text);
    val = val + 10;
    if val > self.resplendentLadderModel.rolesRankDatas.xinjingCount then
        val = self.resplendentLadderModel.rolesRankDatas.xinjingCount
    end
    self.FeedAlertBinder.value.text = val;
end

function M:OnAddButton()
    local val = tonumber(self.FeedAlertBinder.value.text);
    val = val + 1;
    if val > self.resplendentLadderModel.rolesRankDatas.xinjingCount then
        val = self.resplendentLadderModel.rolesRankDatas.xinjingCount
    end
    self.FeedAlertBinder.value.text = val;
end

function M:OnMinusButton()
    local val = tonumber(self.FeedAlertBinder.value.text);
    val = val - 1;
    if val <= 0 then
        val = self.resplendentLadderModel.rolesRankDatas.xinjingCount > 0 and 1 or 0;
    end
    self.FeedAlertBinder.value.text = val;
end

function M:OnCloseFeed()
    self.uiElemsBinder.fillAlert:SetActive(false)
end

function M:OnEffectToggleClick()

    csharp.CryptoPrefs.SetInt("ShiningLadderGiveGifts_effect_state", self.OpenEffect and 1 or 0)
    local openState=csharp.CryptoPrefs.GetInt("ShiningLadderGiveGifts_effect_state", 0)
    self.OpenEffect= openState==0
    self.effectToggleBinder.open:SetActive(self.OpenEffect)
    self.effectToggleBinder.close:SetActive(not self.OpenEffect)
end

function M:OnSelectTab(idx)
    for i, v in ipairs(self.uiElemsBinder.viewList) do
        if i==idx then
            v:SetActive(true)
        else
            v:SetActive(false)
        end
    end
    local datas = self.resplendentLadderModel:GetDatas(idx)
    self.curSelectTab = idx
    if self.curSelectTab == 2 then
        if self.resplendentLadderModel:GetRoleGiftData(self.curShowRoleID) == nil then
            self.playerModel:getCultivateInfo(self.curShowRoleID)
        else
            local datas = self.resplendentLadderModel:GetDatas(self.curSelectTab,self.curShowRoleID)
            self.feedList:UpdateListData(datas)
            csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.feedContent);
        end
        self.curViewlist = self.feedList
    else
        self.curViewlist = self.giftList
        self.giftList:UpdateListData(datas);
        csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.content);
    end
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.selectToggle);
end

function M:RefreshRedPoint()
    local state = self.resplendentLadderModel:CheckLevelRewardRedPoint();
    self.uiElemsBinder.reddot:SetActive(state);
end

function M:OnGetCultivateInfo(data,req_data)
    local itemList = data.itemList;
    self.resplendentLadderModel:SetRoleGiftData(req_data.roleId,itemList)
    local datas = self.resplendentLadderModel:GetDatas(self.curSelectTab,self.curShowRoleID)
    self.feedList:UpdateListData(datas);
    if #datas <= 0 then
        self.uiElemsBinder.noGiftNode:SetActive(true)
    else
        self.uiElemsBinder.noGiftNode:SetActive(false)
    end
end

function M:OnDazzlingFansItemGive(data,req_data)
    --if req_data.fansItemID == 6 then
    --    if self.effect ~= nil then
    --        self.effect:Stop();
    --    end
    --    self.uiElemsBinder.giftAnim:Update(0);
    --    self.uiElemsBinder.giftAnimRoot:SetActive(true);
    --    self.effect = self.timerTable:Append(function()
    --        self.uiElemsBinder.giftAnimRoot:SetActive(false);
    --        self.effect = nil;
    --    end,1,1);
    --    SoundManager.Play("shining_ladder_advance_tool",SoundType.UIBg)
    --else
        SoundManager.Play("shining_ladder_normal_tool",SoundType.UIBg)
    --end
    self:SetContinuousEffect(req_data)
end

function M:OnDazzlingGiftGive(data,req_data,needRefresh)
    if needRefresh then
        self.OnItemClickDown=false
        self.curSendPressAllTime=0
        self.curSendPressTime=0
        local datas = self.resplendentLadderModel:GetDatas(self.curSelectTab,self.curShowRoleID)
        self.feedList:UpdateListData(datas);
        if #datas <= 0 then
            self.uiElemsBinder.noGiftNode:SetActive(true)
        else
            self.uiElemsBinder.noGiftNode:SetActive(false)
        end
    else
        self.feedList:ReloadDatas();
    end
    self.timerTable:Append(function()
        csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.feedContent);
    end,0.1,1);

    SoundManager.Play("shining_ladder_normal_tool",SoundType.UIBg)
    self:SetContinuousEffect(req_data)
end

function M:SetContinuousEffect(req_data)
    local itemBinder=req_data.item_info.elemsBinder
    itemBinder.item1_giftbutton_FX:SetActive(true)
    itemBinder.giftbuttonRoot:Play("giftbuttonRoot",0,0)
    local SpecialEffectsCount=0
    local itemIcon=nil
    local sendCount = 1;
    if req_data.item_info.data.ShiningVal ~= nil then
        SpecialEffectsCount=req_data.item_info.data.SpecialEffects
        --连击特效
        if SpecialEffectsCount>0 then
            itemIcon=req_data.item_info.data.icon
        end
        sendCount = req_data.fansItemNum;
    else
        local item_cfg = Configuration.item_config[req_data.item_info.data.itemID]
        local frame = item_cfg.frame;
        local lv = EnumDefine.ItemQualitySample[frame];
        SpecialEffectsCount = Configuration.shining_ladder_feed_config[lv].SpecialEffects;
        itemIcon=item_cfg.icon
        sendCount = req_data.num;
    end
    self.showContinuousCountTime=true
    if self.curGitItemInfo==req_data.item_info then

        self.giftContinuousCount= self.giftContinuousCount+sendCount
        if self.giftContinuousCount >= SpecialEffectsCount then
            local effectCount=#self.giftEffectList
            local lastEffect=self.giftEffectList[effectCount]
            if lastEffect~=nil and lastEffect.itemIcon ~= itemIcon then
                self.giftEffectList={}
            end
            --放连击特效
            if #self.giftEffectList < 5 then
                table.insert(self.giftEffectList,{type=itemIcon~=nil and 1 or 2,itemIcon=itemIcon})
            end
        end
    else
        self.giftContinuousCount=sendCount
        self.curGitItemInfo=req_data.item_info
        self.curCountTime=0
        --切换了不同的礼物，且达到了触发特效的次数，就清空原来的特效列表，播放新的特效
        if self.giftContinuousCount >= SpecialEffectsCount then
            self.giftEffectList={}
            --连击特效
            table.insert(self.giftEffectList,{type=itemIcon~=nil and 1 or 2,itemIcon=itemIcon})
        end
    end

    self.curCountTime=continuouSendGitCountTime
end

function M:OnUpdate()
    if self.showContinuousCountTime and self.curGitItemInfo then
        self.curCountTime=self.curCountTime -Time.deltaTime
        if self.curCountTime <= 0 then
            --倒计时完毕
            self.showContinuousCountTime=false
            self.curGitItemInfo.elemsBinder.desc.text=i18NStr.ROLE_GIVE_GIFT
            self.curGitItemInfo.elemsBinder.item1_giftbutton_FX:SetActive(false)
            self.curGitItemInfo=nil
            self.curSendPressAllTime=0
            self.curSendPressTime =0
            self.giftContinuousCount=0
        else
            self.curGitItemInfo.elemsBinder.desc.text=string.format(i18NStr.SHINING_LADDER_Gift_Combo,self.giftContinuousCount)
        end
    end
    if self.effectTimer==nil and self.giftEffectList ~= nil and #self.giftEffectList>0 then
        local curEffect=table.remove(self.giftEffectList,1)
        self:PlayGiftEffect(curEffect.itemIcon)
    end

end

function M:PlayGiftEffect(itemIcon)
    if not self.OpenEffect then
        return
    end
    local effect_id=nil
    local time=1
    if itemIcon ~= nil then
        time=1.5
        effect_id = GameModules.EffectMgr:PlayEffect(EResType.UI, "LadderGiftEffect1", EffectType.TOP,Vector3(0,150,0),time);
    else
        time=3
        effect_id = GameModules.EffectMgr:PlayEffect(EResType.UI, "LadderGiftEffect2", EffectType.TOP,Vector3(0,0,0),time);
    end

    local effect = GameModules.EffectMgr:GetEffectTrans(effect_id)
    local binder = CommonHelper.GetUIElemBinder(effect.gameObject)
    if effect ~= nil then
        if itemIcon ~= nil then
            binder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(itemIcon)
            binder.animator:Play("LadderGift_Combo_FX")
        else
            binder.animator:Play("LadderGift_13_FX")
            self.playBigEffect=true
        end
    end

    self.effectTimer=self.timerTable:Append(function()
        self.effectTimer=nil
        --log("---播放动效结束-->"..tostring(itemIcon))
        if itemIcon == nil then
            self.playBigEffect=false
        end
    end,time,1,self)


end

function M:OnDazzlingFansInfo()
    local data = self.resplendentLadderModel.fansData[self.curShowRoleID];
    if data then
        if self.curFansLevel ~= nil and self.curFansLevel ~= data.selfRank then
            UIHelper.ShowView(UIViewDef.ResplendentLadderFansLevelReward,data.selfRank);
            self.resplendentLadderModel:SysLevelRewardRedPointState(true);
        end
        self.curFansLevel = data.selfRank;
        self.uiElemsBinder.heartLv.text = data.selfRank;
        if self.curFansLevel == MAX_FAN_LEVEL then--最大等级
            self.uiElemsBinder.nextLvDesc.text = i18NStr.SHINING_LADDER_FAN_LEVEL_MAX;
            self.uiElemsBinder.fill.fillAmount = 1
        else
            local content = string.gsub(i18NStr.DAZZLING_DREAMS_moreRadiance, "(%%d)", data.upgradeValue-data.nowValue);
            content = string.gsub(content, "(%%s)", data.selfRank+1);
            self.uiElemsBinder.nextLvDesc.text = content;
            self.uiElemsBinder.fill.fillAmount = data.nowValue/data.upgradeValue
        end
        self.uiElemsBinder.heartIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShiningLadderGiveGiftsView",self.resplendentLadderModel:getHeartLevelIcon(data.selfRank));
        self.uiElemsBinder.heartIcon:SetNativeSize();

    end
end

function M:OnDazzlingGiveXinJing()
    self.FeedAlertBinder.value.text = self.resplendentLadderModel.rolesRankDatas.xinjingCount > 0 and 1 or 0;
    self.FeedAlertBinder.nowValue.text = i18NStr.SHINING_LADDER_HEARTS_1..self.resplendentLadderModel.rolesRankDatas.xinjingCount;
    SoundManager.Play("shining_ladder_normal_tool",SoundType.UIBg)
end

function M:OnDazzlingAcceptFansAward()

end

function M:OnClickItem(go, item_info)
    if self.curSelectItemId ~= item_info.data.itemID then
        self.giftContinuousCount=0
        item_info.elemsBinder.item1_giftbutton_FX:SetActive(false)
        self.curCountTime=0
        self.curSendPressAllTime=0
        self.curSendPressTime=0
        self.curSelectItemId = item_info.data.itemID
        self.curViewlist:ReloadDatas()


    end
end

function M:OnSend(go, item_info)
    if item_info.data.ShiningVal ~= nil then
        if item_info.data.buyType == 1 then
            local has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.OwlCoin)
            if has_num < item_info.data.cost then
                --CommonHelper.ShowTips(i18NStr.SHOP_EXCHANGE_COIN_LACK)
                CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10002, function()
                    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
                end)
                return;
            end
        else
            local has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.FangCoupon)
            if has_num < item_info.data.cost then
                --CommonHelper.ShowTips(i18NStr.SHOP_EXCHANGE_TICKET_LACK)
                CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
                    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
                end)
                return;
            end
        end
        self.resplendentLadderModel:dazzlingFansItemGive(self.curShowRoleID,item_info.data.itemID,1,false,item_info)
    else
        if item_info.data.num > 0 then
            self.resplendentLadderModel:dazzlingGiftGive(self.curShowRoleID,item_info.data.itemID,1,item_info)
        else
            UIHelper.ShowView(UIViewDef.GoodsGetWayInfo, item_info.data.itemID)
        end
    end
end

function M:OnInitSubGoodItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.selectAdd, self.OnClickAdd, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.normalAdd, self.OnClickAdd, item_info)
    --UITools.AddSelfClickHandle(self, elemsBinder.collect, self.OnSend, item_info)
    --UITools.AddSelfDoubleClickHandle(self, elemsBinder.collect, self.OnSend, item_info)

    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.LONG_PRESS_UPDATE,nil)
    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.CLICK_UP,nil)
    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.EXIT,nil)
    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.CLICK_DOWN,nil)

    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.CLICK_DOWN,function()
        self.OnItemClickDown=true
    end)
    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.LONG_PRESS_UPDATE,function()
        if self.OnItemClickDown==false then
            return
        end
        self.curSendPressAllTime=self.curSendPressAllTime+Time.deltaTime
        self.onItemPress=self.curSendPressAllTime >0.2

        if self.curSendPressAllTime>=sendGiftPressBeginTime  then
            self.curSendPressTime=self.curSendPressTime+Time.deltaTime
            if self.curSendPressTime>= sendGiftPressDeltaTime then
                self.curSendPressTime =0
                self:OnSend(elemsBinder.collect,item_info)
            end
        end
    end)
    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.CLICK_UP,function()
        self.OnItemClickDown=false
        self.curSendPressAllTime=0
        self.curSendPressTime=0
        if self.onItemPress==true then
            self.onItemPress=false
            return
        end
        self:OnSend(elemsBinder.collect,item_info)
    end)
    UIEventListener.AddEventListener(elemsBinder.collect,UIEventType.EXIT,function()
        self.OnItemClickDown=false
        self.curSendPressAllTime=0
        self.curSendPressTime=0
    end)
end

function M:OnClickAdd(go, item_info)
    self:OnClickItem(go, item_info);
    UIHelper.ShowView(UIViewDef.ResplendentLadderPrompt,self.curShowRoleID,item_info);
end

function M:OnUpdateSubGoodItem(item_info, data, data_idx)
    item_info.elemsBinder.select:SetActive(self.curSelectItemId == data.itemID)
    item_info.elemsBinder.normal:SetActive(self.curSelectItemId ~= data.itemID)
    item_info.elemsBinder.desc.text = i18NStr.ROLE_GIVE_GIFT;
    if self.curSelectItemId == data.itemID and self.giftContinuousCount>0 then--如果选中
        item_info.elemsBinder.desc.text=i18NStr.STAR_GAME_CAROM.."X"..tostring(self.giftContinuousCount)
    else
        item_info.elemsBinder.desc.text = i18NStr.ROLE_GIVE_GIFT;
    end
    item_info.elemsBinder.selectAdd:SetActive(true)
    item_info.elemsBinder.normalAdd:SetActive(true)
    if data.ShiningVal ~= nil then--粉丝团
        item_info.elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(data.icon)
        item_info.elemsBinder.cost:SetActive(true)
        item_info.elemsBinder.costVal.text = data.cost
        if data.buyType == 1 then
            item_info.elemsBinder.costIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common","common_icon_coin_small")
        else
            item_info.elemsBinder.costIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common","common_icon_quan_small")
        end
        item_info.elemsBinder.costIcon:SetNativeSize();
        item_info.elemsBinder.num.text = "";
        if self.curSelectItemId == data.itemID then--如果选中
            item_info.elemsBinder.cost.transform.localPosition = Vector3(18.5, -42.5, 0)
            item_info.elemsBinder.desc.gameObject:SetActive(true)
            item_info.elemsBinder.name.text = "";
        else
            item_info.elemsBinder.cost.transform.localPosition = Vector3(18.5, -86.3, 0)
            item_info.elemsBinder.desc.gameObject:SetActive(false)
            item_info.elemsBinder.name.text = i18NStr[data.name];
        end
        item_info.elemsBinder.lock1:SetActive(false)
        item_info.elemsBinder.lock2:SetActive(false)
        item_info.elemsBinder.quality.gameObject:SetActive(false)
        item_info.elemsBinder.giftColor.gameObject:SetActive(true)
    else
        item_info.elemsBinder.cost:SetActive(false)
        item_info.elemsBinder.quality.gameObject:SetActive(true)
        item_info.elemsBinder.giftColor.gameObject:SetActive(false)
        local item_cfg = Configuration.item_config[data.itemID]
        local frame = item_cfg.frame;
        local lv = EnumDefine.ItemQualitySample[frame];
        item_info.elemsBinder.quality.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShiningLadderGiveGiftsView","common_frame_"..lv)
        item_info.elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        item_info.elemsBinder.num.text = string.format(i18NStr.SHINING_LADDER_Amount,data.num)
        if self.curSelectItemId == data.itemID then--如果选中
            item_info.elemsBinder.num.transform.localPosition = Vector3(0.5, -44.5, 0)
            item_info.elemsBinder.desc.gameObject:SetActive(true)
            item_info.elemsBinder.name.text = "";
        else
            item_info.elemsBinder.num.transform.localPosition = Vector3(0.5, -88.2, 0)
            item_info.elemsBinder.desc.gameObject:SetActive(false)
            item_info.elemsBinder.name.text = item_cfg.name;
        end
        item_info.elemsBinder.lock1:SetActive(item_cfg.is_lock==1)
        item_info.elemsBinder.lock2:SetActive(item_cfg.is_lock==1)
    end
    item_info.elemsBinder.icon:SetNativeSize()
end

function M:OnInitGoodItem(item_info)
    local elemsBinder = item_info.elemsBinder
    local itemList = SimpleListView.new(elemsBinder.itemList, elemsBinder.giftItem, self.OnInitSubGoodItem, self.OnUpdateSubGoodItem, self)
    elemsBinder.listView = itemList
    csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.itemList)
end

function M:OnUpdateGoodItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data
    item_info.data_idx = data_idx
    elemsBinder.title.text = string.format(i18NStr.DAZZLING_DREAMS_RadiancePoints_Value,data)
    local datas = self.resplendentLadderModel:GetItems(self.curSelectTab,data,self.curShowRoleID)
    elemsBinder.listView:UpdateListData(datas);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnHeartPoint()
    UIHelper.ShowView(UIViewDef.ResplendentLadderFansLevelRewardList)
end

function M:OnHeartButton()
    if self.uiElemsBinder.fillAlert.activeSelf then
        self.uiElemsBinder.fillAlert:SetActive(false)
    else
        self.uiElemsBinder.fillAlert:SetActive(true)
        self.FeedAlertBinder.roleName.text = i18NStr["role_name_" .. self.curShowRoleID];
        self.FeedAlertBinder.value.text = self.resplendentLadderModel.rolesRankDatas.xinjingCount > 0 and 1 or 0;
        self.FeedAlertBinder.nowValue.text = i18NStr.SHINING_LADDER_HEARTS_1..self.resplendentLadderModel.rolesRankDatas.xinjingCount;
        ---@type ActivityModel
        self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
        if self.activityModel:IsVip() then
            self.FeedAlertBinder.explain.text = string.format(i18NStr.DAZZLING_DREAMS_Heart_Radiance,1,10);
        else
            self.FeedAlertBinder.explain.text = string.format(i18NStr.DAZZLING_DREAMS_Heart_Radiance,1,5);
        end
    end
end

function M:OnClickClose()
    if self.isClosing == true then
        return;
    end
    if self.playBigEffect then
        return
    end

    self.isClosing = true;
    -- self.uiElemsBinder.animator:Play("ShiningLadderGiveGiftsPanel_close",0,0)
    -- self:DelayClose(GameParam.NormalPopDelayTime)
    self:Close()
end

function M:ShowRoleData(roleId, is_red)
    self.uiElemsBinder.red:SetActive(is_red)
    self.uiElemsBinder.blue:SetActive(not is_red)

    if is_red then
        self.uiElemsBinder.redIcon_1.sprite = UIHelper.LoadHeadSimple(roleId,0,0,self.uiResLoaderCmptCache)
    else
        self.uiElemsBinder.blueIcon_1.sprite = UIHelper.LoadHeadSimple(roleId,0,0,self.uiResLoaderCmptCache)
    end
    self.uiElemsBinder.roleNameText.text = i18NStr["role_name_"..roleId]
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.playBigEffect then
        return
    end
    self.effectTimer=nil
    self.isClosing = false;
    self.onItemPress=false
    self.resplendentLadderModel:ClearDatas();
    UpdateBeat:Remove(self.OnUpdate, self)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.FeedAlertBinder)
end

--界面销毁
function M:OnDestroy()

end

return M;