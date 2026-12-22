--[[
    Copyright(c) HappyWoods
    Creator     : chase
    Date        : 2022/9/16 12:46:28
    Comment:
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local Json = require "cjson"
local DMM_REGISTER_TASK_ACTION = 901

local function IsDMMBindEmailTask(taskData)
    return AppInfo.Channel == ChannelName.dmm
        and taskData ~= nil
        and taskData.action == EnumDefine.TaskActionServer.BindEmail
end

local function GetTaskDesc(taskData)
    local action = taskData.action
    if IsDMMBindEmailTask(taskData) then
        action = DMM_REGISTER_TASK_ACTION
    end

    local desc = i18NStr[string.format("chapter_task_%s_%s", action, taskData.awardTimes)]
    if desc == nil or desc == "" then
        if IsDMMBindEmailTask(taskData) then
            desc = "使用DMM注册"
        else
            desc = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
        end
    end
    return desc
end

function M:ctor()
    self.curSelectIndex = 1;
    self.curSelectChapterRewardIndex = 1;
    self.taskModelData = GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel);
    self.remainTime = 0;
end

function M:OnInit(viewGo)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.taskPointlistView = SimpleListView.new(self.uiElemsBinder.taskPointContent, self.uiElemsBinder.taskPoint, self.OnInitTaskPointItem, self.OnUpdateTaskPointItem, self)

    self.chapterRewardlistView = SimpleListView.new(self.uiElemsBinder.rewardContent, self.uiElemsBinder.rewardItem, self.OnInitChapterRewardItem, self.OnUpdateChapterRewardItem, self)

    self.chapterlistView = SimpleListView.new(self.uiElemsBinder.chapterContent, self.uiElemsBinder.chapterItem, self.OnInitChapterItem, self.OnUpdateChapterItem, self)

    self.tasklistView = SimpleListView.new(self.uiElemsBinder.taskContent, self.uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    ---@type NewCaptainTaskModel
    self.newerCaptainTaskModel = GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel);
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    --self.toolListUIBinder = {};
    --self.tagListUIBinder = {};
    --for i,v in ipairs(self.totalProgressBinder.toolList) do
    --    self.toolListUIBinder[i] = CommonHelper.GetUIElemBinder(v);
    --    UITools.AddSelfClickHandle(self, v, self.ClickTool,i);
    --end

end

function M:OnGoToTask(go, item_info)
    if item_info.data.status == EnumDefine.TaskStatus.Finish then
        self.newerCaptainTaskModel:newerChallengeTaskAward(self.curSelectIndex-1,item_info.data.id,false);
        return;
    end
    if IsDMMBindEmailTask(item_info.data) then
        return
    end
    if item_info.data.status == EnumDefine.TaskStatus.Received then
        if item_info.data.action == EnumDefine.TaskActionServer.ChapterAnswer then
            local questionIndex = item_info.data.times + 1;
            if item_info.data.times >= item_info.data.awardTimes then
                questionIndex = item_info.data.awardTimes
            end
            CommonHelper.GameFlowLog("activity_newcaptain_quiz_review", item_info.data.id);
            UIHelper.ShowView(UIViewDef.NewCaptainQuestion,self.curSelectIndex,1,item_info.data);
        else
            return;
        end
    end
    CommonHelper.GameFlowLog("activity_newcaptain_task_go", item_info.data.id);
    local task_jump_config = Configuration.task_jump_config
    local cfg_item = task_jump_config[item_info.data.action]
    if cfg_item ~= nil and cfg_item.jump ~= "" then
        local player_count
        if item_info.data.action == EnumDefine.TaskActionServer.ThreeGame then
            UIHelper.ShowView(UIViewDef.Matching, false, 3)
        elseif item_info.data.action == EnumDefine.TaskActionServer.LeisureGames1 then
            UIHelper.ShowView(UIViewDef.LeisureGames,EnumDefine.LeisureGameType.Casual,true)
        elseif item_info.data.action == EnumDefine.TaskActionServer.CheckSelfProfile then
            UIHelper.ShowView(UIViewDef.PersonalCenter,3);
        elseif item_info.data.action == EnumDefine.TaskActionServer.AdjustHallRole then
            UIHelper.ShowView(UIViewDef.HallDiyDesignMain);
            self:Close()
            UIHelper.HideView(UIViewDef.NewbieAreaMain)
        elseif cfg_item.jump == "Matching" then
            if cfg_item.jump_param ~= "" then
                player_count = tonumber(cfg_item.jump_param)
            else
                local last_join_stage = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetLastJoinStageInfo()
                if last_join_stage == nil then
                    player_count = 4
                else
                    player_count = last_join_stage.player_count
                end
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], false, player_count)
        elseif item_info.data.action == EnumDefine.TaskActionServer.ChapterAnswer then
            local questionIndex = item_info.data.times + 1;
            if item_info.data.times >= item_info.data.awardTimes then
                questionIndex = item_info.data.awardTimes
            end
            UIHelper.ShowView(UIViewDef.NewCaptainQuestion,self.curSelectIndex,questionIndex,item_info.data);
        elseif cfg_item.jump == "Activity" then
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            Event.Brocast(InternalEvt.open_activity,param)
        elseif cfg_item.jump == "LeaderBoard" then
            UIHelper.ShowView(UIViewDef.LeaderBoard,nil,nil,UIViewDef.NewCaptainTask)
            self:Close()
            UIHelper.HideView(UIViewDef.NewbieAreaMain)
        elseif item_info.data.action == EnumDefine.TaskActionServer.RoleFeed then
            UIHelper.ShowView(UIViewDef.Role,nil,nil,nil,nil,1,i18NStr.NEWCAPTAIN_MISSION_GUIDE1)
        elseif item_info.data.action == EnumDefine.TaskActionServer.Draw then
            UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.CommonGril)
        elseif item_info.data.action == EnumDefine.TaskActionServer.ChangeRoleName then
            UIHelper.ShowView(UIViewDef.Role,nil,nil,nil,nil,2,i18NStr.NEWCAPTAIN_MISSION_GUIDE2)
        elseif item_info.data.action == EnumDefine.TaskActionServer.FeelValue100 then
            UIHelper.ShowView(UIViewDef.Role,nil,nil,nil,nil,3,i18NStr.NEWCAPTAIN_MISSION_GUIDE3)
        elseif item_info.data.action == EnumDefine.TaskActionServer.FeelValue500 then
            UIHelper.ShowView(UIViewDef.Role,nil,nil,nil,nil,3,i18NStr.NEWCAPTAIN_MISSION_GUIDE3)
        elseif item_info.data.action == EnumDefine.TaskActionServer.FriendMatchCPUGame then
            self.newerCaptainTaskModel:SetCPUGuide(true);
            UIHelper.ShowView(UIViewDef.FriendRoomMain)
        elseif item_info.data.action == EnumDefine.TaskActionServer.ViewPlayrtInfo then
            UIHelper.ShowView(UIViewDef.Friend,3,2)
        elseif item_info.data.action == EnumDefine.TaskActionServer.AddFriend then
            UIHelper.ShowView(UIViewDef.Friend,3,2)
        elseif item_info.data.action == EnumDefine.TaskActionServer.ChangeFrame then
            UIHelper.ShowView(UIViewDef.PersonalCenter,nil,nil,2);
        elseif cfg_item.jump == "GameSet" then
            UIHelper.ShowView(UIViewDef.GameSet,1,"RedeemCode","MQYFJCM")
        elseif cfg_item.jump == "TournamentOffice" then
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            if param == 1 then
                UIHelper.ShowView(UIViewDef.TournamentOffice,nil,nil,1)
            elseif param == 2 then
                UIHelper.ShowView(UIViewDef.TournamentOffice,nil, EnumDefine.MatchType.Full)
            end
        elseif cfg_item.jump == "Role" then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local role_list = playerModel:GetRoleListData()
            local cur_use_role_id = playerModel:GetCurRoleID()
            --第一个可以养成的id
            local first_cultivate_role_id
            local is_use_role_cultivate = false
            if role_list ~= nil and cur_use_role_id ~= nil then
                for k, v in ipairs(role_list) do
                    if v.isOwn and v.cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
                        if first_cultivate_role_id == nil then
                            first_cultivate_role_id = v.roleID
                        end
                        if v.roleID == cur_use_role_id then
                            is_use_role_cultivate = true
                            break
                        end
                    end
                end
            end
            if is_use_role_cultivate then
                first_cultivate_role_id = cur_use_role_id
            end

            UIHelper.ShowView(UIViewDef[cfg_item.jump], first_cultivate_role_id)
            --self:Close()
        elseif cfg_item.jump == "ShopGuide" then
            UIHelper.ShowView(UIViewDef.Shop, nil, nil, nil, nil, nil, true)
        elseif item_info.data.action == EnumDefine.TaskActionServer.ViewLexicon then
            self:Close()
            UIHelper.HideView(UIViewDef.NewbieAreaMain)
            GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(2062)
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            --self:Close()
        end
    else
        if item_info.data.action == EnumDefine.TaskActionServer.CheckRoleDangAn then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local role_id = playerModel:GetCurRoleID()
            UIHelper.ShowView(UIViewDef.RoleDes,nil,nil,role_id,EnumDefine.RoleSubViewType.RoleSkin)
        elseif item_info.data.action == EnumDefine.TaskActionServer.ZhiQueSchoolDuizhanXiuXingJoin then
            UIHelper.ShowView(UIViewDef.MahjongStudyMain,3)
        elseif item_info.data.action == EnumDefine.TaskActionServer.AIPaipuAnalys then
            UIHelper.ShowView(UIViewDef.Log)
        end
    end
