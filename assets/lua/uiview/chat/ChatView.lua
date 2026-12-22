--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/13 15:23:26
    Comment: 聊天界面
]]
local TimerTable       = require "Common/TimerTable"
local UIListView       = require "UIView/Common/UIListView"
local TabList          = require "UIView/Common/TabList"
local csharp           = csharp
local isMobilePlatform = csharp.Application.isMobilePlatform
local Input            = csharp.Input
local TouchPhase       = TouchPhase
local UIViewBase       = require "Modules/UIView/UIViewBase"
local Util             = csharp.Util
local M                = class(UIViewBase)
local preChatTime      = 0;


function M:ctor()

end

function M:OnInit(viewGo)

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --
    local uiElemsBinder = self.uiElemsBinder
    self.tabList = TabList.new(uiElemsBinder.tabs, self.OnTabChange, self)
    local chatListViews = {}
    local uiListView = UIListView.new(self.uiElemsBinder.chatListViews[1], self.OnInitImgItem, self.OnUpdateImgItems, self)
    chatListViews[1] = uiListView
    uiListView = UIListView.new(self.uiElemsBinder.chatListViews[2], self.OnInitTxtItem, self.OnUpdateTxtItems, self)
    chatListViews[2] = uiListView
    uiListView = UIListView.new(self.uiElemsBinder.chatListViews[3], self.OnInitImgItem, self.OnUpdateImgItems, self)
    chatListViews[3] = uiListView
    self.uiElemsBinder.chatListViews[2].gameObject:SetActive(false)
    self.uiElemsBinder.chatListViews[3].gameObject:SetActive(false)
    self.chatListViews = chatListViews
    self.normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.grayMaterial = uiElemsBinder.grayMaterial.material
    self.normalMaterial = nil
    self.cur_cd_time = self.normalModel:GetSendTimeCD()
    self.customer_emoji_list = {}
    self.own_expand_emoticon = false
end

function M:OnShow()
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    local roleId,skinId,model = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetCurPlayerInfo(self.playerModel:GetUserID())
    if roleId and roleId > 0 then
        self.use_skin_id = skinId
        self.use_model = model
        self.role_id = roleId
    else
        self.use_skin_id = self.playerModel:GetUseSkinID()
        self.use_model = self.playerModel:GetUseModel()
        self.role_id = self.playerModel:GetCurRoleID()
    end
    self.use_skin_id = CommonHelper.TrySetSubWaySkinId(self.playerModel:GetUserID(),self.use_skin_id)
    self.chat_txt_cfg_item = Configuration.chat_txt_config[self.role_id]
    local emojo_datas = Configuration.GetRoleEmojo(self.role_id)
    self.emojo_datas = emojo_datas


    local player_data = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetPlayerData(self.playerModel:GetUserID())

    if player_data then
       --自定义的表情包资源
       self.customer_emoji_list = {}
       local list = player_data.user.expand_emoticon_ids
       self.own_expand_emoticon = player_data.user.own_expand_emoticon
       for k,id in pairs(list or {}) do
           local item_cfg = Configuration.item_config[id]
           if item_cfg then
               local _id = tonumber(item_cfg.poster_folder)
               local emojo_datas = Configuration.GetRoleEmojo(_id)
               for _,v in pairs(emojo_datas or {}) do
                   if v.name == item_cfg.anim_name then  
                       local copy_data = TableUtil.CloneTable(v)
                       copy_data.id = id
                       table.insert(self.customer_emoji_list,copy_data)
                       break
                   end
               end 
           end
       end
       
    end

    Event.Brocast(InternalEvt.open_chat_panel)
    self.timerTable = TimerTable.new()


    local refreshCount = 0;
    self.requestingCount = 0;

    --刷新信息
    local catch_role_data = self.playerModel:GetRoleListData()
    if catch_role_data == nil then
        self.playerModel:getRoleInfo(self.role_id)
        self.requestingCount = self.requestingCount + 1;
    else

        --刷新表情列表
        for _, role_data in ipairs(catch_role_data) do
            if role_data.roleID == self.role_id then
                self.role_data = role_data
                break
            end   
        end
        refreshCount = refreshCount + 1;
    end

    local catch_skin_data = self.playerModel:GetRoleSkinListData()
    if catch_skin_data == nil or catch_skin_data[self.role_id] == nil then
        self.playerModel:getSkinInfo(self.role_id)
        self.requestingCount = self.requestingCount + 1;
    else
        self.skin_info_list = catch_skin_data[self.role_id]
        refreshCount = refreshCount + 1;
    end

    if refreshCount >= 2 then
        self:SortEmojiList()
        self.chatListViews[1]:UpdateListData(self.emojo_datas)
    end

    -- self.normalModel:SetChatEmojiFlag(true)
    if self:IsCD() then
        self:ShowCDView(true);
    end

    local cache_select_tab = self.normalModel:GetCacheChatIdx()
    self.tabList:SelectTab(cache_select_tab)
    self:OnTabChange(nil,{idx = cache_select_tab},nil)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    --GameModules.RemoveUIUpdate(self, self.OnUpdate)
    self.role_data = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
    Event.Brocast(InternalEvt.close_chat_panel)
