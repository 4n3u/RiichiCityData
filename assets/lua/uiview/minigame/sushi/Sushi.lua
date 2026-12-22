local M = class()
local DOTween = csharp.DOTween

local SuShiType = {
    Salmon = 1, --三文鱼寿司
    Tuna   = 2, --金枪鱼寿司
    Shrimp = 4, --甜虾寿司
    Wagyu  = 3, --和牛寿司
}

--寿司的零件
local SuShiComponent = {
    Rice        = 1, --米饭
    SeaMoss     = 2, --海苔
    Salmon      = 3, --三文鱼
    Tuna        = 4, --金枪鱼
    Wagyu       = 5, --和牛
    Shrimp      = 6, --甜虾

    GreenPlate  = 7, --绿色盘子
    BluePlate   = 8, --蓝色盘子
    RedPlate     = 9, --红色盘子
}

--寿司零件
local SuShiStepConfig1 = {
    [SuShiComponent.Salmon] = "icon_sushi_swy",
    [SuShiComponent.Tuna]   = "icon_sushi_jqy",
    [SuShiComponent.Wagyu]  = "icon_sushi_hn",
    [SuShiComponent.Shrimp] = "icon_sushi_tx"
}

local SuShiStepConfig2 = {
    [SuShiComponent.Salmon] = "icon_sushi_swyht",
    [SuShiComponent.Tuna]   = "icon_sushi_jqyht",
    [SuShiComponent.Wagyu]  = "icon_sushi_hnht",
    [SuShiComponent.Shrimp] = "icon_sushi_txht"
}

local PlateConfig = {
    [SuShiComponent.GreenPlate] = "icon_dz_g",
    [SuShiComponent.BluePlate] = "icon_dz_b",
    [SuShiComponent.RedPlate] = "icon_dz_r",
}



function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.component_list       = {}
    self.append_plate         = nil
    self.apppend_rice         = nil
    self.append_meet          = nil
    self.append_seat          = false
    self.seat_idx             = nil
    self.can_recycle          = false
    self.clean_time           = 1
    self.is_using             = true
    self.origin_container     = self.go.transform.parent
    self:Init()
    self:InitEvent()
end

function M:Init()


end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickSuShi)
end

function M:ReSetOriginContainer()
    self.go.transform.parent = self.origin_container
end


function M:SetContainer(container)
    self.go.transform.parent = container
end


function M:SetSeatIdx(idx)
    self.seat_idx = idx
end

function M:GetSeatIdx()
    return self.seat_idx
end

function M:OnClickSuShi(go)
    if self.can_recycle then
        --回收盘子
        Event.Brocast(InternalEvt.on_sushi_clean,self)
        return
    end

    if self.append_plate and self.apppend_rice == nil then
        Event.Brocast(InternalEvt.on_sushi_obj_select)
        --放回盘子
        return
    end
    

    if self.append_plate and self.append_meet then
        Event.Brocast(InternalEvt.on_sushi_select,self)
    else
        Event.Brocast(InternalEvt.on_sushi_obj_select)
    end
end


function M:AppendReady(comp)
    local elemsBinder = self.elemsBinder
    local pos = elemsBinder.progress.transform.position
    --盘子
    if comp == SuShiComponent.GreenPlate or comp == SuShiComponent.BluePlate or comp == SuShiComponent.RedPlate then
        if self.append_plate == nil then
            return true,comp
        end
        return false,comp
    end

    --米饭
    if comp == SuShiComponent.Rice then
        if self.apppend_rice == nil then
            return true,comp,pos
        end
        return false,comp
    end

    --肉类
    if comp == SuShiComponent.Salmon or comp == SuShiComponent.Shrimp or comp == SuShiComponent.Tuna or comp == SuShiComponent.Wagyu then
        if self.apppend_rice == nil then
            return false,comp
        end
        if self.append_meet == nil then
            return true,comp,pos
        end
        return false,comp
    end
    

    --海苔
    if comp == SuShiComponent.SeaMoss then
        if self.append_meet == nil then
            return false,comp
        end
        if self.append_seat == false then
            return true,comp,pos
        end
        return false,comp
    end 
end

