local M = class()

--instane:章节开始

function M:ctor(root,parent)
    self.root = root
    self.cur_chapter_name = "DefaultChapterDialog"
    self.go = nil
    self.elemsBinder = nil
    --创建选项
    self:CreateChapterDialog()
end

function M:CreateChapterDialog()
    if self.go then
        csharp.GameObject.Destroy(self.go)
    end
    local pf_name = self.cur_chapter_name
    local pf_go = GameModules.ResMgr:LoadPrefab(EResType.UI,pf_name) 
    if pf_go == nil then
       return 
    end
    self.go = FunctionUtil.newObject(pf_go,self.root.transform)
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.go:SetActive(false)
end

function M:SetChapterDialog(chapter_dialog)
    if self.cur_chapter_name == chapter_dialog then
        return
    end
    self.cur_chapter_name = chapter_dialog
    self:CreateChapterDialog()
end

function M:SetActive(flag)
    local go = self.go
    if go == nil then
        return
    end
    go:SetActive(flag)
end


function M:SetChapter(content)
    local elemsBinder = self.elemsBinder
    elemsBinder.content.text = content
end

return M