--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/4/28 14:47:37
    Comment     : 独珍服饰店
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel        = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.clothDrawModel       = GameModules.ModelMgr:GetModel(EModelType.ClothDrawModel)
    self.item_eles            = {}
    self.activity_data        = nil
    self.cloth_info_data      = nil
    self.topcurrencyView      = nil
    self.timerTable           = nil
    self.count_down_timer     = nil
    self.play_award_cor       = nil
    self.grey_material        = uiElemsBinder.greyMat.material
    self.cur_time             = 0
    self.is_activity_end      = false
    self.can_ctrl             = false
    self.skeletonGraphic      = uiElemsBinder.skeleton
    --初始化
    for _,go in ipairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.item_eles,ele)
    end
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, uiElemsBinder.currencyNode)
end

function M:OnShow(activity_data)
    if activity_data == nil then
        --self:Close()
        return
    end
    self.activity_data = activity_data
    self.cur_time = activity_data.currentTime
    self.timerTable = TimerTable.new()
    --刷新缓存的数据
    local info_data = self.clothDrawModel:GetClothInfoData(EnumDefine.ActivityType.ArxDraw)
    if info_data then
        self:RefreshInfo(info_data)
    end
    self.topcurrencyView:Show()
    self.clothDrawModel:clothDrawActivityInfo(self.activity_data.activityId)
    self:StartCountDown()
    self:PlayActBGM()
    CommonHelper.GameFlowLog("activity_URlottery01_display")
    self.curRoleState = 1
    self:ChangeCurRoleState()
    --[[self.timerTable:Append(function()
        self.curRoleState = self.curRoleState == 1 and 2 or 1
        self:ChangeCurRoleState()
    end,5,-1)]]
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.drawBtn, self.OnClickDraw)
    UITools.AddSelfClickHandle(self, uiElemsBinder.probabilityBtn, self.OnClickProbability)
    UITools.AddSelfClickHandle(self, uiElemsBinder.previewBtn, self.OnClickPreview)
    UITools.AddSelfClickHandle(self, uiElemsBinder.checkBtn, self.OnClickSkinCheckBtn)
    --Net_Event--
    Event.AddSelfListener(self, InternalEvt.clothDrawActivityInfo, self.OnClothDrawActivityInfo)
    Event.AddSelfListener(self, InternalEvt.clothDrawUserDraw, self.OnClothDrawUserDraw)
    --添加点击物品事件
    for idx,ele in pairs(self.item_eles or {}) do
        local icon = ele.icon
        if icon then
            UITools.AddSelfClickHandle(self, icon.gameObject, self.OnClickGoods,idx)
        end
    end
end

function M:ChangeCurRoleState()
    local skinList = {"fuzhuang/fuzhunag2","Normal"}
    local skins = FunctionUtil.GetSpineSkins(self.skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    self.skeletonGraphic.Skeleton:SetSkin(mult_skin)
    self.skeletonGraphic.Skeleton:SetToSetupPose()
    --[[
    if self.curRoleState == 1 then
        local skinList = {"fuzhuang/fuzhuang1","Normal"}
        local skins = FunctionUtil.GetSpineSkins(self.skeletonGraphic.SkeletonData,skinList)
        local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
        self.skeletonGraphic.Skeleton:SetSkin(mult_skin)
        self.skeletonGraphic.Skeleton:SetToSetupPose()
    elseif self.curRoleState == 2 then
        local skinList = {"fuzhuang/fuzhunag2","Normal"}
        local skins = FunctionUtil.GetSpineSkins(self.skeletonGraphic.SkeletonData,skinList)
        local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
        self.skeletonGraphic.Skeleton:SetSkin(mult_skin)
        self.skeletonGraphic.Skeleton:SetToSetupPose()
    end]]
end

function M:PlayActBGM()
    local bg_name = "bgm_cloth_draw"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("clothdraw", bg_name, SoundType.back, true)
    end  
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
    self:StopOutDirCardCor()
end

function M:OnClickClose()
    --self:Close()
    UIHelper.HideView(UIViewDef.ActivityURDrawMain)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityArxUrDrawTip)
end

