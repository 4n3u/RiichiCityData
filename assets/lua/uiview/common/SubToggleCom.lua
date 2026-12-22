local M = class();
local cache_vec3 = Vector3.New(0, 0, 0)
local offsetY = 0;
local tweenTime = 0.2;
local TimerTable = require "Common/TimerTable"
function M:ctor(toggleList,onToggle,handler,mainTagColor,subTagColor)
	self.toggleList = toggleList;
	self.onToggle = onToggle;
	self.handler = handler;
	self.tabList = {};
	self.selectMainIndex=0;
	self.selectSubIndex=0;
	self.subTagColor = subTagColor;
	self.mainTagColor = mainTagColor;
	self.timerTable = TimerTable.new();
	self.disableSubTags = {};
	self:Init();
end

function M:Init( ... )
	for k,v in pairs(self.toggleList) do
		local mainBinder = CommonHelper.GetUIElemBinder(v);
		local data = {mainBinder=mainBinder,main=nil,sub=nil,isFold=true,subInitPos=nil};
		data.main = CommonHelper.GetUIElemBinder(mainBinder.main);
		data.main.rect = mainBinder.main:GetComponent("RectTransform");
		UITools.AddSelfClickHandle(self, mainBinder.main, self.OnClickMainToggle,k);
		if mainBinder.subList ~= nil then
			data.sub = {};
			data.subInitPos = {};
			for _,subGo in pairs(mainBinder.subList) do
				UITools.AddSelfClickHandle(self,subGo, self.OnClickSubToggle,{mainIndex=k,subIndex=_});
				data.sub[_] = CommonHelper.GetUIElemBinder(subGo);
				data.sub[_].rect = subGo:GetComponent("RectTransform");
				data.subInitPos[_] = subGo.transform.localPosition;
			end
		end
		self.tabList[k] = data;
		self:RefreshLayout();
	end
end

function M:DisableSubTags(main,sub)
	if self.disableSubTags[main] == nil then
		self.disableSubTags[main] = {};
	end
	self.disableSubTags[main][sub]=1;
	self:RefreshLayout();
end

function M:EnableSubTags(main,sub)
	if self.disableSubTags[main] ~= nil then
		self.disableSubTags[main][sub] = nil;
	end
	self:RefreshLayout();
end

function M:RefreshSelectState( ... )
	for k,v in pairs(self.tabList) do
		if k == self.selectMainIndex then
			v.main.select:SetActive(true);
			v.main.name_txt.color = self.mainTagColor[1];
			v.main.unSelectTag:SetActive(false);
			v.main.selectTag:SetActive(true);
			if v.sub ~= nil then
				if v.isFold == true then
					v.main.unFold:SetActive(false);
					v.main.fold:SetActive(true);
				else
					v.main.unFold:SetActive(true);
					v.main.fold:SetActive(false);
				end
			end
		else
			v.main.select:SetActive(false);
			v.main.unSelectTag:SetActive(true);
			v.main.selectTag:SetActive(false);
			v.main.name_txt.color = self.mainTagColor[2];
		end
		if self.selectSubIndex ~= 0 then
			if v.sub == nil then
				v.main.select:SetActive(false);
			else
				for _,subBinder in pairs(v.sub) do
					if k ~= self.selectMainIndex then
						subBinder.select:SetActive(false);
						subBinder.name_txt.color = self.subTagColor[2];
					else
						if _ == self.selectSubIndex then
							subBinder.select:SetActive(true);
							subBinder.name_txt.color = self.subTagColor[1];
						else
							subBinder.select:SetActive(false);
							subBinder.name_txt.color = self.subTagColor[2];
						end
					end
				end
			end
		end
	end
end

--折叠其他页签
function M:FoldOtherTag(index)
	for k,v in pairs(self.tabList) do
		if index ~= k then
			v.isFold = true;
		end
	end
end

