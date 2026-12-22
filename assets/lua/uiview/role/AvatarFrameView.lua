--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/5 17:16:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

local params = {
    [30201] = 3,
    [30202] = 4,
    [30203] = 5,
    [30204] = 6,
    [30205] = 7
}
local clickInfo = nil

local tab_clolors = {
    Color.New(62/255,66/255,150/255,1),
    Color.New(1,1,1, 1),
}

local cache_vec3 = Vector3.New(1.52, 1.52, 1.52)
local tab_idx_tab_type = {
    [1] = EnumDefine.AvatarTabType.All,
    [2] = EnumDefine.AvatarTabType.Draw,
    [3] = EnumDefine.AvatarTabType.Shop,
    [4] = EnumDefine.AvatarTabType.Nurturancered,
    [5] = EnumDefine.AvatarTabType.Activity,
    [6] = EnumDefine.AvatarTabType.Official,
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
    self.frame_tabs = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    self.frame_list = SimpleListView.new(uiElemsBinder.frameContent, uiElemsBinder.frameItem, self.OnInitFrameItem, self.OnUpdateFrameItem, self)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.is_frist = true
end

function M:OnShow(tab_type)
    if tab_type == nil then
        tab_type = EnumDefine.AvatarTabType.All
    end

    self.select_tab_idx = get_tab_idx_by_tab_type(tab_type)

    self.frame_datas = self.bagpackModel:GetAvatarFrameDatas() or {}
    self.frame_list:UpdateListData(self.frame_datas)
    self:RefreshFrameInfo()
    self.bagpackModel:userProfileFrame()
    if #self.frame_datas > 0 then
        self:OnTabChange(self.select_tab_idx)
        self:RefreshTabs()
    end

    local is_view_ald = self.playerModel:GetIsViewAvatarState()
    if is_view_ald == false then
        self.playerModel:SetViewAvatarStateDone()
        Event.Brocast(InternalEvt.viewAvatarFrame,true)
    end

    clickInfo = nil
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okbtn,self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.jumpBtn,self.OnClickJump)
    Event.AddSelfListener(self, NetEvt.userProfileFrame, self.OnUserAvatarFrame)
    Event.AddSelfListener(self, NetEvt.equipAvatarFrame,self.OnequipAvatarFrame)
    Event.AddSelfListener(self, NetEvt.userDraw, self.OnUserDraw)
    Event.AddSelfListener(self, NetEvt.receiveWelfareAward, self.OnReceiveWelfareAward)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnNurturanceHeadRedUpdate)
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

function M:OnClickOkBtn()

    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return 
    end
    if select_item.expiredAt == nil or select_item.expiredAt <= 0 or CommonHelper.GetRemainTime(select_item.expiredAt)>0 then
        self.playerModel:equipAvatarFrame(select_item.itemID )
    else
        local config = Configuration.item_config[select_item.itemID]
        CommonHelper.ShowTips(config.name..i18NStr.VIP_EXPIRED);
    end
end

function M:OnClickJump()
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return 
    end
    local config = Configuration.item_config[select_item.itemID]
    if config then
        local getway = config.getways[1]
        if getway == 5 then
            local aim_lv = params[select_item.itemID]
            ItemHelper.ItemGetWayJump(getway,select_item.itemID,aim_lv)
        elseif getway == 22 then
            ItemHelper.ItemGetWayJump(getway,select_item.itemID,1)
        else
            ItemHelper.ItemGetWayJump(getway,select_item.itemID,config.getwayParam)
        end
    end
end

function M:OnTabChange(idx, pre_select_idx)
    self.select_tab_idx = idx 
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_tab_idx])
    self.frame_datas = datas
    self.select_item_idx = self:GetCurUseFrameIdx()
    self.frame_list:UpdateListData(self.frame_datas)

    if  #self.frame_datas > 12 then
        self.frame_list:ScrollTo(self.select_item_idx)
    end
     
    if #self.frame_datas > 0 then
        self.uiElemsBinder.empty_node:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(true)
    end
    self:RefreshFrameInfo()
end

function M:OnInitFrameItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickFrameItem, item_info)
    -- UITools.AddSelfDoubleClickHandle(self, elemsBinder.clickGo, self.OnDoubleClickFrameItem, item_info)
