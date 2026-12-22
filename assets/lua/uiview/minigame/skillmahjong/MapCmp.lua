--ins MapCmp
local M = class()
--地块类型
local TiledType = {

}
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)

    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder

end


function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:SetActive(flag)
    self.go:SetActive(false)
end

--生成地图
function M:GenMaps()


end


function M:GetTileds()
    

end

function M:SetDatas(datas)
    
end

function M:Destroy() 

end

return M
