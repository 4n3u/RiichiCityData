--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/12/23 10:28:38
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local TaskStatus = EnumDefine.TaskStatus
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(237/255, 106/255, 71/255, 1),
    Color.New(59/255, 59/255, 59/255, 1),
}
local cache_vec3 = Vector3.New(0, 0, 0)

local TabType = {
    HeadLine = 1,      --今日头条
    ForumTask = 2,     --论坛任务
    MyGroup = 3,       --我的圈子
    VersionNotice = 4, --版务公告
}

local LikesType = {
    News    = 0, -- 头条
    Commend = 1, -- 评论
    Notice  = 2, -- 公告
    Card    = 3, -- 朋友圈打卡
}

--
local notice_rewards = {
    {itemId = 10001,num = 15},
    {itemId = 10001,num = 10},
    {itemId = 10001,num = 5},
} 

local content_format = "<color=#ff6c8b>#%s%s#</color>%s"
local header_format = "<color=#ff6c8b>#%s#</color>%s"

local vr_role_config = {
    [100] = {--夏海真凜
        icon = 10009,
        type = 1,
        name = "ACT_ANN_VR_NAME_100"
    },
    [101] = {---Secret
        icon = 10005,
        type = 1,
        name = "ACT_ANN_VR_NAME_101"
    },
    [102] = {--赤芥末籽
        icon = 10012,
        type = 1,
        name = "ACT_ANN_VR_NAME_102"
    },
    [103] = {  --三宅小兔
        icon = 10002,
        type = 1,
        name = "ACT_ANN_VR_NAME_103"
    },
    [104] = { -- 兔兔次郎
        icon = "star_avatar_2",
        type = 2,
        name = "ACT_ANN_VR_NAME_104"
    },
    [105] = { --机车骑士哈姆雷特
        icon = 20002,
        type = 1,
        name = "ACT_ANN_VR_NAME_105"
    },
    [106] = {--温柔护士一枚呀
        icon = 10004,
        type = 1,
        name = "ACT_ANN_VR_NAME_106"
    },
    [107] = { --竹林大侠
        icon = 20001,
        type = 1,
        name = "ACT_ANN_VR_NAME_107"
    },
    [108] = {--水逆退散
        icon = 10003,
        type = 1,
        name = "ACT_ANN_VR_NAME_108"
    },   
    [109] = {--天和队长
        icon = 10008,
        type = 1,
        name = "ACT_ANN_VR_NAME_109"
    },
    [110] = {--冰魄之魔眼术士
        icon = "star_avatar_3",
        type = 2,
        name = "ACT_ANN_VR_NAME_110"
    },
    [111] = {--一拳击破
        icon = 20003,
        type = 1,
        name = "ACT_ANN_VR_NAME_111"
    },
    [112] = {--刀不语
        icon = "star_avatar_1",
        type = 2,
        name = "ACT_ANN_VR_NAME_112"
    },
    [113] = {--一名普通店员
        icon = 10011,
        type = 1,
        name = "ACT_ANN_VR_NAME_113"
    },
    [114] = {--打麻雀真开心啊
        icon = 10001,
        type = 1,
        name = "ACT_ANN_VR_NAME_114"
    },
    [115] = {--彩色气泡与音符
        icon = 10007,
        type = 1,
        name = "ACT_ANN_VR_NAME_115"
    },
    [116] = {--烟斗中燃烧的故事
        icon = 10006,
        type = 1,
        name = "ACT_ANN_VR_NAME_116"
    },
    [117] = {--梦见猫在笑
        icon = 10010,
        type = 1,
        name = "ACT_ANN_VR_NAME_117"
    },
    [118] = {--式部神人
        icon = "star_avatar_4",
        type = 2,
        name = "ACT_ANN_VR_NAME_118"
    },
    [1] = {--一番街周年庆官方
        icon = "star_avatar_5",
        type = 2,
        name = "ACT_ANN_VR_NAME_1"
    },
    [2] = {--东方雀庄官方
        icon = "star_avatar_10",
        type = 2,
        name = "ACT_ANN_VR_NAME_2"
    },
    [3] = {--星辰传媒事务所
        icon = "star_avatar_9",
        type = 2,
        name = "ACT_ANN_VR_NAME_3"
    },
    [4] = {--天和气象局
        icon = "star_avatar_8",
        type = 2,
        name = "ACT_ANN_VR_NAME_4"
    },
    [5] = {--八坂会
        icon = "star_avatar_7",
        type = 2,
        name = "ACT_ANN_VR_NAME_5"
    },
    [6] = {--樱满茶社
        icon = "star_avatar_6",
        type = 2,
        name = "ACT_ANN_VR_NAME_6"
    },
    [200] = {--小星星粉丝后援团
        icon = "star_avatar_11",
        type = 2,
        name = "ACT_ANN_VR_NAME_200"
    },
    [201] = {--抓心少女
        icon = "star_avatar_20",
        type = 2,
        name = "ACT_ANN_VR_NAME_201"
    },
    [202] = {--小兔的毛茸茸尾巴
        icon = "star_avatar_12",
        type = 2,
        name = "ACT_ANN_VR_NAME_202"
    },
    [203] = {--真凛的小剪刀
        icon = "star_avatar_13",
        type = 2,
        name = "ACT_ANN_VR_NAME_203"
    },
    [204] = {--红烧狮子头
        icon = "star_avatar_14",
        type = 2,
        name = "ACT_ANN_VR_NAME_204"
    },
    [205] = {--红酒咖啡屋
        icon = "star_avatar_17",
        type = 2,
        name = "ACT_ANN_VR_NAME_205"
    },
    [206] = {--鸡蛋瘦肉羹
        icon = "star_avatar_21",
        type = 2,
        name = "ACT_ANN_VR_NAME_206"
    },
    [207] = {--红烧肉西红柿
        icon = "star_avatar_22",
        type = 2,
        name = "ACT_ANN_VR_NAME_207"
    },
    [208] = {--巧克力香蕉酱
        icon = "star_avatar_16",
        type = 2,
        name = "ACT_ANN_VR_NAME_208"
    },
    [209] = {--五角形的樱花
        icon = "star_avatar_15",
        type = 2,
        name = "ACT_ANN_VR_NAME_209"
    },
    [210] = {--白色小猫猫
        icon = "star_avatar_18",
        type = 2,
        name = "ACT_ANN_VR_NAME_210"
    },
    [211] = {--秋山兔子
        icon = "star_avatar_19",
        type = 2,
        name = "ACT_ANN_VR_NAME_211"
    },
}

