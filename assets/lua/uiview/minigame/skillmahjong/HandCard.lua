--ins SkillItem
local M          = class()
local OffsetX    = 100
local PDL        = 60
local WIDTH      = 670

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiCamera             = nil
    self.flag                 = nil
    self.origin_flag          = nil
    self.id                   = nil
    self.point                = nil
    self.show_bao_pai_light   = false
    self.effect               = 0
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickCardItem) 
end

function M:OnClickCardItem()
    Event.Brocast(InternalEvt.on_select_hand_build_item,2,self)
end


function M:SetFlag(flag)
    self.flag = flag
    UIHelper.ShowCardFlag(self.go,flag,self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
end

function M:SetOriginFlag(flag)
    self.origin_flag = flag
end

function M:GetOriginFlag()
    return self.origin_flag
end

function M:GetFlag()
    return self.flag
end

function M:GetRealFlag()
    return self.flag & 0xFF
end


function M:SetPoint(p)
    self.point = p
end

function M:GetPoint()
    return self.point
end

function M:SetId(id)
    self.id = id
end

function M:SetEffect(effect)
    self.effect = effect
end

function M:GetEffect()
    return self.effect
end

function M:GetId()
    return self.id
end

function M:SetLocalPos(pos)
    self.go.transform.localPosition = pos
end

function M:SetWorldPos(pos)
    self.go.transform.position = pos
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetWorldPos()
    return self.transform.position
end

function M:GetLocalPos()
    return self.transform.localPosition
end

function M:SetSelect(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.select:SetActive(flag)
end


function M:ShowBaoPaiLight(flag)
    local elemsBinder = self.elemsBinder
    self.show_bao_pai_light = flag
    if GameParam.BaoPaiTipType == EMBaoPaiDisplayType.None then
        elemsBinder.baoPaiEffect:SetActive(false)
        return
    end
    if flag then
        elemsBinder.baoPaiEffect:SetActive(true)
        if GameParam.BaoPaiTipType == EMBaoPaiDisplayType.Static then
            elemsBinder.effectAnim.gameObject:SetActive(false)
            elemsBinder.staticEffect:SetActive(false)
            elemsBinder.staticEffect:SetActive(true)
        else
            elemsBinder.effectAnim.gameObject:SetActive(false)
            elemsBinder.effectAnim.gameObject:SetActive(true)
            elemsBinder.staticEffect:SetActive(false)
        end
    else
        elemsBinder.baoPaiEffect:SetActive(false)
    end
end

function M:SyncBaoPaiLight()
    if self.show_bao_pai_light then
        self:ShowBaoPaiLight(self.show_bao_pai_light)
    end
end

function M:Destroy() 

end

return M
