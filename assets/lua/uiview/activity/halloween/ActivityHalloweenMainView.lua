--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/10/14 18:21:38
    Comment: 
]]

local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
-- local StockMarket = require "UIView/Activity/MagicRealm/StockMarket"
-- local Programme = require "UIView/Activity/MagicRealm/Programme"

-- local InvestmentCmp = require "UIView/Activity/MagicRealm/InvestmentCmp"
local StockMarketCmp = require "UIView/Activity/MagicRealm/StockMarketCmp"
-- local FortuneCmp = require "UIView/Activity/MagicRealm/FortuneCmp"


local TaskStatus = EnumDefine.TaskStatus
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

local MAX_SEND_NUM = 6

local tab_clolors = {
    Color.New(255/255, 237/255, 125/255, 1),
    Color.New(254/255, 249/255, 254/255, 1),
}

local get_goods_short_name= function(origin_name,split_char)
    if origin_name == nil  then
        return 
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3,#names do
            res = res..split_char..names[i]
        end
      return  FormatUtil.Trim(res) 
    end
    return names[1]
end

--菜单tab 定义
local MenuType = {
    Task = 1,
    Shop = 2,
    SendGift = 3,
}

local BubbleAction = {

    Enter = 1,
    RecReward = 2,
    Click = 3,
    Exchange = 4,
    SendCandy = 5,
}

--角色立绘配置
local RolePosterConfig = {
    [MenuType.Task] = {
        role_id = 10022,
        skin_id = 1002202,
        res_name = "10022_2",
        model = 0,
        pos = {x = -163,y = 44},
        size = {x = 2125 ,y = 1901}
    },
    [MenuType.Shop] = {
        role_id = 10021,
        skin_id = 1002103,
        res_name = "10021_3",
        model = 0,
        pos = {x = -109,y = -215},
        size = {x = 1659 ,y = 1659}
    },
    [MenuType.SendGift] = {
        role_id = 10002,
        skin_id = 1000206,
        res_name = "10002_6",
        model = 0,
        pos = {x = -122,y = -132},
        size = {x = 1311 ,y = 1311}
    },
}


