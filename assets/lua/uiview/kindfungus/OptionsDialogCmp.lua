local M = class()

--instane:选项

function M:ctor(root,parent)
    self.root = root
    self.parent = parent
    self.cur_options_name = "DefaultOptionsDialog"
    self.options_ele = {}
    self.go = nil
    self.options = {} --当前的选项
    self.is_wait_select = false
    self.menu_item = nil
    --创建选项
    self:CreateOptions()
end

function M:CreateOptions()

    if self.go then
        csharp.GameObject.Destroy(self.go)
    end
    local options_name = self.cur_options_name
    local options_go = GameModules.ResMgr:LoadPrefab(EResType.UI,options_name) 
    if options_go == nil then
       return 
    end
    self.options_ele = {}
    self.go = FunctionUtil.newObject(options_go,self.root.transform)
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    for idx,go in pairs(self.elemsBinder.options or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.options_ele,ele)
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickOption,idx) 
    end
    self.go:SetActive(false)
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
    
end

function M:setOptionsDialog(options_name)
    if options_name == self.cur_options_name then   
        return
    end
    self.cur_options_name = options_name
    self:CreateOptions()
end

function M:SetOptions(options,menu_item)
    
    self.menu_item = menu_item
    self.go:SetActive(true)
    self.options = options
    local select_alds = menu_item.select_alds or {}
    local open_lock = false
    local select_count = 0
    for k,v in pairs(options or {}) do
        if v.lock ~= 1 and v.lock ~= 2 then
            select_count = select_count + 1 
        end
    end

    if select_count == #select_alds then
        open_lock = true
    end
    for idx,ele in pairs(self.options_ele or {}) do
        local option = options[idx]
        if option then
            ele.optionsName.text = i18NStr[option.text]
            local display = true
            if option.count and option.count <= 0 then
                --不可选中 
                display = false
            end
            if option.lock == 1 then
                --不可选中
                display = false
            end
            if option.lock == 2 then
                display = false
                if open_lock then
                    display = true
                end
            end
            ele.go:SetActive(display)
        else
            ele.go:SetActive(false)
        end
    end
    self.is_wait_select = true
end

function M:OnClickOption(go,idx)
    local option = self.options[idx]
    if option == nil then
        return
    end
    --只能选中一次
    if option.count and option.count <= 0 then
        return
    end
    self.go:SetActive(false)
    self.parent:SelectOptions(option)
    self.is_wait_select = false
    --减少1次
    if option.count and option.count >= 1 then
        option.count = option.count - 1
    end

    local select_alds = self.menu_item.select_alds
    if self.menu_item.select_alds == nil then 
        self.menu_item.select_alds = {idx}
    else
        table.insert(self.menu_item.select_alds,idx)
    end
    --特指三周年梦狐剧情的关键分支
    if option.lockPlotId then
        ---@type DreamFoxModel
        local dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
        dreamFoxModel:SetPlotLockIdCache(option.lockPlotId)
    end
    if option.lockPlotId4Anniv then
        ---@type Anniversary4Model
        local anniversary4Model = GameModules.ModelMgr:GetModel(EModelType.Anniversary4Model)
        anniversary4Model:SetPlotLockIdCache(option.lockPlotId4Anniv)
    end
end

function M:GetIsWaittingSelect()
    return self.is_wait_select
end

return M