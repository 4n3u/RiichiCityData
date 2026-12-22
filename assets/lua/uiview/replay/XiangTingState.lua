local M = class()
--ins 向听数
function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.xiang_ting_num = 0
    self.is_show = false
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
    self:UpdateLanguage()
end

function M:Init()

end

function M:SetIsShow(is_flag)
    self.is_show = is_flag
    if self.is_show then
        if self.xiang_ting_num > 0 then
            self:SetActive(true)
        else
            self:SetActive(false)
        end
    else
        self:SetActive(false)
    end
end

function M:Refresh(xiang_ting_num)
    self.xiang_ting_num = xiang_ting_num
    if xiang_ting_num > 0 then
        if self.is_show then
            self:SetActive(true)
        else
            self:SetActive(false)
        end
        self.elemsBinder.name.text = string.format(i18NStr.ai_study_overview_title1_table_sided_wait,self.xiang_ting_num)
    else
        self:SetActive(false)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:UpdateLanguage()
    self:Refresh(self.xiang_ting_num)
end

function M:Destroy()

end

return M