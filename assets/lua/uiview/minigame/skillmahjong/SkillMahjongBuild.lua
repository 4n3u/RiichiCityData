--ins Build
local SkillItem = require "UIView/MiniGame/SkillMahjong/Skills/SkillItem"
local SoltItem  = require "UIView/MiniGame/SkillMahjong/SoltItem"
local M         = class()

local IN_CLASS = {
    ["SkillItem"]   = SkillItem,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)    
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.data                 = nil
    self.tempGo               = self.elemsBinder.skillItem
    self.container            = self.elemsBinder.container
    self.skill_items          = {}
    self.solt_items           = {}
    self.drag_go              = nil
    self.can_edit             = true
    self.skill_gos            = {}
    self.ctrl_type            = 0
    self.is_me                = true
    self.pos_dir              = 1
    self.custom_click_event   = false
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:SetDisplay(data)
    self.data = data
end

function M:SetCustomClickEvent(flag)
    self.custom_click_event = flag
    for k,v in pairs(self.skill_items or {}) do
        v:SetCustomClickEvent(flag)
    end
end

function M:SetIsMe(flag)
    self.is_me = flag
end

function M:SetPosDir(dir)
    self.pos_dir = dir
end

function M:SetCtrlType(use)
    self.ctrl_type = use
    for k,v in pairs(self.skill_items or {}) do
       v:SetCtrlType(use)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetCanEdit(can_edit)
    self.can_edit = can_edit
    for k,v in pairs(self.skill_items or {}) do
        v:SetCanEdit(can_edit)
    end
end

function M:SetType(type)
    for k,v in pairs(self.skill_items or {}) do
        v:SetType(type)
    end
end

function M:GetItemByNetId(net_id)
    local aim_item = nil
    for k,v in pairs(self.skill_items or {}) do
        local find_id = v:GetNetId()
        if find_id == net_id then
            aim_item = v
            break
        end
    end
    return aim_item
end

function M:GetAldTriggerItems()
    local list = {}
    for k,v in pairs(self.skill_items or {}) do
        if v:IsTrigger() then
            table.insert(list,v)
        end
    end
    return list
end

function M:GetNoTriggerItems()
    local list = {}
    for k,v in pairs(self.skill_items or {}) do
        if not v:IsTrigger() then
            table.insert(list,v)
        end
    end
    return list
end

function M:GetSkillItemByIdx(find_idx)
    for k,v in pairs(self.skill_items or {}) do
        local id = v:GetId()
        if id == find_idx then
            return v
        end
    end
    return nil
end

