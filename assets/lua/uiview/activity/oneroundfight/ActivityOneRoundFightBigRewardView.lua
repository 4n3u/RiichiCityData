--[[
    Copyright(c) HappyWoods
    Creator     : chase.chen
    Date        : 2023/7/9 18:17:15
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local box_config = 
{
    [1]={name=i18NStr.item_name_10036,icon="common_icon_10036",dayLimit=true},
    [2]={name=i18NStr.item_name_34005,icon="common_icon_owl_01_bold",dayLimit=false},
    [3]={name=i18NStr.item_name_34006,icon="common_icon_cardback_01_bold",dayLimit=false},
}
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.oneRoundFightModel = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)

end

--[[
0 require commontars::HuSizeType            sizeType;
1 require vector<commontars::ItemBriefInfo> itemList;
2 require int                               awardMultiple; // 奖励倍数，放大10倍
]]
function M:OnShow(data,back_handler)
    self.back_handler = back_handler
    self.resultData = data;
    SoundManager.Play("superjackpot", SoundType.UI)
    self:RefreshDataView()
end

function M:RefreshDataView( ... )
    local award = self.resultData.itemList[1]
    if award ~= nil then
        if award.itemID == EnumDefine.ItemID.OwlCoin then
            self.uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFightReward", "yijuzhan_img_maobi")
            self.uiElemsBinder.animator:Play("AORFBR_Panel_1",0,0)
        else
            self.uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFightReward", "yijuzhan2_jackpot_icon_2")
            self.uiElemsBinder.animator:Play("AORFBR_Panel_2",0,0)
        end
        self.uiElemsBinder.icon:SetNativeSize()
        self.uiElemsBinder.count.text = "x"..award.num
    end
end

--订阅事件
function M:OnInitEvent()
   
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.maskGo,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.back_handler then
        self.back_handler()
        self.back_handler = nil
    end
end

--界面销毁
function M:OnDestroy()
end


function M:OnClickClose()
    -- self.uiElemsBinder.animator:Play("close_common")
    -- self:DelayClose(GameParam.NormalPopDelayTime)
    self:Close()
end

function M:OnClickMask()
    -- self.uiElemsBinder.animator:Play("close_common")
    -- self:DelayClose(GameParam.NormalPopDelayTime)
    self:Close()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

       
end

return M
