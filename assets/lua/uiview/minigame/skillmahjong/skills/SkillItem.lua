--ins SkillItem base class
local M          = class()
local OffsetX    = 110
local OffsetY    = 110
local PDL        = 60
local WIDTH      = 670

function M:ctor(go,id,idx,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.id                   = id
    self.idx                  = idx
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.isDrag               = false
    self.uiCamera             = nil
    self.origin_wpos          = nil
    self.can_edit             = true
    self.beginPosX            = 0
    self.trigger_times        = 0
    self.ctrl_type            = 0
    self.config               = nil
    self.bao_cards            = {}
    self.build_hand_cards     = {}
    self.data                 = nil
    self.type                 = 0
    self.customer_click_event = false
    self:Init()
    self:InitEvent()
end

function M:SetCustomClickEvent(flag)
    self.customer_click_event = flag
end

function M:Init()
    local elemsBinder = self.elemsBinder

    local cfg = Configuration.skill_mahjong_config[self.id]
    if cfg then 
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(self.id)
        elemsBinder.name.text = ""
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)
    end
    local pos = self:GetCurItemPos(self.idx)
    self:SetLocalPos(pos)
    self.origin_wpos = self.transform.position
    self.uiCamera = GameModules.UIMgr:GetCamera()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.go, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    UITools.RemoveSelfClickHandle(self, elemsBinder.go)
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickSKillItem)
end

function M:SetData(data)
    self.data = data
end

function M:GetData()
    return self.data
end

function M:SetConfig(cfg)
    self.config = cfg
end

function M:GetConfig()
    return self.config
end

function M:GetNetId()
    return self.data.id
end

function M:GetdValue()
    return self.data.dValue
end

function M:GetCoins()
    return self.data.coins
end

function M:GetSellConis()
    return self.data.sellCoins
end

function M:SetType(type)
    self.type = type
end

function M:SetBuildHandCards(hand_cards)
    self.build_hand_cards = hand_cards
end

function M:GetBuildHandCards()
    return self.build_hand_cards
end

function M:SetBaoCards(bao_cards)
    self.bao_cards = bao_cards
end

function M:GetBaoCards()
    return self.bao_cards
end

function M:GetCurItemPos(idx)
    local begainX = - WIDTH / 2
    local x =  begainX + PDL + OffsetX * (idx - 1)
    local y = 0
    return Vector2.New(x,y)
end

function M:GetCurExpandPos(idx,line,expand_count)
    local begainX = - WIDTH / 2
    local x =  begainX + PDL + OffsetX * ((idx - line * expand_count) - 1)
    local y = -line * OffsetY
    return Vector2.New(x,y)
end


function M:TriggerTimes()
    return self.trigger_times
end

function M:IsTrigger()
    return self.trigger_times > 0
end

--返回手牌和待定牌的flag 数量
function M:GetFlagNum(realFlag)
    local selectCards = self.skillMahjongModel:GetSelectCards()
    local handCards = self.skillMahjongModel:GetUIHandCards()
    local count = 0
    for _,card in pairs(selectCards or {}) do
        if card:GetRealFlag() == realFlag then
            count = count + 1 
        end
    end
    for _,card in pairs(handCards or {}) do
        if card:GetRealFlag() == realFlag then
            count = count + 1 
        end
    end
    return count
end


function M:GetFlagNumIncRed(flag)
    local selectCards = self.skillMahjongModel:GetSelectCards()
    local handCards = self.skillMahjongModel:GetUIHandCards()
    local count = 0
    for _,card in pairs(selectCards or {}) do
        if card:GetFlag() == flag then
            count = count + 1 
        end
    end
    for _,card in pairs(handCards or {}) do
        if card:GetFlag() == flag then
            count = count + 1 
        end
    end
    return count
end

--------------------------------------------------------------------------------------------
function M:ReadyTrigger()
    --触发前奏，改变显示之类的逻辑
    return true
end

function M:ExitTrigger()
    ---退出触发
end

function M:Trigger()
    --触发
    self.trigger_times  = self.trigger_times + 1
    self:Shake()
end


function M:TriggerInTable()
    
    Event.Brocast(InternalEvt.on_skill_table_item_trigger,self)
end

--------------------------------------------------------------------------------------------

function M:Shake(speed)
    local elemsBinder = self.elemsBinder 
    if elemsBinder.aniamtor then
        elemsBinder.aniamtor:Play("SkillItemAnim",0,0)
        elemsBinder.aniamtor.speed = speed
    end
end

function M:ShakeDone()
    local elemsBinder = self.elemsBinder 
    if elemsBinder.aniamtor then
        elemsBinder.aniamtor:Update(1)
    end
end

function M:OnClickSKillItem(go)
    if self.customer_click_event then
       Event.Brocast(InternalEvt.skill_mahjong_click_item,self) 
    else
       UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,self.type,self.data.id,self.id,self.ctrl_type,nil,self.data.dValue,self.data.coins)
    end
end

function M:OnBeginDrag(eventData)
    if not self.can_edit then
        return
    end
    self.isDrag = true
    self:SetTopSibling()
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    self.beginPosX = worldPos.x
end

function M:OnDrag(eventData)
    if not self.can_edit then
        return
    end
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    local newPos = Vector3.New(worldPos.x,self.origin_wpos.y,0)
    self.transform.position = newPos 
    local dir = worldPos.x > self.beginPosX and 1 or -1
    local item = self.parent:CheckPassItem(self,self.idx,dir,newPos)
end

function M:OnEndDrag(eventData)
    if not self.can_edit then
        return
    end
    self.isDrag = false
    local solt = self.parent:GetSolt(self.idx)
    local wolrd_pos = solt:GetWorldPos()
    self:SetWorldPos(wolrd_pos)
    Event.Brocast(InternalEvt.on_skillmahjong_item_sort)
end

function M:MoveLeft(min_idx)
    if self.idx <= min_idx then
        return false
    end
    self.idx = self.idx - 1
    return true,self.idx
end

function M:MoveRight(max_idx)
    if self.idx >= max_idx then
        return false
    end
    self.idx = self.idx + 1
    return true,self.idx
end

function M:SetCanEdit(flag)
    self.can_edit = flag
    if flag == false then
        local cmp = csharp.EventHandlerComp.GetOrAdd(self.go)
        cmp.onDrag = nil
        cmp.onEndDrag = nil
        cmp.onBeginDrag = nil
    end
end

function M:SetLocalPos(pos)
    self.go.transform.localPosition = pos
end

function M:SetWorldPos(pos)
    self.go.transform.position = pos
end

function M:SetCtrlType(ctrl)
    self.ctrl_type = ctrl
end

function M:GetIdx()
    return self.idx
end

function M:SetIdx(idx)
    self.idx = idx
end

function M:GetId()
    return self.id
end

function M:SetDisplay(data)
    self.data = data
end

function M:SetTopSibling()
    self.transform:SetSiblingIndex(10)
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

function M:Destroy() 
    local elemsBinder = self.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.go)
    local cmp = csharp.EventHandlerComp.GetOrAdd(self.go)
    cmp.onDrag = nil
    cmp.onEndDrag = nil
    cmp.onBeginDrag = nil
end

return M
