--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/13 15:26:36
    Comment: 抽卡結果界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local ten_draw_result_key = "ten_draw_result_key"

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.select_pool = EnumDefine.CardPoolType.CommonGril
    --self.result_list_view = SimpleListView.new(uiElemsBinder.resultList, uiElemsBinder.resultItem, nil, self.OnInitResultItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    local draw_data, draw_req_data = self.shopModel:GetUserDrawResult()
    self.draw_req_data = draw_req_data
    self.select_pool = draw_req_data.pool
    self.poolData = self.shopModel:GetAimPool(self.select_pool)
    self.gotRoles = {}
    self:UpdateDrawInfo()
    self:UpdateResult()
    --刷新下抽卡消耗信息
    self.shopModel:getDraw()
    self.shopModel:SetAchCanPop(true)
    if self.select_pool == EnumDefine.CardPoolType.NewbePool then
        self.uiElemsBinder.drawAgain:SetActive(false)
    end
    --成就这里才弹如果有的话
    achievementModel:TryPopAchNotice()
    self:CheckGHPoolRoleChange()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.drawAgain, self.OnClickDrawAgain)

    --local shopModel =  GameModules.ModelMgr:GetModel(EModelType.Shop)
    --local is_skip = shopModel:GetSkipCardEffect()
    --if is_skip then
    --    Event.AddSelfListener(self,NetEvt.userDraw,self.OnUserDraw)
    --end
    Event.AddSelfListener(self, NetEvt.getDraw, self.OnGetDraw)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.UpdateDrawInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_show_review = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirmBtn()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.Draw, self.is_show_review)
end

function M:OnClickDrawAgain()
    local draw_info = self.shopModel:GetDrawInfo()
    if self.draw_req_data.type == EnumDefine.DrawType.oneDraw then
        --证明抽卡券足够
        if draw_info.oneDrawItemID == EnumDefine.VirtualItemID.Ticket then
            local has_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(draw_info.oneDrawItemID)
            if draw_info.oneDrawNum > has_item_num and (draw_info.drawTicket <= 0 ) then
                CommonHelper.ShowConfirm(i18NStr.DRAW_CONFIRM_BUY_TICKET, function()
                    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
                end)
                return
            end
        end
        
        self.shopModel:userDraw(EnumDefine.DrawType.oneDraw,self.select_pool)
    else
        local has_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(draw_info.tenDrawItemID)
        local needTicket = 10
        if draw_info.tenDrawNum > has_item_num and (draw_info.drawTicket < needTicket) then
            local needTicketNum = needTicket - draw_info.drawTicket
            local needDrawNum = needTicketNum * 200
            if has_item_num >= needDrawNum then
                local select_pool_type = self.select_pool
                local item_info ={
                    needTicketNum = needTicketNum,
                    needDrawNum = needDrawNum,
                    isExtra = true
                }
                UIHelper.ShowView(UIViewDef.DrawConfirm,item_info,function ()
                    self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,select_pool_type)
                end)
            else
                CommonHelper.ShowConfirm(i18NStr.DRAW_CONFIRM_BUY_TICKET, function()
                    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
                end)
            end
            return
        end
        self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,self.select_pool)
    end
end

function M:OnClickResultItem(go, data, idx)
    local pos = go.transform.position
    if idx ~= 0 and idx <= 5 then
        pos.y = 0.4
    end
    if  data.type ~= EnumDefine.DrawItemType.role then
        CommonHelper.ShowNewItemTips(data.ItemID,pos,nil,nil,EnumDefine.UserClickFromType.Draw)
    end
end