end

function M:RefreshTagsRedPoint( ... )
    local states = self.taskModelData:getDaysRedPointState();
    for i,v in ipairs(self.tagListUIBinder) do
        if states[i] == true then
            v.redPoint:SetActive(true);
        else
            v.redPoint:SetActive(false);
        end
    end
end

function M:ClickReward( go,item_info )
    if item_info.data.itemId == 1000202 then
        if item_info.data.category == EnumDefine.Category.Emotion then
            UIHelper.ShowView(UIViewDef.RoleDes, nil,0,10002,EnumDefine.RoleSubViewType.RoleDes,{isShowEmoji=true},0)
        elseif item_info.data.category == EnumDefine.Category.Skin then
            self:CheckRole();
        end
        return
    end
    if item_info.data.itemId == 10046 then
        UIHelper.ShowView(UIViewDef.NewCaptainHelp,2);
        return
    end
    local awardData = item_info.data;
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, awardData, pos)
end

function M:SelectChapter(chapterId)
    self.curSelectChapterRewardIndex = chapterId
    if self.curSelectChapterRewardIndex <= self.newerCaptainTaskModel.CaptainChapterData.userChapter+1 then
        self.curSelectIndex = self.curSelectChapterRewardIndex;
    end
    self:RefreshTaskList();
    self:RefreshChapterList();
    self:RefreshTaskPoint();
    self:RefreshRewardList();