local role2skin = {
    [10022] = 1002202,
    [10021] = 1002103,
    [10002] = 1000206,
    [10007] = 1000703,
    [10009] = 1000902,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.halloweenModel = GameModules.ModelMgr:GetModel(EModelType.HalloweenModel)
    self.prefabLoader = PrefabLoader.new()
    self.act_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.taskEle = CommonHelper.GetUIElemBinder(uiElemsBinder.taskNode)
    self.shopEle = CommonHelper.GetUIElemBinder(uiElemsBinder.shopNode)
    self.giftEle = CommonHelper.GetUIElemBinder(uiElemsBinder.sendGiftNode)
    self.task_list_view = SimpleListView.new(self.taskEle.content, self.taskEle.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.shop_list_view = SimpleListView.new(self.shopEle.content, self.shopEle.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.role_eles = {}
    for idx,go in pairs(self.giftEle.roles or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.role_eles,ele)
    end
    self.activity_data = nil
    self.activity_id = nil
    self.play_content_cor = nil
    self.count_timer = nil
    self.timerTable = nil
    self.cur_menu_idx = nil
    self.roleGo = nil
    self.is_activity_end = false --活动是否结束
    self.refresh_ex_show = false 
    self.re_show_bubble = false
    self.task_req = false
    self.shop_req = false
    self.gift_rep = false
    self.curTime = 0
    self.instance_list = {}
end

function M:OnShow(activity_data,menu_idx)
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.cur_menu_idx = menu_idx or MenuType.Task
    if activity_data then
        local pass_time = Time.realtimeSinceStartup - activity_data.recv_time
        self.curTime = activity_data.currentTime + pass_time
        if self.curTime >= activity_data.endTime then
            --兑换期间
            self.refresh_ex_show = true
        end
        self.activity_id = activity_data.activityId
    else
        self:Close()
        return 
    end

    self:OnHalloweenInfo()
    self:OnTabChange(self.cur_menu_idx)
    self.act_tabs:SetSelect(self.cur_menu_idx)
    self:PlayActMusic()
    if self.halloweenModel:GetFirstEnterAct() then
        self.halloweenModel:SetFirstEnterActDone()
        --播放开场剧情
        UIHelper.ShowView(UIViewDef.ActivityHalloweenStory,0,1)
    end
    self:StartCountDown()

    local uiElemsBinder = self.uiElemsBinder
    local stockMarket = StockMarketCmp.new(uiElemsBinder.drawNode,self)
    -- local node = {
    --     {
    --         start_point = {x = 2,y = 2},
    --         end_point = {x = 3,y = 0}
    --     },
    --     {
    --         start_point = {x = 3,y = 0},
    --         end_point = {x = 4,y = 2},
    --     }
    -- }
    -- stockMarket:Draw(node)

    -- local programmeIns = Programme.new(uiElemsBinder.programmeNode,self)
    -- programmeIns:Init({{1},{2},{3},{4},{5}})
    -- programmeIns:Push({6})
end

function M:RegisterIns(ins)
    table.insert(self.instance_list,ins)
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.buySkinBtn,self.OnClickBuySkin)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.storyBtn,self.OnClickStory)
    UITools.AddSelfClickHandle(self,uiElemsBinder.candyItem,self.OnClickCandyItem)
    UITools.AddSelfClickHandle(self,uiElemsBinder.pumpkinItem,self.OnCkickPumpkinItem)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rolePoster.gameObject,self.OnClickRolePoster)

    for idx,ele in pairs(self.role_eles or {}) do
        UITools.AddSelfClickHandle(self,ele.sendBtn,self.OnClickSend,idx)
        UITools.AddSelfClickHandle(self,ele.notSendBtn,self.OnClickNotSend,idx)
    end

    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCMDActivityTaskFinish)
    Event.AddSelfListener(self, InternalEvt.halloweenInfo, self.OnHalloweenInfo)
    Event.AddSelfListener(self, InternalEvt.halloweenReceiveAward, self.OnHalloweenReceiveAward)
    Event.AddSelfListener(self, InternalEvt.halloweenShopInfo, self.OnHalloweenShopInfo)
    Event.AddSelfListener(self, InternalEvt.halloweenShopBuy, self.OnHalloweenShopBuy)
    Event.AddSelfListener(self, InternalEvt.halloweenSendInfo, self.OnHalloweenSendInfo)
    Event.AddSelfListener(self, InternalEvt.halloweenSendCandy, self.OnHalloweenSendCandy)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    for k,v in pairs(self.instance_list or {}) do
        v:Destroy()
    end

end


--界面销毁
function M:OnDestroy()

    GameHelper.PlayDefaultBGM()
    if self.play_content_cor ~= nil then
        coroutine.stop(self.play_content_cor)
        self.play_content_cor = nil
    end

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self:StopCountTimer()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    --退出请求一次活动列表
    self.activityModel:activityList()
end

function M:StopCountTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:PlayActMusic()
    local bg_name = "bgm_event_halloween"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_halloween, bg_name, SoundType.back, true)
    end     
end


--加载spine 
function M:LoadSpine(skin_id)
    local role_prfab = self.prefabLoader:Load(EResType.Spine, skin_id)
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleRtf.transform)
end

function M:RefreshRolePoster()
    local role_cfg = RolePosterConfig[self.cur_menu_idx]
    if role_cfg == nil then
        return 
    end
    self.cur_show_role = role_cfg.role_id
    local res_name = role_cfg.res_name
    local role_sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, res_name)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.rolePoster.sprite = role_sprite
    uiElemsBinder.rolePosterRtf.sizeDelta = cache_vec3:Set(role_cfg.size.x,role_cfg.size.y,0)
    uiElemsBinder.rolePosterRtf.anchoredPosition = cache_vec3:Set(role_cfg.pos.x,role_cfg.pos.y,0)
