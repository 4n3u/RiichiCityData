--[[
    %@des
]]
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local HallDiyDesignRoleChangeCmp = require "UIView/HallDiyDesign/HallDiyDesignRoleChangeCmp"

local M = class(UIViewBase)
local sizeInit = {
    80,
    200
}

local cache_vec3 = Vector3.New(0, 0, 0)

local normalSizeSliderValue = 0.58333

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class HallDiyDesignMainDoubleDetailsViewBinder
---@field changeEffBtn UnityEngine.GameObject
---@field changeBGMBtn UnityEngine.GameObject
---@field changeHallBgBtn UnityEngine.GameObject
---@field changeSkinBtn UnityEngine.GameObject
---@field changeRoleBtn UnityEngine.GameObject
---@field saveBtn UnityEngine.GameObject
---@field revertBtn UnityEngine.GameObject
---@field toggle UnityEngine.GameObject
---@field rootAnimRoot UnityEngine.RectTransform
---@field roleImgRect UnityEngine.RectTransform
---@field roleNode UnityEngine.RectTransform
---@field roleImg UnityEngine.UI.Image
---@field slider UnityEngine.UI.Slider
---@field sizeVal UnityEngine.UI.Text
---@field leftVal UnityEngine.UI.Text
---@field rightVal UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type HallDiyDesignMainDetailsViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.prefabLoader = PrefabLoader.new()
    self.initPos = nil;
    self.initScale = 1;
    self.viceInitScale = 1
    self.curTouchPos = nil;
    self.curLocalPos = nil;
    self.curScale = nil;

    self.viceInitScale2D = cache_vec3:Set(1,1,1)
    self.initScale2D = cache_vec3:Set(1,1,1)
    self.initPos2D = nil;
    self.curTouchPos2D = nil;
    self.curLocalPos2D = nil;
    self.curScale2D = nil;
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    --主雀士操作组件
    self.mainRoleChangeCmp = HallDiyDesignRoleChangeCmp.new(self,self.uiElemsBinder)
    --副雀士操作组件
    self.viceRoleChangeCmp = HallDiyDesignRoleChangeCmp.new(self,self.uiElemsBinder,true)

    local roleCanvasGroups1 = {}
    local roleCanvasGroups2 = {}
    local canvasGroup1_1 = LuaUtil.GetOrAddComponent(self.uiElemsBinder.roleImgRoot.gameObject.transform, typeof("UnityEngine.CanvasGroup"))
    local canvasGroup1_2 = LuaUtil.GetOrAddComponent(self.uiElemsBinder.roleNode.gameObject.transform, typeof("UnityEngine.CanvasGroup"))
    local canvasGroup2_1 = LuaUtil.GetOrAddComponent(self.uiElemsBinder.roleImgRoot2.gameObject.transform, typeof("UnityEngine.CanvasGroup"))
    local canvasGroup2_2 = LuaUtil.GetOrAddComponent(self.uiElemsBinder.roleNode2.gameObject.transform, typeof("UnityEngine.CanvasGroup"))
    table.insert(roleCanvasGroups1, canvasGroup1_1)
    table.insert(roleCanvasGroups1, canvasGroup1_2)
    table.insert(roleCanvasGroups2, canvasGroup2_1)
    table.insert(roleCanvasGroups2, canvasGroup2_2)

    self.roleCanvasGroups1 = roleCanvasGroups1
    self.roleCanvasGroups2 = roleCanvasGroups2
end


function M:Check2DToggleState()
    local mainRoleChangeCmp = self:GetCurRoleChangeCmp()
    self.is2DToggle = mainRoleChangeCmp:Check2DToggleState()
    local otherChangeCmp = self:GetOtherRoleChangeCmp()
    otherChangeCmp:Check2DToggleState()
end

function M:OnShow(isVice)
    self.isVice = isVice
    self.hallView = UIHelper.FindView(UIViewDef.Hall)
    self:Check2DToggleState();
    self.toggle_comp:SetSelect(self.is2DToggle)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.leftVal.text = sizeInit[1]
    self.uiElemsBinder.rightVal.text = sizeInit[2]
    self:ShowRoleImg()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.AdjustHallRole)
    self:OnRefreshDesignData(true)
    self:RefershRoleCanvasGroup()
    self:RefershRoleChangeShow()
end

function M:OnRefreshData()
    self:OnRefreshDesignData()
end

function M:OnRefresh(isChangeBgm)
    self:OnRefreshDesignData(isChangeBgm)
    self:RefershRoleChangeShow()
end

