local M           = class()
local cache_vec3  = Vector3.New(0, 0, 0)
local grayColor   = Color.New(0,0,0,1)
local normalColor = Color.New(1,1,1,1)


local InnerSpr = {
    ["icon_doubt"]     = true,
    ["icon_talk"]      = true,
    ["icon_story"]     = true,
    ["icon_important"] = true,
    ["icon_start"]     = true,
    ["title_sg_event"] = true,
    ["icon_next"]      = true,
}


local Link2Link = {
    ["r1"] = "l3",
    ["r2"] = "l2",
    ["r3"] = "l1",

    ["l1"] = "r3",
    ["l2"] = "r2",
    ["l3"] = "r1"
}

--instane:地块
function M:ctor(go,parent,uiResLoaderCmptCache)
    self.go           = go
    self.parent       = parent
    self.elemsBinder  = CommonHelper.GetUIElemBinder(go)
    self.lineBinder   = nil
    self.line_state   = {}
    self.spawn_state  = false
    self.display_data = nil
    self.config       = nil
    self.link_states  = {}
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.is_trigger   = false
    self.idx          = 0
    self.ready_trigger  = nil
    self.is_display   = false
    self.is_play_anim = true
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.lineBinder = CommonHelper.GetUIElemBinder(elemsBinder.line)
    self.lineBinder["r1"]:SetActive(false)
    self.lineBinder["r2"]:SetActive(false)
    self.lineBinder["r3"]:SetActive(false)
    self.lineBinder["l1"]:SetActive(false)
    self.lineBinder["l2"]:SetActive(false)
    self.lineBinder["l3"]:SetActive(false)
end

function M:InitEvent()
    UITools.RemoveSelfClickHandle(self,self.go) 
    UITools.AddSelfClickHandle(self,self.go,self.OnClickSelect) 
end

function M:SetIdx(idx)
    self.idx = idx
    local elemsBinder = self.elemsBinder
    elemsBinder.gridName.text = ""
end

function M:GetIdx()
    return self.idx
end

function M:SetLocalPos(pos)
    self.go.transform.localPosition = pos
end

function M:GetLocalPos()
    local pos = self.go.transform.localPosition
    return pos
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:SetLineEnAble(line,state)
    local lineBinder = self.lineBinder
    lineBinder[line]:SetActive(state)
    self.line_state[line] = state
end

function M:SetSpawnState(state)
    self.spawn_state = state
end

function M:GetSpawnState()
    return self.spawn_state
end

function M:SetDisplay(data)
    self.display_data = data
    self.is_trigger = data.triggered
    self.ready_trigger = data.ready_trigger

    local show_trigger = self.is_trigger and data.ready_trigger == nil
    local elemsBinder = self.elemsBinder
    elemsBinder.lockedTag:SetActive(not data.isUnlock)
    if show_trigger then
        elemsBinder.style.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgWalking","center_map_grid_grid_triggered")
    else
        elemsBinder.style.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgWalking","center_map_grid_grid_not_triggered")
    end
    if show_trigger then
        elemsBinder.icon.gameObject:SetActive(false)
    else
        if data.icon ~= "" then
            elemsBinder.icon.gameObject:SetActive(true)
            if InnerSpr[data.icon] then
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgWalking",data.icon)
                if data.icon == "title_sg_event" then
                    elemsBinder.icon.transform.localScale = cache_vec3:Set(1,1,1)
                else
                    elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7,0.7,0.7)
                end

            else
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(data.icon)
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7,0.7,0.7)
            end
            elemsBinder.icon:SetNativeSize()
        else
            elemsBinder.icon.gameObject:SetActive(false)
        end
    end
    self.is_display = data.isDisplay
    self:SetActive(data.isDisplay)
end

function M:SetConfig(cfg)
    self.config = cfg
end

function M:GetConfig()
    return self.config
end

function M:OnClickSelect()
    Event.Brocast(InternalEvt.on_sg_grid_select,self)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:AddLinkState(link_name,link_idx)

    self.link_states[link_name] = { link_idx = link_idx,link_name = link_name ,origin_idx = self.idx}
end

function M:GetLinkState(link_name)
    return self.link_states[link_name]
end

function M:GetAllLinkState()
    return self.link_states
end

function M:CleanLinkState()
    self.link_states = {}
end

--是否为相同的连接
function M:CheckLinkSame(state)
    if state == nil then
        return false
    end
    local tran_name = Link2Link[state.link_name]
    local cur_link_state = self.link_states[tran_name]
    if cur_link_state == nil then
        return false
    end
    return true
end

function M:GetIsTrigger()
    return self.is_trigger
end

function M:GetReadyTrigger()
    return self.ready_trigger
end

function M:GetIsDisplay()
    return self.is_display
end

function M:SetLinkLine(line,state)
    local lineGo = self.lineBinder[line]
    local lineImg = lineGo:GetComponent("Image")
    if state then
        lineImg.color = normalColor
    else
        lineImg.color = grayColor
    end
end

function M:TryPlayAim(pos)

    if self.is_play_anim then
        local dis = Vector2.Distance(pos,self:GetLocalPos())
        local time = math.min(0.5,(dis / 342 * 0.1))
        if dis <= 0 then
            time = -1
        end
        local elemsBinder = self.elemsBinder
        elemsBinder.animator.enabled = false
        elemsBinder.animator.enabled = true
        elemsBinder.animator:Update(-time)
        self.is_play_anim = false
    end
end

function M:UpdateLanguage()
    

end

function M:Destroy()
    UITools.RemoveSelfClickHandle(self, self.go)
end

return M