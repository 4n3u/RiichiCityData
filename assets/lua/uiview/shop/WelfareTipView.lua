--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/30 19:19:17
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(is_from_shop)

    local point_configs = {
        [1] = {orgin = 80,to = 6},
        [2] = {orgin = 400,to = 30},
        [3] = {orgin = 850,to = 60},
        [4] = {orgin = 1700,to = 130},
        [5] = {orgin = 2700,to = 198},
        [6] = {orgin = 4500,to = 328},
        [7] = {orgin = 10000,to = 648}
    }

    local pack_configs = {
        [1] = {id = 31046,img = "basics_egg", point = 15,scale=1},
        [2] = {id = 31047,img = "basics_egg", point = 25,scale=1},
        [3] = {id = 31048,img = "special_egg", point = 60,scale=1},
        [4] = {id = 31049,img = "basics_Rabbit", point = 15,scale=1},
        [5] = {id = 31050,img = "basics_Rabbit", point = 25,scale=1},
        [6] = {id = 31051,img = "special_Rabbit", point = 60,scale=1},
        [7] = {id = 33001, point = 30,scale=1},
        [8] = {id = 33002, point = 98,scale=1},
        [9] = {id = 33003, point = 198,scale=1},
    }

    local gift_configs
    if not self.activityModel:IsDMMChannel() then
        gift_configs = {
            [1] = {id = 31021, point = 58,scale=0.6},
            [2] = {id = 31004, point = 30},
            [3] = {id = 31005, point = 98},
            [4] = {id = 31006, point = 98},
            [5] = {id = 31007, point = 198},
            [6] = {id = 31022, point = 60},
            [7] = {id = 31023, point = 130},
            [8] = {id = 31024, point = 328},
            --[[
             --[9] = {id = 31075, point = 30,scale=0.5},
             --[[]]
            [9] = {id = 31034, point = 60,scale=0.5},--回归福利点
            [10] = {id = 31035, point = 198,scale=0.45},
            [11] = {id = 31036, point = 898,scale=0.45},
            [12] = {id = 31063, point = 60,scale=0.9},
            [13] = {id = 31064, point = 168,scale=0.82},
            [14] = {id = 31072, point = 30,scale=0.7},
            --[[[15] = {id = 31100, point = 328,scale=0.6},--新抽卡券礼包
            [16] = {id = 31101, point = 648,scale=0.55},
            [17] = {id = 31102, point = 898,scale=0.55},]]
            [15] = {id = 31043, point = 328,scale=0.6},--异度链接礼包
            [16] = {id = 31044, point = 648,scale=0.55},
            [17] = {id = 31045, point = 898,scale=0.55},
            --[[        [15] = {id = 31038, point = 328,scale=0.6},--抽卡券礼包
                    [16] = {id = 31039, point = 648,scale=0.55},
                    [17] = {id = 31040, point = 898,scale=0.55},]]
            --[[        [15] = {id = 31028, point = 328,scale=0.6},
                    [16] = {id = 31029, point = 648,scale=0.55},
                    [17] = {id = 31030, point = 898,scale=0.55}, --周年礼包]]
            --[18] = {id = 32002, point = 258,scale=0.66}, --雀士福袋
            --[[
            --[13] = {id = 32002, point = 258,scale=0.66},
            ]]

            --[14] = {id = 31062, point = 3500,scale=0.66},

            --[[[9] = {id = 31028, point = 328,scale=0.7},
            [10] = {id = 31029, point = 648,scale=0.65},
            [11] = {id = 31030, point = 898,scale=0.65},]]
            -- [15] = {id = 31031, point = 30,scale=0.6},
            -- [16] = {id = 31032, point = 60,scale=0.6},
            -- [17] = {id = 31033, point = 130,scale=0.6},

            --[[[9] = {id = 31028, point = 328,scale=0.7},
            [10] = {id = 31029, point = 648,scale=0.65},
            [11] = {id = 31030, point = 898,scale=0.65},]]
            --[9] = {id = 32002, point = 258,scale=0.65},
            --[9] = {id = 31043, point = 328,scale=0.65},
            --[10] = {id = 31044, point = 648,scale=0.65},
            --[11] = {id = 31045, point = 898,scale=0.65},
        }
    else
        gift_configs =
        {
                [1] = {id = 31021, point = 58,scale=0.6},
                [2] = {id = 31004, point = 30},
                [3] = {id = 31005, point = 98},
                [4] = {id = 31006, point = 98},
                [5] = {id = 31007, point = 198},
                [6] = {id = 31022, point = 60},
                [7] = {id = 31023, point = 130},
                [8] = {id = 31024, point = 328},
                [9] = {id = 31034, point = 60,scale=0.5},--回归福利点
                [10] = {id = 31035, point = 198,scale=0.45},
                [11] = {id = 31036, point = 898,scale=0.45},
                [12] = {id = 31063, point = 60,scale=0.9},
                [13] = {id = 31064, point = 168,scale=0.82},
                [14] = {id = 31072, point = 30,scale=0.7},
                [15] = {id = 31043, point = 328,scale=0.6},--异度链接礼包
                [16] = {id = 31044, point = 648,scale=0.55},
                [17] = {id = 31045, point = 898,scale=0.55},
                [18] = {id = 31100, point = 328,scale=0.6},--新抽卡券礼包
                [19] = {id = 31101, point = 648,scale=0.55},
                [20] = {id = 31102, point = 898,scale=0.55},
            }
    end
    local outift_configs = {
        [1] = {orgin = 80, to = 6},
        [2] = {orgin = 400,to = 30},
        [3] = {orgin = 800, to = 60},
        [4] = {orgin = 1650, to = 130},
        [5] = {orgin = 2500, to = 198},
        [6] = {orgin = 4200, to = 328},
        [7] = {orgin = 8500, to = 648}
    }
    if CommonHelper.IsOtherPay() and AppInfo.Channel ~= ChannelName.steam then
        table.remove(point_configs,1)
        table.remove(outift_configs, 1)
    end

    --ios
    if Channel.current.ostype == const.os_type.ios then
        outift_configs[1] = {orgin = 140, to = 15}
        outift_configs[2] = {orgin = 350, to = 30}
        point_configs[1] = {orgin = 150,to = 15}
    end

    local uiElemsBinder = self.uiElemsBinder
    for idx,item in ipairs(point_configs or {}) do
        local go = UIHelper.GetChildObj(uiElemsBinder.voucherRoot, uiElemsBinder.currencyItem, idx)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.desc.text = string.format(i18NStr.WELFARE_POINT_FORMAT,item.orgin, item.to)
        local sprit_name = UIHelper.GetTickIcon(item.orgin)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, sprit_name)
        ele.icon:SetNativeSize()
    end
    UIHelper.HideLeftObj(uiElemsBinder.voucherRoot, #point_configs)

    local item_config = Configuration.item_config
    for idx, item in ipairs(pack_configs) do
        local go = UIHelper.GetChildObj(uiElemsBinder.layoutPack, uiElemsBinder.giftItem, idx)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        local cfg_item = item_config[item.id]
        ele.desc.text = string.format(i18NStr.WELFARE_POINT_FORMAT, cfg_item.name, item.point)
        if item.img then
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SpecialPackNewGiftHN", item.img)
        else
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        end
        ele.icon:SetNativeSize()
        if item.scale ~= nil then
            ele.icon.transform.localScale = Vector3.New(item.scale, item.scale, item.scale)
        else
            ele.icon.transform.localScale = Vector3.New(0.7, 0.7, 0.7)
        end
    end
    UIHelper.HideLeftObj(uiElemsBinder.layoutPack, #pack_configs)

    for idx,item in ipairs(outift_configs or {}) do
        local go = UIHelper.GetChildObj(uiElemsBinder.layoutOutfit, uiElemsBinder.outfitItem, idx)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.desc.text = string.format(i18NStr.WELFARE_POINT_FORMAT,item.orgin, item.to)
        local sprit_name = UIHelper.GetOutfitIcon(item.orgin)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, sprit_name)
        ele.icon:SetNativeSize()
    end
    UIHelper.HideLeftObj(uiElemsBinder.layoutOutfit, #point_configs)

    local item_config = Configuration.item_config
    for idx, item in ipairs(gift_configs) do
        local go = UIHelper.GetChildObj(uiElemsBinder.giftRoot, uiElemsBinder.giftItem, idx)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        local cfg_item = item_config[item.id]
        local name = string.gsub(cfg_item.name,"\n","")
        ele.desc.text = string.format(i18NStr.WELFARE_POINT_FORMAT, name, item.point)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        ele.icon:SetNativeSize()
        if item.scale ~= nil then
            ele.icon.transform.localScale = Vector3.New(item.scale, item.scale, item.scale)
        else
            ele.icon.transform.localScale = Vector3.New(0.7, 0.7, 0.7)
        end
    end
    UIHelper.HideLeftObj(uiElemsBinder.giftRoot, #gift_configs)

    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.WelfarePointTip)
    --uiElemsBinder.bonusBtn:SetActive(not is_from_shop)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
   
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    --UITools.AddSelfClickHandle(self,uiElemsBinder.bonusBtn,self.OnClickBonus)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickBonus()
    Event.Brocast(InternalEvt.jump_welfare_view)
    self:Close()
end


function M:UpdateLanguage()
    local uiElemBinder = self.uiElemsBinder
    uiElemBinder.title.text = i18NStr.WELFARE_DES_TIT
    --uiElemBinder.bubbleTxt.text = i18NStr.WELFARE_DES_TIP
    --uiElemBinder.btnTxt.text = i18NStr.WELFARE_DES_GO

    uiElemBinder.titleTxt1.text = i18NStr.WELFARE_SUB_TITLE1
    uiElemBinder.titleTxt2.text = i18NStr.WELFARE_SUB_TITLE2
    uiElemBinder.titleTxt3.text = i18NStr.WELFARE_SUB_TITLE3
    uiElemBinder.titleTxt4.text = i18NStr.SPECIAL_PACK_TITLE2
end


return M