function M:OnRefreshDesignData(isChangeBgm)
    local item_config = Configuration.item_config
    local hallBgInfo = self.hallDiyDesignModel:GetCurEitorItemInfo(EnumDefine.ItemType.HallBg)
    local hallBgmInfo = self.hallDiyDesignModel:GetCurEitorItemInfo(EnumDefine.ItemType.HallBGM)
    local hallEffInfo = self.hallDiyDesignModel:GetCurEitorItemInfo(EnumDefine.ItemType.SceneEffect)
    local clickEffInfo = self.hallDiyDesignModel:GetCurEitorItemInfo(EnumDefine.ItemType.ClickEff)
    local hallBgmId_cfg = item_config[hallBgmInfo.ItemID]
    local hallEffId_cfg = item_config[hallEffInfo.ItemID]
    local clickEffId_cfg = item_config[clickEffInfo.ItemID]
    local isLive2dBg = GameHelper.IsLive2dBg(hallBgInfo.ItemID)
    self.uiElemsBinder.live2dBgFlag:SetActive(false)
    self.uiElemsBinder.limitBgFlag:SetActive(isLive2dBg)
    self.uiElemsBinder.changeHallBgBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("HallDiyDesignMain","hall_diy_bg_"..hallBgInfo.ItemID)
    self.uiElemsBinder.curBgmImg.sprite = self.uiResLoaderCmptCache:LoadItem(hallBgmId_cfg.icon)
    self.uiElemsBinder.curEffImg.sprite = self.uiResLoaderCmptCache:LoadItem(hallEffId_cfg.icon)
    self.uiElemsBinder.curClickEffImg.sprite = self.uiResLoaderCmptCache:LoadItem(clickEffId_cfg.icon)
    self.uiElemsBinder.curBgmImg:SetNativeSize()
    self.uiElemsBinder.curEffImg:SetNativeSize()
    self.uiElemsBinder.curClickEffImg:SetNativeSize()
    self.uiElemsBinder.curBgmRadomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",self.hallDiyDesignModel:GetAudioPlayModelImg(hallBgmInfo.Model))
    if hallBgmInfo.Model > 0 then
        self.uiElemsBinder.curBgmRadomFlagText.text = #hallBgmInfo.RandItemIDs
    else
        self.uiElemsBinder.curBgmRadomFlagText.text = ""
    end
    if isChangeBgm then
        local bg_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.HallBGM,hallBgmInfo.ItemID)
        if not SoundManager.IsPlayBgMusic(bg_name) then
            SoundManager.PlayBgMusic(bg_name)
        end
    end
end

--改变大厅的预设信息
function M:OnChangeEditorRoleInfo(transHomeData,isChangeRole,isVice)
    if transHomeData then
        self.hallDiyDesignModel:SetCurEditorDesignData(transHomeData)
    end
    self:Check2DToggleState();

    if isChangeRole then
        --主雀士完全重置参数后加载新的雀士皮肤
        local roleChangeCmp = self:GetRoleChangeCmpByFlag(isVice)
        roleChangeCmp:ResetLoadRole()
    else
        self:ReloadRoleInfoByEditorData()
    end
    --在编辑界面中改变完位置了发事件给主界面刷新
    Event.Brocast(InternalEvt.OnChangeHallInfo,transHomeData)
    if isChangeRole then
        Event.Brocast(InternalEvt.OnChangeHallBgInfo,transHomeData)
    end
    --[[self:RefershShowRoleImg(isChangeRole)
    if isChangeRole then
        self:OnClickRevertBtn()
        self:SaveRolePos()
    end]]
    --self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeClickEffBtn, self.OnClickChangeClickEffBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeEffBtn, self.OnClickChangeEffBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeBGMBtn, self.OnClickChangeBGMBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeHallBgBtn, self.OnCliCkchangeHallBgBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeSkinBtn, self.OnClickChangeSkinBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeRoleBtn, self.OnClickChangeRoleBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeEditorRoleBtn, self.OnClickExChangeRoleBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.leftChangeRoleBtn, self.OnClickChangeEditorRoleBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.rightChangeRoleBtn, self.OnClickChangeEditorRoleBtn)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.revertBtn, self.OnClickRevertBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.saveBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.saveAndUseBtn, self.OnClickConfirmBtn,true)
    UITools.AddSelfSliderListener(self, self.uiElemsBinder.slider.gameObject, self.OnSliderChange)
    Event.AddSelfListener(self, InternalEvt.OnChangeEditorRoleInfo, self.OnChangeEditorRoleInfo)
    --Event.AddSelfListener(self, InternalEvt.OnChangeHallInfo, self.OnChangeEditorRoleInfo)


    self:Check2DToggleState()
    self.toggle_comp = UIToggleComp.new(self.uiElemsBinder.toggle,self.is2DToggle, nil, function(is_select, item_info)
        self:OnToggleClick(is_select)
    end)