end

function M:ShowBubbleContent(b_action,send_role_id)
    if self.play_content_cor ~= nil then
        coroutine.stop(self.play_content_cor)
        self.play_content_cor = nil
    end
    local content = self:GetSayContent(b_action,send_role_id)
    self.uiElemsBinder.bubble:SetActive(true) 
    self.uiElemsBinder.bubbleAnim:Update(0)
    self.play_content_cor = coroutine.start(self.PrintStoryContent,self, content)
end

function M:GetSayContent(b_action,send_role_id)
    local show_content = nil
    local cur_menu_idx = self.cur_menu_idx
    if cur_menu_idx == MenuType.Task then
        if b_action == BubbleAction.Enter then
            local has_reward = false
            local task_list_data = self.halloweenModel:GetTaskListData()
            for _,v in pairs(task_list_data or {}) do
                if v.status == EnumDefine.TaskStatus.Finish then
                    has_reward = true
                    break
                end
            end
            if has_reward then
                show_content = "ACT_SWEET_SAY_01"
            else
                show_content = "ACT_SWEET_SAY_02"
            end
        elseif b_action == BubbleAction.RecReward then
            show_content = "ACT_SWEET_SAY_03"
        else
            local cfgs = {
                "ACT_SWEET_SAY_04",
                "ACT_SWEET_SAY_05",
                "ACT_SWEET_SAY_06",
                "ACT_SWEET_SAY_07",
            }
            LuaUtil.UpdateRandomSeed()
            local rand_idx = math.random(1,#cfgs)
            show_content = cfgs[rand_idx]
        end
    elseif cur_menu_idx == MenuType.Shop then
        if b_action == BubbleAction.Enter then
            local can_exchange = false
            local shop_data = self.halloweenModel:GetShopData()
            if shop_data == nil then
                return 
            end
            local main_page_data = self.halloweenModel:GetMainPageData()
            if main_page_data == nil then
                return 
            end

            for k,v in pairs(shop_data.products or {}) do
                if main_page_data.pumpkinNum >= v.payment.count and v.leftNum > 0 then
                    can_exchange = true
                end
            end

            if can_exchange then
                show_content = "ACT_SWEET_SAY_08"
            else
                show_content = "ACT_SWEET_SAY_11"
            end
        elseif b_action == BubbleAction.Exchange then
            show_content = "ACT_SWEET_SAY_12"
        else
            local cfgs = {
                "ACT_SWEET_SAY_13",
                "ACT_SWEET_SAY_14",
                "ACT_SWEET_SAY_15",
                "ACT_SWEET_SAY_16"
            }
            LuaUtil.UpdateRandomSeed()
            local rand_idx = math.random(1,#cfgs)
            show_content = cfgs[rand_idx]
        end

    elseif cur_menu_idx == MenuType.SendGift then

        if b_action == BubbleAction.Enter then
            local can_send = false
            local main_page_data = self.halloweenModel:GetMainPageData()
            if main_page_data == nil then
                return 
            end
            can_send = main_page_data.candyNum > 0 

            if can_send then
                show_content = "ACT_SWEET_SAY_21"
            else
                show_content = "ACT_SWEET_SAY_22"
            end
        elseif b_action == BubbleAction.SendCandy then
            if send_role_id == 10002 then
                show_content = "ACT_SWEET_SAY_23"
            else
                show_content = "ACT_SWEET_SAY_24"
            end
        else
            local cfgs = {
                "ACT_SWEET_SAY_25",
                "ACT_SWEET_SAY_26",
                "ACT_SWEET_SAY_27",
                "ACT_SWEET_SAY_28"
            }
            LuaUtil.UpdateRandomSeed()
            local rand_idx = math.random(1,#cfgs)
            show_content = cfgs[rand_idx]
        end
    end
    return i18NStr[show_content]
end

--打字机效果
function M:PrintStoryContent(content)
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        self.uiElemsBinder.bubbleContent.text = str
        coroutine.wait(0.01)
    end
    coroutine.wait(7)
    self.uiElemsBinder.bubble:SetActive(false) 
end

function M:OnTabChange(idx, pre_select_idx)

    local uiElemsBinder = self.uiElemsBinder
    --请求数据
    local show_bubble = true  --如果不需要请求数据，立刻显示Enter气泡内容
    if idx == MenuType.Task then
        if not self.task_req  then
            self.halloweenModel:halloweenInfo(self.activity_id)
            self.task_req = true
            show_bubble = false
        end
        SoundManager.PlayWithPathByRole(EResType.Audios_halloween,"enter_10022",SoundType.RoleAct,10022)
        uiElemsBinder.timeRtf.gameObject:SetActive(false)
        uiElemsBinder.timeRtf.gameObject:SetActive(true)
        uiElemsBinder.timeRtf.anchoredPosition = cache_vec3:Set(495,-459,0)
        CommonHelper.GameFlowLog("activity_sweet_tab_quests_click")
    elseif idx == MenuType.Shop then
        if  not self.shop_req  then
            self.halloweenModel:halloweenShopInfo(self.activity_id)
            self.shop_req = true
            show_bubble = false
        else
            local shop_red = self:GetRedPoint(MenuType.Shop)
            if shop_red then
                self.halloweenModel:halloweenShopInfo(self.activity_id,true)
            end
        end
        SoundManager.PlayWithPathByRole(EResType.Audios_halloween,"enter_10021",SoundType.RoleAct,10021)
        uiElemsBinder.shopRedPoint:SetActive(false)
        uiElemsBinder.timeRtf.gameObject:SetActive(false)
        uiElemsBinder.timeRtf.gameObject:SetActive(true)
        uiElemsBinder.timeRtf.anchoredPosition = cache_vec3:Set(495,-441,0)
        CommonHelper.GameFlowLog("activity_sweet_tab_exchange_click")
    elseif idx == MenuType.SendGift then
        self.giftEle.fX_Node:SetActive(false)
        if not self.gift_rep then
            self.gift_rep = true
            self.halloweenModel:halloweenSendInfo(self.activity_id)
        else
            local send_red = self:GetRedPoint(MenuType.SendGift)
            if send_red then 
                self.halloweenModel:halloweenSendInfo(self.activity_id)
            end
        end
        SoundManager.PlayWithPathByRole(EResType.Audios_halloween,"enter_10002",SoundType.RoleAct,10002)
        uiElemsBinder.sendGiftRedPoint:SetActive(false)
        uiElemsBinder.timeRtf.gameObject:SetActive(false)
        uiElemsBinder.timeRtf.gameObject:SetActive(true)
        uiElemsBinder.timeRtf.anchoredPosition = cache_vec3:Set(495,-441,0)
        CommonHelper.GameFlowLog("activity_sweet_tab_give_click")
    end
    self.cur_menu_idx = idx
    uiElemsBinder.taskNode:SetActive(idx == MenuType.Task)
    uiElemsBinder.shopNode:SetActive(idx == MenuType.Shop)
    uiElemsBinder.sendGiftNode:SetActive(idx == MenuType.SendGift)

    if show_bubble then
       self:ShowBubbleContent(BubbleAction.Enter)
    end
    self:RefreshRolePoster()
end

function M:GetRedPoint(menu_type)
    local main_page_data = self.halloweenModel:GetMainPageData()
    if main_page_data == nil then
        return false
    end
    if menu_type == MenuType.Task then
        return main_page_data.dailyTaskRed
    end
    if menu_type == MenuType.Shop then
        return main_page_data.shopRed
    end
    if menu_type == MenuType.SendGift then
        return main_page_data.sendRed
    end
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskReceive, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goodsItem, self.OnClickTaskGoods, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local task_data = data
    local elemsBinder = item_info.elemsBinder
    local task_status = task_data.status
    local format_content = i18NStr["ACTIVITY_ACTION_"..task_data.action]
    if format_content then
        elemsBinder.taskName.text = string.format(format_content,task_data.awardTimes)
    end
    elemsBinder.animator:Update(- data_idx * 0.05)
    elemsBinder.taskProgress.text = string.format("%s/%s",task_data.times,data.awardTimes)
    elemsBinder.receiveBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.mask:SetActive(task_status == TaskStatus.Received)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo and task_data.action ~= 2000)
    elemsBinder.receiveTxt.text = i18NStr.SUMMER_REC_NOW
    elemsBinder.jumpTxt.text = i18NStr.TASK_JUMP_TO
    local awards = task_data.award
    local ele = CommonHelper.GetUIElemBinder(elemsBinder.goodsItem)
    local award = awards[1]
    local itemId = award.itemId
    local item_cfg = Configuration.item_config[itemId]
    ele.numTxt.text = award.count
    if item_cfg then
        ele.icon = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    end
end

function M:SortTask(task_list_data)

    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then
            return a.sortIdx < b.sortIdx
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then           
            return a.sortIdx < b.sortIdx
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.sortIdx < b.sortIdx
        end
    end)
    return task_list_data
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.goodsItem, self.OnClickShopGoods, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)    
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local short_name =  i18NStr["item_name_"..data.product.itemId]
    local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
    short_name = get_goods_short_name(short_name,split_char)
    local less = data.leftNum < 0 and "∞" or data.leftNum
    elemsBinder.less.text = string.format("%s%s",i18NStr.THE_REMAINDER,less)
    elemsBinder.shopName.text = short_name
    elemsBinder.cost.text = data.payment.count
    elemsBinder.out:SetActive(data.leftNum <= 0)
    self:SetItemShow(elemsBinder.goodsItem,data.product)
