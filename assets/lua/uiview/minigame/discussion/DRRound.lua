local M = class()

--instane:DR 对话框

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.elemBinder = nil
    self.roleAnimator = nil
    self.bind_shoot_call = nil
    self.shoot_ald = false
    self.shooting_fly = false
    self.play_enter = false
    self.bind_bullet_call = nil
    self.hander = nil
    self.hander2 = nil
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.roleAnimator = self.elemBinder.roleAnimator
    self.elemBinder.shootEvent.luaFunc = function(event_idx)
        if self.bind_shoot_call then
            self.bind_shoot_call(self.hander)
        end
    end
    UITools.AddSelfClickHandle(self, self.elemBinder.bullet.gameObject, self.OnClickBullet)
end

function M:OnClickBullet()
    if self.bind_bullet_call then
        self.bind_bullet_call(self.hander2)
    end
end

function M:BinderBulletEvent(call_back,hander)
    self.bind_bullet_call = call_back
    self.hander2 = hander
end

function M:BinderShootEvent(call_back,hander)
    self.bind_shoot_call = call_back
    self.hander = hander
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetBullet(bullet,mjicon,b_name,native_size)
    local elemBinder = self.elemBinder
    local text_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("DiscussGame",bullet)
    elemBinder.bullet.sprite = text_spr
    if native_size then
        elemBinder.bullet:SetNativeSize()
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

function M:SetRoleShow(actor)
    local elemBinder = self.elemBinder
    if actor == nil then
        self:SetActive(false)
        return
    end
    local role_id = actor:GetRoleId()
    if role_id then
        elemBinder.roleName.text = i18NStr["role_name_"..role_id]
        elemBinder.head.sprite = UIHelper.LoadHeadSimple(role_id,0,nil, self.uiResLoaderCmptCache)
        self:SetActive(true)
    end

    if self.play_enter == false then
        self.roleAnimator:Play("DRDiscussionMainPanel_Into")
        self.roleAnimator:Update(0)
        self.play_enter = true
    end
end

function M:Shoot()
    self.roleAnimator:Play("DRDiscussionMainPanel_Shoot")
end

function M:ShootDone()
    self.roleAnimator:Play("DRDiscussionMainPanel_BulletFill")
end

function M:CleanPanel()

    self.roleAnimator:Play("DRDiscussionMainPanel_Exit")
end


function M:ReadyPanel()


end


function M:ReSet()

end

function M:Destroy()
    
end

return M