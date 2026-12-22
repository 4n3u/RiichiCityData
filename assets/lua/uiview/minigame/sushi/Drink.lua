--饮料
local M = class()
function M:ctor(go,drink_type,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.drink_type           = drink_type
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.sushiGameModel       = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.start_cd             = false
    self.is_locked            = false
    self.cd_time              = 0
    self.cur_time             = 0
    self.is_ready             = true
    self.is_pause             = false
    self.origin_container     = self.go.transform.parent
    self:SetFever(false)
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    elemsBinder.fill.fillAmount = 0
    elemsBinder.cdNode:SetActive(false)
    elemsBinder.waitNode:SetActive(false)
    elemsBinder.finishNode:SetActive(true)

    if self.drink_type == 7 then
        --果汁
        local lv = self.sushiGameModel:GetItemLevel(101)
        if lv >= 2 then
            self:SetActive(true)
        else
            self:SetActive(false)
        end
    elseif self.drink_type == 6 then
       --汽水
       local lv = self.sushiGameModel:GetItemLevel(101)
       if lv >= 1 then
          self:SetActive(true)
       else
          self:SetActive(false)
       end
    end
end


function M:SetFever(flag)
    if flag then
        local val = self.sushiGameModel:GetConstFloatByName("fever_drink_cd")
        self.cd_time = val
    else
        local val = self.sushiGameModel:GetConstFloatByName("drink_cd")
        self.cd_time = val
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, self.go, self.OnClickDrink)
end

function M:SetContainer(container)
    self.go.transform.parent = container
end

function M:ReSetOriginContainer()
    self.go.transform.parent = self.origin_container
end

function M:OnClickDrink(go)
    Event.Brocast(InternalEvt.on_drink_select,self)
end

function M:SetLocked(flag)
    local elemsBinder = self.elemsBinder
    self.is_locked = flag
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetDrinkType()
    return self.drink_type
end

function M:StartCD()
    local elemsBinder = self.elemsBinder
    local is_fever = self.parent:GetIsInFever()
    self:SetFever(is_fever)
    self.is_ready = false
    elemsBinder.cdNode:SetActive(true)
    elemsBinder.finishNode:SetActive(false)
    elemsBinder.waitNode:SetActive(true)
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:StopCD()
    UpdateBeat:Remove(self.OnUpdate, self)
end

function M:IsReady()
    return self.is_ready
end

function M:OnUpdate()
    if self.is_pause then
        return
    end
    local elemsBinder = self.elemsBinder
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.cd_time then
        self.cur_time = 0
        self.is_ready = true
        elemsBinder.waitNode:SetActive(false)
        elemsBinder.cdNode:SetActive(false)
        elemsBinder.finishNode:SetActive(true)
        self:StopCD()
    else
        local precent = 1 - self.cur_time / self.cd_time
        elemsBinder.fill.fillAmount = precent
    end
end

function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end



function M:Destroy()    
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M