end

function M:ClickChapter(go,item_info)
    self:SelectChapter(item_info.data.id+1)
end

function M:ShowAllCollect()
    self.uiElemsBinder.allCollect:SetActive(true);
    local empty = self.uiElemsBinder.empty.transform;
    empty:SetParent(self.uiElemsBinder.taskContent);
    empty:SetSiblingIndex(0);
end

function M:HideAllCollect()
    self.uiElemsBinder.allCollect:SetActive(false);
    local empty = self.uiElemsBinder.empty.transform;
    empty:SetParent(self.uiElemsBinder.right);
end

--任务点列表
function M:OnInitTaskPointItem(item_info)

end

--[[
NewerTask_State = {
	TaskLock = 0,--锁定
	TaskDoing = 1,--正在进行
	TaskFinish = 2,--已完成
	TaskCollected = 3,--已领取
}
]]
function M:OnUpdateTaskPointItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data;
    local elemsBinder = item_info.elemsBinder
    local chapterData = self.newerCaptainTaskModel.CaptainChapterData.chapters[self.curSelectChapterRewardIndex];
    elemsBinder.shine_FX:SetActive(false);
    if data_idx <= chapterData.finishedCount then
        elemsBinder.finish:SetActive(true);
    else
        elemsBinder.finish:SetActive(false);
    end
end