end

--界面销毁
function M:OnDestroy()
end

function M:OnTabChange(go, tab_info, pre_select_idx)
    local uiElemsBinder = self.uiElemsBinder
    local chatListViews = self.uiElemsBinder.chatListViews
    if pre_select_idx ~= nil then
        chatListViews[pre_select_idx].gameObject:SetActive(false)
    end
    chatListViews[tab_info.idx].gameObject:SetActive(true)
    if self:IsCD() or self.chatListViews[tab_info.idx].list_data == nil or #self.chatListViews[tab_info.idx].list_data <= 0 then
        if tab_info.idx == 1 then
            self.chatListViews[tab_info.idx]:UpdateListData(self.emojo_datas)
        elseif tab_info.idx == 2 then
            self.chatListViews[tab_info.idx]:UpdateListData(self.chat_txt_cfg_item)
        elseif tab_info.idx == 3 then
            --加载资源
            self.chatListViews[tab_info.idx]:UpdateListData(self.customer_emoji_list)
        end
    end

    --
    if tab_info.idx == 3 then
        if self.own_expand_emoticon then
            --拥有但是没装备
            if #self.customer_emoji_list <= 0 then
                uiElemsBinder.customerTipTxt2.gameObject:SetActive(true)
                uiElemsBinder.customerTipTxt.gameObject:SetActive(false)
            else
                uiElemsBinder.customerTipTxt.gameObject:SetActive(false)
                uiElemsBinder.customerTipTxt2.gameObject:SetActive(false)
            end
        else
            uiElemsBinder.customerTipTxt.gameObject:SetActive(true)
            uiElemsBinder.customerTipTxt2.gameObject:SetActive(false)
        end
    else
        uiElemsBinder.customerTipTxt.gameObject:SetActive(false)
        uiElemsBinder.customerTipTxt2.gameObject:SetActive(false)
    end
    self.normalModel:SetCacheChatIdx(tab_info.idx)
end

function M:OnInitImgItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.itemGo = itemGo
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.imgBg.gameObject, self.OnClickImg, item_info)
    return item_info
end

function M:OnUpdateImgItems(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data
    
    UIHelper.LoadEmoticonIcon(self.uiResLoaderCmptCache,elemsBinder.image,data.atlas_name, data.name, data.show_idx,data.isSpine)
    local finish_awake = false
    if self.role_data ~= nil then
        finish_awake = self.role_data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken
    end
    local is_lock = data.anim_info.is_awake and not finish_awake
    elemsBinder.unlock_root:SetActive(is_lock)
    local unlock_tips_res = "personal_icon_tips"
    if data.anim_info.skin_id ~= nil then
        local is_get = false
        if self.skin_info_list ~= nil then
            for _, skin_data in ipairs(self.skin_info_list) do
                if skin_data.skinID == data.anim_info.skin_id then
                    is_get = skin_data.ownemoticon
                    break
                end
            end
        end
        elemsBinder.unlock_root:SetActive(not is_get)
        --elemsBinder.unlock_tips:SetActive(false)
        unlock_tips_res = "personal_icon_tips2"
        if not is_get then
            elemsBinder.unlock_tips:SetActive(true)
            elemsBinder.unlock_dec.text = CommonHelper.GetEmojiUnlockTips(data.anim_info.skin_id)
        end
    else
        --elemsBinder.unlock_tips:SetActive(true)
        if is_lock then
            elemsBinder.unlock_tips:SetActive(true)
            elemsBinder.unlock_dec.text = i18NStr.CHARACTER_PROFILE_INTRODUCTION_EMOTES_AWAKE
        end
    end
    -- local sprite = LocalizationUtil.GetLanSprite(unlock_tips_res, EnumDefine.AtlasName.PersonalInfo, self.uiResLoaderCmptCache)
    -- elemsBinder.unlock_tips_img.sprite = sprite
    if self:IsCD() then
        elemsBinder.image.material = self.grayMaterial
    else
        elemsBinder.image.material = self.normalMaterial
    end
end

function M:OnInitTxtItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.itemGo = itemGo
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickTxt, item_info)

    return item_info
