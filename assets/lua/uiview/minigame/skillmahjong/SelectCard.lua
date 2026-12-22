--ins SkillItem
local M          = class()
local OffsetX    = 100
local PDL        = 60
local WIDTH      = 670

local ColorGray  = Color.New(114 / 255, 114 / 255, 114 / 255,1)
local ColorWhite  = Color.New(1,1,1,1)

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiCamera             = nil
    self.origin_wpos          = nil
    self.origin_local_pos     = nil
    self.flag                 = nil
    self.card_bg_id           = nil
    self.card_face_id         = nil
    self.id                   = nil
    self.point                = nil
    self.disable_drag         = false
    self.show_bao_pai_light   = false
    self.effect               = 0
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.uiCamera = GameModules.UIMgr:GetCamera()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.go)
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickCardItem) 
    UITools.AddSelfOnDrag(self, elemsBinder.go, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:SetFlag(flag)
    self.flag = flag
    if flag ~= 0 then
        UIHelper.ShowCardFlag(self.go,flag,self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id) 
    end
end

function M:GetFlag()
    return self.flag
end

function M:GetRealFlag()

    return self.flag & 0xFF
end

function M:GetId()
    return self.id
end

function M:SetId(id)
    self.id = id
end

function M:SetPoint(p)
    self.point = p
end

function M:SetEffect(effect)
    self.effect = effect
end

function M:GetPoint()
    return self.point
end

function M:GetEffect()
    return self.effect
end

function M:OnBeginDrag(eventData)
    if self.disable_drag then
        return
    end
    self:SetTopSibling()
    Event.Brocast(InternalEvt.on_select_hand_build_item,0,nil)
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
end

function M:OnClickCardItem()
    log("DDDDD____XXXX")
    Event.Brocast(InternalEvt.on_select_hand_build_item,1,self)
end

function M:OnDrag(eventData)
    if self.disable_drag then
        return
    end
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    self.transform.position = worldPos
    self.parent:CheckReplace(self,worldPos)
   
end

function M:OnEndDrag(eventData)
    if self.disable_drag then
        return
    end
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    local flag = self.parent:TryReplace(self,worldPos)
    self.transform.localPosition = self.origin_local_pos
    Event.Brocast(InternalEvt.on_select_hand_build_item,0,nil)
end

function M:SetOrginLocalPos(pos)
    self.origin_local_pos = pos
end


function M:SetLocalPos(pos)
    self.go.transform.localPosition = pos
end

function M:SetWorldPos(pos)
    self.go.transform.position = pos
end

function M:SetSelect(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.select:SetActive(flag)
end

function M:SetDisplay(data)
    self.data = data
end

function M:SetTopSibling()
    self.transform:SetSiblingIndex(100)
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

function M:SetDisable(flag)
    local elemsBinder = self.elemsBinder
    if not flag then
        UITools.RemoveSelfClickHandle(self,elemsBinder.go)
        UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickSelectCard)
        elemsBinder.cardBg.color = ColorWhite
    else
      --禁止
      UITools.RemoveSelfClickHandle(self,elemsBinder.go)
      elemsBinder.cardBg.color = ColorGray
    end
    self.disable_drag = flag
end

function M:ReBindClickEvent()
    local elemsBinder = self.elemsBinder
    UITools.RemoveSelfClickHandle(self,elemsBinder.go)
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickCardItem)
end

function M:OnClickSelectCard(go)
    Event.Brocast(InternalEvt.on_skillmahjong_item_ready,self.id)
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