function M:PlayTaskRewardEffect(chapterId)
    local chapter_data = self.newerCaptainTaskModel.CaptainChapterData.chapters[chapterId];
    if chapter_data.updateTaskCount == nil then
        return
    end
    local count = self.taskPointlistView.dataCount;
    local preIndex = chapter_data.finishedCount - chapter_data.updateTaskCount;
    for i = 1, count do
        if i > preIndex and i <= chapter_data.finishedCount then
            local item_info = self.taskPointlistView:GetItemInfoByIdx(i);
            item_info.elemsBinder.shine_FX:SetActive(true);
        end
    end
    chapter_data.updateTaskCount = 0;
    SoundManager.Play("role_charging_heartfill",SoundType.UI);
end

---章节奖励
function M:OnInitChapterRewardItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.ClickReward, item_info)
end

function M:OnUpdateChapterRewardItem(item_info, data, data_idx)
    ---@type Award
    local rewardData = data;
    local item_cfg = Configuration.item_config[rewardData.itemId];
    local elemsBinder = item_info.elemsBinder
    if rewardData.itemId == 1000202 then
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
        if rewardData.category == EnumDefine.Category.Emotion then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, "1000202");
            elemsBinder.icon:SetNativeSize();
            elemsBinder.numTxt.text = "";
            elemsBinder.icon.transform.localScale = Vector3(0.96,0.96,0.96);
        elseif rewardData.category == EnumDefine.Category.Skin then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Skin, "1000202");
            elemsBinder.icon:SetNativeSize();
            elemsBinder.numTxt.text = "";
            elemsBinder.icon.transform.localScale = Vector3(0.96,0.96,0.96);
        end
    else
        if item_cfg ~= nil then
            ItemHelper.UpdateItemData(elemsBinder, data, self.uiResLoaderCmptCache)
        end
    end

    if self.newerCaptainTaskModel.CaptainChapterData.userChapter + 1 > self.curSelectChapterRewardIndex then
        elemsBinder.get:SetActive(true);
        elemsBinder.mask:SetActive(true);
    else
        elemsBinder.get:SetActive(false);
        elemsBinder.mask:SetActive(false);
    end
end

--章节列表
function M:OnInitChapterItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.ClickChapter, item_info)
end

function M:OnUpdateChapterItem(item_info, data, data_idx)
    ---@type Chapter
    local chapter = data;
    local elemsBinder = item_info.elemsBinder
    if self.curSelectIndex == chapter.id+1 then
        elemsBinder.select:SetActive(true);
        elemsBinder.normal.gameObject:SetActive(false);
    else
        elemsBinder.select:SetActive(false);
        elemsBinder.normal.gameObject:SetActive(true);
    end

    if self.newerCaptainTaskModel.CaptainChapterData.userChapter == chapter.id then
        elemsBinder.curDo:SetActive(true);
    else
        elemsBinder.curDo:SetActive(false);
    end

    if self.curSelectChapterRewardIndex == chapter.id+1 then
        elemsBinder.line:SetActive(true);
    else
        elemsBinder.line:SetActive(false);
    end

    elemsBinder.selectDesc.text = "CH."..(chapter.id+1)
    elemsBinder.normal.text = "CH."..(chapter.id+1)
    if data_idx <= self.newerCaptainTaskModel.CaptainChapterData.userChapter+1 then
        elemsBinder.icon_lock:SetActive(false);
    else
        elemsBinder.icon_lock:SetActive(true);
    end
end

function M:ClickItem(go,item_info)
    local award = item_info.data.award[1];
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, award,pos)
end

