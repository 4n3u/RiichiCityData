--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/13 19:15:55
    Comment: 抽卡詳情界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.pool = nil
    self.pool_cfg = nil

    self.desLayout1UIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.desLayout1Obj)
    self.desLayout2UIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.desLayout2Obj)
    
end

function M:OnShow(pool, role_items, prop_items, equip_items, pool_cfg)

    local uiElemsBinder = self.uiElemsBinder
    self.pool_cfg = pool_cfg
    self.pool = pool
    self:RrefreshBaseProbInfo()
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.contentRtf)
    for _, item in ipairs(role_items) do
        local go = uiElemsBinder.roleItem
        if _ > 1 then
            go = FunctionUtil.newObject(go, uiElemsBinder.roleLayout)
        end

        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(item.id, 0, 0, self.uiResLoaderCmptCache)
        local is_up = item.up == true
        local is_limit = item.limit == true
        if elemsBinder.canUp then
            elemsBinder.canUp:SetActive(item.canUp==true and is_up == false);
        end
        local proportion = self:GetRoleRate(item.id)
        if proportion then
            elemsBinder.proportion.text = i18NStr[proportion]
            if is_limit then
                local rtf = elemsBinder.proportion.gameObject:GetComponent("RectTransform")
                rtf.anchoredPosition = cache_vec3:Set(0, 100, 0)
            end
        else
            elemsBinder.proportion.text = ""
        end
        elemsBinder.limitTag:SetActive(is_limit)
        elemsBinder.limitText.text = i18NStr.DRAW_LIMIT_TAG
        elemsBinder.upTag:SetActive(is_up)
        UITools.AddSelfClickHandle(self, go, self.OnClickRoleItem, item.id)
    end

    for _, item in ipairs(prop_items) do
        local go = uiElemsBinder.propItem
        if _ > 1 then
            go = FunctionUtil.newObject(go, uiElemsBinder.propLayout)
        end
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        local item_cfg = Configuration.item_config[item.id]
        local is_up = item.up == true
        local is_limit = item.limit == true
        local proportion = self:GetGoodsRate(item.id)
        if proportion then
            elemsBinder.proportion.text = i18NStr[proportion]
            if is_limit then
                local rtf = elemsBinder.proportion.gameObject:GetComponent("RectTransform")
                rtf.anchoredPosition = cache_vec3:Set(0, 100, 0)
            end
        else
            elemsBinder.proportion.text = ""
        end
        elemsBinder.limitTag:SetActive(is_limit)
        elemsBinder.limitText.text = i18NStr.DRAW_LIMIT_TAG
        elemsBinder.upTag:SetActive(is_up)
        elemsBinder.propIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        UITools.AddSelfClickHandle(self, go, self.OnClickPropItem, item.id)
    end

    for _, item in ipairs(equip_items) do
        local go = uiElemsBinder.equipItem
        if _ > 1 then
            go = FunctionUtil.newObject(go, uiElemsBinder.equipLayout)
        end
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        local item_cfg = Configuration.item_config[item.id]

        if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.equipcon.gameObject:SetActive(false)
            local frame_id = item.id
            CommonHelper.SetAvatarFrame(frame_id, elemsBinder.avatarFrame.transform)
            elemsBinder.avatarFrame:SetActive(true)
        elseif item_cfg.type == EnumDefine.ItemType.PersonalHead then
            elemsBinder.avatarFrame:SetActive(false)
            elemsBinder.equipcon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = UIHelper.LoadCustomHead(item.id, nil, nil, nil, self.uiResLoaderCmptCache)
        else
            elemsBinder.avatarFrame:SetActive(false)
            elemsBinder.equipcon.gameObject:SetActive(true)
            elemsBinder.equipcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        end
        local is_limit = item.limit == true
        local is_up = item.up == true
        local proportion = self:GetGoodsRate(item.id)
        if proportion then
            elemsBinder.proportion.text = i18NStr[proportion]
            if is_up then
                local rtf = elemsBinder.proportion.gameObject:GetComponent("RectTransform")
                rtf.anchoredPosition = cache_vec3:Set(0, 100, 0)
            end
        else
            elemsBinder.proportion.text = ""
        end
        elemsBinder.limitTag:SetActive(is_limit)
        elemsBinder.limitText.text = i18NStr.DRAW_LIMIT_TAG
        elemsBinder.upTag:SetActive(is_up)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        if item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.Tablecloth or
                item_cfg.type == EnumDefine.ItemType.LiZhiEffect or item_cfg.type == EnumDefine.ItemType.PersonalHead
                or item_cfg.type == EnumDefine.ItemType.MingpaiEff then
            elemsBinder.equipcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            elemsBinder.equipcon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        elemsBinder.equipcon:SetNativeSize()
        UITools.AddSelfClickHandle(self, go, self.OnClickPropItem, item.id)
    end

    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewDrawContent)
    self:UpdateLanguage()
