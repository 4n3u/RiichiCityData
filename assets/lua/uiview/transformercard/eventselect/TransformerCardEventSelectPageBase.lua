---@class TransformerCardEventSelectPageBase
local M = class()

---@param mainView TransformerCardMainView
function M:ctor(go, uiResLoaderCmptCache,mainView)
    self.itemGo = go
    self.transform = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.mainView = mainView

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    local uiElemsBinder = CommonHelper.GetUIElemBinder(go)
    self.uiElemsBinder = uiElemsBinder

    self:OnInit()
end

-- override
function M:OnInit() end
function M:OnInitEvent() end
function M:OnUnInitEvent() Event.RemoveSelfListener(self) end
function M:UpdateView(nodeInfo) end

function M:IsShowed()
    return self.itemGo.gameObject.activeSelf
end

function M:SetActive(isActive)
    self.itemGo:SetActive(isActive)
    if isActive then
        self:OnShow()
    else
        self:OnClose()
    end
end

function M:DatasToGroupDatas(datas)
    local len = #datas
    local groupDatas = {}

    if len <= 3 then
        table.insert(groupDatas, datas)
    else
        local colCnt = self:GetGroupDataColCnt(datas)
        local groupData = {}
        local cnt = 1
        for i, v in ipairs(datas) do
            if cnt > colCnt then
                cnt = 1
                groupData = {}
            end

            if cnt == 1 then
                table.insert(groupDatas, groupData)
            end

            table.insert(groupData, v)
            cnt = cnt + 1
        end
    end
    return groupDatas
end

function M:GetGroupDataColCnt(datas)
    return math.ceil(#datas / 2)
end

function M:OnShow()

end

function M:OnClose()

end

return M