function M:OnClickDraw()
    if not self.can_ctrl then
        return
    end
    local data = self.cloth_info_data
    if data == nil then
        return
    end
    --全部抽完了
    local is_draw_all = self:GetIsDrawAll()
    if is_draw_all then
        CommonHelper.ShowTips(i18NStr.activity_urstyling5_tips_008)
        return
    end

    local times = data.drawTimes + 1
    CommonHelper.GameFlowLog("activity_URlottery01_extract_display",times)
    --免费？
    if data.canFreeDraw then
        self.clothDrawModel:clothDrawUserDraw(self.activity_data.activityId)
        return
    end
    local drawPayItem = data.drawPayItem
    local currencyId = drawPayItem.itemId
    local has_num = self.bagpackModel:GetItemNum(currencyId)
    if has_num < drawPayItem.count then
        CommonHelper.JumpBuyItem(currencyId,function ()
            if currencyId == EnumDefine.ItemID.FangCoupon or currencyId == EnumDefine.ItemID.OwlCoin or currencyId == EnumDefine.ItemID.OutfitTokens then
                UIHelper.HideView(UIViewDef.ActivityURDrawMain)
            end
        end)
        return
    end
    self.clothDrawModel:clothDrawUserDraw(self.activity_data.activityId)
end

function M:OnClickProbability()
    if not self.can_ctrl then
        return
    end
    if self.cloth_info_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityArxUrDrawProbability,self.cloth_info_data)
end

function M:OnClickPreview()
    local skin_id = 1003406
    local role_id = 10034
    local model = 0
    CommonHelper.GameFlowLog("activity_URlottery01_preview_display")
    CommonHelper.ShowSkillPreview(role_id,skin_id,model)
end

function M:OnClickSkinCheckBtn()
    UIHelper.ShowView(UIViewDef.ShowRole, 10034, 1003406)
end

function M:OnClickGoods(go,idx)
    local data = self.cloth_info_data
    if data == nil then
        return
    end
    local pool_data = data.drawPool 
    if pool_data == nil then
        return
    end
    local item_data = pool_data[idx]
    if item_data == nil then
        return
    end
    local award = item_data.awards[1]
    if award == nil then
        return
    end
    if award.category == EnumDefine.Category.Skin then
        return
    end
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemId, num = 1, award}, go.transform.position)
end

function M:GetStartSpr(lv)
    local spr_name = ""
    if lv == 1 then
        spr_name = "qizhen_pop_icon_yellow"
    end
    if lv == 2 then
        spr_name = "qizhen_pop_icon_purple"
    end

    if lv == 3 then
        spr_name = "qizhen_pop_icon_blue"
    end
    local sp = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityClothDraw",spr_name)
    return sp
end

function M:RefreshInfo(temp_data)
    local data = temp_data or self.cloth_info_data
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local drawPool = data.drawPool
    local has_free = data.canFreeDraw
    local cost_num = data.drawPayItem.count
    for idx,item in pairs(drawPool or {}) do
        local ele = self.item_eles[idx]
        local award = item.awards[1]
        if award.category == EnumDefine.Category.Item then
            local item_cfg = Configuration.item_config[award.itemId]
            if item_cfg then
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.icon:SetNativeSize()
                ele.numTxt.text = string.format("%s",award.count)
            end
            ele.tag.gameObject:SetActive(true)
            ele.tag.sprite = self:GetStartSpr(item.rarity)
            ele.select:SetActive(false)
        else
            ele.tag.gameObject:SetActive(true)
            ele.skinLevel.text = i18NStr.activity_urstyling_tips_003
            ele.tag.sprite = self:GetStartSpr(item.rarity)
            uiElemsBinder.tipTxt.text = string.format(i18NStr.activity_urstyling5_tips_002,item.minDrawTimes)
        end
        --是否可以抽取
        if item.canDraw then
            ele.get:SetActive(false)
            ele.vFX_splineRays:SetActive(true)
            ele.spark_loopFX:SetActive(true)
        else
            ele.get:SetActive(true)
            ele.vFX_splineRays:SetActive(false)
            ele.spark_loopFX:SetActive(false)
        end
    end

    uiElemsBinder.drawNum.text = cost_num
  
    uiElemsBinder.notFree:SetActive(not has_free)
    uiElemsBinder.free:SetActive(has_free)
    local is_draw_all = self:GetIsDrawAll()
    if is_draw_all then
        --置灰抽取按钮
        uiElemsBinder.iconCost.material = self.grey_material
        uiElemsBinder.drawIcon.material = self.grey_material
        uiElemsBinder.drawBg.material = self.grey_material
        uiElemsBinder.drawTxt1.material = self.grey_material

        if uiElemsBinder.maskEff then
            uiElemsBinder.maskEff:SetActive(false)
        end
    else
        uiElemsBinder.iconCost.material = nil
        uiElemsBinder.drawIcon.material = nil
        uiElemsBinder.drawBg.material = nil
        uiElemsBinder.drawTxt1.material = nil
        if uiElemsBinder.maskEff then
            uiElemsBinder.maskEff:SetActive(true)
        end
    end
    if uiElemsBinder.drawNode then
        uiElemsBinder.drawNode:SetActive(true)
    end