end

function M:OnUpdateTxtItems(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data
    local txt_key = CommonHelper.GetSoundContentName(data.role_id,self.use_skin_id,self.use_model,data.sound)
    elemsBinder.txt.text = i18NStr[txt_key]
    if self:IsCD() then
       elemsBinder.txt.material = self.grayMaterial
       elemsBinder.bgImg.material = self.grayMaterial
       elemsBinder.spaceLine.material = self.grayMaterial  
    else
        elemsBinder.txt.material = self.normalMaterial
        elemsBinder.bgImg.material = self.normalMaterial
        elemsBinder.spaceLine.material = self.normalMaterial    
    end
end

function M:OnClickImg(go, item_info)
    if self:IsCD() then
        self:ShowCDView();
        return;
    end
    local finish_awake = false
    if self.role_data ~= nil then
        finish_awake = self.role_data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken
    end
    local is_lock = item_info.data.anim_info.is_awake and not finish_awake
    if is_lock then
        return
    end
    if item_info.data.anim_info.skin_id ~= nil then
        local is_get = false
        if self.skin_info_list ~= nil then
            for _, skin_data in ipairs(self.skin_info_list) do
                if skin_data.skinID == item_info.data.anim_info.skin_id then
                    is_get = skin_data.ownemoticon
                    break
                end
            end
        end
        if not is_get then
            return
        end
    end

    --打点
    local params = {
        role_id = self.role_id,
        emoji_idx = item_info.data.anim_info.idx, --表情idx
        locked_all = self:CheckIsLockAllEmj()  --是否解锁所有
    }

    CommonHelper.GameLogEvent(EnumDefine.LogEventID.SendEmojiEVD, params)
    local idx = item_info.data.anim_info.idx
    if item_info.data.id ~= nil then
        GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqSendSymbol(EnumDefine.ChatType.CustomerEmoji, item_info.data.id)
    else
        GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqSendSymbol(EnumDefine.ChatType.Img, idx)
    end


    preChatTime = os.time()
    self.chatListViews[1]:UpdateListData(self.emojo_datas)
    self.chatListViews[3]:UpdateListData(self.customer_emoji_list)
    self:OnClickClose()
    local eventStr = UIHelper.CreateEventKey("emoji_"..idx.."_use");
    CommonHelper.GameFlowLog(eventStr)

    -- 显示
    local cur_time = os.time()  
    local count = self:GetSendCount(cur_time - 60) --计算前60s发了多少个
  
    if count >= 4 then
        self.cur_cd_time = 10
    else
        self.cur_cd_time = 5
    end

    self.normalModel:SetSendTimeCD(self.cur_cd_time)
    self.normalModel:PushSendTimes(cur_time)
end

function M:CheckIsLockAllEmj()
    --判断是否解锁该角色所有表情
    local emji_datas = Configuration.GetRoleEmojo(self.role_id)
    for _,data in pairs(emji_datas or {}) do
       
        local finish_awake = false
        if self.role_data ~= nil then
            finish_awake = self.role_data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken
        end
        local is_lock = data.anim_info.is_awake and not finish_awake
        if is_lock then
            return false
        end
        if data.anim_info.skin_id ~= nil then
            local is_get = false
            if self.skin_info_list ~= nil then
                for _, skin_data in ipairs(self.skin_info_list) do
                    if skin_data.skinID == data.anim_info.skin_id then
                        is_get = skin_data.ownemoticon
                        break
                    end
                end
            end
            if not is_get then
                return false
            end
        end
    end
    return true
end


function M:OnClickTxt(go, item_info)
    --Event.Brocast(InternalEvt.chat_show_txt, item_info.data)
    if self:IsCD() then
        self:ShowCDView();
        return;
    end
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqSendSymbol(EnumDefine.ChatType.Txt, item_info.data_idx)
    preChatTime = os.time()
    self.chatListViews[2]:UpdateListData(self.chat_txt_cfg_item)
    self:OnClickClose()
    local eventStr = UIHelper.CreateEventKey("shortcuts_"..item_info.data_idx.."_use");
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnClickClose()
    self.uiElemsBinder.chatPanelAnim:Play("ChatPanel_Close")
    self:DelayClose(0.15)
end


function M:IsCD( ... )
    if os.time() - preChatTime >= self.cur_cd_time then--不在CD中
        return false;
    else
        return true;
    end
end

function M:ShowCDView( isShowView )
    local remainTime = self.cur_cd_time - (os.time() - preChatTime);

    if remainTime > 0 then
        
        self.timerTable:Clear();
        self.timerTable:Append(function()
            self.chatListViews[1]:UpdateListData(self.emojo_datas)
            self.chatListViews[2]:UpdateListData(self.chat_txt_cfg_item)
            self.chatListViews[3]:UpdateListData(self.customer_emoji_list)
        end, remainTime+0.1, 1)
        if isShowView ~= true then
            self.uiElemsBinder.cdView:SetActive(true);
            self.timerTable:Append(function()
                self:CloseCDView()
            end, 1, 1)
        end
    end
end

function M:CloseCDView( ... )
    self.uiElemsBinder.cdView:SetActive(false);
end

local function IsTouchDown()
    if isMobilePlatform then
        if Input.touchCount > 0 then
            return true
        else
            return false
        end
    else
        --在电脑上
        --return Input.GetMouseButton(0)
        return Input.GetMouseButtonDown(0)
    end

end

function M:OnUpdate()
    if not Util.IsPointerOverUIObject() and IsTouchDown() then
        self:OnClickClose()
    end
end

function M:OnGlobalPointDown(is_click_ui)
    if not is_click_ui then
        self:OnClickClose()
    end
end

function M:OnGlobalPointUp()
    self:OnClickClose()
end

function M:SortEmojiList()
    if self.skin_info_list ~= nil and self.role_data ~= nil then
        Configuration.SortEmojiList(self.emojo_datas, self.skin_info_list, self.role_data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken)
    end
end

function M:OnGetRoleInfo(data, req_data)
    if req_data.roleID == self.role_id then
        for _, role_data in ipairs(data.roleList) do
            if role_data.roleID == self.role_id then
                self.role_data = role_data
                break
            end   
        end
        self.requestingCount = self.requestingCount - 1
        if self.requestingCount <= 0 then
            self:SortEmojiList()
            self.chatListViews[1]:UpdateListData(self.emojo_datas)
        end
    end
end

function M:OnGetSkinInfo(data, req_data)
    if req_data.roleID == self.role_id then
        self.skin_info_list = data
        self.requestingCount = self.requestingCount - 1
        if self.requestingCount <= 0 then
            self:SortEmojiList()
            self.chatListViews[1]:UpdateListData(self.emojo_datas)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if self.IsShow and self.chatListViews[2] then
       self.chatListViews[2]:UpdateListData(self.chat_txt_cfg_item)
    end
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    uiElemsBinder.customerTipTxt.text = i18NStr.Sp_Emotes_Error_2
    uiElemsBinder.customerTipTxt2.text = i18NStr.Sp_Emotes_Error_1
end

--往前推60s发送了多少个
function M:GetSendCount(time)

    local count = 0
    local cache_send_times = self.normalModel:GetCacheSendTime()
    if #cache_send_times > 0 then
        for i = #cache_send_times ,1,-1 do
            local cal_time = cache_send_times[i]
            if cal_time > time then
                count = count + 1
            end
            if count >= 5 then
                break
            end
        end
    end 
    return count
end


return M