local get_max_num_short = function(num)
    if num >= 10000 then
        num = num / 10000
        local spt = string.format("%.1f", num).."w"
        return spt
    end
    return num
end

local get_vr_role_config = function(id)
    return vr_role_config[id]
end

function M:ctor()

end

function M:OnInit(viewGo)

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.anniversaryModel = GameModules.ModelMgr:GetModel(EModelType.AnniversaryModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    local uiElemsBinder = self.uiElemsBinder
    self.act_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)

    self.headBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.headNode)
    self.taskBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.taskNode)
    self.groupBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.groupNode)
    self.noticeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.noticeNode)

    self.head_list_view = SimpleListView.new(self.headBinder.contentRtf, self.headBinder.headItem, self.OnInitHeadItem, self.OnUpdateHeadItem, self)
    self.head_comment_list_view = SimpleListView.new(self.headBinder.commentRtf, self.headBinder.commentItem, self.OnInitCommentItem, self.OnUpdateCommentItem, self)
    self.head_ask_list_view = SimpleListView.new(self.headBinder.askRtf, self.headBinder.askItem, self.OnInitAskItem, self.OnUpdateAskItem, self)
   
    self.task_list_view = SimpleListView.new(self.taskBinder.contentRtf, self.taskBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.group_list_view = SimpleListView.new(self.groupBinder.contentRtf, self.groupBinder.item, self.OnInitGroupItem, self.OnUpdateGroupItem, self)

    self.activity_data = nil
    self.is_activity_end = false
    self.curTime = 0
    self.refresh_ex_show = false
    self.count_timer = nil
    self.select_head_data = nil
    self.activity_id = nil
end

function M:OnShow(activity_data,jump_tab)

    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    jump_tab = jump_tab or TabType.HeadLine
    
    if activity_data then
        self.refresh_ex_show = activity_data.currentTime >= activity_data.endTime
    end

    self:OnTabChange(jump_tab)
    self.act_tabs:SetSelect(jump_tab)
    self:RefreshCM()
    self:RefreshNotice()
    --请求红点数据
    self.activityModel:activityList()
    self:OnAnniversaryMainPage()
    self.anniversaryModel:anniversaryMainPage(self.activity_id) 
    self:RefreshNoticeTipPos()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.otherBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickActTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShop)

    --今日头条
    local headBinder = self.headBinder
    UITools.AddSelfClickHandle(self,headBinder.likeBtn,self.OnClickHeaderLike)
    UITools.AddSelfClickHandle(self,headBinder.commentBtn,self.OnClickHeaderComment)
    UITools.AddSelfClickHandle(self,headBinder.commentBackBtn,self.OnClickCommentBack)
    UITools.AddSelfClickHandle(self,headBinder.toCommentBtn,self.OnClickToComment)
    UITools.AddSelfClickHandle(self,headBinder.hideCommentBtn,self.OnClickHideComment)
    

    --我的圈子
    local groupBinder = self.groupBinder
    UITools.AddSelfClickHandle(self,groupBinder.checkBtn,self.OnClickCheck)

    --版务公告
    local noticeBinder = self.noticeBinder
    UITools.AddSelfClickHandle(self,noticeBinder.tipBtn,self.OnClickNoticeTip)
    UITools.AddSelfClickHandle(self,noticeBinder.tipContentNode,self.OnClickTipMask)
    UITools.AddSelfClickHandle(self,noticeBinder.likeBtn,self.OnClickNoticeLike)
    ---------------------NET_EVENT
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.todayNews, self.OnTodayNews)
    Event.AddSelfListener(self, NetEvt.newsCommend, self.OnNewsCommend)
    Event.AddSelfListener(self, NetEvt.addNewsCommend, self.OnAddNewsCommend)

    Event.AddSelfListener(self, NetEvt.anniversaryTask, self.OnAnniversaryTask)
    Event.AddSelfListener(self, NetEvt.anniversaryNotice, self.OnAnniversaryNotice)

    Event.AddSelfListener(self, NetEvt.userCircle, self.OnUserCircle)
    Event.AddSelfListener(self, NetEvt.pushCard, self.OnPushCard)
    Event.AddSelfListener(self, NetEvt.anniversaryLikes, self.OnAnniversaryLikes)
    Event.AddSelfListener(self, NetEvt.anniversaryNotLikes, self.OnAnniversaryNotLikes)
    Event.AddSelfListener(self, NetEvt.anniversaryTaskAward, self.OnAnniversaryTaskAward)
    Event.AddSelfListener(self, NetEvt.anniversaryMainPage, self.OnAnniversaryMainPage)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountTimer()
    self.activityModel:activityList()
