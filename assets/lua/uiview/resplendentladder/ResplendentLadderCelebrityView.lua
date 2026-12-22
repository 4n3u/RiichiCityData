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
---@class ResplendentLadderCelebrityBinder
---@field animRoot UnityEngine.GameObject
---@field close_Button UnityEngine.GameObject
---@field piyoList UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field sItem UnityEngine.GameObject
---@field item1 UnityEngine.GameObject

---@class SItem
---@field ldi UnityEngine.GameObject
---@field rdi UnityEngine.GameObject
---@field icon1 UnityEngine.UI.Image
---@field icon2 UnityEngine.UI.Image
---@field logo UnityEngine.GameObject


---@class noRole
---@field roleIcon UnityEngine.Component
---@field nameText UnityEngine.UI.Text
---@field qh_Button UnityEngine.GameObject
---@field avatar UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type ResplendentLadderCelebrityBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local cache_vec2 = Vector3.New(0, 0)

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.themeList=SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.sItem,self.OnSItemItemInit,self.OnSItemUpdate,self)
    self.uiElemsBinder.sItem.gameObject:SetActive(false)
    ---@type ResplendentLadderModel
    self.celebrityModel=GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)

end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.celebrityModel:dazzlingHallOfFameRsp()
    --self.celebrityData=TableUtil.TableDeepCopy(sRoleIds)

    self.noChangeRoleMask={}
    --for k,v in pairs(self.celebrityData) do
    --    self.noChangeRoleMask[k]=false
    --end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.close_Button,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.dazzlingHallOfFame, self.OnShowRoles)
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

------------------------事件-------------------------

function M:OnClickClose()
    self:Close();
end

function M:OnSItemItemInit(item_info,params,index)
    local cur_idx=index
    ---@type SItem
    local elemsBinder=item_info.elemsBinder;
    local showL=cur_idx % 2 ==1
    elemsBinder.ldi:SetActive(showL)
    elemsBinder.rdi:SetActive(not showL)
    elemsBinder.icon1.sprite=self.uiResLoaderCmptCache:LoadAtlasSpr("ShiningLadderCelebrityPanel","center_piyolist_item2_icon_s"..cur_idx)
    elemsBinder.icon2.sprite=elemsBinder.icon1.sprite
end

function M:OnClickNickName(go,userId)
    UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
end

function M:OnSItemUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type SItem
    local elemsBinder=item_info.elemsBinder;
    elemsBinder.root:SetActive(false)
    self.timerTable:Append(function()
        elemsBinder.root:SetActive(true)
    end,0.05* cur_idx,1)

    local sIndex=cur_idx
    elemsBinder.logo.gameObject:SetActive(cur_idx == 1);

    local roles=elemsBinder.roles
    for i = 1, #roles do

        local rolesIndex=i
        ---@type noRole
        local roleItem=CommonHelper.GetUIElemBinder(roles[rolesIndex])
        local roleId=data.roles[rolesIndex]
        UITools.AddSelfClickHandleSafe(self,roleItem.nickName.gameObject,self.OnClickNickName,data.userIds[rolesIndex])
        roleItem.nameText.text= i18NStr["role_name_" .. data.roles[rolesIndex]]
        if data.nicknames[rolesIndex] then
            roleItem.rankInfo:SetActive(true)
            roleItem.nickName.text = data.nicknames[rolesIndex]
            roleItem.fansDesc.text = i18NStr.DAZZLING_DREAMS_HALLOFFAME_TOP1;
        else
            roleItem.rankInfo:SetActive(false)
        end

        if i == 1 then
            local showSpecialSkin=self.noChangeRoleMask[sIndex] and self.noChangeRoleMask[sIndex] or false
            local topOneRoleSpecialSkin = self.celebrityModel:GetTopOneRoleSpecialSkin();
            local skinId=topOneRoleSpecialSkin[sIndex] and topOneRoleSpecialSkin[sIndex] or 0
            if showSpecialSkin then
                UIHelper.LoadRoleImg(roleId, skinId,nil, self.uiResLoaderCmptCache, roleItem.avatar, EnumDefine.ShowRolePanel.FriendRoomReady)
                roleItem.icon.gameObject:SetActive(true)
            else
                UIHelper.LoadRoleImg(roleId, 0,nil, self.uiResLoaderCmptCache, roleItem.avatar, EnumDefine.ShowRolePanel.FriendRoomReady)
                roleItem.icon.gameObject:SetActive(false)
            end

            if roleItem.qh_Button then
                local isShow_qhBtn = skinId ~= 0 and index ~= 1
                roleItem.qh_Button:SetActive(isShow_qhBtn)
                if skinId ~= 0 then
                    UITools.RemoveSelfClickHandle(self,roleItem.qh_Button)
                    UITools.AddSelfClickHandle(self,roleItem.qh_Button,function()
                        showSpecialSkin=self.noChangeRoleMask[sIndex] and self.noChangeRoleMask[sIndex] or false
                        if  not showSpecialSkin then
                            roleItem.icon.gameObject:SetActive(true)
                            UIHelper.LoadRoleImg(roleId, skinId,nil, self.uiResLoaderCmptCache, roleItem.avatar, EnumDefine.ShowRolePanel.FriendRoomReady)
                        else
                            roleItem.icon.gameObject:SetActive(false)
                            UIHelper.LoadRoleImg(roleId, 0,nil, self.uiResLoaderCmptCache, roleItem.avatar, EnumDefine.ShowRolePanel.FriendRoomReady)
                        end
                        self.noChangeRoleMask[sIndex]=not showSpecialSkin
                    end)
                end
            end

        else
            UIHelper.LoadRoleImg(roleId, 0,nil, self.uiResLoaderCmptCache, roleItem.avatar, EnumDefine.ShowRolePanel.FriendRoomReady)
        end

    end
end


function M:OnShowRoles(data,req_data)

    self.celebrityData= { }
    --收到服务器返回当前最新赛季的结果后  添加到固定配置后面
    for k,v in pairs(data.roleIDs) do
        if #v > 0 then
            table.insert(self.celebrityData,{roles=v,nicknames=data.firstNickname[k],userIds=data.firstUserIDs[k]})
        end
    end

    for k,v in pairs(self.celebrityData) do
        self.noChangeRoleMask[k]=false
    end

    self.themeList:UpdateListData(self.celebrityData)
end

return M