function M:OnInitResultItem(elemsBinder, data, itemGo, idx)
    local notProp = data.type ~= EnumDefine.DrawItemType.prop
    if notProp then
        elemsBinder.lightImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawResult", "draw_result_item_light_"..data.type)
        local stateNameArr = {'ResultItem_GoldenVFX', 'ResultItem_NoVFX', 'ResultItem_ PurpleVFX'}
        FunctionUtil.SetKeepAnimatorStateOnDisable(elemsBinder.itemAnim,true)
        elemsBinder.itemAnim:Play(stateNameArr[data.type], 0, 0)
        --elemsBinder.flashImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawResult", "draw_result_item_flash_"..data.type)
        --elemsBinder.flashImg:SetNativeSize()
    else
        elemsBinder.lightImg.gameObject:SetActive(false)
    end
    elemsBinder.newFlagObj:SetActive(notProp and not data.exist)
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawResult", "draw_result_item_bg_" .. data.type)
    if data.type == EnumDefine.DrawItemType.role then
        elemsBinder.propObj:SetActive(false)
        elemsBinder.roleImg.gameObject:SetActive(true)
        --elemsBinder.itemAnim:Play("ResultItem_GoldenVFX")
        UIHelper.LoadRoleImg(data.ItemID, 0,0, self.uiResLoaderCmptCache, elemsBinder.roleImg, EnumDefine.ShowRolePanel.DrawResult)
        if data.exist or self.gotRoles[data.ItemID] then
            table.insert(self.switchAnimList, elemsBinder.characteSwitch)
        end
        if self.draw_req_data.pool == EnumDefine.CardPoolType.optionPool then--检测自选卡池是否已经抽到目标
            self.shopModel:CheckOptionPoolResult(self.poolData,data);
        --[[elseif self.draw_req_data.pool == EnumDefine.CardPoolType.FourFivethDoubleUP then
            self.shopModel:CheckDualUpPoolResult(self.poolData,data);]]
        end
    else
        elemsBinder.propObj:SetActive(true)
        elemsBinder.roleImg.gameObject:SetActive(false)
        local item_cfg = Configuration.item_config[data.ItemID]
        if item_cfg ~= nil then
            local cur_language =  LocalizationUtil.GetLanguage()
            if cur_language == LanguageType.ChineseTraditional or cur_language == LanguageType.ChineseSimplified then
                elemsBinder.name.fontSize = 28
            else
                elemsBinder.name.fontSize = 26
            end
            --elemsBinder.name.text = item_cfg.name
            elemsBinder.name.text = FormatUtil.LimitTextWithWidth(elemsBinder.name, item_cfg.name)
            --头像框处理
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                elemsBinder.icon.gameObject:SetActive(false)
                if elemsBinder.avatarFrame ~= nil then
                    elemsBinder.avatarFrame:SetActive(true)
                    local frame_id = data.ItemID
                    CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
                end
            elseif item_cfg.type == EnumDefine.ItemType.PersonalHead then
                elemsBinder.icon.gameObject:SetActive(true)
                if elemsBinder.avatarFrame ~= nil then
                    elemsBinder.avatarFrame:SetActive(false)
                end
                elemsBinder.icon.sprite = UIHelper.LoadCustomHead(data.ItemID,nil,nil,nil,self.uiResLoaderCmptCache)
            else
                elemsBinder.icon.gameObject:SetActive(true)
                if elemsBinder.avatarFrame ~= nil then
                    elemsBinder.avatarFrame:SetActive(false)
                end
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end
            elemsBinder.propBgObj:SetActive(true)
            if item_cfg.type == EnumDefine.ItemType.Tablecloth then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
            elseif item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect or item_cfg.type == EnumDefine.ItemType.MingpaiEff then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
            else
                elemsBinder.propBgObj:SetActive(false)
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.95, 0.95, 1)
            end
            elemsBinder.icon:SetNativeSize()
            UITools.RemoveSelfClickHandle(self,elemsBinder.propObj)
            UITools.AddSelfClickHandle(self, elemsBinder.propObj, self.OnClickResultItem, data, idx)
        else
            logError("item_cfg is nil %s", data.ItemID)
        end
        if (data.exist or self.gotRoles[data.ItemID]) and data.type == EnumDefine.DrawItemType.equip then
            table.insert(self.switchAnimList, elemsBinder.propSwitch)
        end
    end
    self.gotRoles[data.ItemID] = true
end

function M:PlaySwitchEffect()
    for _, animator in ipairs(self.switchAnimList) do
        animator:Play("Switch", 0, 0)
        FunctionUtil.SetKeepAnimatorStateOnDisable(animator,true)
    end
end