end

function M:OnClickClose()
    self:Close()
end

function M:OnTabChange(idx,pre_idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.headNode:SetActive(idx == TabType.HeadLine)
    uiElemsBinder.taskNode:SetActive(idx == TabType.ForumTask)
    uiElemsBinder.groupNode:SetActive(idx == TabType.MyGroup)
    uiElemsBinder.noticeNode:SetActive(idx == TabType.VersionNotice)

    --请求数据
    if idx == TabType.HeadLine then
        local lang = LocalizationUtil.GetLanguageCode()
        self.anniversaryModel:todayNews(self.activity_id,lang)
    elseif idx == TabType.ForumTask then
        self.anniversaryModel:anniversaryTask(self.activity_id)
    elseif idx == TabType.MyGroup then
        self.anniversaryModel:userCircle(self.activity_id)
    elseif idx == TabType.VersionNotice then
        self.anniversaryModel:anniversaryNotice(self.activity_id)
    end
end

function M:OnClickShop()
    UIHelper.ShowView(UIViewDef.ActivityAnniversaryShop,self.activity_data)
    --点击红点要消失
    self.uiElemsBinder.shopRedPoint:SetActive(false)
end

function M:OnClickActTip()
    UIHelper.ShowView(UIViewDef.ActivityAnniversaryTip)
end


function M:RefreshCM()
   local groupBinder =  self.groupBinder
   local skin_id = self.playerModel:GetUseSkinID()
   local role_id = self.playerModel:GetCurRoleID()
   local model = self.playerModel:GetUseModel()
   local uid = self.playerModel:GetUserID()
   local nick_name = self.playerModel:GetNickName()
   groupBinder.icon.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
   groupBinder.name.text = nick_name
   groupBinder.uid.text = string.format("UID：%s",uid)
end
-------------------------------------------------------------今日头条
function M:OnInitHeadItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.headItem, self.OnClickHeadItem, item_info)
end

function M:OnUpdateHeadItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local pb_cfg = get_vr_role_config(data.publisherId)
    if pb_cfg then
         elemsBinder.name.text = i18NStr[pb_cfg.name]
         elemsBinder.icon.sprite = self:GetHeadSprite(pb_cfg,elemsBinder.icon)
         elemsBinder.icon:SetNativeSize()
    end    

    if self.select_head_data then
        if self.select_head_data.id == data.id then
            elemsBinder.select:SetActive(true)
        else
            elemsBinder.select:SetActive(false)
        end
    else
        elemsBinder.select:SetActive(false)
    end
    local header_suff = string.match(data.title,"%#(.+)%#") or ""
    local the_content = string.gsub(data.title, "%#"..header_suff.."%#", "",1)
    the_content = string.gsub(the_content, " ", " ",1)
    elemsBinder.content.text = string.format(header_format,header_suff,the_content)
    if data_idx <= 3 then
        elemsBinder.num.gameObject:SetActive(true)
        elemsBinder.num.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAnniversary", "star_ui_number_"..data_idx)
    else
        elemsBinder.num.gameObject:SetActive(false)
    end

   
    elemsBinder.tag.sprite = self:GetTopSprite(data.level)
    elemsBinder.redPoint:SetActive(not data.comments)
    elemsBinder.lineNode:SetActive(data_idx ~= 3)