end

function M:SetItemShow(go,product)
    local ele = CommonHelper.GetUIElemBinder(go)
    local itemId = product.itemId
    local item_cfg = Configuration.item_config[itemId]
    if item_cfg then
        if item_cfg.frame == "common_frame_light" then
            ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityNewHalloweenStory","avatar_frame_basic_small")
        else
            ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        end
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        ele.lockRoot:SetActive(item_cfg.is_lock == 1)
        ele.numTxt.text = product.count
        ele.icon:SetNativeSize()
        ele.icon.gameObject:SetActive(true)
        ele.avatar:SetActive(false)
        local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.AvatarFrame then
            --头像框
            ele.avatar:SetActive(true)
            ele.icon.gameObject:SetActive(false)
            CommonHelper.SetAvatarFrame(itemId,ele.avatar.transform)
        else
            ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickBuySkin()
    if self.cur_show_role == 10022 then
        CommonHelper.GameFlowLog("activity_sweet_buy_Mahiru_click")
    elseif self.cur_show_role == 10021 then
        CommonHelper.GameFlowLog("activity_sweet_buy_Kanade_click")
    elseif self.cur_show_role == 10002 then
        CommonHelper.GameFlowLog("activity_sweet_buy_Kanna_click")
    end
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityHalloweenTip)
end

