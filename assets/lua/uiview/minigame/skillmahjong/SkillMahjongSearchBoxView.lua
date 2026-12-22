--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local TimerTable    = require "Common/TimerTable"
local UIViewBase    = require "Modules/UIView/UIViewBase"
local M             = class(UIViewBase)
local MaxSearchTime = 3
local OneSearchTimeMin = 1500
local OneSearchTimeMax = 2200

local ItemCategory ={
    Skill		= 0, --技能
    PropItem 	= 1, --道具
}


local HandleType = {
	Pick = 0, -- 拾取
	Sell = 1, -- 出售
}
function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.search_times         = 0
    self.grids                = {}
    self.common_eles          = {}
    self.temporary_eles       = {}
    self.timerTable           = nil
    self.search_list          = {}
    self.keep_game            = false

    for i = 1,8 do
        local tempGo = UIHelper.GetChildObj(uiElemsBinder.commonLayout, uiElemsBinder.armItem, i)
        local ele = CommonHelper.GetUIElemBinder(tempGo)
        self.common_eles[i] = ele
    end

    for i = 1,6 do
        local tempGo = UIHelper.GetChildObj(uiElemsBinder.temporaryLayout, uiElemsBinder.armItem, i)
        local ele = CommonHelper.GetUIElemBinder(tempGo)
        self.temporary_eles[i] = ele
    end

    self.equip_commons = {}
    self.equip_temporary = {}
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.skillMahjongModel:balatroGetGame()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.searchBtn, self.OnClickSearch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.nextBtn, self.OnClickNext)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart)
    for k,ele in pairs(self.grids or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickGrids,k)
    end

    for k,ele in pairs(self.common_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickArm,1,k)
        ele.icon.gameObject:SetActive(false)
    end

    for k,ele in pairs(self.temporary_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickArm,2,k)
        ele.icon.gameObject:SetActive(false)
    end
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_pick_item,self.OnSkillMahjongPickItem)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_shop_item,self.OnSkillMahjongShopItem)
    Event.AddSelfListener(self, NetEvt.balatroCreateGame, self.OnBalatroCreateGame)
    Event.AddSelfListener(self, NetEvt.balatroGameHandleGiftItem, self.OnBalatroGameHandleGiftItem)
    Event.AddSelfListener(self, NetEvt.balatroGameGiftDone, self.OnBalatroGameGiftDone)
    Event.AddSelfListener(self, NetEvt.balatroGameStartRoom, self.OnBalatroGameStartRoom)
    Event.AddSelfListener(self, NetEvt.balatroGameSell, self.OnBalatroGameSell)
    Event.AddSelfListener(self, NetEvt.balatroGetGame, self.OnBalatroGetGame)
    Event.AddSelfListener(self, NetEvt.balatroGetRoomInfo, self.OnBalatroGetRoomInfo)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickSearch()
    if self.keep_game then
        local saveId = self.skillMahjongModel:GetSaveId()
        self.skillMahjongModel:balatroGameGiftDone(saveId)
    else
        self.skillMahjongModel:balatroCreateGame()
    end

end

function M:OnClickNext()

    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameGiftDone(saveId)
end

function M:UpdateSearch(times)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = string.format("第%s次搜索",times)
end

function M:OnClickStart()
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameStartRoom(saveId)
end

function M:OnClickGrids(go,idx)
    local data = self.search_list[idx]
    UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,data.id,data.itemId or data.skillId,1)
end

function M:OnClickArm(go,armtype,idx)    

    if armtype == 1 then
        local data = self.equip_commons[idx]
        if data == nil then
            return
        end
        local item_id = data.data.itemId or data.data.skillId
        UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,data.id,item_id,4)
    end

    if armtype == 2 then
        local data = self.equip_temporary[idx]
        if data == nil then
            return
        end
        local item_id = data.data.itemId or data.data.skillId
        UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,data.id,item_id,3)        
    end
end

