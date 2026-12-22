
local M = class()
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIToggleComp = require "UIView/Common/UIToggleComp"

local multi_toggle_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(33 / 255, 69 / 255, 107 / 255)
}

local single_toggle_colors = {
    [1] = Color.New(53 / 255, 115 / 255, 159 / 255),
    [2] = Color.New(110 / 255, 159 / 255, 196 / 255),
}

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.tabs = nil
    self.input = nil
    self.toggle = nil
    self.eye_open = false
    self.tab_change_call = nil
    self.toggle_change_call = nil
    self.unfouce_change_call = nil
    self.custom_input_change_call = nil
    self.unfouce_change_idx_call = nil
    self.drop_down_change_call = nil
    self.cur_num = 0
    self.tip_str = nil
    self.tab_def = nil

    self:Init()
    self:InitEvent()
end

function M:Init()

end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    if elemsBinder.tabs then
       self.tabs = MultiToggleComp.new(elemsBinder.tabs, 1, multi_toggle_colors,function (is_select,idx)
           self:ChangeTab(idx)
       end)
    end

    if elemsBinder.setTip then
        UITools.AddSelfClickHandle(self,elemsBinder.setTip,self.OnClickTip)
    end

    if elemsBinder.toggle then
       self.toggle = UIToggleComp.new(elemsBinder.toggle, true, single_toggle_colors,function(is_select,idx)
            if self.toggle_change_call then
                self.toggle_change_call(is_select,elemsBinder)
            end
       end)
    end

    if elemsBinder.openEyeBtn then
        UITools.AddSelfClickHandle(self,elemsBinder.openEyeBtn,self.OnClickOpenEye)
    end

    if elemsBinder.closeEyeBtn then
        UITools.AddSelfClickHandle(self,elemsBinder.closeEyeBtn,self.OnClickCloseEye)
    end

    if elemsBinder.reduceBtn then
        UITools.AddSelfClickHandle(self,elemsBinder.reduceBtn,self.OnClickReduce)
    end

    if elemsBinder.addBtn then
        UITools.AddSelfClickHandle(self,elemsBinder.addBtn,self.OnClickAdd)
    end

    if elemsBinder.addTenBtn then
        UITools.AddSelfClickHandle(self,elemsBinder.addTenBtn,self.OnClickAddTen)
    end

    if elemsBinder.timeInput then
        UITools.AddSelfClickHandle(self,elemsBinder.timeInput,self.OnClickTimeSelect)
    end

    if elemsBinder.inputEv then
        elemsBinder.inputEv.luaFunc = function ()
            local val = self:GetInputNumVal()
            if self.unfouce_change_call then
                self.unfouce_change_call(val)
            end
        end
    end

    if elemsBinder.inputEvs then
        for idx,v in pairs( elemsBinder.inputEvs or {}) do
            v.luaFunc = function ()
                local val = self:GetInputNumByIdx(idx)
                if self.unfouce_change_idx_call then
                    self.unfouce_change_idx_call(idx,val)
                end
            end
        end
    end

    if elemsBinder.startDropdown then
        elemsBinder.startDropdown.onValueChanged:AddListener(
            function(idx)
               if self.drop_down_change_call then
                  self.drop_down_change_call(1,idx,self)
               end
            end
        )
    end

    if elemsBinder.endDropdown then
        elemsBinder.endDropdown.onValueChanged:AddListener(
            function(idx)
                if self.drop_down_change_call then
                    self.drop_down_change_call(2,idx,self)
                 end
            end
        )
    end  
end

function M:SetPlaceHolder(str)
    local elemsBinder = self.elemsBinder
    if elemsBinder.input then
        elemsBinder.input.placeholder.text = str
    end
end

function M:ChangeTab(idx)
    if self.tab_change_call then
        self.tab_change_call(idx,self.elemsBinder)
    end
end

function M:SetStartOptions(options)
    local elemsBinder = self.elemsBinder
    local start_options = elemsBinder.startDropdown.options
    start_options:Clear()
    for k,v in pairs(options or {}) do
        local option_data = UnityEngine.UI.Dropdown.OptionData.New()
        option_data.text = v
        start_options:Add(option_data)
    end
end

function M:SetEndOptions(options)
    local elemsBinder = self.elemsBinder
    local end_options = elemsBinder.endDropdown.options
    end_options:Clear()
    for k,v in pairs(options or {}) do
        local option_data = UnityEngine.UI.Dropdown.OptionData.New()
        option_data.text = v
        end_options:Add(option_data)
    end
end

