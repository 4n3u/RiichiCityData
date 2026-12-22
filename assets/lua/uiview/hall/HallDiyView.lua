--[[
    Copyright(c) HappyWoods
    Creator     : chase
    Date        : 2023/4/21 16:44:05
    Comment: Hall DIY
]]
local TimerTable = require "Common/TimerTable"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local sizeInit = {
	100,
	200
}

function M:ctor()
end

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
	---@type PlayerModel
	self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:InitPosData()
	local homeData = self.playerModel:GetHomeUserData()
	if self.is2DToggle then
		if homeData.skinSize2D ~= 0 and homeData.skinSize2D ~= nil then
			self.curScale2D = homeData.skinSize2D/100;
			self.curLocalPos2D = Vector3(homeData.skinX2D,homeData.skinY2D,1);
			if self.is2DToggle then
				self.uiElemsBinder.slider.value = self.curScale2D-0.5
				self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
			end
		else
			self:SetNoramlState()
		end
	else
		if homeData.skinSize ~= 0 and homeData.skinSize ~= nil then
			self.curScale = homeData.skinSize/100;
			self.curLocalPos = Vector3(homeData.skinX,homeData.skinY,1);
			if not self.is2DToggle then
				self.uiElemsBinder.slider.value = self.curScale-0.5
				self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
			end
		else
			self.uiElemsBinder.slider.value = 0.5
			if not self.is2DToggle then
				self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
			end
		end
	end
end

function M:OnShow(hallView)
	self.hallView = hallView
	self.isCanToggle = true
	local homeData = self.playerModel:GetHomeUserData()
	self.is2DToggle = homeData.is2D
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.leftVal.text = sizeInit[1]
    self.uiElemsBinder.rightVal.text = sizeInit[2]
    self:ShowRoleImg()
    self.uiElemsBinder.matchRevert:SetActive(false)
	self.uiElemsBinder.matchPreview:SetActive(false)
	self.orinHomeDataIs2D = homeData.is2D
	GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.AdjustHallRole);
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.matchPreview, self.OnClickMatchPreview)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.matchRevert, self.OnClickMatchRevert)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.revertBtn, self.OnClickRevertBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfSliderListener(self, self.uiElemsBinder.slider.gameObject, self.OnSliderChange)
	local homeData = self.playerModel:GetHomeUserData()
	self.is2DToggle = homeData.is2D
	self.toggle_comp = UIToggleComp.new(self.uiElemsBinder.toggle,self.is2DToggle, nil, function(is_select, item_info)
		self:OnToggleClick(is_select)
	end)
end

function M:OnToggleClick(is_select)
	local homeData = self.playerModel:GetHomeUserData()
	homeData.is2D = is_select
	self.is2DToggle = homeData.is2D
	self:ShowRoleImg()
end

function M:OnClickRevertBtn()
	if not self.is2DToggle then
		self.curLocalPos = self.initPos
		self.curScale = 1
		self.roleGo.transform.localPosition = self.curLocalPos
		self.uiElemsBinder.slider.value = 0.5
		self:OnSliderChange(self.uiElemsBinder.slider.gameObject,self.uiElemsBinder.slider.value)
		if self.hallView ~= nil and self.hallView.roleGo ~= nil then
			self.hallView.roleGo.transform.localPosition = self.curLocalPos
			self.hallView.roleGo.transform.localScale = self.roleGo.transform.localScale
		end
	else
		self:SetNoramlState()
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

function M:SetNoramlState()
	self.uiElemsBinder.slider.value = 0.5
	local curVal = math.ceil(sizeInit[1]+0.5*100)
	self.uiElemsBinder.sizeVal.text = curVal
	local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
	local role_id = playerModel:GetCurRoleID()
	local skin_id = playerModel:GetUseSkinID()
	local model = playerModel:GetUseModel() --使用的形态
	UIHelper.LoadRoleImg(role_id, skin_id, model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Hall)
	self.curLocalPos2D = self.uiElemsBinder.roleImg.transform.localPosition
	self.curScale2D = self.uiElemsBinder.roleImg.transform.localScale.x
	if self.hallView ~= nil then
		self.hallView.uiElemsBinder.roleImgRect.localPosition = self.curLocalPos2D
		self.hallView.uiElemsBinder.roleImgRect.transform.localScale = self.initScale2D*self.curScale2D
	end
end

function M:OnClickConfirmBtn()
	if not self.is2DToggle then
		if self.curLocalPos ~= nil then
			local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
			local skin_id = playerModel:GetUseSkinID()
			local role_id = playerModel:GetCurRoleID()
			local x = math.ceil(self.curLocalPos.x)
			local y = math.ceil(self.curLocalPos.y)
			local scale = math.ceil(self.curScale*100)
			playerModel:setRoleCoordSize(role_id,skin_id,x,y,scale)
			local homeData = playerModel:GetHomeUserData()
			homeData.skinSize = scale
			homeData.skinX = x
			homeData.skinY = y
			self:Close()
		end
	else
		if self.curLocalPos2D ~= nil then
			local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
			local skin_id = playerModel:GetUseSkinID()
			local role_id = playerModel:GetCurRoleID()
			local x2D = math.ceil(self.curLocalPos2D.x)
			local y2D = math.ceil(self.curLocalPos2D.y)
			local scale2D = math.ceil(self.curScale2D*100)
			playerModel:setRoleCoordSize(role_id,skin_id,nil,nil,nil,x2D,y2D,scale2D,true)
			local homeData = playerModel:GetHomeUserData()
			homeData.skinSize2D = scale2D
			homeData.skinX2D = x2D
			homeData.skinY2D = y2D
			self:Close()
		end
	end