end

function M:OnInitCommentItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.likeBtn.gameObject, self.OnClickCommentLike, item_info)
end

function M:OnUpdateCommentItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.virtual then
        --虚拟
        local pb_cfg = get_vr_role_config(data.userId)
        if pb_cfg then
            elemsBinder.name.text = i18NStr[pb_cfg.name]
            elemsBinder.icon.sprite = self:GetHeadSprite(pb_cfg,elemsBinder.icon)
            elemsBinder.icon:SetNativeSize()
        end
    else
        --玩家自己
        elemsBinder.name.text = data.nickName
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(data.roleId,data.skinId,data.model,self.uiResLoaderCmptCache)
        elemsBinder.icon.transform.localScale = Vector3.New(0.8,0.8,0.8)
        elemsBinder.icon:SetNativeSize()
    end
    elemsBinder.time.text =  DateUtil.GetTimeOffset(data.leftTime)
    elemsBinder.likeBtn.sprite = self:GetLikeSprite(data.likes) 
    elemsBinder.content.text = data.optionText
end

function M:OnInitAskItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.askItem, self.OnClickAskItem, item_info)
end

function M:OnUpdateAskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = data
end

function M:OnClickAskItem(go,item_info)

    local data = item_info.data
    if data  == nil then
        return
    end
    if self.select_head_data == nil then
        return
    end
    local ask_cfg = {
        [1] = "A",
        [2] = "B"
    }
    local activity_id = self.activity_id
    local news_id = self.select_head_data.id
    local role_id = self.playerModel:GetCurRoleID()
    local skin_id = self.playerModel:GetUseSkinID()
    local usemodle = self.playerModel:GetUseModel()
    local nick_name = self.playerModel:GetNickName()
    local option = ask_cfg[item_info.data_idx]
    self.anniversaryModel:addNewsCommend(activity_id,news_id,role_id,skin_id,usemodle,nick_name,option)
end

function M:OnClickCommentLike(go,item_info)

    local data = item_info.data
    if data == nil then
        return
    end
    local activity_id = self.activity_id
    local like_type = LikesType.Commend
    local id = data.id
    if data.likes then
        self.anniversaryModel:anniversaryNotLikes(activity_id,like_type,id)
    else
        self.anniversaryModel:anniversaryLikes(activity_id,like_type,id)
    end
end

function M:OnClickHeadItem(go,item_info,is_mandatory)
    local data = item_info.data
    if data  then
        local headBinder = self.headBinder 
        headBinder.contentShow:SetActive(false)
        headBinder.contentShow:SetActive(true)
        headBinder.commentShow:SetActive(false)
        headBinder.askListView:SetActive(false)
        self.select_head_data = data
        self.head_list_view:ReloadDatas()
        self:RefreshHeadConentInfo()
    end
end

function M:RefreshHeadConentInfo()

    local data = self.select_head_data
    if data == nil then
        return 
    end
    local headBinder = self.headBinder
    local pb_cfg = get_vr_role_config(data.publisherId)
    if pb_cfg then
          headBinder.icon.sprite = self:GetHeadSprite(pb_cfg,headBinder.icon)
          headBinder.icon:SetNativeSize()
        headBinder.name.text = i18NStr[pb_cfg.name]
    else
        headBinder.name.text = "Unknow"
    end      
    local is_edit_str = data.isEdit and i18NStr.ACT_ANN_EDIT_ALD or ""
    headBinder.time.text = string.format("%s   %s",DateUtil.GetTimeOffset(data.leftTime),is_edit_str)  
    local the_content = data.text
    if LocalizationUtil.GetLanguage() ~= LanguageType.English then
        the_content = string.gsub(the_content, " ", " ")
    end
    headBinder.content.text = the_content
    headBinder.likeNum.text = get_max_num_short(data.likesNum)
    headBinder.commentNum.text =  get_max_num_short(data.commentsNum)
    headBinder.commentNum2.text = get_max_num_short(data.commentsNum)
    headBinder.likeIcon.sprite = self:GetLikeSprite(data.likes)
    headBinder.commentRedPoint:SetActive(not data.comments)
    headBinder.toCommentBtn:SetActive(not data.comments)
    headBinder.toCommentRedPoint:SetActive(not data.comments)
    --评论选项
    local ask_list = {}
    if data.optionA ~= nil then
        table.insert(ask_list,data.optionA)
    end
    if data.optionB ~= nil then
        table.insert(ask_list,data.optionB)
    end
    self.head_ask_list_view:UpdateListData(ask_list)