end

function M:GetRoleRate(role_id)
    for k, v in pairs(self.pool_cfg.role_rate or {}) do
        if v.id == role_id then
            return v.rate
        end
    end
end

function M:GetGoodsRate(goods_id)

    for k, v in pairs(self.pool_cfg.goods_rate or {}) do
        if v.id == goods_id then
            return v.rate
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.desLayout1UIElemsBinder.title5.gameObject, self.OnJumpWeb)

    local goods_id = { 10006, 10003, 10005 }
    for k, v in pairs(self.desLayout1UIElemsBinder.goods) do
        UITools.AddSelfClickHandle(self, v, self.ClickGoods, v, goods_id[k])
    end
    for k, v in pairs(self.desLayout2UIElemsBinder.goods) do
        UITools.AddSelfClickHandle(self, v, self.ClickGoods, v, goods_id[k])
    end
end

function M:OnJumpWeb()
    CommonHelper.OpenURL("https://www.mahjong-jp.com/gachaProbability")
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self);
end

function M:OnClose()
end

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickRoleItem(go, id)
    UIHelper.ShowView(UIViewDef.Role, id)
end

function M:OnClickPropItem(go, id)
    CommonHelper.ShowNewItemTips(id, go.transform.position, nil, nil, EnumDefine.UserClickFromType.Draw)
end

function M:ClickGoods(go, aim, id)
    local pos = aim.transform.position
    pos.x = pos.x - 0.07
    pos.y = pos.y - 0.09
    CommonHelper.ShowNewItemTips(id, pos, nil, nil, EnumDefine.UserClickFromType.Draw)
end

function M:RrefreshBaseProbInfo()
    local key = "DRAW_CONTENT_TITLE"
    if self.pool_cfg and self.pool_cfg.preview then
        key = self.pool_cfg.preview
    end
    self.uiElemsBinder.title.text = i18NStr[key]
end

function M:UpdateLanguage()
    local isSpecialNewPool = self.pool and self.pool == EnumDefine.CardPoolType.NewbePool
    self.uiElemsBinder.desLayout1Obj:SetActive(not isSpecialNewPool)
    self.uiElemsBinder.desLayout2Obj:SetActive(isSpecialNewPool)
    self.uiElemsBinder.prob1Obj:SetActive(not isSpecialNewPool)
    self.uiElemsBinder.prob2Obj:SetActive(isSpecialNewPool)
    if isSpecialNewPool then
        self.desLayout2UIElemsBinder.titleLast.text = i18NStr.DRAW_NEW_RECOMMENDED_CONTENT_DES_1_2_1
    end

    if isSpecialNewPool then
        self:UpdateNewbeView()
    else
        self:UpdateNormalView()
    end
end

