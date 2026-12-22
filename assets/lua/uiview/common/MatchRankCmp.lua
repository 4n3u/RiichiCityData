
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.lobbyModel           = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.player_eles          = {}
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    for k, go in pairs(elemsBinder.players or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.player_eles,ele)
    end
    local cache_rank_info = self.lobbyModel:GetCacheMatchRankData()
    if cache_rank_info == nil then
        elemsBinder.go:SetActive(false)
        return
    end
    elemsBinder.go:SetActive(true)
  
    local eles_list = {}
    if #cache_rank_info == 3 then
        eles_list = {self.player_eles[1],self.player_eles[2],self.player_eles[4],self.player_eles[3]}
        self.player_eles[1].go.transform.localPosition = Vector3.New(-163,0,0)
        self.player_eles[1].bg1:SetActive(false)
        self.player_eles[1].bg2:SetActive(true)
    else
        eles_list = {self.player_eles[1],self.player_eles[2],self.player_eles[3],self.player_eles[4]}
        self.player_eles[1].go.transform.localPosition = Vector3.New(-163,57,0)
        self.player_eles[1].bg1:SetActive(true)
        self.player_eles[1].bg2:SetActive(false)
    end

    for k,ele in ipairs(eles_list or {}) do
        local data = cache_rank_info[k]
        if data then
            ele.go:SetActive(true)
            ele.name.text = data.nickname
            ele.score.text = data.score
            ele.head.sprite = UIHelper.LoadHeadSimple(data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
        else
            ele.go:SetActive(false)
        end
    end
end

function M:Destroy()
    if self.go then
        csharp.GameObject.DestroyImmediate(self.go)
    end
end

return M