function M:OnBalatroCreateGame(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.searchBtn:SetActive(false)
    uiElemsBinder.searchAniNode:SetActive(true)
    self.search_times = self.search_times + 1
    self:UpdateSearch(self.search_times)
    self.search_list = {}
    self:CreateSearchItems()
    self.timerTable:Append(function ()
        uiElemsBinder.searchAniNode:SetActive(false)
        uiElemsBinder.nextBtn:SetActive(true)
        self.search_list = {}
        local currentGift = data.currentGift
        for k,v in pairs(currentGift.propItemList or {}) do
            table.insert(self.search_list,{ data = v ,id = v.id,type = 0})
        end
        for k,v in pairs(currentGift.skillList or {}) do
            table.insert(self.search_list,{ data = v ,id = v.id,type = 1})
        end
        self:CreateSearchItems()
    end,2,1)
end

function M:OnBalatroGameGiftDone(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.searchAniNode:SetActive(true)
    uiElemsBinder.nextBtn:SetActive(false)
    self.search_times = self.search_times + 1
    self:UpdateSearch(self.search_times)
    self.search_list = {}
    self:CreateSearchItems()
    self.timerTable:Append(function ()
        uiElemsBinder.searchAniNode:SetActive(false)
        if data.leftGiftNum <= 0 then
            uiElemsBinder.startBtn:SetActive(true)
        else
            uiElemsBinder.nextBtn:SetActive(true)   
        end
        local currentGift = data.currentGift
        for k,v in pairs(currentGift.propItemList or {}) do
            table.insert(self.search_list,{ data = v ,id = v.id,type = 0})
        end
        for k,v in pairs(currentGift.skillList or {}) do
            table.insert(self.search_list,{ data = v ,id = v.id,type = 1})
        end
        self:CreateSearchItems()
    end,2,1)   
end

function M:OnBalatroGameStartRoom(data,req_data)

    UIHelper.ShowView(UIViewDef.SkillMahjongRoom)
    self:Close()
end

function M:OnBalatroGameSell(data,req_data)

    if req_data.category == ItemCategory.PropItem then
        self.equip_temporary = {}
        for k,v in pairs(data.propItems or {}) do
            table.insert(self.equip_temporary,{ data = v ,id = v.id,type = 1})
        end
        self:RefreshEquipTemporary()
    elseif req_data.category == ItemCategory.Skill then    
        self.equip_commons = {}
        for k,v in pairs(data.skillList or {}) do
            table.insert(self.equip_commons,{ data = v ,id = v.id,type = 0})
        end
        self:RefreshEquipCommons()
    end
end

function M:OnBalatroGetRoomInfo(data,req_data)
    UIHelper.ShowView(UIViewDef.SkillMahjongRoom,true)
    self:Close()
end


function M:OnBalatroGetGame(data,req_data)
    if data.currentRoomId ~= "" then
        self.skillMahjongModel:balatroGetRoomInfo(data.currentRoomId)
        return
    end

    self.keep_game = true
    self.equip_commons = {}
    self.equip_temporary = {}
    for k,v in pairs(data.skillList or {}) do
        table.insert(self.equip_commons ,{ data = v ,id = v.id,type = 0})
    end
    for k,v in pairs(data.propItems or {}) do
        table.insert(self.equip_temporary,{ data = v ,id = v.id,type = 1})
    end
    self:RefreshEquipCommons()
    self:RefreshEquipTemporary()
    local uiElemsBinder = self.uiElemsBinder
    if data.leftGiftNum > 0 then
        uiElemsBinder.searchBtn:SetActive(false)
        uiElemsBinder.searchAniNode:SetActive(true)
        self.search_times = self.search_times + 1
        self:UpdateSearch(self.search_times)
        self.timerTable:Append(function ()
            uiElemsBinder.searchAniNode:SetActive(false)
            uiElemsBinder.nextBtn:SetActive(true)
            self.search_list = {}
            local currentGift = data.currentGift
            for k,v in pairs(currentGift.propItemList or {}) do
                table.insert(self.search_list,{ data = v ,id = v.id,type = 0})
            end
            for k,v in pairs(currentGift.skillList or {}) do
                table.insert(self.search_list,{ data = v ,id = v.id,type = 1})
            end
            self:CreateSearchItems()
        end,2,1)
    else
        uiElemsBinder.nextBtn:SetActive(false)   
        uiElemsBinder.startBtn:SetActive(true)
        uiElemsBinder.searchBtn:SetActive(false)
    end
end

function M:OnSkillMahjongPickItem(saveId,net_id,itemid)
    local type = 0
    for k,v in pairs(self.search_list  or {}) do
        if v.id == net_id then
            type = v.type
        end
    end

    if type == 0 then
        --临时的
        if #self.equip_temporary >= 6 then
            CommonHelper.ShowTips("道具栏已满")
            return
        end
    end
    if type == 1 then
        --常驻的
        if #self.equip_commons >= 8 then
            CommonHelper.ShowTips("道具栏已满") 
            return 
        end
        --查重

        for k,v in pairs(self.equip_commons or {}) do
            local show_id = v.data.skillId or v.data.itemId
            if v.show_id == itemid then
                CommonHelper.ShowTips("已拥有当前物品")
                return
            end
        end
    end
    self.skillMahjongModel:balatroGameHandleGiftItem(saveId,net_id,HandleType.Pick)
end


function M:OnSkillMahjongShopItem(saveId,net_id,id,ctrl_type)
    if ctrl_type == 3 then
        self.skillMahjongModel:balatroGameSell(saveId,net_id,ItemCategory.PropItem)
    elseif ctrl_type == 4 then
        self.skillMahjongModel:balatroGameSell(saveId,net_id,ItemCategory.Skill)
    else
        self.skillMahjongModel:balatroGameHandleGiftItem(saveId,net_id,HandleType.Sell)
    end
end


function M:OnBalatroGameHandleGiftItem(data,req_data)

    if req_data.handleType == 0 then
        --拾取
        for k,v in pairs(self.search_list or {}) do
            if v.id == req_data.itemId then
                if v.type == 0 then
                    --临时道具
                    v.id = #self.equip_temporary + 1
                    v.data.id = #self.equip_temporary + 1
                    table.insert(self.equip_temporary,v)
                    self:RefreshEquipTemporary()
                    break
                end
                if v.type == 1 then
                    v.id = #self.equip_commons  + 1
                    v.data.id = #self.equip_commons + 1 
                    table.insert(self.equip_commons,v)
                    self:RefreshEquipCommons()
                    break
                end
            end
        end
    end
    
    local currentGift = data.currentGift
    self.search_list = {}
    for k,v in pairs(currentGift.propItemList or {}) do
        table.insert(self.search_list,{ data = v ,id = v.id,type = 0})
    end
    for k,v in pairs(currentGift.skillList or {}) do
        table.insert(self.search_list,{ data = v ,id = v.id,type = 1})
    end
    self:CreateSearchItems()
end

function M:RefreshEquipTemporary()
    for idx,ele in pairs(self.temporary_eles or {}) do
        local data = self.equip_temporary[idx]
        if data == nil then
            ele.icon.gameObject:SetActive(false)
            ele.name.text = ""
        else
            ele.icon.gameObject:SetActive(true)
            local show_id = data.data.skillId or data.data.itemId
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(show_id)
            ele.name.text = show_id
        end
    end
end

function M:RefreshEquipCommons()
    for idx,ele in pairs(self.common_eles or {}) do
        local data = self.equip_commons[idx]
        if data == nil then
            ele.icon.gameObject:SetActive(false)
            ele.name.text = ""
        else
            ele.icon.gameObject:SetActive(true)
            local show_id = data.data.skillId or data.data.itemId
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(show_id)
            ele.name.text = show_id
        end
    end
end

function M:CreateSearchItems()

    for k,go in pairs(self.grids or {}) do
       go:SetActive(false)
    end

    local uiElemsBinder = self.uiElemsBinder
    for idx,v in pairs(self.search_list or {}) do    
        local go = self:GetOrCreateSearch(idx)
        local ele = CommonHelper.GetUIElemBinder(go)
        local show_id = v.data.skillId or v.data.itemId
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(show_id)
        ele.name.text = show_id
        UITools.RemoveSelfClickHandle(self, ele.go)
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickSearchItem,idx,v)
        go:SetActive(true)
    end
end

function M:GetOrCreateSearch(idx)
    local uiElemsBinder = self.uiElemsBinder
    local tempGo = self.grids[idx]
    if tempGo == nil then
        tempGo = FunctionUtil.newObject(uiElemsBinder.soltItem, uiElemsBinder.layout)
        self.grids[idx] = tempGo
    end
    return tempGo
end

function M:OnClickSearchItem(go,idx,data)

    UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,data.id,data.data.itemId or data.data.skillId,1)
end

--界面销毁
function M:OnDestroy()
    
end


return M
