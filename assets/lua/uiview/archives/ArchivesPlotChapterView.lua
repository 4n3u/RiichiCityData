--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ArchivesPlotChapterBinder
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field logo UnityEngine.UI.Image
---@field nextImg UnityEngine.UI.Image
---@field curImg UnityEngine.UI.Image
---@field addBtn UnityEngine.GameObject
---@field currencyValueTxt UnityEngine.GameObject
---@field currencyIcon UnityEngine.GameObject
---@field chapterList UnityEngine.GameObject
---@field chapterContent UnityEngine.RectTransform
---@field chapterItem UnityEngine.GameObject



function M:OnBindVariable()
    ---@type ArchivesPlotChapterBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------


function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type ArchivesModel
    self.archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
end

function M:OnShow(reelCfg)
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.chapterItem:SetActive(false)
    self.curReelCfg=reelCfg
    local titleName=self:GetReelTitle(reelCfg.reel_title)
    self.uiElemsBinder.logo.sprite=self.uiResLoaderCmptCache:LoadSprite(EResType.storyReelTitle,titleName)
    self.uiElemsBinder.logo:SetNativeSize()
    self.uiElemsBinder.curImg.sprite=self.uiResLoaderCmptCache:LoadSingleSprite(EResType.storyReelBg, self.curReelCfg.reel_bg);
    self.chapterCfgs={}
    self.chapterList=SimpleListView.new(self.uiElemsBinder.chapterContent,self.uiElemsBinder.chapterItem,self.OnChapterItemInit,self.OnChapterItemUpdate,self)
    self.archivesModel:userStoryChapterInfo(reelCfg.reel_id)
    self:RefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.currency,self.OnClickCurrencyBg)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self,NetEvt.userStoryChapterInfo,self.userStoryChapterInfo)
    Event.AddSelfListener(self,NetEvt.userStoryMarkView,self.userStoryMarkView)
    Event.AddSelfListener(self,NetEvt.userUnlockStory,self.userUnlockStory)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:RefreshChapterList()
    ---@type chapterData[]
    self.chapterData={}
    local noLookCount=0
    for k,v in pairs(self.curReelCfg.chapter) do

        local chapterInfo=self.archivesModel:GetChapterInfo(self.curReelCfg.reel_id,v)
        --logError(string.format("chapterId:%s   status:%s",v,chapterInfo.status))
        --已解锁
        local unLock=chapterInfo.status ~=0
        --已观看
        local hasLook=chapterInfo.status==2 or chapterInfo.status==3
        --已跳过
        local isSkip=chapterInfo.status==2

        --情况一   遇到没有解锁的  直接停止
        --情况二   遇到两个已解锁  没有看过  直接停止
        if not unLock or (not hasLook and noLookCount>=2) then
           break
        end
        if not hasLook then
            noLookCount=noLookCount+1
        end
        local storyFile,fileName=self:GetStoryFile(v)
        local chapterLink=Configuration.story_chapter_link[v]
        ---@type chapterData
        local data={
            chapterId=v,
            title=storyFile.title,
            desc=storyFile.desc,
            indexStr=chapterLink.chapter_index,
            unLock=unLock,
            hasLook=hasLook,
            isSkip=isSkip,
            noLookIndex=noLookCount
        }
        table.insert(self.chapterData,data)

    end
    self.chapterList:UpdateListData(self.chapterData)
end

function M:OnChapterItemInit(item_info)
    local cur_idx=item_info.data_idx;
    ---@type chapterItem
    local elemsBinder=item_info.elemsBinder;
    UITools.AddSelfClickHandle(self,elemsBinder.lookBtn,self.OnClickLook,item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.lockObj,self.OnLockTips,item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.lockObj2,self.OnLockTips2,item_info)


end

---@param data chapterData
function M:OnChapterItemUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type chapterItem
    local elemsBinder=item_info.elemsBinder;

    elemsBinder.skipBtn.gameObject:SetActive(data.isSkip)
    elemsBinder.chapterNameTxt.text=i18NStr[data.title]
    elemsBinder.chapterCountTxt.text=tostring(index)
    elemsBinder.lockObj:SetActive(not data.unLock)
    elemsBinder.lockObj2:SetActive(data.noLookIndex==2)
    elemsBinder.redPoint:SetActive(not data.hasLook and not elemsBinder.lockObj.activeSelf and not elemsBinder.lockObj2.activeSelf)
    elemsBinder.chapterCountTxt.text=string.format(i18NStr["dossier_replay_text_chapter"],data.indexStr)

end

