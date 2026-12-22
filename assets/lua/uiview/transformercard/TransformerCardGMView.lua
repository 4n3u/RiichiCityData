--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local specialCardNormalNum = {
    [0x05]=3,
    [0x15]=3,
    [0x25]=3,
    [0x105]=1,
    [0x115]=1,
    [0x125]=1,
}

local defaultConfig = {
    CardPoolCount = 10,--卡池配牌的数量
    ChangeCardsNumMaxEveryTime=4,--每次换牌的数量
    ChangeCardCount = 3,--换牌的次数
    DrawCardCount=10,--抽排的次数
    luckyCardNum = 4,--开马数量
    targetPoint = 8000,--目标分数
}

local baseScoreConfig = {
    [EnumDefine.TransformerGameCardType.LiZhi] = "1000:0",
    [EnumDefine.TransformerGameCardType.YiFa] = "1000:0",
    [EnumDefine.TransformerGameCardType.HeDiLaoYu] = "1000:0",
    [EnumDefine.TransformerGameCardType.DuanYaoJiu] = "1000:0",
    [EnumDefine.TransformerGameCardType.YiPai] = "1000:0",
    [EnumDefine.TransformerGameCardType.PingHe] = "1000:0",
    [EnumDefine.TransformerGameCardType.ChiBaoPai] = "1000:0",
    [EnumDefine.TransformerGameCardType.HeDiLaoYu] = "1000:0",
    [EnumDefine.TransformerGameCardType.ShuangLiZhi] = "2000:0",
    [EnumDefine.TransformerGameCardType.DuiDuiHe] = "2000:0",
    [EnumDefine.TransformerGameCardType.HunLaoTou] = "2000:0",
    [EnumDefine.TransformerGameCardType.HunQuanDai] = "2000:0",
    [EnumDefine.TransformerGameCardType.ChunQuanDai] = "3000:0",
    [EnumDefine.TransformerGameCardType.HunYiSe] = "3000:0",
    [EnumDefine.TransformerGameCardType.QingYiSe] = "6000:0",
    [EnumDefine.TransformerGameCardType.ZiYiSe] = "13000:0",
    [EnumDefine.TransformerGameCardType.LvYiSe] = "13000:0",
    [EnumDefine.TransformerGameCardType.HongYiDian] = "13000:0",
    [EnumDefine.TransformerGameCardType.QingLaoTou] = "13000:0",
    [EnumDefine.TransformerGameCardType.HongKongQue] = "13000:0",
    [EnumDefine.TransformerGameCardType.HeiYiSe] = "13000:0",
    [EnumDefine.TransformerGameCardType.WuFan] = "1000:0",
    [EnumDefine.TransformerGameCardType.LiangDui] = "2000:0",
    [EnumDefine.TransformerGameCardType.KeZi] = "2000:0",
    [EnumDefine.TransformerGameCardType.TongHuaShun] = "8000:0",
    [EnumDefine.TransformerGameCardType.QuanZi] = "6000:0",
    [EnumDefine.TransformerGameCardType.GangZi] = "6000:0",
    [EnumDefine.TransformerGameCardType.QuanZiLiangDui] = "8000:0",
    [EnumDefine.TransformerGameCardType.QuanZiKeZi] = "10000:0",
    [EnumDefine.TransformerGameCardType.QuanZiGangZi] = "12000:0",
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class TransformerCardGMViewBinder
---@field cardBgObj UnityEngine.GameObject
---@field cardPoolsObj UnityEngine.RectTransform
---@field closeBtnObj UnityEngine.GameObject
---@field cardPoolCountInputField UnityEngine.UI.InputField
---@field changeCardsNumMaxEveryTimeInputField UnityEngine.UI.InputField
---@field changeCardCountInputField UnityEngine.UI.InputField
---@field drawCardCountInputField UnityEngine.UI.InputField
---@field chupaiButtonObj UnityEngine.GameObject
---@field fanghuiButtonObj UnityEngine.GameObject
---@field luckyCardCountInputField UnityEngine.UI.InputField
---@field targetScoreInputField UnityEngine.UI.InputField

------@class TransformerCardBgBinder
---@field cardBg UnityEngine.UI.Image
---@field cardFlag UnityEngine.UI.Image
---@field selectBg UnityEngine.GameObject
---@field cardWG UnityEngine.UI.Image
---@field inputField UnityEngine.UI.InputField
---@field singleEffectInputFieldObj UnityEngine.UI.InputField
---@field mutilEffectInputFieldObj UnityEngine.UI.InputField
function M:OnBindVariable()
    ---@type TransformerCardGMViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self:CreateCardPool();
    self:CreateYiZhong();
    self:ResetView();
    self.transformerCardModel:transformerRoomInfo();
end

function M:CreateYiZhong()
    self.YiZhongBinders = {};
    for k, v in pairs(EnumDefine.TransformerGameCardType) do
        local node = FunctionUtil.newObject(self.uiElemsBinder.inputFieldItem,self.uiElemsBinder.yiZhongConfig);
        local binder = CommonHelper.GetUIElemBinder(node);
        binder.titleTxt.text = Configuration.transformer_card_language_config["t_winning_hand_"..v].ChineseSimplified;
        self.YiZhongBinders[v] = binder;
    end
end

function M:CreateCardPool()
    self.cardPoolConfig = GameHelper.GetCardsTab();
    ---@type TransformerCardBgBinder[]
    self.cardTable = {}
    for i, v in ipairs(self.cardPoolConfig) do
        local cardGo = FunctionUtil.newObject(self.uiElemsBinder.cardBgObj,self.uiElemsBinder.cardPoolsObj)
        cardGo:SetActive(true);
        ---@type TransformerCardBgBinder
        local cardBinder = CommonHelper.GetUIElemBinder(cardGo);
        cardBinder.cardObj = cardGo;
        if specialCardNormalNum[v] then
            cardBinder.inputField.text = specialCardNormalNum[v];
        else
            cardBinder.inputField.text = 4;
        end
        self.cardTable[v] = cardBinder
        if GameHelper.IsBaiBan(v) then
            cardBinder.cardFlag.gameObject:SetActive(false)
        else
            cardBinder.cardFlag.gameObject:SetActive(true)
            local path = EnumDefine.AtlasName.Cards.."/card_26001"
            cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(v))
        end
    end