end

function M:GetCurrentResName()
    local role_id = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    local skin_id = self.hallDiyDesignModel:GetEitorUseSkinID(self.isVice)
    local model = self.hallDiyDesignModel:GetEitorUseModel(self.isVice) --使用的形态
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    return resName
end

--检测角色live2D资源是否已经下载 否则使用静态立绘
function M:CheckRoleLive2DExist()
    local resName = self:GetCurrentResName()
    if CommonHelper.CheckRoleSpineExist(resName) then
        return true
    end
    return false
end

function M:OnClickChangeClickEffBtn()
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.ClickEff)
end

function M:OnClickChangeEffBtn()
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.HallEff)
end

function M:OnClickChangeBGMBtn()
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.HallBgm)
end

function M:OnCliCkchangeHallBgBtn()
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.HallBg)
end

function M:OnClickChangeSkinBtn()
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Skin,self.isVice)
end

function M:OnClickChangeRoleBtn()
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Role,self.isVice)
end

--点击后代表操作主/副雀士
function M:OnClickChangeEditorRoleBtn()
    self.isVice = not self.isVice
    local cmp = self:GetCurRoleChangeCmp()
    cmp:OnClickChangeEditorRoleBtn()
    self:RefershRoleCanvasGroup()
    self:RefershRoleChangeShow()
end

--点击后主副互换
function M:OnClickExChangeRoleBtn()
    local cureditorDesignData = self.hallDiyDesignModel:GetCurEditorDesignData()
    ---@type HallDiyDesignData
    local orignDesignData = TableUtil.DeepCopy(cureditorDesignData)
    cureditorDesignData.viceIs2D = orignDesignData.is2D
    cureditorDesignData.viceSkinSize = orignDesignData.skinSize
    cureditorDesignData.viceSkinX = orignDesignData.skinX
    cureditorDesignData.viceSkinY = orignDesignData.skinY
    cureditorDesignData.viceSkinSize2D = orignDesignData.skinSize2D
    cureditorDesignData.viceSkinX2D = orignDesignData.skinX2D
    cureditorDesignData.viceSkinY2D = orignDesignData.skinY2D
    cureditorDesignData.viceRoleID = orignDesignData.roleID
    cureditorDesignData.viceSkinID = orignDesignData.skinID
    cureditorDesignData.viceModel = orignDesignData.model

    cureditorDesignData.is2D = orignDesignData.viceIs2D
    cureditorDesignData.skinSize = orignDesignData.viceSkinSize
    cureditorDesignData.skinX = orignDesignData.viceSkinX
    cureditorDesignData.skinY = orignDesignData.viceSkinY
    cureditorDesignData.skinSize2D = orignDesignData.viceSkinSize2D
    cureditorDesignData.skinX2D = orignDesignData.viceSkinX2D
    cureditorDesignData.skinY2D = orignDesignData.viceSkinY2D
    cureditorDesignData.roleID = orignDesignData.viceRoleID
    cureditorDesignData.skinID = orignDesignData.viceSkinID
    cureditorDesignData.model = orignDesignData.viceModel

    --items里面的参数也要一起变化
    cureditorDesignData.items[1] = orignDesignData.items[2]
    cureditorDesignData.items[1].IsVice = false
    cureditorDesignData.items[2] = orignDesignData.items[1]
    cureditorDesignData.items[2].IsVice = true

    self.hallDiyDesignModel:SetCurEditorDesignData(cureditorDesignData)
    self.isVice = not self.isVice
    self:ClearRoleShow()
    self:Check2DToggleState()
    self:ReloadRoleInfoByEditorData()
    self:RefershRoleCanvasGroup()
    self:RefershRoleChangeShow()
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    Event.Brocast(InternalEvt.OnChangeHallInfo,homeData,nil,true)
    Event.Brocast(InternalEvt.OnChangeHallBgInfo,homeData)
end

--刷新主副雀士变更后的界面显示
function M:RefershRoleChangeShow()
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    local roleID = self.isVice and homeData.viceRoleID or homeData.roleID
    local skinID = self.isVice and homeData.viceSkinID or homeData.skinID
    local model = self.isVice and homeData.viceModel or homeData.model
    local roleName = CommonHelper.GetRoleDefaultNickNameHallMain(roleID,skinID,model)
    local preName = self.isVice and i18NStr.Lobby_Custom_Two_Minor_Button or i18NStr.Lobby_Custom_Two_Main_Button
    self.uiElemsBinder.changeRoleName.text = string.format("%s·%s",preName,roleName)
    self.uiElemsBinder.changeEditorRoleDesc.text = self.isVice and i18NStr.Lobby_Custom_Two_Main_Button or i18NStr.Lobby_Custom_Two_Minor_Button