--任务列表
function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder;
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.ClickItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goButton, self.OnGoToTask, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data;
    local elemsBinder = item_info.elemsBinder;
    local desc = GetTaskDesc(taskData);
    if desc == nil then
        desc = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
    end
    elemsBinder.icon_pass:SetActive(false);
    elemsBinder.got:SetActive(false);
    elemsBinder.gotMask:SetActive(false);
    elemsBinder.mask1:SetActive(false);
    elemsBinder.mask2:SetActive(false);
    if taskData.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.taskDesc.text = "<color=#AD5D00>"..desc.."</color>";
        elemsBinder.finishCount.text = "<color=#FD922C>"..taskData.times.."</color><color=#AD5D00><size=36>/"..taskData.awardTimes.."</size></color>";
        elemsBinder.btnDesc.text = "<color=#AD5D00>"..i18NStr.NEWCAPTAIN_COLLECT.."</color>";
        elemsBinder.background.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainTask", "right_piyolist_item3_background");
        elemsBinder.btnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainTask", "right_piyolist_item3_draw-down_button_image");
    else
        elemsBinder.taskDesc.text = "<color=#4B7B33>"..desc.."</color>";
        elemsBinder.finishCount.text = "<color=#79D92B>"..taskData.times.."</color><color=#4B7B33><size=36>/"..taskData.awardTimes.."</size></color>";
        elemsBinder.background.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainTask", "right_piyolist_item5_background");
        elemsBinder.btnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainTask", "right_piyolist_item4_go_button_image");
        if taskData.status == EnumDefine.TaskStatus.Received then
            if taskData.action == EnumDefine.TaskActionServer.ChapterAnswer then
                elemsBinder.btnDesc.text = "<color=#2F8F00>"..i18NStr.NEWCAPTAIN_BTN_REDO.."</color>";
                elemsBinder.mask1:SetActive(true);
                elemsBinder.mask2:SetActive(false);
            else
                elemsBinder.btnDesc.text = "";
                elemsBinder.icon_pass:SetActive(true);
                elemsBinder.mask1:SetActive(false);
                elemsBinder.mask2:SetActive(true);
            end
            elemsBinder.got:SetActive(true);
            elemsBinder.gotMask:SetActive(true);
        else
            if taskData.action == EnumDefine.TaskActionServer.ChapterAnswer then
                elemsBinder.btnDesc.text = "<color=#2F8F00>"..i18NStr.NEWCAPTAIN_BTN_DO.."</color>";
            else
                elemsBinder.btnDesc.text = "<color=#2F8F00>"..i18NStr.NEWCAPTAIN_BTN_GO.."</color>";
            end
        end
    end
    --奖励
    ---@type Award
    local award = taskData.award[1];
    ItemHelper.UpdateItemData(elemsBinder, award, self.uiResLoaderCmptCache)
end

function M:ClickTool(gameobject,index)
    local step = self.taskModelData.taskData.steps[index];
    if step ~= nil then
        if step.status == NewerTask_State.TaskFinish then
            self.taskModelData:collectNewerStep(index-1);
        else
            if index < 3 then
                local data = {itemID=step.awards[1].itemId,num=0};
                local pos = gameobject.transform.position;
                pos.y = pos.y - 0.05;
                UIHelper.ShowView(UIViewDef.ItemTips, data, pos)
            else
                local id = step.awards[1].itemId;
                if index == 3 then
                    CommonHelper.ShowEquiPreview(id);
                elseif index == 4 then
                    UIHelper.ShowView(UIViewDef.RoleDes, nil,0,10002,EnumDefine.RoleSubViewType.RoleDes,{isShowEmoji=true},0)
                    -- UIHelper.ShowView(UIViewDef.Role, 10002, EnumDefine.RoleSubViewType.RoleDes,{isShowEmoji=true});
                elseif index == 5 then
                    self:CheckRole();
                end
            end
        end
    end
end

function M:OnUpdate( ... )

end

function M:OnShow(showHelp)
    ---@type TimerTable
    self.timerTable = TimerTable.new()
    if self.newerCaptainTaskModel.CaptainChapterData == nil then
        self.newerCaptainTaskModel:newerChallengeTask();
    else
        self:OnNewerChallengeTask();
    end
    self.needPlayTaskPointAnim = false;
    local isGuide = csharp.CryptoPrefs.GetInt("newcaptainguide",0);
    if isGuide == 0 then
        local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
        guideModel:StartSpecialGuide(1005)
        csharp.CryptoPrefs.SetInt("newcaptainguide",1);
    else
        if showHelp then
            UIHelper.ShowView(UIViewDef.NewCaptainHelp,2);
        end
    end
    --self:PlayActMusic();

    CommonHelper.GameFlowLog("activity_newcaptain_display")
end

function M:OnClickClose( ... )
    self:Close();
    self.curSelectIndex = 1;
    self.curSelectChapterRewardIndex = 1;
end

function M:CheckRole( ... )
    UIHelper.ShowView(UIViewDef.RoleSkin,1000202, 10002,0);
end

function M:CloseTips( ... )
    self.uiElemsBinder.newerSevenTaskTips:SetActive(false);
end