end

function M:ResetView()
    self.uiElemsBinder.cardPoolCountInputField.text = defaultConfig.CardPoolCount;
    self.uiElemsBinder.changeCardsNumMaxEveryTimeInputField.text = defaultConfig.ChangeCardsNumMaxEveryTime;
    self.uiElemsBinder.changeCardCountInputField.text = defaultConfig.ChangeCardCount;
    self.uiElemsBinder.drawCardCountInputField.text = defaultConfig.DrawCardCount;
    self.uiElemsBinder.luckyCardCountInputField.text = defaultConfig.luckyCardNum;
    self.uiElemsBinder.targetScoreInputField.text = defaultConfig.targetPoint;
    for flag, v in pairs(self.cardTable) do
        if specialCardNormalNum[flag] then
            v.inputField.text = specialCardNormalNum[flag];
        else
            v.inputField.text = 4;
        end
    end
    for i, v in pairs( self.YiZhongBinders) do
        v.inputField.text = baseScoreConfig[i];
    end
end

function M:CreateRoomInfo()
    ---@type TransformerUserRoomInfo
    local roomInfo = {};
    roomInfo.type = EnumDefine.TransformerMapNodeType.BossGame;
    roomInfo.roleId = tonumber(self.uiElemsBinder.roleIdSkillInputField.text);;
    roomInfo.matchCardNum = tonumber(self.uiElemsBinder.cardPoolCountInputField.text);
    roomInfo.maxChangePerTime = tonumber(self.uiElemsBinder.changeCardsNumMaxEveryTimeInputField.text);
    roomInfo.remainChangeTimes = tonumber(self.uiElemsBinder.changeCardCountInputField.text);
    roomInfo.randInCardNum = tonumber(self.uiElemsBinder.drawCardCountInputField.text);
    roomInfo.targetPoint = self.uiElemsBinder.targetScoreInputField.text;
    roomInfo.luckyCardNum = tonumber(self.uiElemsBinder.luckyCardCountInputField.text);
    roomInfo.roleTalent = tonumber(self.uiElemsBinder.roleSkillInputField.text);
    roomInfo.modeEffectId = tonumber(self.uiElemsBinder.sceneEffectInputField.text);
    if self.uiElemsBinder.skillListInputField.text ~= "" then
        roomInfo.skillList = {};
        local skillList = string.split(self.uiElemsBinder.skillListInputField.text,',');
        for i, v in ipairs(skillList) do
            ---@field id number
            ---@field skillId number
            ---@field type TransformerSkillType
            ---@field Num number
            ---@field proType TransformerSkillType
            ---@field proNum number
            ---@field level number
            ---@field status number
            ---@field canRepeat boolean
            local skill_ids = string.split(v, '_');
            local _type = tonumber(skill_ids[1]);
            local _level = tonumber(skill_ids[2]);
            roomInfo.skillList[i] = {skillId=_type,level=_level}
        end
    end


    ---@type TransformerGameBattleCard[]
    local cardList = {};
    for flag, v in pairs(self.cardTable) do
        local count = tonumber(v.inputField.text)
        local singleEffect = 0
        local multiEffect = {}
        if v.singleEffectInputFieldObj.text ~= "" then
            singleEffect = tonumber(v.singleEffectInputFieldObj.text)
        end
        if v.mutilEffectInputFieldObj.text ~= "" then
            multiEffect = string.split(v.mutilEffectInputFieldObj.text,',');
        end
        local type,value = self:GetCardTypeAndValue(flag);
        for i = 1, count do
            ---@type TransformerGameBattleCard
            local card = {};
            card.type = type;
            card.cardId = value;
            card.isChi = GameHelper.IsChiBaoPai(flag);
            if singleEffect ~= 0 then
                card.singleEffect = singleEffect;
            end
            if #multiEffect ~= 0 then
                card.multiEffect = {};
                for i, v in pairs(multiEffect) do
                    card.multiEffect[i] = tonumber(v);
                end
            end
            table.insert(cardList, card);
        end
    end
    roomInfo.battleCardList = cardList;

    --一种
    for i, v in pairs( self.YiZhongBinders) do
        if v.inputField.text ~= "" and v.inputField.text ~= "0" then
            local _strings = string.split(v.inputField.text,":");
            local _score = tonumber(_strings[1]);
            local _level = tonumber(_strings[2]);
            local type = i;
            local data = {basePoint=_score,level=_level,type=type};
            if roomInfo.cardTypeList == nil then
                roomInfo.cardTypeList = {};
            end
            table.insert(roomInfo.cardTypeList,data);
        end
    end
    self.transformerCardModel:transformerCreateRoom(roomInfo);
    return roomInfo;
end

function M:GetCardTypeAndValue(flag)
    local value = 0x0F & flag
    local color = 0xF0 & flag
    if color < 0x30 then--非字牌
        return color/16+1,math.floor(value);
    else
        return EnumDefine.TransformerBattleCardType.Zi,math.floor(color/16-2);
    end
end

function M:GetCardValue(flag)
    return 0x0F & flag
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerRoomInfo, self.OnTransformerRoomInfo)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.chupaiButtonObj, self.OnClickStart)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.fanghuiButtonObj, self.OnClickReset)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtnObj, self.OnClickClose)
end

function M:OnTransformerRoomInfo()
    if self.transformerCardModel.curRoomInfo then
        UIHelper.ShowView(UIViewDef.TransformerCardMain)
    end
end

function M:OnClickClose()
    self:Close();
end

function M:OnClickStart()
    self:CreateRoomInfo();
    UIHelper.ShowView(UIViewDef.TransformerCardMain)
end

function M:OnClickReset()
    self:ResetView();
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

return M
