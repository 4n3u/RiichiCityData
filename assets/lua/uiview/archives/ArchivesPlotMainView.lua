--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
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
---@class ArchivesPlotMainBinder
---@field mask UnityEngine.GameObject
---@field bg UnityEngine.GameObject
---@field watchButton UnityEngine.GameObject
---@field unlockButton UnityEngine.GameObject
---@field currencyIcon UnityEngine.UI.Image
---@field addBtn UnityEngine.GameObject
---@field currencyCountTxt UnityEngine.UI.Text
---@field viewList UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field plotContent UnityEngine.RectTransform
---@field plotList UnityEngine.GameObject
---@field reelItem UnityEngine.GameObject
---@field nextImg UnityEngine.UI.Image
---@field curImg UnityEngine.UI.Image
---@field currency UnityEngine.GameObject
---@field animRoot UnityEngine.Animator
---@field chapterItem UnityEngine.GameObject
---@field chapterList UnityEngine.GameObject
---@field chapterContent UnityEngine.RectTransform
---@field previousImg UnityEngine.UI.Image

---@class reelItem
---@field reelItem UnityEngine.GameObject
---@field select UnityEngine.GameObject
---@field banner1 UnityEngine.UI.Image
---@field banner2 UnityEngine.UI.Image
---@field lockOb2 UnityEngine.GameObject
---@field lockObj1 UnityEngine.GameObject


---@class chapterItem
---@field lookBtn UnityEngine.GameObject
---@field chapterCountTxt UnityEngine.UI.Text
---@field chapterNameTxt UnityEngine.UI.Text
---@field indexTxt UnityEngine.UI.Text
---@field indexImg UnityEngine.UI.Image
---@field lockObj UnityEngine.GameObject
---@field skipBtn UnityEngine.GameObject
---@field lockObj2 UnityEngine.GameObject
---@field redPoint UnityEngine.GameObject
---@field layout1 UnityEngine.RectTransform
---@field layout2 UnityEngine.RectTransform

---@class chapterData
---@field chapterId number
---@field title string
---@field desc string
---@field unLock boolean
---@field hasLook boolean
---@field isSkip boolean
---@field noLookIndex number
---@field indexStr string
function M:OnBindVariable()
    ---@type ArchivesPlotMainBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local aossier_story_reel=Configuration.aossier_story_reel

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type ArchivesModel
    self.archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)



end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.isClosing=false
    self.isSwitchView=false
    self.uiElemsBinder.reelItem:SetActive(false)
    --local cfg_item=Configuration.item_config[EnumDefine.ItemID.DossierStoryCoin]
    --self.uiElemsBinder.currencyIcon.sprite=UIHelper.LoadItemIcon(cfg_item,0,self.uiResLoaderCmptCache)
    self.plotList=SimpleListView.new(self.uiElemsBinder.plotContent,self.uiElemsBinder.reelItem,self.OnReelInit,self.OnReelUpdate,self)
    self.chapterList=SimpleListView.new(self.uiElemsBinder.chapterContent,self.uiElemsBinder.chapterItem,self.OnChapterItemInit,self.OnChapterItemUpdate,self)

    self.showType=1
    self.reelSwitchAnimType=1
    self.select_reelId=0
    self.curReelCfg=nil
    self.chapterCfgs={}
    self:RefreshCurrency()
    self.archivesModel:userStoryInfo(true)
    CommonHelper.GameFlowLog("aciton_dossier_replay_display")
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
    --UITools.AddSelfClickHandle(self,self.uiElemsBinder.addBtn,self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.unlockButton,self.OnClickUnlock)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.watchButton,self.OnClickWatch)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.currency,self.OnClickCurrencyBg)


    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self,NetEvt.userStoryInfo,self.userStoryInfo)
    Event.AddSelfListener(self,NetEvt.userUnlockStory,self.userUnlockStory)
    Event.AddSelfListener(self,NetEvt.userStoryChapterInfo,self.userStoryChapterInfo)


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.isClosing=false
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnReelInit(item_info)
    local cur_idx=item_info.data_idx;
    ---@type reelItem
    local elemsBinder=item_info.elemsBinder;
    UITools.AddSelfClickHandle(self,elemsBinder.reelItem,self.OnClickReel,item_info)