function M:OnClickStory()
    UIHelper.ShowView(UIViewDef.ActivityHalloweenChapter,self.activity_id)
end

function M:OnClickCandyItem(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10048], pos)
end

function M:OnCkickPumpkinItem(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10047], pos)
end

function M:OnClickRolePoster(go)
    if self.cur_show_role  == 10021 then
        --小仓奏
        CommonHelper.GameFlowLog("activity_sweet_Kanade_click")
    elseif self.cur_show_role == 10022 then
        CommonHelper.GameFlowLog("activity_sweet_Mahiru_click")
    elseif self.cur_show_role == 10002 then
        CommonHelper.GameFlowLog("activity_sweet_Kanna_click")
    end
    self:ShowBubbleContent(BubbleAction.Click)
end

function M:OnClickSend(go,idx)

    local send_data = self.halloweenModel:GetSendGiftData()
    if send_data == nil then
        return 
    end
    local data = send_data[idx]
    if data == nil then
        return
    end
    
    local cur_send_times = self.halloweenModel:GetSendTimes(data.roleId)
    if cur_send_times == MAX_SEND_NUM then
        local str = i18NStr.ACT_SWEET_CANDY_TIPS
        CommonHelper.ShowConfirm(str,function ()
            self.halloweenModel:halloweenSendCandy(self.activity_id,data.roleId)
        end)
    else
        self.halloweenModel:halloweenSendCandy(self.activity_id,data.roleId)
    end
