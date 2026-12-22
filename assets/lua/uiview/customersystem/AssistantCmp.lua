local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.ass_list_view        = nil
    self.display_data         = nil
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.ass_callback         = nil
    self.editor_able          = false
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.ass_list_view = SimpleListView.new(elemsBinder.content, elemsBinder.assistantItem, self.OnInitAssItem, self.OnUpdateAssItem, self)
end

function M:InitEvent()
    
end

function M:SetEditorAble(able)
    self.editor_able = able
end

function M:BindAssCallBack(ass_callback)
    self.ass_callback = ass_callback
end

function M:SetDisplayData(data)
    self.display_data = data
    self.ass_list_view:UpdateListData(self.display_data)
end

function M:OnInitAssItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickAssItem, item_info)
end

function M:OnUpdateAssItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = i18NStr[data.content]
end

function M:OnClickAssItem(go,item_info)
    if not self.editor_able then
        return
    end

    local data = item_info.data
    if data == nil then
        return
    end
    if self.ass_callback then
        self.ass_callback(self.parent,data)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetClickAssItemIdx(screen_pos)
    local content = self.elemsBinder.content
    for i = 0,content.childCount - 1 do
        local child = content:GetChild(i)
        local ele = CommonHelper.GetUIElemBinder(child.gameObject)
        if ele then
            local rtf = ele.img.transform:GetComponent("RectTransform")
            local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(rtf,screen_pos)
            if rtf.rect:Contains(localPos) then
                local idx = i + 1
                local data = self.display_data[idx]
                return idx,data
            end
        end
    end
    return 1,self.display_data[1]
end


function M:UpdateLanguage()

    if self.display_data == nil then
        return
    end
    self.ass_list_view:ReloadDatas()
end

function M:Destroy()

end

return M