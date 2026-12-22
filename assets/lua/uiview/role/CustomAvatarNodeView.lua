--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/5 17:16:33
    Comment:
]]
local DropDownListComp = require "UIView/Common/DropDownListComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local space = 0.015
local clickInfo = nil

local tab_idx_tab_type = {
    [1] = EnumDefine.HeadType.All,
    [2] = EnumDefine.HeadType.Cute,
}

local tab_idx_tab_name = {
    [1] = i18NStr.avatar_tab_1,
    [2] = i18NStr.avatar_tab_2,
}

local function get_tab_idx_by_tab_type(tab_type)
    for idx, t in ipairs(tab_idx_tab_type) do
        if t == tab_type then
            return idx
        end
    end
    logError("get_tab_idx_by_tab_type not exist tab_type %s", tab_type)
    return 1
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.select_item_idx = 1
    self.frame_list = SimpleListView.new(uiElemsBinder.frameContent, uiElemsBinder.frameItem, self.OnInitFrameItem, self.OnUpdateFrameItem, self)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.is_frist = true
    self.classFlyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.classFlyNode)
    self.classfly_nav = DropDownListComp.new(self.classFlyBinder.navItem, 1, nil, self.OnClassFlySelect, self)
    self.onlyShowHave = csharp.CryptoPrefs.GetInt(InternalEvt.customHeadNodeOnlyShow, 0) == 1 and true or false
    self.onlyShowHaveToggle =  UIToggleComp.new(uiElemsBinder.showOwnToggle, self.onlyShowHave, nil, function(is_select,idx)
        self.onlyShowHave = is_select
        csharp.CryptoPrefs.SetInt(InternalEvt.customHeadNodeOnlyShow,is_select and 1 or 0)
        self:OnClassFlySelect(self.select_nav_idx)
    end,self)
    self.customAvatar_datas =  nil
end

function M:OnShow(tab_type)
    if tab_type == nil then
        tab_type = EnumDefine.AvatarTabType.All
    end
    self.timerTable = TimerTable.new()
    self.select_nav_idx = get_tab_idx_by_tab_type(tab_type)
    self.playerModel:getHeadList()
    self:UpdateNavNames()
    --[[self:ActiveAnimator(#self.frame_datas)
    self.frame_list:UpdateListData(self.frame_datas)]]
   --[[ self.customAvatar_datas = self.playerModel:GetCurCustomFaremList() or {}
    self:RefreshFrameInfo()
    self:ActiveAnimator(#self.customAvatar_datas)]]

    --[[if #self.frame_datas > 0 then
        self:OnClassFlySelect(self.select_nav_idx)
    end]]

   --[[ local is_view_ald = self.playerModel:GetIsViewAvatarState()
    if is_view_ald == false then
        self.playerModel:SetViewAvatarStateDone()
        Event.Brocast(InternalEvt.viewAvatarFrame,true)
    end]]
    self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.ATSystem,8)
    clickInfo = nil
end

function M:OnRefresh()
    self.customAvatar_datas = self.playerModel:GetCurCustomFaremList() or {}
    self:RefreshFrameInfo()
    self:ActiveAnimator(#self.customAvatar_datas)

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okbtn,self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.jumpBtn,self.OnClickJump)
    --UITools.AddSelfClickHandle(self,uiElemsBinder.viewBtn,self.OnClickViewBtn)

    Event.AddSelfListener(self, NetEvt.getHeadList, self.OnGetHeadList)
    Event.AddSelfListener(self, NetEvt.updateHead,self.OnUpdateHead)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)

    Event.AddSelfListener(self, InternalEvt.clearNurturanceRedUpdate, self.OnClearNurturanceRedUpdate)
    --Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnNurturanceHeadRedUpdate) InternalEvt.clearNurturanceRedUpdate
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.select_nav_idx = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()

    self:Close()
end

function M:ActiveAnimator(num)
    self.isShowAnimator = true
    self.timerTable:Clear()
    self.timerTable:Append(function()
        self.isShowAnimator = false
    end,space * 20,1)
end

function M:OnClearNurturanceRedUpdate()
    self:OnClassFlySelect(self.select_nav_idx)
end

function M:OnClickOkBtn()
    ---@type CustomHeadListData
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return
    end
    if select_item.expiredAt == nil or select_item.expiredAt <= 0 or CommonHelper.GetRemainTime(select_item.expiredAt)>0 then
        self.playerModel:updateHead(select_item.headID )
    else
        --local config = Configuration.item_config[select_item.itemID]
        CommonHelper.ShowTips(i18NStr.VIP_EXPIRED)
    end
end

function M:OnClickJump()
    ---@type CustomHeadListData
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return
    end
    local item_config = Configuration.item_config[select_item.headID]
    local userHeadId = select_item.headID or 0
    local testMap = {[1000120] = 37101,[1000220] = 37102,[1001410] = 37001}
    local item_config = Configuration.item_config[userHeadId]
    if item_config == nil then
        userHeadId = testMap[userHeadId]
        item_config = Configuration.item_config[userHeadId]
    end
    if item_config then
        local getway = item_config.getways[1]
        ItemHelper.ItemGetWayJump(getway,userHeadId,item_config.getwayParam)
    end
end

--[[function M:OnClickViewBtn()
    local data = self.frame_list:GetItemInfoByIdx(self.select_item_idx)
    CommonHelper.ShowEquiPreview(data.data.itemID)
end]]

function M:OnInitFrameItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickFrameItem, item_info)
    -- UITools.AddSelfDoubleClickHandle(self, elemsBinder.clickGo, self.OnDoubleClickFrameItem, item_info)