end

function M:OnReelUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type reelItem
    local elemsBinder=item_info.elemsBinder;
    --aossier_story_reel
    local reelData=data
    local reelId=data.reel_id
    local reelBannerName=self:GetReelTitle(reelData.reel_banner)
    elemsBinder.banner1.sprite=self.uiResLoaderCmptCache:LoadSprite(EResType.storyReelBanner, reelBannerName);
    elemsBinder.banner2.sprite=elemsBinder.banner1.sprite
    local isSelect=self.select_reelId == reelId
    elemsBinder.select:SetActive(isSelect)
    elemsBinder.banner1.gameObject:SetActive(not isSelect)
    local reelInfo =self.archivesModel:GetReelInfo(reelId)
    local isUnLock=reelInfo.status==1 or reelInfo.status==2
    elemsBinder.lockObj1:SetActive(not isUnLock)
    elemsBinder.lockOb2:SetActive(not isUnLock)


    self.timerTable:Append(function()
        elemsBinder.animRoot:SetActive(true)
    end,0.05* cur_idx,1)

end

function M:RefreshChapterList()
    ---@type chapterData[]
    self.chapterData={}
    local noLookCount=0
    local unLockCount=0
    for k,v in pairs(self.curReelCfg.chapter) do

        local chapterInfo=self.archivesModel:GetChapterInfo(self.curReelCfg.reel_id,v)
        --logError(string.format("chapterId:%s   status:%s",v,chapterInfo.status))
        --已解锁
        local unLock=chapterInfo.status ~=0
        --已观看
        local hasLook=chapterInfo.status==2 or chapterInfo.status==3
        --已跳过
        local isSkip=chapterInfo.status==2

        --情况一   遇到一个没有解锁的  直接停止
        --情况二   遇到两个已解锁  没有看过  直接停止
        if unLockCount>=1 or (not hasLook and noLookCount>=2) then
            break
        end
        if not hasLook then
            noLookCount=noLookCount+1
        end
        if not unLock then
            unLockCount=unLockCount+1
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
    csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.layout1)
    csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.layout2)


end

function M:ShowReel(reelId,delay)
    if reelId == 0 then
        local index=1
        for k,v in pairs(aossier_story_reel) do
            local info =self.archivesModel:GetReelInfo(v.reel_id)
            if info then
                break
            end
            index=index+1
        end
        self.curReelCfg=aossier_story_reel[index]
        self.select_reelId=self.curReelCfg.reel_id
    else
        self.curReelCfg=self:GetReelCfg(reelId)
    end
    self.plotList:ReloadDatas()
    if not delay then
        self.uiElemsBinder.curImg.sprite=self.uiResLoaderCmptCache:LoadSingleSprite(EResType.storyReelBg, self.curReelCfg.reel_bg);
        local setNextReelBg=false
        for k,v in pairs( self.reelCfgs) do
            if setNextReelBg then
                self.uiElemsBinder.previousImg.sprite=self.uiResLoaderCmptCache:LoadSingleSprite(EResType.storyReelBg, v.reel_bg);
                self.uiElemsBinder.nextImg.sprite=self.uiElemsBinder.previousImg.sprite
                break
            end
            if self.select_reelId == v.reel_id then
                setNextReelBg=true
            end

        end
    end

    local reelInfo =self.archivesModel:GetReelInfo(self.curReelCfg.reel_id)
    local isUnLock=false
    if reelInfo ==nil then
        logError("reel info is nil!! reel_id:"..tostring(self.curReelCfg.reel_id))
    else
        isUnLock=reelInfo.status==1 or reelInfo.status==2
    end
    self.uiElemsBinder.unlockButton:SetActive(not isUnLock)
    self.uiElemsBinder.watchButton:SetActive(isUnLock)


end

function M:GetReelCfg(reelId)
    for k,v in pairs(aossier_story_reel) do
        if tonumber(v.reel_id) == tonumber(reelId) then
            return v
        end
    end
    return nil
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