function M:GetStoryFile(storyId)
    local fileName="story_"..storyId
    local lan_file_name=fileName
    local story_cfg=self.chapterCfgs[fileName]

    if story_cfg ==nil then
        story_cfg = Configuration.GetStoryConfig(fileName)
        if story_cfg then

            local lan_code = "null"
            local lan = LocalizationUtil.GetLanguage()
            if lan == LanguageType.English then
                lan_code = "en"
            end
            if lan == LanguageType.ChineseSimplified then
                lan_code = "chs"
            end

            if lan == LanguageType.ChineseTraditional then
                lan_code = "cn"
            end

            if lan == LanguageType.Korean then
                lan_code = "ko"
            end
            if story_cfg.lan_set and story_cfg.lan_set[lan_code] then
                lan_file_name = fileName.."_"..lan_code
                story_cfg = Configuration.GetStoryConfig(lan_file_name)
            end
            self.chapterCfgs[fileName]=story_cfg
        end
    end
   return story_cfg,fileName
end
function M:GetReelTitle(title)
    local lanTitle=title
    local lan_code = "null"
    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        lan_code = "en"
    end
    if lan == LanguageType.ChineseSimplified then
        lan_code = "chs"
    end

    if lan == LanguageType.ChineseTraditional then
        lan_code = "cn"
    end

    if lan == LanguageType.Korean then
        lan_code = "ko"
    end
    if lan == LanguageType.Japanese then
        lan_code = "jp"
    end
    if lan_code ~="null" then
        lanTitle=title.."_"..lan_code
    end
    return lanTitle
end


-----------------------事件-------------------------------------------------

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("files_story_detail_btn_back_click")
end
function M:OnClickBackMain()
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.ArchivesPlotMain)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_story_detail_btn_home_click")
end

function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.DossierStoryCoin], pos)
end

function M:OnClickLook(go,item_info)
    ---@type chapterData
    local data=item_info.data
    --print("观看章节剧情："..data.chapterId)
    local fileName="story_"..data.chapterId
   --CommonHelper.PlayStoryByConfig(data.fileName,self.ChapterWatchOver,true)

    local reelId=self.curReelCfg.reel_id
    local chapterInfo=self.archivesModel:GetChapterInfo(reelId,data.chapterId)
    local status=chapterInfo.status
   CommonHelper.PlayStoryByFileName(fileName,function(chapterId,isSkip)
       print(string.format("看完剧情:%s  是否跳过：%s",chapterId,isSkip))
       --0未解锁  1未观看  2skip完成观看 3完整观看
       local nowStatus=3
       if isSkip then
           nowStatus=2
       end
       if status ~= nowStatus and status~=3 then
           self.archivesModel:userStoryMarkView(self.curReelCfg.reel_id,chapterId,nowStatus)
       end

   end,true,true);

    if status ==2 then
        CommonHelper.GameFlowLog("files_story_detail_btn_chapeter_skip_click",data.chapterId)
    elseif status == 3 then
        CommonHelper.GameFlowLog("files_story_detail_btn_chapeter_normal_click",data.chapterId)
    else
        CommonHelper.GameFlowLog("files_story_detail_btn_chapeter_unview_click",data.chapterId)
    end

end



function M:OnLockTips(go,item_info)
    ---@type chapterData
    local data=item_info.data
    --print("使用xxx道具进行解锁有弹窗："..data.chapterId)
    CommonHelper.ShowConfirm(string.format(i18NStr.dossier_replay_text_unlock,i18NStr[self.curReelCfg.reel_title]),function()
        logError("解锁章节剧情----："..tostring(self.curReelCfg.reel_id))
        self.archivesModel:userUnlockStory(self.curReelCfg.reel_id)
    end)
    CommonHelper.GameFlowLog("files_story_detail_btn_chapeter_lock_click",data.chapterId)
end

function M:OnLockTips2(go,item_info)
    ---@type chapterData
    local data=item_info.data
    CommonHelper.ShowConfirm(i18NStr.dossier_replay_tips_unlock_view)
    CommonHelper.GameFlowLog("files_story_detail_btn_chapeter_lock_click",data.chapterId)

end

function M:OnClickAddBtn()
    --UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
end

function M:RefreshCurrency()
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.DossierStoryCoin)
    self.uiElemsBinder.currencyValueTxt.text=FormatUtil.FormatAmout7(currNum)
end

function M:userStoryChapterInfo(data,req_data)
    self:RefreshChapterList()

end

function M:userStoryMarkView(data,req_data)
    self.archivesModel:userStoryChapterInfo(self.curReelCfg.reel_id)
end

function M:userUnlockStory(data,req_data)
    self.archivesModel:userStoryChapterInfo(self.curReelCfg.reel_id)
end
return M