end

---@param data CustomHeadListData
function M:OnUpdateFrameItem(item_info, data, data_idx)
    local elemsBinder  = item_info.elemsBinder
    --[[local isHeadFrameHaveRed = self:IsCustomHeadHaveRusted(data.headID)
    elemsBinder.reddot:SetActive(isHeadFrameHaveRed)]]

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.DesignHead,data.headID})
    self:RegisterRed(redPath,elemsBinder.reddot)

    elemsBinder.normal:SetActive(false)

    if self.select_item_idx == item_info.data_idx then
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.select:SetActive(false)
    end

    local is_has = data.headState ~= EnumDefine.HeadState.lock
    local headId = data.headID
    local is_use = data.headState == EnumDefine.HeadState.using --是否使用
    --是否拥有
    local is_day = false  --is Limit Day

    if is_has then
        elemsBinder.lockMask:SetActive(false)
        elemsBinder.lockIcon:SetActive(false)
    else
        elemsBinder.lockMask:SetActive(true)
        elemsBinder.lockIcon:SetActive(true)
    end

    if is_use then
        elemsBinder.use:SetActive(true)
    else
        elemsBinder.use:SetActive(false)
    end

    if is_day then
        elemsBinder.day:SetActive(true)
    else
        elemsBinder.day:SetActive(false)
    end

    local userHeadId = data.headID
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(userHeadId,data.roleID,data.skinID,data.model, self.uiResLoaderCmptCache)

    --[[local frame_id = data.itemID
    CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatar.transform)]]
    if self.isShowAnimator then
        item_info.itemGo:SetActive(false)
        self.timerTable:Append(function()
            item_info.itemGo:SetActive(true)
            elemsBinder.animator:Play("TitleItem")
        end,space,1)
    else
        item_info.itemGo:SetActive(true)
    end
end