function M:SetStartDropDownVal(val)
    local elemsBinder = self.elemsBinder
    elemsBinder.startDropdown.value = val
end

function M:SetEndDropDownVal(val)
    local elemsBinder = self.elemsBinder
    elemsBinder.endDropdown.value = val
end

function M:SetCustomNum(num)
    self.cur_num = num
    self:RefreshNumShow()
end

function M:GetCustomNum()
    return self.cur_num
end

function M:GetStartDropDownVal()
    local elemsBinder = self.elemsBinder
    return elemsBinder.startDropdown.value
end

function M:GetEndDropDownVal()
    local elemsBinder = self.elemsBinder
    return elemsBinder.endDropdown.value
end

function M:BindTabChangeCall(call)
    self.tab_change_call = call
end

function M:BindToggleChangeCall(call)
    self.toggle_change_call = call
end

function M:BindUnFouceChangeCall(call)
    self.unfouce_change_call = call
end

function M:BindUnFouceIdxChangeCall(call)
    self.unfouce_change_idx_call = call
end

function M:BindCustomInputChangeCall(call)
    self.custom_input_change_call = call
end

function M:BindDropDownChangeCall(call)
    self.drop_down_change_call = call
end

function M:SelectTab(idx,auto_call_bind_func)
    if self.tabs then
        self.tabs:SetSelect(idx)
        if auto_call_bind_func then
            if self.tab_change_call then
                self.tab_change_call(idx,self.elemsBinder)
            end
        end
    end
end

function M:GetSelectIdx()
    if self.tabs then
        local idx = self.tabs:GetSelectIdx()
        return idx
    end
    return 0
end

function M:OnClickTimeSelect()
    self.parent:SelectTime()
end

function M:OnClickTip(go)
    if self.tip_str then
        UIHelper.ShowView(UIViewDef.LeftDirectTips, self.tip_str, go.transform.position)
    end
end

function M:OnClickOpenEye()
    local elemsBinder = self.elemsBinder
    self.eye_open = false
    if elemsBinder.input then
        local passct = self.eye_open and csharp.InputField.ContentType.Standard or csharp.InputField.ContentType.Password
        elemsBinder.input.contentType = passct
        elemsBinder.input:ForceLabelUpdate()
        elemsBinder.closeEyeBtn:SetActive(true)
        elemsBinder.openEyeBtn:SetActive(false)
    end
end

function M:OnClickCloseEye()
    local elemsBinder = self.elemsBinder
    self.eye_open = true
    if elemsBinder.input then
        local passct = self.eye_open and csharp.InputField.ContentType.Standard or csharp.InputField.ContentType.Password
        elemsBinder.input.contentType = passct
        elemsBinder.input:ForceLabelUpdate()
        elemsBinder.closeEyeBtn:SetActive(false)
        elemsBinder.openEyeBtn:SetActive(true)
    end
end

function M:OnClickReduce()
    self.cur_num = self.cur_num - 1
    if self.custom_input_change_call then
        self.custom_input_change_call(self.cur_num)
    end
    self:RefreshNumShow()
end

function M:OnClickAdd()
    self.cur_num = self.cur_num + 1
    if self.custom_input_change_call then
        self.custom_input_change_call(self.cur_num)
    end
    self:RefreshNumShow()
end

function M:OnClickAddTen()
    self.cur_num = self.cur_num + 10
    if self.custom_input_change_call then
        self.custom_input_change_call(self.cur_num)
    end
    self:RefreshNumShow()
end

function M:RefreshNumShow()
    local elemsBinder = self.elemsBinder
    if elemsBinder.num then
        elemsBinder.num.text = self.cur_num
    end
end

function M:SetTabNames(names)
    if self.tabs then
        self.tabs:UpdateName(names)
    end
end

function M:SetTabActive(idx,flag)
    local tabs = self.elemsBinder.tabs
    if tabs and tabs[idx] then
        tabs[idx]:SetActive(flag)
    end
end

function M:SetTimeTxt(str)
    local elemsBinder = self.elemsBinder
    if elemsBinder.timeText then
        elemsBinder.timeText.text = str
    end
end

