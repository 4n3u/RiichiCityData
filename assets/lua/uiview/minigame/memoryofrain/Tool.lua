local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local TiledType = {
    Start      = 0, --开始
    Award      = 1, --道具奖励
    GoTo       = 2, --信的指引
    Shop       = 3, --小卖部
    Select     = 4, --选择事件
    Draw       = 5, --抽奖事件
    Memories   = 6, --记忆碎片
    End        = 7, --结束
}


--instane:地图各种道具
function M:ctor(go,idx,parent)
    self.go = go
    self.idx = idx
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.data = nil
    self.is_done = false
    self.parent = parent
    self.show_go = nil
end

function M:SetData(data)
    if data == nil then
        return
    end
    self.data = data
    local elemsBinder = self.elemsBinder

    if self.show_go then
        self.show_go:SetActive(false)
    end
    
    if data.convert then   
        elemsBinder.goodsNode:SetActive(true)
        local award = data.awardList[1]
        local item_cfg = Configuration.item_config[award.itemId]
        if item_cfg then
            elemsBinder.icon.sprite = self.parent.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon:SetNativeSize()
        end
        elemsBinder.num.text = "x"..award.count
        self.show_go = elemsBinder.goodsNode
        return
    end

    if data.type == TiledType.Award then
        elemsBinder.goodsNode:SetActive(true)
        local award = data.awardList[1]
        local item_cfg = Configuration.item_config[award.itemId]
        if item_cfg then
            elemsBinder.icon.sprite = self.parent.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon:SetNativeSize()
        end
        elemsBinder.num.text = "x"..award.count
        self.show_go = elemsBinder.goodsNode
    end

    if data.type == TiledType.End then
        elemsBinder.transmitNode:SetActive(true)
        self.show_go = elemsBinder.transmitNode
    end

    if data.type == TiledType.Memories then
        elemsBinder.memory:SetActive(true)
        self.show_go = elemsBinder.memory
    end

    if data.type == TiledType.Select then
        elemsBinder.question:SetActive(true)
        self.show_go = elemsBinder.question
    end

    if data.type == TiledType.Draw then
        elemsBinder.draw:SetActive(true)
        self.show_go = elemsBinder.draw
    end

    if data.type == TiledType.GoTo then
        elemsBinder.airplane:SetActive(true)
        self.show_go = elemsBinder.airplane
    end
    if data.type == TiledType.Shop then
        elemsBinder.shop:SetActive(true)
        self.show_go = elemsBinder.shop
    end
end

function M:GetData()
    return self.data
end

function M:SetDone(flag)
    self.is_done = flag
    self.elemsBinder.root:SetActive(not flag)
end

function M:GetDone()
    return self.is_done 
end

function M:GetIdx()
    return self.idx
end

function M:Active(flag)
    self.go:SetActive(flag)
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:SetSunnyDollDisplay(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.sunndyDoll:SetActive(flag)
end

function M:DestroySelf()
    csharp.GameObject.Destroy(self.go)
end

function M:GetTranRoot()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    local root = elemsBinder.sunndyDoll.transform.parent
    return root
end

function M:PlayCloseEff()
    
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    if elemsBinder.animator == nil then
        return
    end
    elemsBinder.animator:Play("")
    elemsBinder.animator:Play("TransmitNode_close")

    if elemsBinder.chuansongmen_FX then
        elemsBinder.chuansongmen_FX:SetActive(false)
    end
end

function M:PlayOpenEff()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    if elemsBinder.animator == nil then
        return
    end
    elemsBinder.animator:Play("")
    elemsBinder.animator:Play("TransmitNode_open")
    if elemsBinder.chuansongmen_FX then
       elemsBinder.chuansongmen_FX:SetActive(true)
    end
end


function M:SetMemoryIcon(spr)
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    if elemsBinder.icon2 == nil then
        return
    end
    elemsBinder.icon2.sprite = spr
end

return M