function M:ShowTips( ... )
    UIHelper.ShowView(UIViewDef.NewCaptainHelp);
    --UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.NEWER_TASK_TIPS2, self.uiElemsBinder.tipBtn.transform.position)
end

function M:ShowRule( )
    UIHelper.ShowView(UIViewDef.NewCaptainHelp,1);
end

--任务点状态
function M:RefreshTaskPoint( ... )
    if self.newerCaptainTaskModel.CaptainChapterData ~= nil then
        local chapterData = self.newerCaptainTaskModel.CaptainChapterData.chapters[self.curSelectChapterRewardIndex];
        if chapterData ~= nil then
            self.taskPointlistView:UpdateListData(chapterData.tasks);
        end
    end

end

--章节奖励列表
function M:RefreshRewardList()
    if self.newerCaptainTaskModel.CaptainChapterData ~= nil then
        local chapterData = self.newerCaptainTaskModel.CaptainChapterData.chapters[self.curSelectChapterRewardIndex];
        if chapterData ~= nil then
            self.chapterRewardlistView:UpdateListData(chapterData.awards);
        end
        self.timerTable:Append(function()
            self.chapterlistView:ScrollTo(self.curSelectChapterRewardIndex);
        end,0.01,1)
    end
end

--章节列表
function M:RefreshChapterList()
    if self.newerCaptainTaskModel.CaptainChapterData ~= nil then
        self.uiElemsBinder.chapterName.text = i18NStr["NEWCAPTAIN_CH"..self.curSelectChapterRewardIndex];
        local chapterData = self.newerCaptainTaskModel.CaptainChapterData.chapters;
        if chapterData ~= nil then
            self.chapterlistView:UpdateListData(chapterData);
        end
    end
end

--任务列表
function M:RefreshTaskList()
    if self.newerCaptainTaskModel.CaptainChapterData ~= nil then
        local chapterData = self.newerCaptainTaskModel.CaptainChapterData.chapters[self.curSelectChapterRewardIndex];
        if chapterData ~= nil then
            local finishedCount = 0;
            local collectCount = 0;
            for i, v in pairs(chapterData.tasks) do
                if v.status == EnumDefine.TaskStatus.Received then
                    finishedCount = finishedCount + 1;
                end
            end
            self:HideAllCollect()
            chapterData.finishedCount = finishedCount;
            self.uiElemsBinder.taskProgress.text = string.format("%d/%d",finishedCount,#chapterData.tasks);

            local realchapterData = self.newerCaptainTaskModel.CaptainChapterData.chapters[self.curSelectIndex];
            for i, v in pairs(realchapterData.tasks) do
                if v.status == EnumDefine.TaskStatus.Finish then
                    collectCount = collectCount + 1;
                end
            end
            self.tasklistView:UpdateListData(realchapterData.tasks);
            if collectCount > 1 then
                self.timerTable:Append(function()
                    self:ShowAllCollect()
                end,0.01,1)
            end
        end
    end
end

function M:CollectAllReward( ... )
    self.newerCaptainTaskModel:newerChallengeTaskAward(self.curSelectIndex-1,0,true);
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.newerChallengeTask, self.OnNewerChallengeTask)
    Event.AddSelfListener(self, NetEvt.newerChapterAnswer, self.OnNewerChapterAnswer)
    Event.AddSelfListener(self, NetEvt.newerChallengeTaskAward, self.OnNewerChallengeTaskAward)
    Event.AddSelfListener(self, InternalEvt.newerChapterTaskUpdate, self.OnNewerChallengeTaskUpdate)


    UITools.AddSelfClickHandle(self, self.uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.checkButton, self.CheckRole)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleButton, self.ShowRule)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.claimAllButton, self.CollectAllReward)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.logo.gameObject, self.ShowTestCertificate)


end

function M:ShowTestCertificate()
    --local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    --UIHelper.ShowView(UIViewDef.NewCaptainSignature,1,self.playerModel:GetUserID(),user_base_data.roleID,user_base_data.skinID,user_base_data.model,true);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
    --GameHelper.PlayDefaultBGM()
    Event.Brocast(InternalEvt.newbieAreaAnimationPlay)
end

function M:RefreshAllChapterInfo()
    self:RefreshTaskList();
    self:RefreshChapterList();
    self:RefreshTaskPoint();
    self:RefreshRewardList();