end

function M:OnClickNotSend(go,idx)
    CommonHelper.ShowTips(i18NStr.ACT_SWEET_TIPS_10048)
end

function M:RefreshRedPoint()
    local main_page_data = self.halloweenModel:GetMainPageData()
    if main_page_data then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.taskRedPoint:SetActive(main_page_data.dailyTaskRed)
        uiElemsBinder.shopRedPoint:SetActive(main_page_data.shopRed)
        uiElemsBinder.sendGiftRedPoint:SetActive(main_page_data.sendRed)
    end
end

function M:OnClickTaskReceive(go,item_info)
    local data = item_info.data
    if data then
        local id = data.id
        local action = data.action
        CommonHelper.GameFlowLog("activity_sweet_quests_get_click",nil,action)
        self.halloweenModel:halloweenReceiveAward(self.activity_id,id)
    end
end

function M:OnClickTaskGoods(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local id = data.award[1].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnClickTaskJump(go,item_info)
    --已经到兑换时间了
   if self.refresh_ex_show then
      CommonHelper.ShowTips(i18NStr.ACT_HW_TASK_MISS)
      return
   end
   local data = item_info.data
   local action = data.action
   CommonHelper.GameFlowLog("activity_sweet_quests_go_click",nil,action)
   if action == 2052 then
       self:OnTabChange(MenuType.SendGift)
       self.act_tabs:SetSelect(3)
   else
      CommonHelper.ActivityTaskJump(action)
   end
end

function M:OnClickShopItem(go,item_info)
    
    local data = item_info.data
    if data == nil then
        return
    end
    CommonHelper.GameFlowLog("activity_sweet_exchange_item_click",nil,data.product.itemId)
    if data.leftNum <= 0 then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
    else
        UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
            CommonHelper.GameFlowLog("activity_sweet_exchange_buy_click",nil,data.product.itemId)
            self.halloweenModel:halloweenShopBuy(self.activity_id,data.id,num)
        end)
    end
end

function M:OnClickShopGoods(go,item_info)
    local data = item_info.data
    if data == nil then
        return 
    end
    local id = data.product.itemId
    local num = data.product.num
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnCMDActivityTaskFinish()
    self.halloweenModel:halloweenInfo(self.activity_id,true)
end


function M:OnHalloweenInfo(data,req_data)
    local main_page_data = self.halloweenModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.pumpkinNum.text = main_page_data.pumpkinNum
    uiElemsBinder.candyNum.text = main_page_data.candyNum
    local task_list_data = self.halloweenModel:GetTaskListData()
    if task_list_data then
        for idx,v in pairs(task_list_data or {}) do
            v.sortIdx = idx
        end
        self:SortTask(task_list_data)

        self.timerTable:Append(function()
            self.task_list_view:UpdateListData(task_list_data)
        end,0,1)
    end
    self:RefreshRedPoint()
    if req_data and not req_data.ignore then
        self:ShowBubbleContent(BubbleAction.Enter)
    end

    self:OnHalloweenSendInfo()
end

function M:OnHalloweenReceiveAward(data,req_data)
    local task_id = req_data.id
    local task_data = self.halloweenModel:GetTaskListData()
    if task_data then
        local aim_task = nil
        for k,v in pairs(task_data or {}) do
            if v and v.id == task_id then
                aim_task = v
                break
            end
        end
        if aim_task then
            local awards = {}
            for _, award_data in ipairs(aim_task.award) do
                awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            end
            CommonHelper.ShowReward(awards)
        end
        self:ShowBubbleContent(BubbleAction.RecReward)
    end
    self.halloweenModel:halloweenInfo(self.activity_id,true)