-----------------------事件-------------------------------------------------

function M:OnClickClose()
    if self.isClosing or self.isSwitchView then
        return;
    end
    if self.showType ==2 then
        self.isSwitchView=true
        if self.reelSwitchAnimType == 2 then
            self.reelSwitchAnimType=1
        end

        --切换回剧情卷视角
        self.uiElemsBinder.animRoot:Play("APMP_Chapter_Exit",0,0);
        self.timerTable:Append(function()
            self.showType=1
            self.isSwitchView=false
            self.uiElemsBinder.chapterList.gameObject:SetActive(false)
        end,0.35,1)
        return
    end
    if self.reelSwitchAnimType == 2 then
        --调换一下sprit
        local temSprite=self.uiElemsBinder.previousImg.sprite
        local curSprite=self.uiElemsBinder.curImg.sprite
        self.uiElemsBinder.previousImg.sprite=curSprite
        self.uiElemsBinder.nextImg.sprite=curSprite
        self.uiElemsBinder.curImg.sprite=temSprite
    end

    self.isClosing=true
    self.uiElemsBinder.animRoot:Play("ArchivesPlotMainPanel_Exit",0,0);
    self:DelayClose(0.35)
    CommonHelper.GameFlowLog("files_story_home_btn_back_click")
end
function M:OnClickBackMain()
    if self.isClosing then
        return;
    end
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_story_home_btn_home_click")
end

function M:OnClickCurrencyBg(go)
    if self.isClosing then
        return;
    end
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.DossierStoryCoin], pos)
end

function M:OnClickAddBtn()
    if self.isClosing then
        return;
    end
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
end
function M:OnClickReel(go,item_info)
    if self.isClosing then
        return;
    end
    local reelId =item_info.data.reel_id

    if self.select_reelId ==reelId then
        return
    end
    local nexCfg=self:GetReelCfg(reelId)

    if self.reelSwitchAnimType ==1 then
        self.uiElemsBinder.previousImg.sprite=self.uiResLoaderCmptCache:LoadSingleSprite(EResType.storyReelBg, nexCfg.reel_bg);
        self.uiElemsBinder.nextImg.sprite=self.uiElemsBinder.previousImg.sprite
        self.uiElemsBinder.animRoot:Play("APMP_Switch_Next",0,0);
        self.reelSwitchAnimType=2
        --logError("11111111")
    else
        self.uiElemsBinder.curImg.sprite=self.uiResLoaderCmptCache:LoadSingleSprite(EResType.storyReelBg, nexCfg.reel_bg);
        self.uiElemsBinder.animRoot:Play("APMP_Switch_Previous",0,0);
       -- logError("22222")
        self.reelSwitchAnimType=1
    end

    self.select_reelId=reelId
    self:ShowReel(reelId,true)
    CommonHelper.GameFlowLog("files_story_home_list_reel_click",reelId)


end

function M:OnClickUnlock()
    if self.isClosing then
        return;
    end

    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.DossierStoryCoin)

    if currNum <self.curReelCfg.case then
        CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10080, function()
            UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.sundryExchange)
        end)
        --CommonHelper.ShowTxtTips(i18NStr.dossier_replay_tips_unlock_insufficient)
        return
    end


    CommonHelper.ShowMessageBoxBtn2(string.format(i18NStr.dossier_replay_text_unlock,i18NStr[self.curReelCfg.reel_title]),function()
        --logError("解锁章节剧情----："..tostring(self.curReelCfg.reel_id))
        CommonHelper.GameFlowLog("files_story_unlcock_btn_no_click",self.curReelCfg.reel_id)
    end,function()

        self.archivesModel:userUnlockStory(self.curReelCfg.reel_id)
        CommonHelper.GameFlowLog("files_story_unlcock_btn_yes_click",self.curReelCfg.reel_id)
    end,nil,nil,nil,true)
    CommonHelper.GameFlowLog("files_story_home_btn_unlock_click",self.curReelCfg.reel_id)
end

