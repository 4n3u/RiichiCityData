local M = class()

--instane:选项

function M:ctor(root,config)
    self.root              = root
    self.config            = config
    self.cur_location_name = "DefaultLocationDialog"
    self.go                = nil
    self.elemsBinder       = nil
    self:CreateTransition()
end

function M:CreateTransition()
    if self.go then
        csharp.GameObject.Destroy(self.go)
    end
    local location_name = self.cur_location_name
    local trans_go = GameModules.ResMgr:LoadPrefab(EResType.UI,location_name) 
    if trans_go == nil then
       return 
    end
    self.go = FunctionUtil.newObject(trans_go,self.root.transform)
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.go:SetActive(false)
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
end

--获取配置
function M:GetConfig()
    return self.config
end

function M:SetLocationDialog(location_name)
    if location_name == self.cur_location_name then   
        return
    end
    self.cur_location_name = location_name
    self:CreateTransition()
end

function M:ActiveTransition(flag,content)
    if self.go == nil then
        return
    end
    self.go:SetActive(flag)
    if flag then
        self.elemsBinder.name.text = content
    end
end


return M