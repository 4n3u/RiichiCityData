--[[
    %@des
]]
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local sizeInit = {
    80,
    200
}

local normalSizeSliderValue = 0.58333

--四舍五入取整，避免curScale<->skinSize的浮点误差往返被math.ceil放大成+1
local function RoundInt(num)
    return math.floor(num + 0.5)
end

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class HallDiyDesignMainDetailsViewBinder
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
    self.curTouchPos = nil;
    self.curLocalPos = nil;
    self.curScale = nil;

    self.initScale2D = Vector3(1,1,1)
    self.initPos2D = nil;
    self.curTouchPos2D = nil;
    self.curLocalPos2D = nil;
    self.curScale2D = nil;
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
end

function M:InitPosData()
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    if self.is2DToggle then
        if homeData.skinSize2D ~= 0 and homeData.skinSize2D ~= nil then
            self.curScale2D = homeData.skinSize2D/100 - 0.5
            self.curLocalPos2D = Vector3(homeData.skinX2D,homeData.skinY2D,1);
            local curSliderValue = (homeData.skinSize2D - 80) / 120
            self.uiElemsBinder.slider.value = curSliderValue
            self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
        else
            self:SetNoramlState2D()
        end
    else
        if homeData.skinSize ~= 0 and homeData.skinSize ~= nil then
            self.curScale = homeData.skinSize/100 - 0.5
            self.curLocalPos = Vector3(homeData.skinX,homeData.skinY,1);
            local curSliderValue = (homeData.skinSize - 80) / 120
            self.uiElemsBinder.slider.value = curSliderValue
            self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
        else
            self.uiElemsBinder.slider.value = normalSizeSliderValue
            self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
        end
    end
end

function M:Check2DToggleState()
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    self.is2DToggle = homeData.is2D
    if self.is2DToggle == false and self:CheckRoleLive2DExist() == false then
        self.is2DToggle = true
        Event.Brocast(InternalEvt.load_preload_spine, {self:GetCurrentResName()})
    end
end

function M:OnShow()
    self.hallView = UIHelper.FindView(UIViewDef.Hall)
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    self:Check2DToggleState();
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.leftVal.text = sizeInit[1]
    self.uiElemsBinder.rightVal.text = sizeInit[2]
    self:ShowRoleImg()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.AdjustHallRole)
    self:OnRefreshDesignData(true)
end

function M:OnRefreshData()
    self:OnRefreshDesignData()
end

function M:OnRefresh(isChangeBgm)
    self:OnRefreshDesignData(isChangeBgm)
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
function M:OnChangeHallInfo(transHomeData,isChangeRole)
    if transHomeData then
        self.hallDiyDesignModel:SetCurEditorDesignData(transHomeData)
    end
    self:Check2DToggleState();
    self:ShowRoleImg(isChangeRole)
    if isChangeRole then
        self:OnClickRevertBtn()
        self:SaveRolePos()
    end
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


    UITools.AddSelfClickHandle(self, self.uiElemsBinder.revertBtn, self.OnClickRevertBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.saveBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.saveAndUseBtn, self.OnClickConfirmBtn,true)
    UITools.AddSelfSliderListener(self, self.uiElemsBinder.slider.gameObject, self.OnSliderChange)
    Event.AddSelfListener(self, InternalEvt.OnChangeHallInfo, self.OnChangeHallInfo)

    self:Check2DToggleState();
    self.toggle_comp = UIToggleComp.new(self.uiElemsBinder.toggle,self.is2DToggle, nil, function(is_select, item_info)
        self:OnToggleClick(is_select)
    end)
end

function M:GetCurrentResName()
    local role_id = self.hallDiyDesignModel:GetCurEitorRoleID()
    local skin_id = self.hallDiyDesignModel:GetEitorUseSkinID()
    local model = self.hallDiyDesignModel:GetEitorUseModel() --使用的形态
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    return resName
end

--检测角色live2D资源是否已经下载 否则使用静态立绘
function M:CheckRoleLive2DExist()
    local resName = self:GetCurrentResName();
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
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Skin)
end