end

function M:OnHalloweenShopInfo(data,req_data)
    local shop_data = self.halloweenModel:GetShopData()
    if shop_data == nil then
        return
    end
    local normal_list = {}
    local out_list = {}
    for k,v in pairs(shop_data.products or {}) do
        if v.leftNum == 0 then
            table.insert(out_list,v)
        else
            table.insert(normal_list,v)
        end
    end
    for k,v in pairs(out_list or {}) do
        table.insert(normal_list,v)
    end
    self.shop_list_view:UpdateListData(normal_list)
    if req_data and not req_data.ignore then
        self:ShowBubbleContent(BubbleAction.Enter)
    end
end

function M:OnHalloweenShopBuy(data,req_data)
    if UIHelper.IsViewShow(UIViewDef.ActivityShopBuy) then
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
    end
    local item_id = nil
    local count = 1
    local shop_data = self.halloweenModel:GetShopData()
    if shop_data then
        for k,v in pairs(shop_data.products or {}) do
            if v and v.id == req_data.id then
                item_id = v.product.itemId
                count = v.product.count
                break
            end
        end
        if item_id then
            local awards = {}
            awards[1] = {itemID = item_id, num = count * req_data.num, category = 0}
            CommonHelper.ShowReward(awards)
        end
    end
    self:ShowBubbleContent(BubbleAction.Exchange)
    self.halloweenModel:halloweenInfo(self.activity_id,true)
    self.halloweenModel:halloweenShopInfo(self.activity_id,true)
end

function M:OnHalloweenSendInfo(data,req_data)
    local send_gift_data = self.halloweenModel:GetSendGiftData()
    if send_gift_data == nil then
        return 
    end
    local main_page_data = self.halloweenModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    --糖果数量
    local candy_num = main_page_data.candyNum
    for idx,ele in pairs(self.role_eles or {}) do
        local data = send_gift_data[idx] 
        local role_id = data.roleId
        ele.go:SetActive(true)
        ele.roleName.text = i18NStr["role_name_"..role_id]
        ele.roleHead.sprite = UIHelper.LoadHeadSimple(role_id,role2skin[role_id],0, self.uiResLoaderCmptCache)
        ele.sendBtn:SetActive(candy_num > 0 )
        ele.notSendBtn:SetActive(candy_num <=0 )
        --刷新好感度
        if data.times >= 6 then
            ele.loves[1].fillAmount = 1
            ele.loves[2].fillAmount = 1
            ele.loves[3].fillAmount = 1
        else
            local point = 0
            local aim_idx = 1
            for _ = 1,data.times do
                point = point + 0.5
                ele.loves[aim_idx].fillAmount = point
                if point >= 1 then
                    point = 0
                    aim_idx = aim_idx + 1
                end
            end
        end       
    end
end

function M:OnHalloweenSendCandy(data,req_data)

    local cur_send_times = self.halloweenModel:GetSendTimes(req_data.roleId)
    if cur_send_times <= MAX_SEND_NUM then
         --播放剧情
         UIHelper.ShowView(UIViewDef.ActivityHalloweenStory,req_data.roleId,cur_send_times,function ()
            local rewards = self.halloweenModel:GetCacheReward()
            if rewards then
                CommonHelper.ShowReward(rewards,function()
                    --播放動效
                    self.halloweenModel:ClearCacheReward()
                    self:OnHalloweenSendInfo()
                    self:PlayLoveEffect(req_data.roleId)
                    SoundManager.PlayWithPath(EResType.Audios_halloween, "send_candy", SoundType.UI)
                    self:ShowBubbleContent(BubbleAction.SendCandy,req_data.roleId)
                end)
            else    
                --播放動效
            end
         end)
    else
        local rewards = self.halloweenModel:GetCacheReward()
        if rewards then
            CommonHelper.ShowReward(rewards,function()
                self.halloweenModel:ClearCacheReward() 
                self:OnHalloweenSendInfo()
                self:PlayLoveEffect(req_data.roleId)
                SoundManager.PlayWithPath(EResType.Audios_halloween, "send_candy", SoundType.UI)
                self:ShowBubbleContent(BubbleAction.SendCandy,req_data.roleId)
            end)
        end
    end
    self.halloweenModel:halloweenInfo(self.activity_id,true)
