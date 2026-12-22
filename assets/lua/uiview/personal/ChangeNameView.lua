--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/22 19:18:27
    Comment: 修改昵称界面
]]
local TimerTable = require "Common/TimerTable"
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

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function()
        if self.uiElemsBinder.inputField.isFocused then
            self.uiElemsBinder.inputField.placeholder.text = ""
        else
            self.uiElemsBinder.inputField.placeholder.text = i18NStr.CHANGENAME_INPUT_DEFAULT
        end
    end,0.3,-1)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.bagpackModel = bagpackModel
    self.uiElemsBinder.itemNum.text = ""
    --刷新一次道具数量
    bagpackModel:ReqItemData(EnumDefine.ItemID.ChangeNameCard)
    self:UpdateChangeNameCard()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.updateNickname, self.OnUpdateNickname)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.userCheckContent, self.OnUserCheckContent)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()

    local num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.ChangeNameCard)
    if num <= 0 then
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.CHANGE_NAME_ITEM_LACK, function()
            UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.sundryExchange)
        end)
        return
    end

    local nickname_str = self.uiElemsBinder.inputField.text
    --去掉名字前後空格
    if nickname_str ~= nil then
        nickname_str = FormatUtil.Trim(nickname_str)
    end
        
    if nickname_str == nil or nickname_str == "" then
        CommonHelper.ShowTips(i18NStr.CHANGENAME_TIPS_INPUT_ERR)
        return
    end

    if self:GetStrByte(nickname_str) > 16 then
        CommonHelper.ShowTips(i18NStr.CHANGENAME_INPUT_DEFAULT)
        return
    end

    GameModules.ModelMgr:GetModel(EModelType.Player):userCheckContent(nickname_str)
    --GameModules.ModelMgr:GetModel(EModelType.Player):updateNickname(nickname_str)
end

function M:UpdateChangeNameCard()
    local num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.ChangeNameCard)
    self.uiElemsBinder.haveNum.text = string.format(i18NStr.CHANGENAME_HAVE_NAME.."<color=#34C1E7>%s</color>)",num)
end

function M:OnUserCheckContent(data,req_data)
    if data and data.code ~= 0 then
        self.uiElemsBinder.errorTips.gameObject:SetActive(true)
        self.uiElemsBinder.errorTips.text = i18NStr["error_code_"..data.code]
        return
    end

    local contentStr = data.data
    if contentStr and contentStr ~= "" then
        CommonHelper.ShowMessageBoxBtn2(string.format(i18NStr.CHANGENAME_DOUBLE_CHECK,contentStr),function()
            end,function()
            GameModules.ModelMgr:GetModel(EModelType.Player):updateNickname(contentStr)
        end)
    end
end

function M:OnUpdateNickname(success, data, req_data)
    if not success then
        if data and data.code then
            self.uiElemsBinder.errorTips.gameObject:SetActive(true)
            self.uiElemsBinder.errorTips.text = i18NStr["error_code_"..data.code]
        end
        return
    end
    CommonHelper.ShowTips(i18NStr.CHANGENAME_TIPS_SUCCESS)
    self:Close()
end

function M:OnUserItemList(data, req_data)
    self:UpdateChangeNameCard()
end

function M:OnBuyProduct()
    self.bagpackModel:ReqItemData(EnumDefine.ItemID.ChangeNameCard)
end

--计算实际上Byte是错误的
function M:GetStrByte(str1) 

   local count = 0
   local i = 1 
   while true do 
     local c = string.sub(str1,i,i)
     local b = string.byte(c)
    if b > 128 then
       i = i + 3
       count = count + 2
    else
        i = i + 1
        count = count + 1
    end
    if i > #str1 then
        break
    end
    end
    return count
end


function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title_txt.text = i18NStr.CHANGENAME_TITLE
    uiElemsBinder.ok_txt.text  = i18NStr.CHANGENAME_BTN_OK
    uiElemsBinder.inputField.placeholder.text = i18NStr.CHANGENAME_INPUT_DEFAULT
    uiElemsBinder.needName.text = i18NStr.CHANGENAME_NEED_NAME
    uiElemsBinder.desText.text = i18NStr.PROFILE_EDIT_NICKNAME_HINT
end

return M