function M:UpdateNormalView()
    local uiElemsBinder = self.desLayout1UIElemsBinder
    uiElemsBinder.probName1.text = i18NStr.DRAW_NEW_CONTENT_ROLE_TILE
    uiElemsBinder.probName2.text = i18NStr.DRAW_NEW_CONTENT_DECOR_TITLE
    uiElemsBinder.probName3.text = i18NStr.DRAW_NEW_CONTENT_ITEM_EQUIP
    
    uiElemsBinder.probTitle1.text = i18NStr.DRAW_NEW_CONTENT_ROLE_TILE
    uiElemsBinder.probTitleVal1.text = "5%"
    uiElemsBinder.probTitle2.text = i18NStr.DRAW_NEW_CONTENT_DECOR_TITLE
    uiElemsBinder.probTitleVal2.text = "15%"
    uiElemsBinder.probTitle3.text = i18NStr.DRAW_NEW_CONTENT_ITEM_EQUIP
    uiElemsBinder.probTitleVal3.text = "80%"
    
    uiElemsBinder.title1.text = i18NStr.DRAW_NEW_CONTENT_DES_1
    uiElemsBinder.titleSub1.text = i18NStr.DRAW_NEW_CONTENT_DES_1_2
    uiElemsBinder.titleEx.gameObject:SetActive(i18NStr.DRAW_NEW_CONTENT_DES_1_3 ~= "")
    uiElemsBinder.titleEx.text = i18NStr.DRAW_NEW_CONTENT_DES_1_3
    
    local isChinese = LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional or LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified
    local vec3f = isChinese and Vector2(1346, 44) or Vector2(1346, 95)
    uiElemsBinder.titleExRect.sizeDelta = vec3f

    uiElemsBinder.title2.text = i18NStr.DRAW_NEW_CONTENT_DES_2
    uiElemsBinder.titleSub2.text = i18NStr.DRAW_NEW_CONTENT_DES_2_1

    uiElemsBinder.title3.text = i18NStr.DRAW_NEW_CONTENT_DES_3
    uiElemsBinder.titleSub3.text = i18NStr.DRAW_NEW_CONTENT_DES_3_1
    
    uiElemsBinder.title4.text = i18NStr.DRAW_NEW_CONTENT_DES_4
    uiElemsBinder.title5.text = i18NStr.DRAW_NEW_CONTENT_DES_5
    uiElemsBinder.tagTxt.text = i18NStr.DRAW_NEW_CONTENT_DES_TITLE
    if LocalizationUtil.GetLanguage() == LanguageType.Korean then
        uiElemsBinder.title5.gameObject:SetActive(true)
    else
        uiElemsBinder.title5.gameObject:SetActive(false)
    end
end

function M:UpdateNewbeView()
    local uiElemsBinder = self.desLayout2UIElemsBinder
    uiElemsBinder.titlePro1.text = i18NStr.DRAW_NEW_CONTENT_RECOMMENDED_GUARANTEED
    uiElemsBinder.titlePro2.text = i18NStr.DRAW_NEW_CONTENT_RECOMMENDED_RANDOMLY
    
    uiElemsBinder.probVal1.text = i18NStr.DRAW_NEW_CONTENT_RECOMMENDED_ROLE_TILE
    uiElemsBinder.probVal2.text = i18NStr.DRAW_NEW_CONTENT_RECOMMENDED_DECOR_TITLE
    uiElemsBinder.probVal3.text = i18NStr.DRAW_NEW_CONTENT_RECOMMENDED_ITEM_EQUIP

    uiElemsBinder.probTitle1.text = i18NStr.DRAW_NEW_CONTENT_RECOMMENDED_ROLE_TILE
    uiElemsBinder.probTitleVal1.text = ""
    uiElemsBinder.probTitle2.text = i18NStr.DRAW_NEW_CONTENT_DECOR_TITLE
    uiElemsBinder.probTitleVal2.text = "20%"
    uiElemsBinder.probTitle3.text = i18NStr.DRAW_NEW_CONTENT_ITEM_EQUIP
    uiElemsBinder.probTitleVal3.text = "80%"

    uiElemsBinder.title1.text = i18NStr.DRAW_NEW_RECOMMENDED_CONTENT_DES_1
    uiElemsBinder.titleSub1.text = i18NStr.DRAW_NEW_RECOMMENDED_CONTENT_DES_1_2
    uiElemsBinder.titleEx.gameObject:SetActive(i18NStr.DRAW_NEW_RECOMMENDED_CONTENT_DES_1_3 ~= "")
    uiElemsBinder.titleEx.text = i18NStr.DRAW_NEW_RECOMMENDED_CONTENT_DES_1_3

    local isChinese = LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional or LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified
    local vec3f = isChinese and Vector2(1346, 44) or Vector2(1346, 95)
    uiElemsBinder.titleExRect.sizeDelta = vec3f
    uiElemsBinder.title4Rect.sizeDelta = vec3f

    uiElemsBinder.title2.text = i18NStr.DRAW_NEW_CONTENT_DES_2
    uiElemsBinder.titleSub2.text = i18NStr.DRAW_NEW_CONTENT_DES_2_1

    uiElemsBinder.title3.text = i18NStr.DRAW_NEW_CONTENT_DES_3
    uiElemsBinder.titleSub3.text = i18NStr.DRAW_NEW_CONTENT_DES_3_1
    
    uiElemsBinder.title4.text = i18NStr.DRAW_NEW_RECOMMENDED_CONTENT_DES_4
    uiElemsBinder.tagTxt.text = i18NStr.DRAW_NEW_CONTENT_DES_TITLE
end

return M
