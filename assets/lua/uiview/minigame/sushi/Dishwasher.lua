--洗碗机

local Plate2Icon = {
    [7] = "icon_dz_g",
    [8] = "icon_dz_b",
    [9] = "icon_dz_r"
}


local M = class()
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.sushiGameModel       = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.clean_time           = 0
    self.is_pause             = false
    self.is_cleaning          = false
    self.ready_list           = {}
    self.cur_time             = 0
    self.cleaning_list        = {}
    self:Init()
    self:SetFever(false)
    self:InitEvent()
end

function M:Init()

end

function M:SetFever(flag)
    if flag then
        self.clean_time = self.sushiGameModel:GetConstFloatByName("fever_clean_cd")
    else
        local lv = self.sushiGameModel:GetItemLevel(301)
        local time = self.sushiGameModel:GetItemPrice(301,lv)
        self.clean_time = time
    end
end


function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.cleanBtn, self.OnClickClean)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end


function M:OnUpdate()
    if not self.is_cleaning then
        return
    end
    if self.is_pause then
        return
    end
    local elemsBinder = self.elemsBinder
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.clean_time then
        self:OnCleanDone()
    else
        local precent = 1 - self.cur_time / self.clean_time
        elemsBinder.fill.fillAmount = precent
    end
end

function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end

function M:GetIsClean()
    return self.is_cleaning
end

function M:Append(plate_type)
    local elemsBinder = self.elemsBinder
    table.insert(self.ready_list,plate_type)
    local container = elemsBinder.layout
    local tempGo = elemsBinder.plate.gameObject
    local count = #self.ready_list 
    local go = UIHelper.GetChildObj(container,tempGo,count)
    local img = go:GetComponent("Image")
    go.transform.localPosition = Vector3.New(0,(count - 1) * 15,0)
    img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon",Plate2Icon[plate_type])
    go:SetActive(true)
    if not self.is_cleaning then
        if count > 0 then
            elemsBinder.cleanBtn:SetActive(true)
        end
    end
end

function M:OnClickClean()    
    if self.is_cleaning then
        return
    end
    local elemsBinder = self.elemsBinder
    self.cleaning_list = TableUtil.CloneTable(self.ready_list)
    self.ready_list = {}
    local is_fever = self.parent:GetIsInFever()
    self:SetFever(is_fever)
    self.is_cleaning = true
    local container = elemsBinder.layout
    UIHelper.HideLeftObj(container,0)
    elemsBinder.cdNode:SetActive(true)
    elemsBinder.cleanBtn:SetActive(false)
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:OnCleanDone()
    local elemsBinder = self.elemsBinder
    self.cur_time = 0
    self.is_cleaning = false
    --洗完了
    UpdateBeat:Remove(self.OnUpdate, self)
    --分发
    local blue_num = 0
    local green_num = 0
    local red_num = 0
    for k,v in pairs(self.cleaning_list or {}) do
        if v == 7 then
            green_num = green_num + 1
        end
        if v == 8 then
            blue_num = blue_num + 1
        end
        if v == 9 then
            red_num = red_num + 1
        end
    end
    self.cleaning_list = {}

    if #self.ready_list > 0 then
        elemsBinder.cleanBtn:SetActive(true)
    end
    elemsBinder.cdNode:SetActive(false)
    Event.Brocast(InternalEvt.on_clean_plate_done,green_num,blue_num,red_num)
end

function M:Destroy()    
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M
