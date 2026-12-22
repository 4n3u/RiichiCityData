--连击
local M = class()
function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.sushiGameModel       = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.combo_count          = 0
    self.is_pause             = false
    self.cur_time             = 0
    self.combo_reset_time     = 0
    self.is_comboing          = false
    self.combo_show_time      = 2
    self.show_cur             = 0
    self.combo_show           = false
    self.combo_cal_num        = 0
    self:Init()
    self:InitEvent()
end

function M:Init()
    local val = self.sushiGameModel:GetConstFloatByName("combo_acc")
    self.combo_reset_time = val
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, self.go, self.OnClickPlate)
end


function M:OnUpdate()
    if self.is_pause then
        return
    end 
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.combo_reset_time then
        self.cur_time = 0
        self.combo_count = 0
        self.go:SetActive(false)
    end

    if self.combo_show then
        self.show_cur = self.show_cur + Time.deltaTime
        if self.show_cur >= self.combo_show_time then
            self.go:SetActive(false)
            self.combo_show = false
            self.show_cur = 0
        end 
    end

end

function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end

function M:Append(pos,count)
    local elemsBinder = self.elemsBinder
    self.combo_count = self.combo_count + count
    local combo_done = false
    if self.combo_count >= 3 then
        self.go:SetActive(true)
        self.combo_show = true
        self.show_cur = 0
        elemsBinder.number.text = self.combo_count - 2
        self.go.transform.position = pos
        combo_done = true
        self.combo_cal_num = self.combo_cal_num + 1
    else
        -- self.go:SetActive(false)
        -- self.combo_show = false
    end
    self.cur_time = 0
    return combo_done
end

function M:ResetCombo()
    self.combo_count = 0
    self.cur_time = 0
end

function M:GetComboNum()
    
    return self.combo_cal_num
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()    
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M