end

function M:OnClickMatchPreview()
	if self.isCanToggle == false then
		return;
	end
	self.isCanToggle = false
	-- local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
	-- local skin_id = playerModel:GetUseSkinID()
	-- local role_id = playerModel:GetCurRoleID()
	-- local x = math.ceil(self.curLocalPos.x);
	-- local y = math.ceil(self.curLocalPos.y);
	-- local scale = math.ceil(self.curScale*100);
	-- local data = {roleID=role_id,skinID=skin_id,skinX=x,skinY=y,skinSize=scale};
	-- Event.Brocast(InternalEvt.SHOW_HALL_ROLE,data)
	GameModules.ModelMgr:GetModel(EModelType.Lobby):readStageClassifies()
	self.roleGo:SetActive(false);
	self.uiElemsBinder.matchRevert:SetActive(true)
	self.uiElemsBinder.matchPreview:SetActive(false)
	self.timerTable:Append(function ( ... )
		self.isCanToggle = true;
	end, 1, 1)
end

function M:OnClickMatchRevert()
	if self.isCanToggle == false then
		return;
	end
	self.isCanToggle = false
	Event.Brocast(InternalEvt.HIDE_MATCHING_VIEW)
	self.timerTable:Append(function ( ... )
		self.isCanToggle = true;
		if self.roleGo ~= nil then
			self.roleGo:SetActive(true)
		end
		self.uiElemsBinder.matchRevert:SetActive(false)
		self.uiElemsBinder.matchPreview:SetActive(true)
		self.hallView.uiElemsBinder.hallAnimator:Play("HP_Adjust_Dimension_into",0,0)
		Event.Brocast(InternalEvt.HIDE_HALL_ROLE)
	end, 1, 1)
end

function M:Formate2Num(num)
	local result = tonumber(string.format("%.2f", num))
	if result == nil or result == "" then
		result = 0
	end
	return result
end

function M:OnSliderChange(go, value)
	local curVal = math.ceil(sizeInit[1]+value*100)
	self.uiElemsBinder.sizeVal.text = curVal
	if not self.is2DToggle then
		self:CalScale()
		self:UpdateRoleScale()
	else
		self:CalScale2D()
		self:UpdateRoleScale2D()
	end
end

function M:ShowRoleImg()
	self:InitPosData()
	if not self.is2DToggle then
		self:Show3DRoleImg()
	else
		self:Show2DRoleImg()
	end
	Event.Brocast(InternalEvt.SHOW_HALL_CURROLE)
end

function M:Show3DRoleImg()
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
	self.uiElemsBinder.roleImg.gameObject:SetActive(false)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local role_id = playerModel:GetCurRoleID()
    local skin_id = playerModel:GetUseSkinID()
    local model = playerModel:GetUseModel() --使用的形态
	local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
	local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
	self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
    self.initScale = self.roleGo.transform.localScale
    self.initPos = self.roleGo.transform.localPosition
    if self.curLocalPos ~= nil then
    	self.roleGo.transform.localScale = self.initScale*self.curScale;
    	self.roleGo.transform.localPosition = self.curLocalPos;
    else
    	self.curScale = 1
		self.curLocalPos = self.initPos;
    end
    
    UITools.AddSelfOnDrag(self, self.roleGo, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:UpdateRoleScale( ... )
	if self.roleGo ~= nil then
		local nowScale = self.initScale*self.curScale;
		self.roleGo.transform.localScale = nowScale;
		if self.hallView ~= nil and self.hallView.roleGo ~= nil then
			self.hallView.roleGo.transform.localScale = nowScale;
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
end

function M:OnEndDrag( eventData )
	
end


function M:CalScale( ... )
	local value = self.uiElemsBinder.slider.value;
	self.curScale = 0.5+value;
end

function M:OnClickClose( ... )
	UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.scale_setting_tips_quit, function()
		self.playerModel:SetHomeUserData2D(self.orinHomeDataIs2D)
        self:Close()
    end,nil,nil,i18NStr.EMAIL_REGIST_BTN_NAME,i18NStr.scale_setting_cancel)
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
    Event.Brocast(InternalEvt.SHOW_HALL_ROLE)
    Event.Brocast(InternalEvt.HIDE_MATCHING_VIEW)
end


function M:Show2DRoleImg()
	--Event.Brocast(NetEvt.updateCurRoleInfo)
	UITools.RemoveSelfClickHandle(self, self.uiElemsBinder.roleImg.gameObject)
	self.initScale2D = Vector3(1,1,1)
	self.initPos2D = self.uiElemsBinder.roleImgRect.localPosition
	Event.Brocast(InternalEvt.HIDE_HALL_ROLE)
	local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
	local role_id = playerModel:GetCurRoleID()
	local skin_id = playerModel:GetUseSkinID()
	local model = playerModel:GetUseModel() --使用的形态
	UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Hall)
	self.uiElemsBinder.roleImg.gameObject:SetActive(true)
	if self.curLocalPos2D ~= nil then
		self.uiElemsBinder.roleImg.transform.localScale = self.initScale2D*self.curScale2D;
		self.uiElemsBinder.roleImg.transform.localPosition = self.curLocalPos2D;
	else
		self.curScale2D = self.uiElemsBinder.roleImg.transform.localScale.x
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

end

function M:UpdateRoleScale2D( ... )
	if self.uiElemsBinder.roleImg ~= nil then
		local nowScale = self.initScale2D*self.curScale2D;
		self.uiElemsBinder.roleImg.transform.localScale = nowScale;
		if self.hallView ~= nil then
			self.hallView.uiElemsBinder.roleImgRect.transform.localScale = nowScale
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