function M:SetSkillItems(items)
    items = items or {}
    for k,v in pairs(self.skill_items or {}) do
        v:Destroy()
    end
    for k,go in pairs(self.skill_gos or {}) do
       go:SetActive(false)
    end
    self.skill_items = {}
    self.solt_items = {}

    local line_count = 0
    for idx,v in ipairs(items or {}) do
        local go = self:GetSkillItemGo(idx)
        local _id = v.skillId or v.itemId   
        local cfg = Configuration.skill_mahjong_config[_id]
        if cfg == nil then
            cfg = Configuration.skill_mahjong_config[1001]
        end
        local ins_class = IN_CLASS[cfg.ins_class]
        if ins_class == nil then
            ins_class = require ("UIView/MiniGame/SkillMahjong/Skills/"..cfg.ins_class)
            IN_CLASS[cfg.ins_class] = ins_class
        end
        local skillItem = ins_class.new(go,_id,idx,self.uiResLoaderCmptCache,self)
        skillItem:SetCustomClickEvent(self.custom_click_event)
        skillItem:SetCtrlType(self.ctrl_type)
        skillItem:SetCanEdit(self.can_edit)
        local localpos = skillItem:GetLocalPos()
        local worldpos = skillItem:GetWorldPos()
        if not self.is_me then
            localpos = skillItem:GetCurExpandPos(idx,line_count ,4)
            skillItem:SetLocalPos(localpos)
            worldpos = skillItem:GetWorldPos()
            if idx % 4 == 0 then
                line_count = line_count + 1
            end
        end

        if self.pos_dir == 2 then
            --倒转过来
            localpos = skillItem:GetLocalPos()
            localpos = Vector2.New(- localpos.x ,localpos.y)
            skillItem:SetLocalPos(localpos)
            worldpos = skillItem:GetWorldPos()
        end

        local soltItem = SoltItem.new(localpos,worldpos,idx,self)
        skillItem:SetConfig(nil)
        skillItem:SetData(v)
        table.insert(self.skill_items,skillItem)
        table.insert(self.solt_items,soltItem)
    end
    local elemsBinder = self.elemsBinder
    local str = ""
    if self.is_me then
        local limit_count = self.skillMahjongModel:GetSkillLimit()
        str = string.format("%s: %s/%s",i18NStr.act_4anniv_game_prop1_name1,#items,limit_count)
    else
        str = string.format("%s: %s/%s",i18NStr.act_4anniv_game_title_013 or "",#items,8)
    end
    if elemsBinder.collectNum then
        elemsBinder.collectNum.text = str 
    end
end

function M:CheckPassItem(ins,startIdx,dir,world_pos)
    if dir > 0 then
        --向右边
        local list = {}
        for k,v in pairs(self.skill_items or {}) do
            local idx = v:GetIdx()
            if idx > startIdx then
                local wpos = v:GetWorldPos()
                if world_pos.x > wpos.x then
                    table.insert(list,v)
                end
            end
        end
        for k,v in pairs(list or {}) do
            local flag,new_idx = v:MoveLeft(startIdx)
            if flag then
                local solt = self.solt_items[new_idx]
                local newwpos = solt:GetWorldPos()
                v:SetWorldPos(newwpos)
            end
        end
        ins:SetIdx(#list + startIdx)
    else
        local list = {}
        for k,v in pairs(self.skill_items or {}) do
            local idx = v:GetIdx()
            if idx < startIdx then
                local wpos = v:GetWorldPos()
                if world_pos.x < wpos.x then
                    table.insert(list,v)
                end
            end
        end


        local offset = 0
        for k,v in pairs(list or {}) do
            local flag,new_idx = v:MoveRight(startIdx - offset)
            offset = offset + 1
            if flag then
                local solt = self.solt_items[new_idx]
                local newwpos = solt:GetWorldPos()
                v:SetWorldPos(newwpos)
            end
        end
        ins:SetIdx(startIdx - #list)
    end 

end

--按顺序返回
function M:GetBuildItemsNetIds()
    local res = {}
    table.sort(self.skill_items,function (a,b)
        return a:GetIdx() < b:GetIdx()
    end)
    for k,v in ipairs(self.skill_items or {}) do
        local id = v:GetNetId()
        table.insert(res,id)
    end
    return res
end

function M:GetSkillItemByNetId(id)    
    for k,v in ipairs(self.skill_items or {}) do
        local netid = v:GetNetId()
        if netid == id then
            return v
        end
    end
end


function M:GetSolt(idx)
    return self.solt_items[idx]
end


function M:GetItemCount()
    return #self.skill_items
end


function M:GetSkillItemGo(idx)

    local  go = self.skill_gos[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tempGo,self.container)
        self.skill_gos[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:UpdateLanguage()

    local elemsBinder = self.elemsBinder
    local str = ""
    if self.is_me then
        local limit_count = self.skillMahjongModel:GetSkillLimit()
        str = string.format("%s: %s/%s",i18NStr.act_4anniv_game_prop1_name1,#self.skill_items,limit_count)
    else
        str = string.format("%s: %s/%s",i18NStr.act_4anniv_game_title_013 or "",#self.skill_items,8)
    end
    
    if elemsBinder.collectNum then
        elemsBinder.collectNum.text = str 
    end
end

function M:ShakeDone()
    for k,v in ipairs(self.skill_items or {}) do
        v:ShakeDone()
    end
end


function M:Destroy()    
    for k,ins in pairs(self.skill_items or {}) do
        ins:Destroy()
    end
end

return M