end

function M:OnClickHeaderLike(go)
    if self.select_head_data == nil then
        return
    end
    local activity_id = self.activity_id
    local like_type = LikesType.News
    local id = self.select_head_data.id
    if self.select_head_data.likes then
        self.anniversaryModel:anniversaryNotLikes(activity_id,like_type,id)
    else
        self.anniversaryModel:anniversaryLikes(activity_id,like_type,id)
    end
end

function M:OnClickHeaderComment(go)
    if self.select_head_data == nil then
        return
    end
    local headBinder = self.headBinder
    headBinder.contentShow:SetActive(false)
    headBinder.commentShow:SetActive(true)

    local activityId = self.activity_id
    local newsId = self.select_head_data.id
    local lang = LocalizationUtil.GetLanguageCode()
    self.anniversaryModel:newsCommend(activityId,newsId,lang)
end

function M:OnClickCommentBack()
    local headBinder = self.headBinder

    if headBinder.askListView.activeSelf then
        headBinder.askListView:SetActive(false)
        return
    end
    headBinder.contentShow:SetActive(true)
    headBinder.commentShow:SetActive(false)
end

function M:OnClickToComment()
    if not self.select_head_data.comments then
        local headBinder = self.headBinder
        local is_show = headBinder.askListView.activeSelf
        headBinder.askListView:SetActive(not is_show)
    end
end

function M:OnClickHideComment()
    local headBinder = self.headBinder
    headBinder.askListView:SetActive(false)
end

-------------------------------------------------------------论坛任务
function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goodsItem, self.OnClickGoodsItem, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    if data.action == 203 then
        elemsBinder.taskName.text = string.format(i18NStr["ACTIVITY_ACTION_"..data.action],data.awardTimes)
    else
        elemsBinder.taskName.text = i18NStr["ACTIVITY_ACTION_"..data.action]
    end
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.receiveBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo and data.action ~= 2000)
    elemsBinder.taskProgress.text = "1/1"
    local awards = data.award
    --奖励
    if elemsBinder.goodsItem then
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.goodsItem)
        local award = awards[1]
        local itemId = award.itemId
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.lockRoot.gameObject:SetActive(false)
            ele.use.gameObject:SetActive(false)
            ele.numTxt.text = award.count
            ele.icon:SetNativeSize()
            ele.avatarFrame:SetActive(false)
            ele.icon.gameObject:SetActive(true)
            local item_type = item_cfg.type
            if item_type == EnumDefine.ItemType.Tablecloth then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SpecialEffect then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.AvatarFrame then
                --头像框
                ele.avatarFrame:SetActive(true)
                ele.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
            elseif item_type == EnumDefine.ItemType.PersonalHead then
                ele.icon.sprite = UIHelper.LoadCustomHead(itemId,nil,nil,nil,self.uiResLoaderCmptCache)
                ele.icon.transform.localScale = cache_vec3:Set(1, 1,1)
                ele.icon:SetNativeSize()
            else
                ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
        end
    end
end

function M:OnClickTaskJump(go,item_info)

    local is_end = self.refresh_ex_show
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end

    local data = item_info.data
    if data == nil then
        return
    end
    local action = data.action
    if action == 2020 then
        self:OnTabChange(TabType.MyGroup)
        self.act_tabs:SetSelect(TabType.MyGroup)
    elseif action == 2021 or action == 2022 then
        self:OnTabChange(TabType.HeadLine)
        self.act_tabs:SetSelect(TabType.HeadLine)
    elseif action == 203 or action == 2003 or action == 2004 or action == 2005 then
        UIHelper.ShowView(UIViewDef.Matching, false, 4)
    elseif action == 300 then
        UIHelper.ShowView(UIViewDef.TournamentOffice)
    end
end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.anniversaryModel:anniversaryTaskAward(self.activity_id,data.id)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local id = data.award[1].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:SortTask(task_list_data)

    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then

            if a.action == b.action then
                return a.awardTimes < b.awardTimes
            else
                return a.sort_idx < b.sort_idx
            end
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then    
            if a.action == b.action then
                return a.awardTimes < b.awardTimes
            else
                return a.sort_idx < b.sort_idx
            end
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            if a.action == b.action then
                return a.awardTimes < b.awardTimes
            else
                return a.sort_idx < b.sort_idx
            end
        end
    end)
    return task_list_data
end

-------------------------------------------------------------我的圈子
function M:OnClickCheck(go)
    UIHelper.ShowView(UIViewDef.ActivityAnniversaryEdit,function(msg,emoji_idx)
        if msg then
            self.anniversaryModel:pushCard(msg,emoji_idx)
        end
    end)
