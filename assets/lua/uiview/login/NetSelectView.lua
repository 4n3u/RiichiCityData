local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local NetColor = {
	[1] = Color.New(161/255,224/255,80/255,1),
	[2] = Color.New(253/255,233/255,62/255,1),
	[3] = Color.New(253/255,62/255,89/255,1),
	[4] = Color.New(191/255,201/255,216/255,1),
}
local M = class(UIViewBase);
function M:ctor( ... )
	self.netBinder = {};
	self.bestIpIndex = 0;
	self.waitSelectIPIndex=0;
	self.hadSelect = false;
end

function M:OnInit(viewGo)
   self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow()
	self.timerTable = TimerTable.new()
	self.curSelectIndex = csharp.CryptoPrefs.GetInt("net_select_index", 1);
 	self:CreateNetList();
 	--if self.hadSelect == false then
 	--	AppInfo.CheckBestIPByAverage(true,self.NetResponse,self.NetResponse,self);
 	--else
 		AppInfo.CheckBestIPByAverage(false,self.NetResponse,self.NetResponse,self);
 	--end
end

function M:GetNetLevel( delay )
	if delay <= 0.15 then
		return 1;
	elseif delay <= 0.3 then
		return 2;
	elseif delay <= 1 then
		return 3;
	end
	return 4;
end

function M:NetResponse(isSuccess,ip,delay,isAllFinish)
	if self.timerTable == nil then
		return;
	end
	self.curSelectIndex = csharp.CryptoPrefs.GetInt("net_select_index", 1);
	local index = AppInfo.GetIpIndex(ip);
	if index and self ~= nil and self.netBinder ~= nil then
		local uiBinder = self.netBinder[index];
		if uiBinder then
			--print("delay ",delay);
			if isSuccess then
				if index ~= self.curSelectIndex then
					uiBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline");
					uiBinder.lineName.text = string.format(i18NStr.NET_LINE,index);
				else
					uiBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline_currentlyselect");
					uiBinder.lineName.text = string.format(i18NStr.NET_LINE,index)..i18NStr.NET_SELECT;
				end
				log("AppInfo.bestIP %s %s",AppInfo.bestIP,ip);
				if AppInfo.bestIP == ip then
					uiBinder.tag:SetActive(true);
					self.bestIpIndex = index;
				end
				local level = self:GetNetLevel(delay);
				uiBinder.state.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_icon_signal_0"..level);
				uiBinder.state:SetNativeSize();
				uiBinder.ping.color = NetColor[level];
				if delay > 0.5 then
					uiBinder.ping.text = "500ms";
				else
					uiBinder.ping.text = math.floor(delay*1000).."ms";
				end
			else
				if index ~= self.curSelectIndex then
					uiBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline_una");
					uiBinder.lineName.text = string.format(i18NStr.NET_LINE,index);
				else
					uiBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline");
					uiBinder.lineName.text = string.format(i18NStr.NET_LINE,index)..i18NStr.NET_SELECT;
				end
	    		uiBinder.state.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_icon_signal_05");
	    		uiBinder.state:SetNativeSize();
				uiBinder.ping.text = "";
				uiBinder.ping.color = NetColor[4];
			end
		end
	end
end

function M:CreateNetList( ... )
	local ipList = AppInfo.GetCurIpConfigs();
	for k,v in pairs(ipList) do
		local prefab = FunctionUtil.newObject(self.uiElemsBinder.netItem,self.uiElemsBinder.netList);
	    prefab.transform.localEulerAngles = Vector3.zero;
	    prefab.transform.localScale = Vector3.one;
	    prefab:SetActive(true);
	    UITools.AddSelfClickHandle(self, prefab, self.OnClickNet,k);
	    self.netBinder[k] = CommonHelper.GetUIElemBinder(prefab);
	    local uiBinder = self.netBinder[k];
	    uiBinder.tag:SetActive(false);
	    uiBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline_una");
	    uiBinder.state.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_icon_signal_03");
	    uiBinder.state:SetNativeSize();
	    uiBinder.lineName.text = string.format(i18NStr.NET_LINE,k);
	    LocalizationUtil.UpdateUILanguage(uiBinder);
	end
	self.uiElemsBinder.netItem:SetActive(false);
	self:RefreshSelectState();
end

function M:RefreshSelectState( ... )
	local ipList = AppInfo.GetCurIpConfigs();
	local ipDelay = AppInfo.GetIpDelayInfo();
	for k,v in pairs(self.netBinder) do
		if k == self.curSelectIndex then
			v.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline_currentlyselect");
			v.lineName.text = string.format(i18NStr.NET_LINE,k)..i18NStr.NET_SELECT;
		else
			local ip = ipList[k];
			if ipDelay[ip] ~= nil and ipDelay[ip] >= 999 then
				v.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline_una");
			else
				v.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Login, "login_frame_networkline");
			end
			v.lineName.text = string.format(i18NStr.NET_LINE,k);
		end
	end
end

function M:ChooseIp( index )
	if self.curSelectIndex == index then
		return
	end
	AppInfo.SetIPInfo(index);
	self.curSelectIndex = index;
	csharp.CryptoPrefs.SetInt("net_select_index", index);
	self:RefreshSelectState();
	self.hadSelect = true;
	Event.Brocast(InternalEvt.UPDATE_NET_LINE);
	end

function M:ShowConfirmAlert( index )
	self.waitSelectIPIndex = index;
	self:ChangeView(2)
end

function M:OnClickNet( target,index )
	print("OnClickNet ",index);
	if self.bestIpIndex ~= index and self.bestIpIndex ~= 0 then
		self:ShowConfirmAlert(index);
	else
		self:ChooseIp(index);
	end
	
end

function M:CancelSelect( ... )
	self.waitSelectIPIndex = 0;
	self:ChangeView(1)
end

function M:ConfirmSelect( ... )
	if self.waitSelectIPIndex ~= 0 then
		self:ChooseIp(self.waitSelectIPIndex)
	end
	self.waitSelectIPIndex = 0;
	self:ChangeView(1)
end

function M:ChangeView(stage)
	if stage == 1 then
		self.uiElemsBinder.confirmAnimator:Play("CloseSwitch_common")
		self.timerTable:Append(function()
			self.uiElemsBinder.netSelectNode:SetActive(true)
			self.uiElemsBinder.confirmWindow:SetActive(false)
			self.uiElemsBinder.netSelectNodeAnimator:Play("OpenSwitch_common")
		end,0.2,1)
	elseif stage == 2 then
		self.uiElemsBinder.netSelectNodeAnimator:Play("CloseSwitch_common")
		self.timerTable:Append(function()
			self.uiElemsBinder.netSelectNode:SetActive(false)
			self.uiElemsBinder.confirmWindow:SetActive(true)
			self.uiElemsBinder.confirmAnimator:Play("OpenSwitch_common")
		end,0.2,1)
	end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.netCloseBtn, self.OnClickClose)
	UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.fold, self.CancelSelect)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.oK, self.ConfirmSelect)
end

function M:OnClickClose()
	self.uiElemsBinder.animator:Play("close_common")
	self:DelayClose(GameParam.NormalPopDelayTime)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

function M:OnClose()
	self.waitSelectIPIndex = 0;
	if self.timerTable ~= nil then
		self.timerTable:Clear()
		self.timerTable = nil
	end
end

--界面销毁
function M:OnDestroy()

end

return M;