function M:OnClickChangeRoleBtn()
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Role)
end

function M:OnToggleClick(is_select)
    if is_select == false and self:CheckRoleLive2DExist() == false then
        is_select = true
        self.toggle_comp:SetSelect(true);
        Event.Brocast(InternalEvt.load_preload_spine, {self:GetCurrentResName()})
        CommonHelper.ShowTips(i18NStr.Resource_download_state_3)
    end
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    homeData.is2D = is_select
    self.is2DToggle = homeData.is2D
    self:ShowRoleImg()
    self:OnClickRevertBtn()
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_static")
end

function M:OnClickRevertBtn()
    if not self.is2DToggle then
        self.curLocalPos = self.initPos
        self.curScale = 1
        self.roleGo.transform.localPosition = self.curLocalPos
        self.uiElemsBinder.slider.value = normalSizeSliderValue
        self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
        if self.hallView ~= nil and self.hallView.roleGo ~= nil then
            self.hallView.roleGo.transform.localPosition = self.curLocalPos
            self.hallView.roleGo.transform.localScale = self.roleGo.transform.localScale
        end
    else
        self:SetNoramlState2D()
        --[[self.curLocalPos2D = self.initPos2D
        self.curScale2D = 1
        self.uiElemsBinder.roleImgRect.localPosition = self.curLocalPos2D
        self.uiElemsBinder.slider.value = 0.5
        self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
        if self.hallView ~= nil and self.hallView.roleGo ~= nil then
            self.hallView.uiElemsBinder.roleImgRect.localPosition = self.curLocalPos2D
            self.hallView.uiElemsBinder.roleImgRect.localScale = self.uiElemsBinder.roleImgRect.localScale
        end]]
    end

end

function M:SetNoramlState2D()
    self.uiElemsBinder.slider.value = normalSizeSliderValue
    local curVal = math.ceil(sizeInit[1]+70)
    self.uiElemsBinder.sizeVal.text = curVal
    local role_id = self.hallDiyDesignModel:GetCurEitorRoleID()
    local skin_id = self.hallDiyDesignModel:GetEitorUseSkinID()
    local model = self.hallDiyDesignModel:GetEitorUseModel() --使用的形态
    UIHelper.LoadRoleImg(role_id, skin_id, model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Hall)
    self.curLocalPos2D = self.uiElemsBinder.roleImg.transform.localPosition
    --local roleInitScale2D = self.uiElemsBinder.roleImg.transform.localScale.x
    self.initScale2D = Vector3(1,1,1)
    self.curScale2D = 1
    if self.hallView ~= nil then
        self.hallView.uiElemsBinder.roleImgRect.localPosition = self.curLocalPos2D
        self.hallView.uiElemsBinder.roleImgRect.transform.localScale = self.initScale2D*self.curScale2D
    end
end

function M:OnClickConfirmBtn(go,isSaveAndUse)
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_confirm")
    local cureditorDesignData = self.hallDiyDesignModel:GetCurEditorDesignData()

    if not self.is2DToggle then
        if self.curLocalPos ~= nil then
            local x = math.ceil(self.curLocalPos.x)
            local y = math.ceil(self.curLocalPos.y)
            local scale = RoundInt((self.curScale + 0.5)*100)
            cureditorDesignData.skinSize = scale
            cureditorDesignData.skinX = x
            cureditorDesignData.skinY = y
            cureditorDesignData.is2D = false
            if self.ParentView.isDesignNewDesign then
                self.hallDiyDesignModel:addHomePage(cureditorDesignData,isSaveAndUse)
            else
                self.hallDiyDesignModel:editHomePage(cureditorDesignData,isSaveAndUse)
            end
            self.ParentView.isSaveAndUse = isSaveAndUse
            self:Close()
        end
    else
        if self.curLocalPos2D ~= nil then
            local x2D = math.ceil(self.curLocalPos2D.x)
            local y2D = math.ceil(self.curLocalPos2D.y)
            local scale2D = RoundInt((self.curScale2D + 0.5)*100)
            cureditorDesignData.skinSize2D = scale2D
            cureditorDesignData.skinX2D = x2D
            cureditorDesignData.skinY2D = y2D
            cureditorDesignData.is2D = true
            if self.ParentView.isDesignNewDesign then
                self.hallDiyDesignModel:addHomePage(cureditorDesignData,isSaveAndUse)
            else
                self.hallDiyDesignModel:editHomePage(cureditorDesignData,isSaveAndUse)
            end
            self.ParentView.isSaveAndUse = isSaveAndUse
            self:Close()
        end
    end