end

function M:PlayLoveEffect(roleId)
    local send_gift_data = self.halloweenModel:GetSendGiftData()
    if send_gift_data == nil then
        return 
    end
    local target_idx = nil
    local target_love = nil
    for idx,v in pairs(send_gift_data or {}) do
        if v.roleId == roleId then
            target_idx = idx
            target_love = v.times
            break
        end
    end
    if target_idx then
        local idx = math.min(3,math.ceil(target_love / 2))
        local go = self.role_eles[target_idx].loves[idx]
        self.giftEle.fX_Node.transform.position = go.transform.position
        self.giftEle.fX_Node:SetActive(false)
        self.giftEle.fX_Node:SetActive(true)
    end
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Halloween2023)
        if aim_act then
            self:StopCountTimer()
            self.count_timer = self.timerTable:Append(function()
                self.curTime = self.curTime + 1
                if self.curTime >= aim_act.endTime then
                    self.refresh_ex_show = true
                end
                if self.curTime >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:ShowActEndNotice()
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self:Close()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.buySkinTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.ACT_HW_BUY_SKIN)
    uiElemsBinder.timeEndTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.ACT_SWEET_TIME_END)
    uiElemsBinder.timeExchangeTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.ACT_SWEET_TIME_EXCHANGE)
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    
    self.taskEle.taskDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.ACT_SWEET_TASK_RENEW)
    self.taskEle.taskTitle.text = i18NStr.ACT_SWEET_TAB_TASK

    local shop_ele_item = CommonHelper.GetUIElemBinder(self.shopEle.shopItem)
    LocalizationUtil.UpdateUILanguage(shop_ele_item)
    self.shopEle.shopTitle.text = i18NStr.ACT_SWEET_TAB_EXCHANGE

    --送礼多语言
    self.giftEle.title.text = i18NStr.ACT_SWEET_TAB_CANDY
    self.giftEle.desc.text = i18NStr.ACT_SWEET_CANDY_ILLUSTRATE
    for _,ele in pairs(self.role_eles or {} ) do
        ele.notSendTxt.text = i18NStr.ACT_SWEET_CANDY_BTN
        ele.sendTxt.text = i18NStr.ACT_SWEET_CANDY_BTN
    end

    -- 任务item
    local itemEle = CommonHelper.GetUIElemBinder(self.taskEle.taskItem)
    itemEle.receiveTxt.text = i18NStr.SUMMER_REC_NOW
    itemEle.jumpTxt.text = i18NStr.TASK_JUMP_TO
    LocalizationUtil.UpdateUILanguage(itemEle)


    local tab_ele1 = CommonHelper.GetUIElemBinder(uiElemsBinder.tabs[1])
    local tab_ele2 = CommonHelper.GetUIElemBinder(uiElemsBinder.tabs[2])
    local tab_ele3 = CommonHelper.GetUIElemBinder(uiElemsBinder.tabs[3])
    tab_ele1.name_txt.text = i18NStr.ACT_SWEET_TAB_TASK
    tab_ele1.name_txt_nor_1.text = i18NStr.ACT_SWEET_TAB_TASK

    tab_ele2.name_txt.text = i18NStr.ACT_SWEET_TAB_EXCHANGE
    tab_ele2.name_txt_nor_1.text = i18NStr.ACT_SWEET_TAB_EXCHANGE

    tab_ele3.name_txt.text = i18NStr.ACT_SWEET_TAB_CANDY
    tab_ele3.name_txt_nor_1.text = i18NStr.ACT_SWEET_TAB_CANDY
end

return M
