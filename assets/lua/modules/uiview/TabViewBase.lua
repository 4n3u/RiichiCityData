--[[
    Copyright(c) LanwuGame
    Creator     : liaoguobiao
    Date        : 4/27/2020
    Comment: UI导航视图类 管理导航按钮与子视图关系
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TabViewBase = class(UIViewBase)

function TabViewBase:ctor()
    log("TabViewBase:ctor")
end

function TabViewBase:InitTabView(tabsRootGo, tabSucceedFunc)
    self.TabSucceedFunc = tabSucceedFunc
    local tmpTabsRootTrans = tabsRootGo.transform
    self.TabBtns = {}
    self.TabIdx2View = {}

    for i = 0, tmpTabsRootTrans.childCount - 1 do
        local tmpTabTrans = tmpTabsRootTrans:GetChild(i)
        local tmpTabNormal = tmpTabTrans:Find("NormalGo")
        local tmpTabActive = tmpTabTrans:Find("ActiveGo")
        self.TabBtns[i] = {NormalGo = tmpTabNormal.gameObject, ActiveGo = tmpTabActive.gameObject}
        UITools.AddSelfClickHandle(self, tmpTabTrans.gameObject, self.OnClickTabBtn, i)
    end
end

function TabViewBase:SetTabViewShowParam(showParam)
    self.tabViewShowParam = showParam
end

function TabViewBase:AddTabRelation(tabIdx, uiView)
    if self.TabIdx2View == nil then
        self.TabIdx2View = {}
    end

    self.TabIdx2View[tabIdx] = uiView
end

function TabViewBase:OnClickTabBtn(go, index)
    self:SwitchTab(index)
end

function TabViewBase:SwitchTab(tabIdx, isForce)
    if self.CurrentTabIdx == tabIdx and not isForce then
        return
    end

    if self.TabBtns ~= nil then
        for k,v in pairs(self.TabBtns) do
            if not IsNil(v.NormalGo) then
                v.NormalGo:SetActive(k ~= tabIdx)
            end

            if not IsNil(v.ActiveGo) then
                v.ActiveGo:SetActive(k == tabIdx)
            end
        end
    end
    
    if self.TabIdx2View then
        for k,v in pairs(self.TabIdx2View) do
            if k ~= tabIdx then
                v:Close()
            end
        end

        if self.TabIdx2View[tabIdx] then
            self.TabIdx2View[tabIdx]:Show(self.tabViewShowParam)
        end
    end
    
    self.CurrentTabIdx = tabIdx

    if self.TabSucceedFunc ~= nil then
        self.TabSucceedFunc(self, tabIdx)
    end
    
end

return TabViewBase