end

function M:Formate2Num(num)
    local result = tonumber(string.format("%.2f", num))
    if result == nil or result == "" then
        result = 0
    end
    return result
end

function M:OnSliderChange(go, value)
    local curVal = RoundInt(sizeInit[1]+value*120)
    self.uiElemsBinder.sizeVal.text = curVal

    if self.is2DToggle then
        --self:CalScale2D()
        self.curScale2D = curVal/100 - 0.5
        self:UpdateRoleScale2D(curVal)
    else
        --self:CalScale()
        self.curScale = curVal/100 - 0.5
        self:UpdateRoleScale(curVal)
    end
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_scale")
end

function M:ShowRoleImg(isChangeRole)
    self:InitPosData()
    if not self.is2DToggle then
        self:Show3DRoleImg(isChangeRole)
    else
        self:Show2DRoleImg(isChangeRole)
    end
    self:SaveRolePos()
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    Event.Brocast(InternalEvt.SHOW_HALL_CURROLE,homeData)
end

function M:Show3DRoleImg(isChangeRole)
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    self.uiElemsBinder.roleImg.gameObject:SetActive(false)
    local role_id = self.hallDiyDesignModel:GetCurEitorRoleID()
    local skin_id = self.hallDiyDesignModel:GetEitorUseSkinID()
    local model = self.hallDiyDesignModel:GetEitorUseModel() --使用的形态
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
    self.initScale = self.roleGo.transform.localScale
    self.initPos = self.roleGo.transform.localPosition
    self.initPos.z = 0
    if isChangeRole then --如果发现改了角色，那么修改当前位置缓存
        self.curLocalPos =  self.roleGo.transform.localPosition
    end
    if self.curLocalPos ~= nil then
        self.curLocalPos.z = 0
        self.roleGo.transform.localScale = self.initScale*self.curScale;
        self.roleGo.transform.localPosition = self.curLocalPos;
    else
        self.curScale = 1
        self.curLocalPos = self.initPos;
    end

    UITools.AddSelfOnDrag(self, self.roleGo, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:UpdateRoleScale( curVal )
    if self.roleGo ~= nil then
        local nowScale = self.initScale*self.curScale;
        self.roleGo.transform.localScale = nowScale;
        if self.hallView ~= nil and self.hallView.roleGo ~= nil then
            self.hallView.roleGo.transform.localScale = nowScale;
        end
        if curVal then
            local curEditorData = self.hallDiyDesignModel:GetCurEditorDesignData()
            curEditorData.skinSize = curVal
        end
    end
end

function M:OnDrag(eventData)
    local b,startPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleNode, eventData.pressPosition)
    local a,nowPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleNode, eventData.position)
    local offset = nowPos - startPos;
    offset.z = 0;
    local pos = self.curTouchPos + offset;
    self.roleGo.transform.localPosition = pos;
    self.curLocalPos = pos;
    if self.hallView ~= nil and self.hallView.roleGo ~= nil then
        self.hallView.roleGo.transform.localPosition = pos;
    end
end

function M:OnBeginDrag( eventData )
    self.curTouchPos = self.roleGo.transform.localPosition;
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_location")
end

function M:OnEndDrag( eventData )
    self:SaveRolePos()
end