function M:UpdateResult()
    local uiElemBinder = self.uiElemsBinder
    local draw_data, draw_req_data = self.shopModel:GetUserDrawResult()
    local isTenDraw = self.draw_req_data.type == EnumDefine.DrawType.tenDraw
    self.switchAnimList = {}
    if isTenDraw then        
        uiElemBinder.resultList:SetActive(true)
        uiElemBinder.oneDrawRoot:SetActive(false)
        for _, data in ipairs(draw_data) do
            self:OnInitResultItem(CommonHelper.GetUIElemBinder(uiElemBinder.result_list[_]), data, uiElemBinder.result_list[_], _)
        end
        uiElemBinder.animator:Play('DrawResultPanel_Ten', 0, 0)
    else
        uiElemBinder.resultList:SetActive(false)
        uiElemBinder.oneDrawRoot:SetActive(true)
        self:OnInitResultItem(CommonHelper.GetUIElemBinder(uiElemBinder.resultItem), draw_data[1], uiElemBinder.resultItem, 0)
        uiElemBinder.animator:Play('DrawResultPanel_Single', 0, 0)
    end
    SoundManager.Play( isTenDraw and 'draw_result_10' or 'draw_result_1', SoundType.UIBg)
    self.timerTable:Append(self.PlaySwitchEffect, isTenDraw and 3 or 2, 1, self)
    --self.result_list_view:UpdateListData(draw_data)
    --記錄所有10抽信息
    local ten_draw_result_data = {}
    if self.draw_req_data.type == EnumDefine.DrawType.tenDraw then
        local ten_draw_result_str = csharp.PlayerPrefs.GetString(ten_draw_result_key, nil)
        if ten_draw_result_str ~= nil and ten_draw_result_str ~= "" then
            ten_draw_result_data = Json.decode(ten_draw_result_str)
        end
        local result = 0
        for _, data in ipairs(draw_data) do
            if data.type == EnumDefine.DrawItemType.role then
                result = 1
                break
            end
        end
        table.insert(ten_draw_result_data, result)

        csharp.PlayerPrefs.SetString(ten_draw_result_key, Json.encode(ten_draw_result_data))
    end

    --2025.01 去除单抽、3个十连以内抽到角色时，播放完抽卡结果回到其他页面时弹出
    --[[
    if not self.is_show_review then
        if self.draw_req_data.type == EnumDefine.DrawType.tenDraw then
            --檢測最近幾次的抽獎
            local len = #ten_draw_result_data
            if ten_draw_result_data[len] == 1 then
                if len <= 3 then
                    self.is_show_review = true
                else
                    if ten_draw_result_data[len - 3] == 1 or ten_draw_result_data[len - 2] == 1 or ten_draw_result_data[len - 1] == 1 then
                        --倒數第4次是中了，則代表3個十連中了角色
                        self.is_show_review = true
                    end
                end
            end
        else
            if draw_data[1].type == EnumDefine.DrawItemType.role then
                --單抽獲得角色
                self.is_show_review = true
            end
        end
    end
    --]]

    --2025.01 单UP卡池，玩家10抽内（含第10抽）抽到未持有的UP雀士后，播放完雀士动画、回到卡池界面弹出
    if not self.is_show_review then

        --先判断是否为单卡池
       local aim_pool=  self.shopModel:GetAimPool(self.draw_req_data.pool)
        if aim_pool ==nil then
            return
        end
        local singleUpRoleId=nil
        for k,v in ipairs(aim_pool.ups or {}) do
            if v.type == 1 then
                if singleUpRoleId ~= nil then
                    --已经赋值了  证明不是单卡池
                    log("引导弹窗打印：不是单Up卡池")
                    return
                end
                singleUpRoleId=v.itemId
            end
        end

        --判断是否为10抽以内
        local drawCount=1
        if self.draw_req_data.type == EnumDefine.DrawType.tenDraw then
            drawCount=10
        end
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local key = playerModel:GetUserID()..PrefsKey.review_draw_one_up_role_count..self.draw_req_data.pool;
        local hasDrawCount=csharp.CryptoPrefs.GetInt(key, 0)

        local curDrawCount=hasDrawCount + drawCount
        --logError("抽卡次数："..tostring(curDrawCount))
        csharp.CryptoPrefs.SetInt(key, curDrawCount)
        if curDrawCount >10 then
            return
        end
        --判断是否抽中角色  并且和单Up角色一致
        for k,v in pairs(draw_data) do
            if v.type == EnumDefine.DrawItemType.role then
                log("引导弹窗打印：抽到的角色id："..v.ItemID)
                if v.ItemID == singleUpRoleId then
                    self.is_show_review = true
                end
            end
        end

    end
end

function M:UpdateDrawInfo()
    local draw_req_data = self.draw_req_data
    local draw_info = self.shopModel:GetDrawInfo()
    local num = 1
    if draw_req_data.type == EnumDefine.DrawType.oneDraw then
        self.uiElemsBinder.costNum.text = draw_info.oneDrawNum
        self.uiElemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(draw_info.oneDrawItemID, self.uiResLoaderCmptCache)
    else
        num = 10
        self.uiElemsBinder.costNum.text = draw_info.tenDrawNum
        self.uiElemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(draw_info.tenDrawItemID, self.uiResLoaderCmptCache)
    end
    self.uiElemsBinder.numTxt.text = '+'.. FormatUtil.FormatAmout7(num)
    self.uiElemsBinder.numSizeFitter:SetLayoutHorizontal()
end

function M:OnGetDraw()
    self:UpdateDrawInfo()
end

function M:OnUserDraw()
    local draw_data, draw_req_data = self.shopModel:GetUserDrawResult()
    self.draw_req_data = draw_req_data
    local is_get_role = false
    for _, d_data in ipairs(draw_data or {}) do
        if d_data.type == EnumDefine.DrawItemType.role then
            is_get_role = true
            break
        end
    end

    --同步一下角色数据
    if is_get_role then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)      
        playerModel:getRoleInfo(0)
    end

    self:UpdateDrawInfo()
    self:UpdateResult()
    --刷新下抽卡消耗信息
    self.shopModel:getDraw()
end

--检测GH卡池的特殊逻辑
function M:CheckGHPoolRoleChange()
    if self.shopModel.curGhPoolDrawData and self.shopModel.curGhPoolDrawData.roleId and self.shopModel.curGhPoolDrawData.changeRoleId and self.shopModel.curGhPoolDrawData.poolId then
        UIHelper.ShowView(UIViewDef.GHPoolPop,self.shopModel.curGhPoolDrawData.poolId,self.shopModel.curGhPoolDrawData.roleId,self.shopModel.curGhPoolDrawData.changeRoleId)
    end
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.drawAgainBtnTxt.text = i18NStr.DRAW_RESULT_AGAIN_BTN
    uiElemsBinder.confirmBtnTxt.text = i18NStr.COMMON_NAME_OK
end

return M