end

function M:OnNewerChallengeTask(data)
    self.curSelectIndex = self.newerCaptainTaskModel.CaptainChapterData.userChapter+1;
    if self.curSelectIndex > #self.newerCaptainTaskModel.CaptainChapterData.chapters then--所有章节已完成
        self.curSelectIndex = #self.newerCaptainTaskModel.CaptainChapterData.chapters
        if self.newerCaptainTaskModel:HasSign() ~= true then
            local user_base_data = self.playerModel:GetHomeUserBaseData(4)
            UIHelper.ShowView(UIViewDef.NewCaptainSignature,1,self.playerModel:GetUserID(),user_base_data.roleID,user_base_data.skinID,user_base_data.model,true);
        end
    end
    self.curSelectChapterRewardIndex = self.curSelectIndex;
    self:RefreshAllChapterInfo();
end

function M:OnNewerChapterAnswer(data)

end

function M:OnNewerChallengeTaskAward(data,req_data)
    local taskAwards = data.taskAward;
    local chapterAwards = data.chapterAward;
    local callback = nil;
    local signatureCallback = function()
        local user_base_data = self.playerModel:GetHomeUserBaseData(4)
        UIHelper.ShowView(UIViewDef.NewCaptainSignature,1,self.playerModel:GetUserID(),user_base_data.roleID,user_base_data.skinID,user_base_data.model,true);
    end
    local nextCallback = function()
        self:RefreshAllChapterInfo();
    end
    if chapterAwards ~= nil and #chapterAwards > 0 then
        callback = function()
            self:RefreshTaskList();
            self.needPlayTaskPointAnim = true;
            self:RefreshTaskPoint();
            self.timerTable:Append(function()
                self:PlayTaskRewardEffect(req_data.chapterId+1)
            end,0.001,1)
            self.timerTable:Append(function()
                self.curSelectIndex = self.newerCaptainTaskModel.CaptainChapterData.userChapter + 1
                self.curSelectChapterRewardIndex = self.curSelectIndex
                if self.newerCaptainTaskModel.CaptainChapterData.userChapter == #self.newerCaptainTaskModel.CaptainChapterData.chapters then--最后一章
                    self.curSelectIndex = self.newerCaptainTaskModel.CaptainChapterData.userChapter;
                    self.curSelectChapterRewardIndex = self.curSelectIndex
                    CommonHelper.ShowReward(chapterAwards,signatureCallback,"benzhangjiangli_title");
                    nextCallback();
                else
                    CommonHelper.ShowReward(chapterAwards,nextCallback,"benzhangjiangli_title");
                end
            end,0.8,1)
        end
        self.newerCaptainTaskModel:UpdateTaskStatus(req_data.chapterId+1);
        self.newerCaptainTaskModel:UpdateChapterStatus(req_data.chapterId+1);
    else
        if req_data.all ~= true then
            self.newerCaptainTaskModel:UpdateTaskStatus(req_data.chapterId+1,req_data.taskId);
        else
            self.newerCaptainTaskModel:UpdateTaskStatus(req_data.chapterId+1);
        end
        self:RefreshTaskList();

        callback = function()
            self.timerTable:Append(function()
                self.needPlayTaskPointAnim = true;
                self:RefreshTaskPoint();
            end,0.19,1)
            self.timerTable:Append(function()
                self:PlayTaskRewardEffect(req_data.chapterId+1)
            end,0.2,1)
        end
    end
    local awards = {};
    local list = {};
    for i, v in pairs(taskAwards) do
        if awards[v.itemId] == nil then
            awards[v.itemId] = v
        else
            awards[v.itemId].count = awards[v.itemId].count + v.count
        end
    end
    for i, v in pairs(awards) do
        table.insert(list, v)
    end
    CommonHelper.ShowReward(list,callback);
end

function M:OnNewerChallengeTaskUpdate(chapters)
    if chapters ~= nil then
        local needRefresh = false;
        for id, v in pairs(chapters) do
            if id + 1 == self.curSelectIndex then
                needRefresh = true;
                break
            end
        end
        if needRefresh then
            self:RefreshTaskList();
        end
    end
end

function M:PlayActMusic()
    local bg_name = "bgm_newcaptain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()

end

return M