function M:OnClickFrameItem(go,item_info)
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    elemsBinder.reddot:SetActive(false)
    --self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.CustonHead,item_info.data.headID)
    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.DesignHead,item_info.data.headID})
    self.redTreeModel:TryClearRedByName(redPath)

    local cur_time = os.time()
    if clickInfo ~= nil and clickInfo.headID == item_info.data.headID and cur_time - clickInfo.time <= 0 then
        --判定为是双击事件
        self:OnDoubleClickFrameItem(go,item_info)
        clickInfo = nil
        return
    else
        clickInfo = {}
        clickInfo.headID = item_info.data.headID
        clickInfo.time = cur_time
    end
    self.select_item_idx = item_info.data_idx
    self.isShowAnimator = false
    self.frame_list:ReloadDatas()
    self:RefreshFrameInfo()
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnDoubleClickFrameItem(go,item_info)
    ---@type CustomHeadListData
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return
    end
    -- 是否拥有
    local isOwn = select_item.headState ~= EnumDefine.HeadState.lock
    local isUse = select_item.headState == EnumDefine.HeadState.using
    if isOwn then
        if isUse == false then
            self.playerModel:updateHead(select_item.headID)
        end
    else
        CommonHelper.ShowTips(i18NStr.AVATAR_FRAME_NOT_YET)
    end
end

function M:OnRefresh()
    self:OnClassFlySelect(self.select_nav_idx)
end