function M:AppendDone(comp)



     --盘子
     if comp == SuShiComponent.GreenPlate or comp == SuShiComponent.BluePlate or comp == SuShiComponent.RedPlate then
        if self.append_plate == nil then
            self.append_plate = comp
            self:RefreshSuShi()
            SoundManager.PlayWithPath("sushigame","se_gh_game_choose",SoundType.UI)
            return true,comp
        end
        return false,comp
    end

    --米饭
    if comp == SuShiComponent.Rice then
        if self.apppend_rice == nil then
            self.apppend_rice = comp
            self:RefreshSuShi()
            SoundManager.PlayWithPath("sushigame","se_gh_game_choose",SoundType.UI)
            return true ,comp
        end
        return false,comp
    end

    --肉类
    if comp == SuShiComponent.Salmon or comp == SuShiComponent.Shrimp or comp == SuShiComponent.Tuna or comp == SuShiComponent.Wagyu then
        if self.apppend_rice == nil then
            return false,comp
        end
        if self.append_meet == nil then
            self.append_meet = comp
            self:RefreshSuShi()
            SoundManager.PlayWithPath("sushigame","se_gh_game_choose",SoundType.UI)
            return true,comp
        end
        return false,comp
    end
    

    --海苔
    if comp == SuShiComponent.SeaMoss then
        if self.append_meet == nil then
            return false,comp
        end
        
        if self.append_seat == false then
            self.append_seat = true
            self:RefreshSuShi()
            SoundManager.PlayWithPath("sushigame","se_gh_game_choose",SoundType.UI)
            return true,comp
        end
        return false,comp
    end 
end

--寿司类型
function M:GetSuShiType()
    --三文鱼
    if self.append_meet == SuShiComponent.Salmon and self.append_plate == SuShiComponent.GreenPlate then
        return SuShiType.Salmon,self.append_seat
    end

    --金枪鱼 
    if self.append_meet == SuShiComponent.Tuna and self.append_plate == SuShiComponent.BluePlate then
        return SuShiType.Tuna,self.append_seat
    end

    --和牛
    if self.append_meet == SuShiComponent.Wagyu and self.append_plate == SuShiComponent.RedPlate then
        return SuShiType.Wagyu,self.append_seat
    end

    --甜虾
    if self.append_meet == SuShiComponent.Shrimp  and self.append_plate == SuShiComponent.RedPlate then
        return SuShiType.Shrimp,self.append_seat
    end
    return nil
end

--获取寿司类型
function M:GetPlateType()
    return self.append_plate
end

function M:AnimProgress()
    local elemsBinder = self.elemsBinder
    local target = elemsBinder.progress.transform
    local seq = DOTween.Sequence()
    local ac1 = target:DOScale(Vector3.New(1.2,1.2,1.2),0.1):SetEase(csharp.Ease.InSine)
    local ac2 = target:DOScale(Vector3.New(1,1,1),0.1):SetEase(csharp.Ease.InSine)
    seq:SetAutoKill(true)
    seq:Append(ac1)
    seq:Append(ac2)
end


--刷新寿司的显示
function M:RefreshSuShi()
    local elemsBinder = self.elemsBinder
    local count = #self.component_list
    --盘子
    if self.append_plate then
        elemsBinder.plate.gameObject:SetActive(true)
        local spr_name = PlateConfig[self.append_plate]
        elemsBinder.plate.sprite  = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon",spr_name)
    else
        elemsBinder.plate.gameObject:SetActive(false)
    end

    --海苔
    if self.append_seat then
        local spr_name = SuShiStepConfig2[self.append_meet]
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon",spr_name)
        elemsBinder.progress.sprite = spr
        elemsBinder.progress.gameObject:SetActive(true)
    else
        if self.append_meet == nil  and self.apppend_rice == nil then
            elemsBinder.progress.gameObject:SetActive(false)
        elseif self.apppend_rice and self.append_meet == nil then
            local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon","icon_sc_mf")
            elemsBinder.progress.sprite = spr
            elemsBinder.progress.gameObject:SetActive(true)
        elseif self.append_meet and self.apppend_rice then
            local spr_name = SuShiStepConfig1[self.append_meet]
            local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon",spr_name)
            elemsBinder.progress.sprite = spr
            elemsBinder.progress.gameObject:SetActive(true)
        end
    end
end

--吃掉了
function M:Eat()
    self.can_recycle = true
    local elemsBinder = self.elemsBinder
    elemsBinder.progress.gameObject:SetActive(false)
    elemsBinder.recycleBtn:SetActive(true)
end

function M:Throw()
    self.can_recycle = true
    local elemsBinder = self.elemsBinder
    elemsBinder.recycleBtn:SetActive(true)
end

function M:Recycle()
    csharp.GameObject.DestroyImmediate(self.go)
end

function M:SetLoaclPos(localpos)
    self.go.transform.localPosition = localpos
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetParent()
    return self.go.transform.parent
end


function M:Destroy()


end

return M