end

function M:RefershRoleCanvasGroup()
    local mainRoleFlag = self.isVice and 0 or 1
    for i,canvasGroupCmp in pairs(self.roleCanvasGroups1) do
        FunctionUtil.SetCanvasGroupBlocksRaycasts(canvasGroupCmp, mainRoleFlag == 1)
    end
    for i,canvasGroupCmp in pairs(self.roleCanvasGroups2) do
        FunctionUtil.SetCanvasGroupBlocksRaycasts(canvasGroupCmp, mainRoleFlag == 0)
    end
end

function M:OnToggleClick(is_select)
    local cmp = self:GetCurRoleChangeCmp()
    cmp:OnToggleClick(is_select)
end

function M:OnClickRevertBtn()
    local cmp = self:GetCurRoleChangeCmp()
    cmp:OnClickRevertBtn()
end

function M:GetCurEditorHallRoleGo()
    local roleGo
    if self.hallView ~= nil then
        if self.isVice then
            roleGo = self.hallView.roleGo2
        else
            roleGo =  self.hallView.roleGo
        end
    end
    return roleGo
end

function M:GetCurEditorRoleGo()
    local roleGo
    if self.isVice then
        roleGo = self.roleGo2
    else
        roleGo = self.roleGo
    end
    return roleGo
end

function M:OnClickConfirmBtn(go,isSaveAndUse)
    local roleChangeCmp = self:GetCurRoleChangeCmp()
    roleChangeCmp:OnClickConfirmBtn(go,isSaveAndUse)
end

function M:Formate2Num(num)
    local result = tonumber(string.format("%.2f", num))
    if result == nil or result == "" then
        result = 0
    end
    return result
end

function M:OnSliderChange(go, value)
    local curRoleCmp = self:GetCurRoleChangeCmp()
    curRoleCmp:OnSliderChange(go, value)
end

function M:GetCurRoleChangeCmp()
    if self.isVice then
        return self.viceRoleChangeCmp
    else
        return self.mainRoleChangeCmp
    end
end

function M:GetRoleChangeCmpByFlag(isVice)
    if isVice then
        return self.viceRoleChangeCmp
    else
        return self.mainRoleChangeCmp
    end
end


function M:GetOtherRoleChangeCmp()
    if self.isVice then
        return self.mainRoleChangeCmp
    else
        return self.viceRoleChangeCmp
    end
end

function M:ClearRoleShow()
    local otherChangeCmp = self:GetOtherRoleChangeCmp()
    local roleChangeCmp = self:GetCurRoleChangeCmp()
    otherChangeCmp:ClearRoleShow()
    roleChangeCmp:ClearRoleShow()
end

--第一次进入界面刷新的时候用，初始化+刷新角色
function M:ShowRoleImg(isChangeRole)
    --新建双雀士方案第一次进来不加载副雀士
    if not self.ParentView.isNewDesign then
        local otherChangeCmp = self:GetOtherRoleChangeCmp()
        otherChangeCmp:ShowRoleImg(isChangeRole,true)
    end
    local roleChangeCmp = self:GetCurRoleChangeCmp()
    roleChangeCmp:ShowRoleImg(isChangeRole)
end

--改变角色或者皮肤信息时用，只刷新和初始化主雀士
function M:RefershShowRoleImg(isChangeRole)
    local otherChangeCmp = self:GetOtherRoleChangeCmp()
    otherChangeCmp:ReloadRole()
    local roleChangeCmp = self:GetCurRoleChangeCmp()
    roleChangeCmp:ShowRoleImg(isChangeRole)
end

function M:ReloadRoleInfoByEditorData()
    local otherChangeCmp = self:GetOtherRoleChangeCmp()
    otherChangeCmp:ReloadRoleInfoByEditorData()
    local roleChangeCmp = self:GetCurRoleChangeCmp()
    roleChangeCmp:ReloadRoleInfoByEditorData(true)
end


function M:SaveRolePos()
    local roleChangeCmp = self:GetCurRoleChangeCmp()
    roleChangeCmp:SaveRolePos()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    if self.roleGo2 ~= nil then
        FunctionUtil.destroy(self.roleGo2)
        self.roleGo2 = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

return M