function M:SaveRolePos()
    local cureditorDesignData = self.hallDiyDesignModel:GetCurEditorDesignData()
    if not self.is2DToggle then
        if self.curLocalPos ~= nil then
            local x = math.ceil(self.curLocalPos.x)
            local y = math.ceil(self.curLocalPos.y)
            local scale = RoundInt((self.curScale + 0.5)*100)
            cureditorDesignData.skinSize = scale
            cureditorDesignData.skinX = x
            cureditorDesignData.skinY = y
            cureditorDesignData.is2D = false
        end
    else
        if self.curLocalPos2D ~= nil then
            local x2D = math.ceil(self.curLocalPos2D.x)
            local y2D = math.ceil(self.curLocalPos2D.y)
            local scale2D = RoundInt((self.curScale2D + 0.5)*100)
            cureditorDesignData.skinSize2D = scale2D
            cureditorDesignData.skinX2D = x2D
            cureditorDesignData.skinY2D = y2D
            cureditorDesignData.is2D = true
        end
    end
end

function M:CalScale( ... )
    local value = self.uiElemsBinder.slider.value;
    self.curScale = 0.5+value;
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
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end


function M:Show2DRoleImg(isChangeRole)
    --Event.Brocast(NetEvt.updateCurRoleInfo)
    UITools.RemoveSelfClickHandle(self, self.uiElemsBinder.roleImg.gameObject)
    --self.initScale2D = Vector3(1,1,1)
    self.initPos2D = self.uiElemsBinder.roleImgRect.localPosition
    Event.Brocast(InternalEvt.HIDE_HALL_ROLE)

    local role_id = self.hallDiyDesignModel:GetCurEitorRoleID()
    local skin_id = self.hallDiyDesignModel:GetEitorUseSkinID()
    local model = self.hallDiyDesignModel:GetEitorUseModel() --使用的形态
    UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Hall)
    --local roleInitScale2D = self.uiElemsBinder.roleImg.transform.localScale.x
    self.initScale2D = Vector3(1,1,1)
    self.uiElemsBinder.roleImg.gameObject:SetActive(true)

    if isChangeRole then --如果发现改了角色，那么修改当前位置缓存
        self.curLocalPos2D =  self.uiElemsBinder.roleImg.transform.localPosition
    end
    if self.curLocalPos2D ~= nil then
        self.uiElemsBinder.roleImg.transform.localScale = self.initScale2D*self.curScale2D;
        self.uiElemsBinder.roleImg.transform.localPosition = self.curLocalPos2D;
    else
        self.curScale2D = 1
        self.curLocalPos2D = self.uiElemsBinder.roleImg.transform.localPosition
    end
    UITools.AddSelfOnDrag(self, self.uiElemsBinder.roleImg.gameObject, self.OnDrag2D,self.OnBeginDrag2D,self.OnEndDrag2D)
end

function M:OnDrag2D(eventData)
    local b,startPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleImgRoot, eventData.pressPosition)
    local a,nowPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleImgRoot, eventData.position)
    local offset = nowPos - startPos;
    offset.z = 0;
    local pos = self.curTouchPos2D + offset;
    self.uiElemsBinder.roleImg.transform.localPosition = pos;
    self.curLocalPos2D = pos;
    if self.hallView ~= nil and self.hallView.roleGo ~= nil then
        self.hallView.uiElemsBinder.roleImgRect.transform.localPosition = pos;
    end
end

function M:OnBeginDrag2D( eventData )
    self.curTouchPos2D = self.uiElemsBinder.roleImg.transform.localPosition;
end

function M:OnEndDrag2D( eventData )
    self:SaveRolePos()
end

function M:UpdateRoleScale2D( curVal )
    if self.uiElemsBinder.roleImg ~= nil then
        local nowScale = self.initScale2D*self.curScale2D;
        self.uiElemsBinder.roleImg.transform.localScale = nowScale;
        if self.hallView ~= nil then
            self.hallView.uiElemsBinder.roleImgRect.transform.localScale = nowScale
        end
        if curVal then
            local curEditorData = self.hallDiyDesignModel:GetCurEditorDesignData()
            curEditorData.skinSize2D = curVal
        end
    end
end

function M:CalScale2D( ... )
    local value = self.uiElemsBinder.slider.value
    self.curScale2D = value+0.5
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