function M:OnClickWatch()
    if self.isClosing then
        return;
    end
    --UIHelper.ShowView(UIViewDef.ArchivesPlotChapter,self.curReelCfg)

    if self.reelSwitchAnimType == 2 then
        --调换一下sprit
        local temSprite=self.uiElemsBinder.previousImg.sprite
        local curSprite=self.uiElemsBinder.curImg.sprite
        self.uiElemsBinder.previousImg.sprite=curSprite
        self.uiElemsBinder.nextImg.sprite=curSprite
        self.uiElemsBinder.curImg.sprite=temSprite
    end



    CommonHelper.GameFlowLog("files_story_home_btn_view_click",self.curReelCfg.reel_id)
    if self.showType ==1 then
        self.uiElemsBinder.chapterList.gameObject:SetActive(true)
        --切换回剧情卷视角
        self.uiElemsBinder.animRoot:Play("APMP_Chapter_Into",0,0);
        self.timerTable:Append(function()
            self.showType=2
        end,0.5,1)
    end

    self.archivesModel:userStoryChapterInfo(self.curReelCfg.reel_id)
end


function M:RefreshCurrency()
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.DossierStoryCoin)
    self.uiElemsBinder.currencyCountTxt.text=FormatUtil.FormatAmout7(currNum)
end
function M:userStoryInfo(data,req_data)
    self.reelCfgs={}
    for k,v in pairs(aossier_story_reel)do
        local reelInfo =self.archivesModel:GetReelInfo(v.reel_id)
        if reelInfo then
            table.insert(self.reelCfgs,v)
        end

    end
    self.plotList:UpdateListData(self.reelCfgs)
    if req_data.refreshBg then
        self:ShowReel(self.select_reelId,false)
    else
        self:ShowReel(self.select_reelId,true)
    end

end

function M:userUnlockStory(data,req_data)
    self.archivesModel:userStoryInfo(false)
end
function M:userStoryChapterInfo(data,req_data)
    self:RefreshChapterList()

end

function M:OnClickLook(go,item_info)
    if self.isClosing then
        return;
    end
    ---@type chapterData
    local data=item_info.data
    --print("观看章节剧情："..data.chapterId)
    local fileName="story_"..data.chapterId
    --CommonHelper.PlayStoryByConfig(data.fileName,self.ChapterWatchOver,true)

    local reelId=self.curReelCfg.reel_id
    local chapterInfo=self.archivesModel:GetChapterInfo(reelId,data.chapterId)
    local status=chapterInfo.status
    CommonHelper.PlayStoryByFileName(fileName,function(chapterId,isSkip)
       -- print(string.format("看完剧情:%s  是否跳过：%s",chapterId,isSkip))
        --0未解锁  1未观看  2skip完成观看 3完整观看
        local nowStatus=3
        if isSkip then
            nowStatus=2
        end
        if status ~= nowStatus and status~=3 then
            self.archivesModel:userStoryMarkView(self.curReelCfg.reel_id,chapterId,nowStatus)
        end
        self.archivesModel:userStoryChapterInfo(self.curReelCfg.reel_id)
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
    if self.isClosing then
        return;
    end
    ---@type chapterData
    local data=item_info.data
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.DossierStoryCoin)

    if currNum <self.curReelCfg.case then
        CommonHelper.ShowTxtTips(i18NStr.dossier_replay_tips_unlock_insufficient)
        return
    end

    --print("使用xxx道具进行解锁有弹窗："..data.chapterId)
    CommonHelper.ShowConfirm1(string.format(i18NStr.dossier_replay_text_unlock,i18NStr[self.curReelCfg.reel_title]),function()
        --logError("解锁章节剧情----："..tostring(self.curReelCfg.reel_id))
        self.archivesModel:userUnlockStory(self.curReelCfg.reel_id)
    end)
    CommonHelper.GameFlowLog("files_story_detail_btn_chapeter_lock_click",data.chapterId)
end

function M:OnLockTips2(go,item_info)
    if self.isClosing then
        return;
    end
    ---@type chapterData
    local data=item_info.data
    CommonHelper.ShowTxtTips(i18NStr.dossier_replay_tips_unlock_view)
    CommonHelper.GameFlowLog("files_story_detail_btn_chapeter_lock_click",data.chapterId)

end


return M
