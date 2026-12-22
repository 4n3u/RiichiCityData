--碟子堆
local M = class()
function M:ctor(go,uiResLoaderCmptCache,plate_id,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.plate_id             = plate_id
    self.sushiGameModel       = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.count                = 3
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    local container = elemsBinder.layout
    local tempGo = elemsBinder.item.gameObject
    local lv = self.sushiGameModel:GetItemLevel(201)
    local count = self.sushiGameModel:GetItemPrice(201,lv)
    self.count = count
    
    for i = 1,self.count do
        local go = UIHelper.GetChildObj(container,tempGo,i)
        go:SetActive(true)
        go.transform.localPosition = Vector3.New(0,(i - 1) * 15,0)
    end

    --红色盘子
    if self.plate_id == 9 then
        local level = self.sushiGameModel:GetItemLevel(101)
        if level >= 1 then
            self:SetActive(true)
        else
            self:SetActive(false)
        end
    end
  
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, self.go, self.OnClickPlate)
end


function M:Append(count)
    local elemsBinder = self.elemsBinder

    local container = elemsBinder.layout
    local tempGo = elemsBinder.item.gameObject
    for i = 1,count do
        local go = UIHelper.GetChildObj(container,tempGo,self.count + i)
        go:SetActive(true)
        go.transform.localPosition = Vector3.New(0,((self.count+ i)  - 1) * 15,0)
    end
    self.count = self.count + count
end

function M:Reduce(count)
    local elemsBinder = self.elemsBinder
    self.count = self.count - count
    local container = elemsBinder.layout
    UIHelper.HideLeftObj(container,self.count)
end

function M:GetPlateType()
    return self.plate_id
end


function M:OnClickPlate(go)
    if self.count <= 0 then
        return
    end
    Event.Brocast(InternalEvt.on_plate_select,self,self.plate_id)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()    

end

return M