end

function M:OnInitGroupItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.likeBtn, self.OnClickGroupLike, item_info)
end

function M:OnUpdateGroupItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local the_content = data.text
    if data.imgId > 0 then
        the_content= string.gsub(the_content, "%["..data.imgId.."%]", "",1)
    end
    elemsBinder.icon.sprite =  UIHelper.LoadHeadSimple(data.roleId,data.skinId,data.model, self.uiResLoaderCmptCache)
    elemsBinder.icon.transform.localScale = Vector3.New(0.8,0.8,0.8)
    elemsBinder.content.text = string.format(content_format,i18NStr.ACT_ANN_CM_FORMAT,data.cardDays,the_content)
    elemsBinder.likeNum.text = data.likesNum
    elemsBinder.commentNum.text = data.commendsNum
    elemsBinder.name.text = data.nickName
    elemsBinder.time.text = DateUtil.GetTimeOffset(data.leftTime)
    elemsBinder.uid.text = string.format("UID: %s", data.userId)
    if data.imgId > 0 then
       elemsBinder.emoji.gameObject:SetActive(true)
       elemsBinder.emoji.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAnniversaryEmoji", "act_emoji_"..data.imgId)
    else
       elemsBinder.emoji.gameObject:SetActive(false)
    end
    elemsBinder.likeIcon.sprite = self:GetLikeSprite(data.likes)
    elemsBinder.tag.sprite = self:GetTagSprite(data.level)
end