end

function M:GetIsDrawAll()
    local data = self.cloth_info_data
    if data == nil then
        return true
    end
    local is_draw_all = true
    local drawPool = data.drawPool
    for idx,item in pairs(drawPool or {}) do
        if item.drawTimes <= 0 then
            is_draw_all = false
            break
        end
    end
    return is_draw_all
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activity_data
        if aim_act then
            self:StopCountDownTimer()
            local pass_time = Time.realtimeSinceStartup - aim_act.recv_time
            self.cur_time = aim_act.currentTime + pass_time
            self.count_down_timer = self.timerTable:Append(function()
                self.cur_time = self.cur_time + 1
                if self.cur_time >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountDownTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:ShowActEndNotice()
    UIHelper.HideView(UIViewDef.ActivityArxUrDrawTip)
    UIHelper.HideView(UIViewDef.ActivityArxUrDrawProbability)
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    UIHelper.HideView(UIViewDef.ActivityURDrawMain)
end

function M:OnClothDrawActivityInfo(data,req_data)
    local activityType = CommonHelper.ActivityIdToActivityType(req_data.activityId)
    if activityType ~= EnumDefine.ActivityType.ArxDraw then
        return
    end
    self.cloth_info_data = data
    self.can_ctrl = true
    self:RefreshInfo()
end

function M:StopOutDirCardCor()
    if self.play_award_cor then
        coroutine.stop(self.play_award_cor)
        self.play_award_cor = nil
    end
end

function M:OnClothDrawUserDraw(data,req_data)
    local activityType = CommonHelper.ActivityIdToActivityType(req_data.activityId)
    if activityType ~= EnumDefine.ActivityType.ArxDraw then
        return
    end
    --进行抽奖表现
    self.can_ctrl = false
    self:StopOutDirCardCor()
    self.play_award_cor = coroutine.start(self.PlayAwardCor,self, data.drawItemId,data.awards)
end

function M:PlayAwardCor(get_id,get_awards)

    local data = self.cloth_info_data
    if data == nil then
        return
    end

    local pool_data = data.drawPool
    local cur_round = data.drawTimes + 1

    --暂停流光效果
    for idx,ele in ipairs(self.item_eles or {}) do
        ele.vFX_splineRays:SetActive(false)
    end

    ---表演
    for idx,ele in ipairs(self.item_eles or {}) do
        local item = pool_data[idx]
        if cur_round >= item.minDrawTimes and item.drawTimes <= 0 then
            ele.select:SetActive(true)
            coroutine.wait(0.15)
            ele.select:SetActive(false)
        end
    end

    --抽取结果
    local get_select_go = nil
    local get_ele = nil
    for idx,ele in ipairs(self.item_eles or {}) do
        local item = pool_data[idx]
        if item.drawItemId == get_id then
            ele.select:SetActive(true)
            get_select_go = ele.select
            get_ele = ele
            break
        else
            if cur_round >= item.minDrawTimes and item.drawTimes <= 0 then
                ele.select:SetActive(true)
                coroutine.wait(0.15)
                ele.select:SetActive(false)
            end
        end
    end

    if get_ele then
        get_ele.rewardFX:SetActive(true)
    end
    coroutine.wait(0.5)
    if get_ele then
        get_ele.rewardFX:SetActive(false)
    end

    --展示奖励
    local show_rewards = {}
    local get_skin = false
    for _,v in pairs(get_awards or {}) do
        local item = {itemId = v.itemId,num = v.count,category = v.category}
        table.insert(show_rewards,item)
        if v.category == EnumDefine.Category.Skin then
            get_skin = true
        end
    end
    
    CommonHelper.ShowReward(show_rewards)
    if get_select_go then
        get_select_go:SetActive(false)
    end
    if get_skin then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        playerModel:getSkinInfo(10034)

        --判断是否保底
        local is_last = true
        local drawPool = data.drawPool
        for idx,item in pairs(drawPool or {}) do
            if item.canDraw  then
                --可以抽  并且不是皮肤
                for k,v in pairs(item.awards) do
                    if v.category ~=EnumDefine.Category.Skin then
                        is_last=false
                        break
                    end
                end
            end
            if not is_last then
                CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.URDraw)
                break
            end
        end
    end
    self.clothDrawModel:clothDrawActivityInfo(self.activity_data.activityId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.preivewTxt.text = i18NStr.activity_urstyling5_btn_002
    uiElemsBinder.probabilityTxt.text = i18NStr.activity_urstyling5_btn_001
    uiElemsBinder.actTime.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_urstyling5_time_001)
end

return M