function M:SetDisable(flag)

    if self.tabs then
        self.tabs:DisableEditor(flag)
    end

    if self.toggle then
        self.toggle:DisableEditor(flag)
    end
    local elemsBinder = self.elemsBinder

    if elemsBinder.input then
        elemsBinder.input.interactable = not flag 
    end

    for k,v in pairs(elemsBinder.inputs or {}) do
        v.interactable = not flag 
    end
    if elemsBinder.startDropdown then
        elemsBinder.startDropdown.interactable = not flag 
    end
    if elemsBinder.endDropdown then
        elemsBinder.endDropdown.interactable = not flag 
    end
    if elemsBinder.addBtn then
    
        elemsBinder.addBtn:GetComponent("Image").raycastTarget = not flag
    end
    if elemsBinder.reduceBtn then
        elemsBinder.reduceBtn:GetComponent("Image").raycastTarget = not flag
    end
    if elemsBinder.addTenBtn then
        elemsBinder.addTenBtn:GetComponent("Image").raycastTarget = not flag
    end

    if elemsBinder.timeInput then
        elemsBinder.timeInput:GetComponent("Image").raycastTarget = not flag
    end

    if elemsBinder.closeEyeBtn then
        elemsBinder.closeEyeBtn:GetComponent("Image").raycastTarget = not flag
    end

    if elemsBinder.openEyeBtn then
        elemsBinder.openEyeBtn:GetComponent("Image").raycastTarget = not flag
        if flag then
            -- elemsBinder.input.contentType  = csharp.InputField.ContentType.Password
        else
            local passct = self.eye_open and csharp.InputField.ContentType.Standard or csharp.InputField.ContentType.Password
            elemsBinder.input.contentType = passct
        end
    end
end

function M:SetName(name)
    local set_name = self.elemsBinder.setName
    if set_name then
        set_name.text = name
    end
end

function M:SetNameFontSize(font_size)
    local set_name = self.elemsBinder.setName
    if set_name then
        set_name.fontSize = font_size
    end
end


function M:SetItemNames(names) 
    local elemsBinder = self.elemsBinder 
    for idx,v in pairs(elemsBinder.itemNames or {}) do
        local name = names[idx]
        v.text = name
    end
end

function M:SetTip(tip_str)
    self.tip_str = tip_str
end

function M:SetInputTip(input_tip)
    local elemsBinder = self.elemsBinder 
    if elemsBinder.inputTip then
        elemsBinder.inputTip.text = input_tip
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetBinder()
    return self.elemsBinder
end

function M:GetInputVal()
    local elemsBinder = self.elemsBinder 
    if elemsBinder.input then
        return elemsBinder.input.text
    end
    return nil
end

function M:GetToggleOn()
    if self.toggle then
        return self.toggle:IsSelect()
    end
    return false
end

function M:GetInputNumVal()
    local elemsBinder = self.elemsBinder 
    if elemsBinder.input then
        if elemsBinder.input.text == "" then
            return 0
        end
        return tonumber(elemsBinder.input.text)
    end
    return nil
end

function M:GetInputNumByIdx(idx)
    local elemsBinder = self.elemsBinder 
    if elemsBinder.inputs then
        if elemsBinder.inputs[idx].text == "" then
            return 0
        end
        return tonumber(elemsBinder.inputs[idx].text)
    end
    return nil
end

function M:SetInputValByIdx(idx,val)
    local elemsBinder = self.elemsBinder 
    if elemsBinder.inputs then
        elemsBinder.inputs[idx].text = val
    end
end

function M:SetInputDisplayByIdx(idx,flag)
    local elemsBinder = self.elemsBinder 
    if elemsBinder.inputs then
        local obj = elemsBinder.inputs[idx]
        obj.gameObject:SetActive(flag)
    end
end

function M:SetInputVal(val)
    local elemsBinder = self.elemsBinder 
    if elemsBinder.input then
        elemsBinder.input.text = val
    end
end

function M:SetTabValDef(def)
    self.tab_def = def
end


function M:GetSelectTabVal()
    local idx = self:GetSelectIdx()
    local val = self.tab_def[idx]
    return val
end

function M:SetToggle(flag,auto_call_bind_func)

    if self.toggle then
        self.toggle:SetSelect(flag)
    end
    if auto_call_bind_func then
        if self.toggle_change_call then
            self.toggle_change_call(flag,self.elemsBinder)
        end
    end
end

function M:SetSelectTabByVal(val,auto_call_bind_func)
    if self.tab_def == nil then
        return
    end
    local aim_idx = 1
    for idx,v in pairs(self.tab_def or {}) do
        if v == val then
            aim_idx = idx
            break
        end
    end

    if self.tabs then
        self.tabs:SetSelect(aim_idx)
    end
    if auto_call_bind_func then
        if self.tab_change_call then
            self.tab_change_call(aim_idx,self.elemsBinder)
        end
    end
end

function M:GetTabVal()
    return self.tab_def
end


return M