function M:RefreshFrameInfo()
    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local frame_id = user_base_data.profileFrameID
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.frameRtf)

    --profileFrameID

    ---@type CustomHeadListData
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        -- CommonHelper.SetAvatarFrame(0,uiElemsBinder.frameRtf,nil,cache_vec3)
        uiElemsBinder.not_empty:SetActive(false)
        return
    end
    uiElemsBinder.not_empty:SetActive(true)
    local is_has = select_item.headState ~= EnumDefine.HeadState.lock
    local headId = select_item.headID
    local is_equip = select_item.headState == EnumDefine.HeadState.using

    local userHeadId = select_item.headID
    local item_config = Configuration.item_config[userHeadId]

    if item_config then
        local head_name = i18NStr["item_name_"..headId] or ""
        if head_name and head_name ~= "" then
            local key_str = "アイコン・"
            if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
                key_str = "頭像框・"
            elseif LocalizationUtil.GetLanguage() == LanguageType.English then
                key_str = "Avatar"
            elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
                key_str = "아이콘・"
            elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified then
                key_str = "头像・"
            end

            local res_name = string.gsub(head_name,key_str,"")
            if LocalizationUtil.GetLanguage() == LanguageType.English then
                res_name = string.gsub(res_name,"-","",1)
            end
            uiElemsBinder.frameName.text = res_name
        else
            uiElemsBinder.frameName.text = ""
        end
        uiElemsBinder.frameDesc.text = i18NStr["item_des_"..userHeadId]
    else
        uiElemsBinder.frameName.text = i18NStr["role_name_"..select_item.roleID]
        uiElemsBinder.frameDesc.text = string.format(i18NStr.avatar_common_dis,i18NStr["role_name_"..select_item.roleID])
    end
    uiElemsBinder.headImg.sprite = UIHelper.LoadCustomHead(select_item.headID,select_item.roleID,select_item.skinID,select_item.model, self.uiResLoaderCmptCache)

    --[[local frame_config = Configuration.item_config[frame_id]
    local frame_name =  i18NStr["item_name_"..frame_id]
    if frame_name and frame_name ~= "" then
        local key_str = "アイコンフレーム・"
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            key_str = "頭像框・"
        elseif LocalizationUtil.GetLanguage() == LanguageType.English then
            key_str = "Avatar Frame"
        elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
            key_str = "아이콘 프레임・"
        elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified then
            key_str = "头像框・"
        end

        local res_name = string.gsub(frame_name,key_str,"")
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            res_name = string.gsub(res_name,"-","",1)
        end
        uiElemsBinder.frameName.text = res_name
    else
        uiElemsBinder.frameName.text = ""
    end
    uiElemsBinder.frameDesc.text = i18NStr["item_des_"..frame_id]..]]

    local getwayStr = ""
    --[[
    if frame_config.getways[1] then
        getwayStr = i18NStr["item_get_ways_".. frame_config.getways[1]]--[[
    end]]
    uiElemsBinder.frameGetWay.text = ""
    if is_equip then
        uiElemsBinder.okbtn:SetActive(false)
        uiElemsBinder.jumpBtn:SetActive(false)
        uiElemsBinder.aldbtn:SetActive(true)
    elseif is_has then
        uiElemsBinder.okbtn:SetActive(true)
        uiElemsBinder.jumpBtn:SetActive(false)
        uiElemsBinder.aldbtn:SetActive(false)
    else
        uiElemsBinder.okbtn:SetActive(false)
        uiElemsBinder.aldbtn:SetActive(false)
        userHeadId = select_item.headID or 0
        if item_config then
            local get_ways = item_config.getways
            local can_jump = ItemHelper.CheckItemGetWay(get_ways,userHeadId)
            uiElemsBinder.jumpBtn:SetActive(can_jump)

            local getwayNum = item_config.getways[1]
            if getwayNum then
                uiElemsBinder.frameGetWay.text = i18NStr["item_get_ways_"..getwayNum]
            else
                uiElemsBinder.frameGetWay.text = i18NStr.avatar_common_get_way_0
            end
        else
            uiElemsBinder.jumpBtn:SetActive(false)
            if select_item.skinID == 0 and select_item.model == 0 then
                if select_item.roleID == 10001 or select_item.roleID == 10002 then
                    uiElemsBinder.frameGetWay.text = i18NStr.avatar_common_get_way_0
                else
                    uiElemsBinder.frameGetWay.text = i18NStr.avatar_common_get_way_1
                end
            else
                uiElemsBinder.frameGetWay.text = i18NStr.avatar_common_get_way_2
            end
        end
    end
    local getwayStr2 = ""
    local serverTime = CommonHelper.GetCurrSrvTime();
    if select_item.expiredAt ~= nil and select_item.expiredAt > 0 and serverTime < select_item.expiredAt then
        local d,h,m = DateUtil.TimeToDMS(select_item.expiredAt);
        local time = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
        getwayStr2 = time
    else

    end
    if "" == getwayStr2 then
        uiElemsBinder.remainTimeText.text = getwayStr
    else
        uiElemsBinder.remainTimeText.text = getwayStr .. "\n" .. getwayStr2
    end
end

---@return CustomHeadListData
function M:GetCurSelectItem()
    if self.customAvatar_datas == nil or self.select_item_idx == nil then
        return nil
    end
    return self.customAvatar_datas[self.select_item_idx]
end

function M:OnGetHeadList(data,req_data)
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_nav_idx])
    self.customAvatar_datas =  datas

    if self.is_frist == true then
        self.select_item_idx = self:GetCurUseFrameIdx()
    end

    if self.customAvatar_datas then
        --self.isShowAnimator = true

        self.frame_list:UpdateListData(self.customAvatar_datas)
        --[[ self.timerTable:Append(function()
             self.isShowAnimator = false
         end,space * #self.frame_datas,1)]]
        if self.is_frist and #self.customAvatar_datas > 12 then
            self.frame_list:ScrollTo(self.select_item_idx)
            self.is_frist = false
        end
    end

    if #self.customAvatar_datas > 0 then
        self.uiElemsBinder.empty_node:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(true)
    end
    self:RefreshFrameInfo()
    --self:RefreshTabs()
end

function M:OnUpdateHead(data,req_data)
    CommonHelper.ShowTips(i18NStr.AVATAR_TIPS_SUCCESS_EQUIP)
    self.playerModel:getHeadList()
end

function M:OnBuyProduct(data,req_data)
    self.playerModel:getHeadList()
end

function M:IsCustomHeadHaveRusted(headFrameID)
    return self.playerModel:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.CustonHead,headFrameID)
end

function M:GetListByLabel(tab_type)
    local datas = self.playerModel:GetCurCustomFaremList()
    local list = {}
    if tab_type == EnumDefine.AvatarTabType.All then
        list =  datas
    else
        for k,v in ipairs(datas or {}) do
            if v.type == tab_type then
                table.insert(list,v)
            end
        end
    end

    if list == nil then
        list = {}
    end
    --使用服务器排序
    -- table.sort(list,function(a,b)
    --     local has_a = a.num > 0
    --     local has_b = b.num > 0

    --     if has_a == true and has_b == true then
    --         return a.itemID < b.itemID
    --     elseif has_a == true and has_b == false then
    --         return true
    --     elseif has_a == false and has_b == true then
    --         return false
    --     elseif has_a == false and has_b == false then
    --         return a.itemID < b.itemID
    --     end
    -- end)
    if self.onlyShowHave then
        local finalData = {}
        for i,v in pairs(list) do
            if v.headState ~= EnumDefine.HeadState.lock then
                table.insert(finalData,v)
            end
        end
        return finalData
    else
        return list
    end
end

function M:RefreshTabs()

    local tab_status = { }
    for idx, tab_type in ipairs(tab_idx_tab_type) do
        tab_status[idx] = false
    end
    local datas = self.playerModel:GetCurCustomFaremList()
    if datas == nil then
        return
    end

    for k,v in pairs(datas) do
        if v then
            tab_status[get_tab_idx_by_tab_type(v.label)] = true
        end
    end

    --刷新tabs
    for k,v in pairs(tab_status) do
        self.uiElemsBinder.tab_list[k].gameObject:SetActive(v)
    end
end

--返回当前使用的头像框idx
function M:GetCurUseFrameIdx()
    local customHeadIndex = 1
    for i,data in pairs(self.customAvatar_datas or {}) do
        if data.headState == EnumDefine.HeadState.using then
            customHeadIndex = i
            break
        end
    end
    return customHeadIndex
end

function M:OnClassFlySelect(idx)
    self.select_nav_idx = idx
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_nav_idx])
    self.customAvatar_datas = datas
    self.select_item_idx = self:GetCurUseFrameIdx()
    self:ActiveAnimator(#self.customAvatar_datas)
    self.frame_list:UpdateListData(self.customAvatar_datas)
    if  #self.customAvatar_datas > 12 then
        self.frame_list:ScrollTo(self.select_item_idx)
    end

    if #self.customAvatar_datas > 0 then
        self.uiElemsBinder.empty_node:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(true)
    end
    self:RefreshFrameInfo()
    self:UpdateNavSelect()
end

function M:UpdateNavSelect()
    for k,v in pairs(self.classFlyBinder.navselects or {}) do
        v:SetActive(k ==self.select_nav_idx)
    end
end

function M:UpdateNavNames()
    self.classfly_nav:UpdateNames(tab_idx_tab_name)
end

function M:RefreshClassFly(need_class,nav_classfly)
    if need_class == nil then
        return
    end
    for k,v in pairs(self.classFlyBinder.navselects or {}) do
        local sp_type = nav_classfly[k]
        if sp_type == 0 or need_class[sp_type] == true then
            v.transform.parent.gameObject:SetActive(true)
        else
            v.transform.parent.gameObject:SetActive(false)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if tab_idx_tab_name then
        local names = {
            [1] = i18NStr.avatar_tab_1,
            [2] = i18NStr.avatar_tab_2,
        }
        tab_idx_tab_name = names
        self.classfly_nav:UpdateNames(names)
    end
    uiElemsBinder.okTxt.text = i18NStr.AVATAR_FRAME_EQUIP
    uiElemsBinder.jumTxt.text = i18NStr.AVATAR_FRAME_GO_TO
    uiElemsBinder.aldTxt.text = i18NStr.AVATAR_FRAME_EQUIP_ALD
    uiElemsBinder.empty_txt.text = i18NStr.MATCH_WORKING.."!"
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end



return M