end


function M:OnUpdateFrameItem(item_info, data, data_idx)
    local elemsBinder  = item_info.elemsBinder
    local isHeadFrameHaveRed = self:IsHeadFrameHaveRed(data.itemID)
    elemsBinder.reddot:SetActive(isHeadFrameHaveRed)
    elemsBinder.normal:SetActive(false)

    if self.select_item_idx == item_info.data_idx  then
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.select:SetActive(false)
    end

    --是否拥有
    local is_has = data.num > 0 
    local is_use = data.isEquip   --是否使用
    local is_day = false  --is Limit Day
    
    if is_has then
        elemsBinder.lockMask:SetActive(false)
    else
        elemsBinder.lockMask:SetActive(true)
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
    local frame_id = data.itemID
    CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatar.transform)
end

function M:OnClickFrameItem(go,item_info)
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    elemsBinder.reddot:SetActive(false)
    self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.HeadFarme,item_info.data.itemID)
    local cur_time = os.time()
    if clickInfo ~= nil and clickInfo.itemID == item_info.data.itemID and cur_time - clickInfo.time <= 0 then
        --判定为是双击事件
        self:OnDoubleClickFrameItem(go,item_info)
        clickInfo = nil
        return 
    else
        clickInfo = {}
        clickInfo.itemID = item_info.data.itemID
        clickInfo.time = cur_time
    end
    self.select_item_idx = item_info.data_idx
    self.frame_list:ReloadDatas()
    self:RefreshFrameInfo()
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnDoubleClickFrameItem(go,item_info)
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return 
    end
    -- 是否拥有
    local isOwn = select_item.num > 0 
    local isUse = select_item.isEquip 
    if isOwn then
        if isUse == false then
            self.playerModel:equipAvatarFrame(select_item.itemID)
        end
    else
        CommonHelper.ShowTips(i18NStr.AVATAR_FRAME_NOT_YET)
    end
end

function M:RefreshFrameInfo()

    local uiElemsBinder = self.uiElemsBinder
    local skin_id = self.playerModel:GetHallSkinID()
    local role_id = self.playerModel:GetHallRoleID()
    local model = self.playerModel:GetHallModel()
    uiElemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        -- CommonHelper.SetAvatarFrame(0,uiElemsBinder.frameRtf,nil,cache_vec3)
        uiElemsBinder.not_empty:SetActive(false)
        return
    end
    uiElemsBinder.not_empty:SetActive(true)
    local is_has = select_item.num > 0 
    local frame_id = select_item.itemID
    local is_equip = select_item.isEquip
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.frameRtf)

    local frame_config = Configuration.item_config[frame_id]

    local frame_name =  i18NStr["item_name_"..frame_id]

    if frame_name and frame_name ~= "" then
        local key_str = "アイコンフレーム・"
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            key_str = "頭像框・"
        elseif LocalizationUtil.GetLanguage() == LanguageType.English then
            key_str = "Avatar Frame"
        elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
            key_str = "아이콘 프레임・"
        end
    
        local res_name = string.gsub(frame_name,key_str,"")
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            res_name = string.gsub(res_name,"-","",1)
        end
        uiElemsBinder.frameName.text = res_name
    else
        uiElemsBinder.frameName.text = ""
    end
      
    uiElemsBinder.frameDesc.text = i18NStr["item_des_"..frame_id]

    if frame_config.getways[1] then
        uiElemsBinder.frameGetWay.text = i18NStr["item_get_ways_".. frame_config.getways[1]]
    else
        uiElemsBinder.frameGetWay.text = ""
    end
   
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
        local get_ways = frame_config.getways
        local can_jump = ItemHelper.CheckItemGetWay(get_ways,frame_id)
        uiElemsBinder.jumpBtn:SetActive(can_jump)
    end
    local serverTime = CommonHelper.GetCurrSrvTime();
    if select_item.expiredAt ~= nil and select_item.expiredAt > 0 and serverTime < select_item.expiredAt then
        local d,h,m = DateUtil.TimeToDMS(select_item.expiredAt);
        local time = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
        uiElemsBinder.frameDesc.text = i18NStr["item_des_"..frame_id].." "..time;
    else
        uiElemsBinder.frameDesc.text = i18NStr["item_des_"..frame_id];
    end