function M:OnClickGroupLike(go ,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local activity_id = self.activity_id
    local like_type = LikesType.Card
    local id = data.id
    if data.likes then
        self.anniversaryModel:anniversaryNotLikes(activity_id,like_type,id)
    else
        self.anniversaryModel:anniversaryLikes(activity_id,like_type,id)
    end
end

-------------------------------------------------------------版务公告
function M:RefreshNotice()
    local noticeBinder = self.noticeBinder
    for k,v in pairs(noticeBinder.reward_list or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        if ele then
            local item = notice_rewards[k]
            if item then
                local item_id = item.itemId
                local item_cfg = Configuration.item_config[item_id]
                if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                    ele.icon.gameObject:SetActive(false)
                    ele.avatar:SetActive(true)
                    CommonHelper.SetAvatarFrame(item_id,ele.avatar.parent)
                elseif item_cfg.type == EnumDefine.ItemType.PersonalHead then
                    ele.icon.sprite = UIHelper.LoadCustomHead(item_id,nil,nil,nil,self.uiResLoaderCmptCache)
                    ele.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
                    ele.icon:SetNativeSize()
                else
                    ele.icon.gameObject:SetActive(true)
                    ele.avatar:SetActive(false)
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end
                ele.name.text = string.format("%sx%s",i18NStr.ACT_ANN_SPC_NAME,item.num)
            end  
        end
    end
    noticeBinder.time.text = DateUtil.GetTimeOffset(os.time() - self.activity_data.startTime )
end

function M:OnClickTipMask()
    local noticeBinder = self.noticeBinder
    noticeBinder.tipContentNode:SetActive(false)
end

function M:OnClickNoticeLike()

    local data = self.anniversaryModel:GetNoticeData()
    local activity_id = self.activity_id
    local like_type = LikesType.Notice
    local id = data.id
    if data.likes then
        self.anniversaryModel:anniversaryNotLikes(activity_id,like_type,id)
    else
        self.anniversaryModel:anniversaryLikes(activity_id,like_type,id)
    end
end

function M:OnClickNoticeTip(go)
    local noticeBinder = self.noticeBinder
    noticeBinder.tipContentNode:SetActive(true)
    local pos = noticeBinder.tipBtn.transform.position
    noticeBinder.tipContentBg.transform.position = pos 
end

--加载点赞图标 
function M:GetLikeSprite(is_like)
    local sprite_name = is_like == true and "star_down_btn_zan_s" or "star_down_btn_zan"
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAnniversary", sprite_name)
    return spr
end

--加载圈子lv 图标
function M:GetTagSprite(level)
    local cfg = {
        [1] = "star_moments_mark_best",
        [2] = "star_moments_mark_top",
        [3] = "star_moments_mark_Hot"
    }
    local spr = LocalizationUtil.GetLanSprite(cfg[level], "ActivityAnniversary", self.uiResLoaderCmptCache)
    return spr
end

--加载头条tag 图标
function M:GetTopSprite(level)

    local cfg = {
        [1] = "star_icon_top",
        [2] = "star_icon_hot"
    }
    local spr = LocalizationUtil.GetLanSprite(cfg[level], "ActivityAnniversary", self.uiResLoaderCmptCache)
    return spr
end

--加载头像
function M:GetHeadSprite(cfg,img)
    local spr = nil
    if cfg.type == 1 then
        spr = UIHelper.LoadHeadSimple(cfg.icon,0,0, self.uiResLoaderCmptCache)
        img.transform.localScale = Vector3.New(0.8,0.8,0.8)
    else
        if cfg.icon ~= "" then
            spr = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAnniversaryEmoji", cfg.icon)
        else
            spr = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAnniversaryEmoji", "star_top_btn_rule")
        end
        img.transform.localScale = Vector3.New(1,1,1)
    end
    return spr
end

function M:OnActivityList(data,req_data)
    local data = self.activityModel:GetAimActivity(self.activity_id)
    if data then
        self.activity_data = data
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activityModel:GetAimActivity(self.activity_id)
        if aim_act then
            self:StopCountTimer()
            self.curTime = aim_act.currentTime
            self.count_timer = self.timerTable:Append(function()
                self.curTime = self.curTime + 1
                if self.curTime >= aim_act.endTime then
                    if self.refresh_ex_show == false then
                        --请求一次数据
                    end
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

function M:StopCountTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:OnTodayNews(data,req_data)

    local header_data = self.anniversaryModel:GetHeaderData() 
    if header_data == nil then
        return
    end
    local header_list = header_data.news
    --默认显示第一条内容
    local aim_data = nil
    if self.select_head_data == nil then
        aim_data = header_list[1] 
    else
        for k,v in pairs(header_list or {}) do
            if v.id == self.select_head_data.id then
                aim_data = v
                break
            end
        end
    end
    --刷新
    local headBinder = self.headBinder
    if self.select_head_data == nil then
        headBinder.contentShow:SetActive(true)
        headBinder.commentShow:SetActive(false)
        headBinder.askListView:SetActive(false)  
    end
    self.select_head_data = aim_data
    self.head_list_view:UpdateListData(header_list)
    self:RefreshHeadConentInfo()
end

function M:OnNewsCommend(cm_list,req_data)
    if cm_list then 
       self.head_comment_list_view:UpdateListData(cm_list)
    end
end

function M:OnAddNewsCommend(data,req_data)

    local headBinder = self.headBinder
    if headBinder.askListView.activeSelf then
        headBinder.askListView:SetActive(false)
        headBinder.commentRedPoint:SetActive(false)
    end

    --奖励
    if data and data.award then
        CommonHelper.ShowReward(data.award)
    end

    --刷新评论数据
    local activityId = self.activity_id
    local newsId = self.select_head_data.id
    local lang = LocalizationUtil.GetLanguageCode()
    self.anniversaryModel:newsCommend(activityId,newsId,lang)
    self.anniversaryModel:todayNews(activityId,lang)
    self.anniversaryModel:anniversaryMainPage(activityId) 
end

function M:OnAnniversaryTask(data,req_data)

    local task_list = self.anniversaryModel:GetTaskData()
    if task_list == nil then
        return
    end

    for k,v in pairs(task_list or {}) do
        v.sort_idx = k
    end
    task_list = self:SortTask(task_list)
    self.task_list_view:UpdateListData(task_list)
end

function M:OnUserCircle(data,req_data)

    local group_data = self.anniversaryModel:GetGroupData()
    if group_data == nil then
        return
    end
    local groupBinder = self.groupBinder
    groupBinder.checkBtn:SetActive(not group_data.isCard and  (not self.refresh_ex_show) )
    groupBinder.checkDone.gameObject:SetActive(group_data.isCard  and (not self.refresh_ex_show))
    if group_data.cards then
        self.group_list_view:UpdateListData(group_data.cards)
        groupBinder.empty:SetActive(#group_data.cards <= 0)
    end
end

function M:OnPushCard(data,req_data)
    if data and data.award then
        CommonHelper.ShowReward(data.award)
    end
     --打卡成功，刷新列表，刷新状态
     self.anniversaryModel:userCircle(self.activity_id)
     --货币红点的变化
     self.anniversaryModel:anniversaryMainPage(self.activity_id) 
end

function M:OnAnniversaryLikes(data,req_data)

    if req_data.type == LikesType.News then
        local lang = LocalizationUtil.GetLanguageCode()
        self.anniversaryModel:todayNews(self.activity_id,lang)
        self.anniversaryModel:anniversaryMainPage(self.activity_id) 
    elseif req_data.type == LikesType.Commend then
        --重新刷新评论列表
        if self.select_head_data then
            local activityId = self.activity_id
            local newsId = self.select_head_data.id
            local lang = LocalizationUtil.GetLanguageCode()
            self.anniversaryModel:newsCommend(activityId,newsId,lang)
        end
    elseif req_data.type == LikesType.Card then
        self.anniversaryModel:userCircle(self.activity_id)
    elseif req_data.type == LikesType.Notice then
        self.anniversaryModel:anniversaryNotice(self.activity_id)
    end
end

function M:OnAnniversaryNotLikes(data,req_data)
    self:OnAnniversaryLikes(data,req_data)
end

function M:OnAnniversaryNotice(data,req_data)

    local notice_data = self.anniversaryModel:GetNoticeData()
    if notice_data == nil then
        return 
    end
    local noticeBinder = self.noticeBinder
    noticeBinder.likeNum.text = notice_data.likesNum
    noticeBinder.commentNum.text = notice_data.commendsNum
    noticeBinder.likeIcon.sprite = self:GetLikeSprite(notice_data.likes)
end

function M:OnAnniversaryTaskAward(data,req_data)
    local task_id = req_data.id
    local task_list = self.anniversaryModel:GetTaskData()
    if task_list then
        local aim_task = nil
        for k,v in pairs(task_list or {}) do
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
            --重新请求数据
            self.anniversaryModel:anniversaryTask(self.activity_id)
            self.anniversaryModel:anniversaryMainPage(self.activity_id) 
        end
    end
end

function M:OnAnniversaryMainPage(data,req_data)
    local main_page_data = self.anniversaryModel:GetMainPageData()
    if main_page_data == nil then
        return  
    end
    --刷新红点和货币数量
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.headRedPoint:SetActive(main_page_data.newsRed)
    uiElemsBinder.taskRedPoint:SetActive(main_page_data.taskRed)
    uiElemsBinder.groupRedPoint:SetActive(main_page_data.cardRed)
    uiElemsBinder.noticeRedPoint:SetActive(false)
    uiElemsBinder.shopRedPoint:SetActive(main_page_data.storeRed)
    uiElemsBinder.currencyNum.text = main_page_data.ActivityItemNum
end

function M:RefreshNoticeTipPos()
    local noticeBinder = self.noticeBinder
    local lang = LocalizationUtil.GetLanguage()
    local pos = nil
    if lang == LanguageType.ChineseTraditional then
       pos = Vector3.New(606,0,0)
    elseif lang == LanguageType.English then
        pos = Vector3.New(882,0,0)
    elseif lang == LanguageType.Japanese then
        pos = Vector3.New(881,0,0)
    else
        pos = Vector3.New(827,0,0)
    end
    noticeBinder.tipBtnRtf.anchoredPosition = pos
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.ACT_ANN_TITLE
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local names = { i18NStr.ACT_ANN_TAB_HEAD,i18NStr.ACT_ANN_TAB_TASK,i18NStr.ACT_ANN_TAB_GROUP,i18NStr.ACT_ANN_TAB_NOTICE}
    self.act_tabs:UpdateName(names)
    local headBinder = self.headBinder
    local taskBinder = self.taskBinder
    local groupBinder = self.groupBinder
    local noticeBinder = self.noticeBinder

    headBinder.commentTxt.text = i18NStr.ACT_ANN_TO_COMMENT
    taskBinder.taskRefresh.text = i18NStr.ACT_ANN_TASK_REFRESH
    local task_ele = CommonHelper.GetUIElemBinder(taskBinder.taskItem)
    task_ele.receiveTxt.text = i18NStr.SUMMER_REC_NOW
    task_ele.jumpTxt.text = i18NStr.TASK_JUMP_TO
    task_ele.taskTitle.text = i18NStr.ACT_ANN_TASK_TIT

    groupBinder.emptyTxt.text = i18NStr.ACT_ANN_GROUP_EMPTY
    groupBinder.checkDone.text = i18NStr.ACT_ANN_CEHCK_ALD
    groupBinder.checkTxt.text = i18NStr.ACT_ANN__TO_CHECK_IN
    LocalizationUtil.UpdateUILanguage(headBinder)
    LocalizationUtil.UpdateUILanguage(taskBinder)
    LocalizationUtil.UpdateUILanguage(groupBinder)
    LocalizationUtil.UpdateUILanguage(noticeBinder)
    LocalizationUtil.UpdateUILanguage(task_ele)
    
    noticeBinder.tipTitle.text = i18NStr.ACT_ANN_ITEM_GET
    noticeBinder.tipContent.text = i18NStr.ACT_ANN_POINT_CFG
    noticeBinder.content.text = i18NStr.ACT_ANN_NOTICE_CT_1
    noticeBinder.content2.text = i18NStr.ACT_ANN_NOTICE_CT_2
    noticeBinder.content3.text = i18NStr.ACT_ANN_NOTICE_CT_3
    noticeBinder.name.text = i18NStr.ACT_ANN_VR_NAME_ROOT
    noticeBinder.uid.text = "Administrator"
end


return M