function M:OnClickMainToggle(go,index)
	self:FoldOtherTag(index);
	if self.tabList[index].sub ~= nil then
		local data = self.tabList[index];
		data.isFold = not data.isFold;
		if self.selectMainIndex ~= index then
			self.selectMainIndex = index;
			self.selectSubIndex = 1;
			self.onToggle(self.handler,self.selectMainIndex,self.selectSubIndex);
		end
	else
		self.selectMainIndex = index;
		self.selectSubIndex = 0;
		self.onToggle(self.handler,index,0);
	end
	self:RefreshSelectState();
	self:RefreshLayout();
end

function M:OnClickSubToggle(go,data)
	self.selectMainIndex = data.mainIndex;
	self.selectSubIndex = data.subIndex;
	if self.disableSubTags[self.selectMainIndex] ~= nil and self.disableSubTags[self.selectMainIndex][self.selectSubIndex] == 1 then
		return;
	end
	self.onToggle(self.handler,data.mainIndex,data.subIndex);
	self:RefreshSelectState();
end

function M:SelectTag(mainIndex,subIndex)
	if self.tabList[mainIndex].sub ~= nil then
		local data = self.tabList[mainIndex];
		data.isFold = false;
		self.selectMainIndex = mainIndex;
		self.selectSubIndex = subIndex;
		self:RefreshLayout();
		self:RefreshSelectState();
	else
		self.selectMainIndex = mainIndex;
		self.selectSubIndex = 0;
		self:RefreshSelectState();
	end
end

function M:HideAllSubTag( main )
	if self.tabList[main] ~= nil then
		local mainbinder = self.tabList[main];
		local subs = mainbinder.sub;
		if subs ~= nil then
			mainbinder.sub = nil;
			mainbinder.main.unFold:SetActive(false);
			mainbinder.main.fold:SetActive(false);
			mainbinder.main.arrow:SetActive(false);
		end
	end
end

function M:UpdateTagDesc(mainIndex,subIndex,txt)
	local mainbinder = self.tabList[mainIndex];
	local subs = mainbinder.sub;
	if subs ~= nil then
		for k,v in pairs(subs) do
			if k == subIndex then
				v.name_txt.text = txt;
			end
		end
	end
end

function M:HideSubTag(main,subIndex,refresh)
	if self.tabList[main] ~= nil then
		local mainbinder = self.tabList[main];
		local subs = mainbinder.sub;
		if subs ~= nil then
			table.remove(subs,subIndex);
			if #subs <= 0 then
				self.tabList[main].sub = nil;
				mainbinder.main.unFold:SetActive(false);
				mainbinder.main.fold:SetActive(false);
				mainbinder.main.arrow:SetActive(false);
			end
			if refresh then
				self:RefreshLayout();
			end
		end
	end
end

--刷新布局
function M:RefreshLayout( ... )
	self.timerTable:StopAll();
	local initY=0;
	for k,v in pairs(self.tabList) do
		local curHeight=0;
		local tab = self.toggleList[k].transform;
		local localPos = tab.localPosition;
		local dstPos = cache_vec3:Set(localPos.x, initY, 0);
		tab:DOLocalMove(dstPos,tweenTime);
		--tab.localPosition = cache_vec3:Set(localPos.x, initY, 0);
		local mainHeight = v.main.rect.rect.size.y;
		if v.sub ~= nil then
			for _,subBinder in pairs(v.sub) do
				local subTran = v.mainBinder.subList[_].transform;
				if v.isFold == false then
					v.mainBinder.subList[_]:SetActive(true);
					local subHeight = subBinder.rect.rect.size.y;
					subTran:DOScaleY(1,tweenTime);
					subTran:DOLocalMove(v.subInitPos[_],tweenTime);
					mainHeight = mainHeight + subHeight;
				else
					local tween = subTran:DOScaleY(0.01,tweenTime);
					subTran:DOLocalMove(v.subInitPos[1],tweenTime);
					self.timerTable:Append(function()
				        subTran.gameObject:SetActive(false);
				    end, tweenTime,1);
				end
				if self.disableSubTags[k] ~= nil and self.disableSubTags[k][_] == 1 then
					subTran.gameObject:SetActive(false);
				end
			end
		end
		curHeight = curHeight + mainHeight+offsetY;
		initY = initY-curHeight;
	end
end

return M;