end

function M:GetCurSelectItem()

    if self.frame_datas == nil or self.select_item_idx == nil then
        return nil
    end
    return self.frame_datas[self.select_item_idx]
end

function M:OnUserAvatarFrame(data,req_data)
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_tab_idx])
    self.frame_datas =  datas 

    if self.is_frist == true then
        self.select_item_idx = self:GetCurUseFrameIdx()
    end

    if self.frame_datas then
        self.frame_list:UpdateListData(self.frame_datas)
        if self.is_frist and #self.frame_datas > 12 then
            self.frame_list:ScrollTo(self.select_item_idx)
            self.is_frist = false
        end
    end

    if #self.frame_datas > 0 then
        self.uiElemsBinder.empty_node:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(true)
    end
    self:RefreshFrameInfo()
    self:RefreshTabs()
end

function M:OnequipAvatarFrame(data,req_data)
    CommonHelper.ShowTips(i18NStr.BAG_EQUIP_SUCCESS)
    self.bagpackModel:userProfileFrame()
end

function M:OnBuyProduct(data,req_data)
    self.bagpackModel:userProfileFrame()
end

function M:OnNurturanceHeadRedUpdate()
    local farmeTypeRedMap = {}
    local redMap = self.playerModel:GetRedMapByType(EnumDefine.NurturanceRedStatus.HeadFarme)
    for farmeId,isShowRed in pairs(redMap) do
        if isShowRed then
            local farmeType = self.bagpackModel:GetAvatarFrameType(farmeId)
            farmeTypeRedMap[farmeType] = true
        end
    end
    local isShowAllRed = false
    for farmeType=1,#self.uiElemsBinder.tab_reds do
        if farmeTypeRedMap[farmeType] then
            self.uiElemsBinder.tab_reds[farmeType]:SetActive(true)
            isShowAllRed = true
        else
            self.uiElemsBinder.tab_reds[farmeType]:SetActive(false)
        end
    end
    self.uiElemsBinder.tab_reds[1]:SetActive(isShowAllRed)
end

function M:IsHeadFrameHaveRed(headFrameID)
    return self.playerModel:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.HeadFarme,headFrameID)
end

function M:GetListByLabel(tab_type)
    local datas = self.bagpackModel:GetAvatarFrameDatas()
    local list = {}
    if tab_type == EnumDefine.AvatarTabType.All then
        list =  datas
    else
        for k,v in ipairs(datas or {}) do
            if v.label == tab_type then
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
    return list
end


function M:OnUserDraw(data,req_data)
    self.bagpackModel:userProfileFrame()
end

function M:OnReceiveWelfareAward(data,req_data)
    self.bagpackModel:userProfileFrame()
end

function M:RefreshTabs()

    local tab_status = { }
    for idx, tab_type in ipairs(tab_idx_tab_type) do
        tab_status[idx] = false
    end
    local datas = self.bagpackModel:GetAvatarFrameDatas()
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
    local user_base_data = self.playerModel:GetMyUserBaseData()
    for idx,v in ipairs(self.frame_datas or {}) do
        if v and v.itemID == user_base_data.profileFrameID then
            return idx
        end
    end
    return 1
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder 
    --local names = {i18NStr.AVATAR_TAB_0,i18NStr.AVATAR_TAB_1,i18NStr.AVATAR_TAB_2,i18NStr.AVATAR_TAB_3,i18NStr.AVATAR_TAB_4}
    local names = {}
    for idx = 1, 6 do
        local tab_type = tab_idx_tab_type[idx]  --EnumDefine.AvatarTabType.All
        if tab_type == 5 then
            names[idx] = i18NStr.TABNAME_BOND
        else
            names[idx] = i18NStr["AVATAR_TAB_" .. tab_type]
        end
    end
    self.frame_tabs:UpdateName(names)
    uiElemsBinder.okTxt.text = i18NStr.AVATAR_FRAME_EQUIP
    uiElemsBinder.jumTxt.text = i18NStr.AVATAR_FRAME_GO_TO
    uiElemsBinder.aldTxt.text = i18NStr.AVATAR_FRAME_EQUIP_ALD
    uiElemsBinder.empty_txt.text = i18NStr.MATCH_WORKING.."!"
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end



return M
