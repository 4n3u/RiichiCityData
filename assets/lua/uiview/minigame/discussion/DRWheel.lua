local M = class()

--instane:DR 转轮

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.elemBinder = nil
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetBullet(bullet,mjicon,b_name,navtive_size)
    local elemBinder = self.elemBinder
    local text_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("DiscussGame",bullet)
    elemBinder.bullet.sprite = text_spr
    if navtive_size then
        elemBinder.bullet:SetNativeSize()
    end

    if bullet == "center_icon2" then
        elemBinder.bullet.transform.localScale = Vector3.New(1,1.25,1)
    end

    if mjicon and mjicon ~= "" then
        elemBinder.mJIcon.gameObject:SetActive(true)
        elemBinder.mJIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DiscussGame",mjicon) 
    else
        elemBinder.mJIcon.gameObject:SetActive(false)
    end
    
    if b_name and b_name ~= "" then
        elemBinder.bulletName.text = b_name
    else
        elemBinder.bulletName.text = ""
    end
end

function M:Destroy()
    self:StopPrintTextCor()
end

return M