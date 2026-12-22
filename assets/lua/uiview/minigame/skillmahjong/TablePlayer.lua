--牌桌内玩家
local M             = class()
local cache_vec3    = Vector3.New(0,0, 0)
local discard_space = 0.002

local chair_id_to_lizhibang = {
    [1] = {
        lizhibang_pos = Vector3.New(0, 0.024, -0.125), 
        lizhibang_rot = Vector3.New(0, 90, 0), 
    },
    [2] = {
        lizhibang_pos = Vector3.New(0.125, 0.024, 0), 
        lizhibang_rot = Vector3.New(0, 0, 0),
    },
    [3] = {
        lizhibang_pos = Vector3.New(0, 0.024, 0.125),
        lizhibang_rot = Vector3.New(0, -90, 0),
    },
    [4] = {
        lizhibang_pos = Vector3.New(-0.125, 0.024, 0),
        lizhibang_rot = Vector3.New(0, 180, 0),
    }
}

function M:ctor(go,seat_idx,parent)
    local elemsBinder     = CommonHelper.GetUIElemBinder(go)
    self.elemsBinder      = elemsBinder
    self.privateNode      = elemsBinder.privateNode
    self.cachePrivateNode = self.privateNode
    self.discardNode      = elemsBinder.discardNode
    self.publicNode       = elemsBinder.publicNode
    self.northNode        = elemsBinder.northNode
    self.seat_idx         = seat_idx
    self.isLook           = false
    self.isSortAnim       = true
    self.isCameraLock     = false
    self.lizhiGo          = nil
    self.parent           = parent
    self.isLizhi          = false
    self.discardList      = {}
    self.outCardList      = {}
    self.privateList      = {}
    self.items            = {}
    self.groupList        = {}
    self.ziMoList         = {}
    self.publicList       = {}
    self.ting_list        = nil
    self.chair_id         = 0
    self.lastOutCard      = nil
 
    self.lizhi_bang_id    = 13001
    self.lastDrawCard     = nil
    self.cur_score        = 0
    self.init_score       = 0
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:SetChairId(id)
    self.chair_id = id
end

function M:SetLizhiBangId(id)
    self.lizhi_bang_id = id
end

function M:SetCameraLock(isCameraLock, lookPrivateNode)
    self.isCameraLock = isCameraLock
    self.isLook = isCameraLock
    if isCameraLock then
        self.privateNode = lookPrivateNode
    else
        self.privateNode = self.cachePrivateNode
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

--出牌
function M:Play(flag, index,is_lizhi)
    local card = nil
    if self.isLook then
        if index == nil then
            for i = #self.privateList,1,-1 do
                local find_card = self.privateList[i]        
                if find_card:GetFlag() == flag then
                    card = find_card 
                    index = i
                    break
                end
            end
        else
            card = self.privateList[index]
        end
    else
        local idx = #self.privateList
        card = self.privateList[idx]
        index = idx
    end

    if card == nil then
        return
    end

    local cardFlag = card:GetFlag()
    if cardFlag == 0 then
        card:ChangeFlag(flag)
    else
        if cardFlag ~= flag then
            card:ChangeFlag(flag)
        end
    end
    self.lastAction  = EMjActionType.ActionOutCard
    self.lastOutCard = card
    card:SetIsOper(false)
    card:ShowCard(true)
    table.remove(self.privateList, index)
    --放到弃牌牌堆去
    self:MoveToDiscard(card, is_lizhi)
    self.isLizhi = is_lizhi
    return card
end

--摸牌
function M:Deal(card)
    card:SetParent(self.privateNode)
    local privateCount = #self.privateList
    local beginPosX = 0
    cache_vec3.x = GameParam.MjCardW * privateCount + beginPosX
    cache_vec3.y = 0
    cache_vec3.z = 0
    card:SetPos(cache_vec3)
    card:SetIndexOfSet(privateCount + 1)
    table.insert(self.privateList, card)
    if self.isCameraLock then
        card:ChangeToLockView(true)
        card:UpdateCardNode(EMjTileNode.LockNode)
    else
        card:UpdateCardNode(EMjTileNode.Private)
    end
end

function M:Draw(card)
    self.lastAction = EMjActionType.ActionDrawCard 
    card:SetParent(self.privateNode)
    local privateCount = #self.privateList
    local beginPosX = 0
    cache_vec3.x = GameParam.MjCardW * privateCount + beginPosX + GameParam.DrawOffsetDis  
    cache_vec3.y = 0
    cache_vec3.z = 0
    card:SetPos(cache_vec3)
    card:SetIndexOfSet(privateCount + 1)
    table.insert(self.privateList, card)
    if self.isCameraLock then
        card:ChangeToLockView(true)
        card:UpdateCardNode(EMjTileNode.LockNode)
    else
        card:UpdateCardNode(EMjTileNode.Private)
    end
    self.lastDrawCard = card

end

function M:AnGang(flag)

    local real_flag = flag & 0xFF
    local cardIdxs = {}
    if self.isLook then
        for k,card in ipairs(self.privateList or {}) do
            if card:GetRealFlag() == real_flag and #cardIdxs < 4 then
                table.insert(cardIdxs,k)
            end
        end
    else
        for k,card in ipairs(self.privateList or {}) do
            if #cardIdxs < 4 then
                table.insert(cardIdxs,k)
            end
        end
    end

    local removeList = {}
    --按真实位置取
    local privateCount = #self.privateList
    for i = privateCount, 1 , -1 do
        local card = self.privateList[i]
        for _, idx in ipairs(cardIdxs) do
            if idx == i then
                table.insert(removeList, card)
                table.remove(self.privateList, i)
                break
            end
        end 
    end

    local is_chi_bao = GameHelper.IsChiBaoPai(flag)

    if not self.isLook then
        if is_chi_bao then
            for k,card in pairs(removeList or {}) do
                if k == 2 then
                    card:ChangeFlag(flag)
                else
                    card:ChangeFlag(real_flag)
                end
            end
        else
            for k,card in pairs(removeList or {}) do
                card:ChangeFlag(flag)
            end
        end
    end

    self:MoveToPublic(removeList, EMjActionType.ActionAnGang)
    self:RepositionHandCard(true)
    self.lastAction  = EMjActionType.ActionAnGang
    return removeList
end

function M:ChiHu(card)
    --胡了--
    self.lastAction  = EMjActionType.ActionChiHu
    Event.Brocast(InternalEvt.on_skillmahjong_animtion,6,self.seat_idx)
end

function M:ZiMo(card,flag)
    local find_card = nil
    for _, _card in ipairs(self.privateList) do
        if _card == card then
            find_card = _card
            table.remove(self.privateList, _)
            break
        end
    end

    if find_card then
        card:ChangeFlag(flag)
    end
    self.lastAction  = EMjActionType.ActionZiMo
    Event.Brocast(InternalEvt.on_skillmahjong_animtion,5,self.seat_idx)
    return find_card
end

function M:RepositionHandCard(isAnim, keepDrawCard)
    local privateCount = #self.privateList
    local beginPosX = 0  
    local offset_z, offset_y = self:GetPrivateOffsetZ()
    cache_vec3:Set(0, 0, offset_z)
    local lastCard
    if keepDrawCard and self.lastAction == EMjActionType.ActionDrawCard then
        lastCard = self.privateList[privateCount]
    end

    for i = 1, privateCount do
        local card = self.privateList[i]
        if card ~= lastCard then
            card:ShowCard(true)
            cache_vec3.y = offset_y
            cache_vec3.x = GameParam.MjCardW * (i - 1) + beginPosX
            card:MoveToPos(cache_vec3, isAnim and self.isSortAnim,self.isLook,false)
            cache_vec3.y = 0
            card:UpdatePos(cache_vec3)
        end
    end
end



function M:GetPrivateOffsetZ()
    return 0, 0
end

--立直棒
function M:FallLiZhiBang()
    local lizhibang_resname = CommonHelper.GetRealResNameOnRoom(EnumDefine.ItemType.RiichiStick,self.lizhi_bang_id);
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, lizhibang_resname)
    local liZhiGo = FunctionUtil.newObject(prefab,nil)
    local pos_info = chair_id_to_lizhibang[self.chair_id]
    liZhiGo.transform.parent = nil
    liZhiGo.transform.position = pos_info.lizhibang_pos
    liZhiGo.transform.localEulerAngles = pos_info.lizhibang_rot
    self.lizhiGo = liZhiGo
end

function M:DestroyLizhiBang()
    if self.lizhiGo then
        csharp.GameObject.DestroyImmediate(self.lizhiGo)
        self.lizhiGo = nil
    end
end

function M:MoveToDiscard(card,is_lizhi)    
    if self.isCameraLock then
        card:ChangeToLockView(false)
    end
    card:KillTweens()
    card:UpdateCardNode(EMjTileNode.Discard)
    local discardNode = self.discardNode
    card:SetParent(discardNode)
    card:SetIsLiZhi(is_lizhi)
    --移入弃牌堆
    local x,y, z = self:GetCurDiscardPos(is_lizhi)
    card:KillTweens()
    card:SetPos(cache_vec3:Set(x, y, z))
    if not is_lizhi then
        --打乱下牌的旋转
        local r_v = math.random(1, 100)
        if r_v <= 30 then
            if math.random(1, 100) <= 50 then
                card:SetLocalAngles(cache_vec3:Set(0, 1.65, 0))
            else
                card:SetLocalAngles(cache_vec3:Set(0, -1.65, 0))
            end
        end
    end
    table.insert(self.discardList, card)
    table.insert(self.outCardList, card)
    card:ChangeToSmallTex()
    card:SetIsOutCard(true)
end

function M:MoveToZimoNode(card)
    card:KillTweens()
    card:SetParent(self.northNode)
    card:ChangeToLockView(false)
    card:UpdateCardNode(EMjTileNode.Public)
    card:ChangeToSmallTex()
    local x, y, z = self:GetCurZiMoPos()
    card:SetPos(cache_vec3:Set(x, y, z))
    table.insert(self.ziMoList, card)
end


function M:GetCurPublicPos(isHorizontal)
    local x = 0
    local y = 0
    local z = 0

    for _, card in ipairs(self.publicList) do
        if not card:GetIsBuGang() then
            if card:GetIsHorizontal() then
                x = x - GameParam.MjCardH
            else
                x = x - GameParam.MjCardW
            end
        end
    end

    if isHorizontal then
        x = x - (GameParam.MjCardH - GameParam.MjCardW) / 2
        z = z + (GameParam.MjCardH - GameParam.MjCardW) / 2
    end

    return x, y, z
end


function M:GetCurDiscardPos(is_lizhi)
    local x = 0
    local z = 0
    local y = 0

    local tile_with = GameParam.MjCardW - 0.001
    local mj_card_width = tile_with + discard_space
    local expand_space = 0.005
    local defaultMaxRowCount = 12 -- 默认区域最多单行数量
    local maxRow = 2 -- 最大行数
    local lastIsLiZhi = false
    local cnt = #self.discardList + 1
    local level = -1
    for i = 1, cnt do
        local card = self.discardList[i]
        local index = i
        local maxRowCount = defaultMaxRowCount

        local col_num = (index - 1) % maxRowCount + 1 --列
        local row_num = math.ceil(index / maxRowCount)  --行

        level = math.floor((row_num - 1) / 2)

        if row_num % 2 == 0 then
            row_num = 2
            z = GameParam.MjCardH
        else
            row_num = 1
            z = 0
        end

        if col_num == 1 then
            x = 0
            lastIsLiZhi = false
            z = (row_num - 1) * GameParam.MjCardH
        else
            x = x + mj_card_width
        end


        if lastIsLiZhi then
            x = x + (GameParam.MjCardH - tile_with) / 2 - discard_space
            lastIsLiZhi = false
        end

        local isLiZhi = (card and card:GetIsLiZhi()) or (not card and is_lizhi)

        if isLiZhi then
            x = x + (GameParam.MjCardH - tile_with) / 2 - discard_space
            lastIsLiZhi = true
        end
    end

    return x,-level * GameParam.MjCardTH, z
end

function M:GetCurZiMoPos()
    --要叠叠乐
    local x = 0
    local y = 0
    local z = 0
    local total_count = #self.ziMoList + 1
    if total_count > 4 then
        local h = math.floor(total_count / 4)
        local less = total_count % 4 
        if less == 0 then
            less = 4
            h = h - 1
        end
        for i = 1,less - 1,1 do
            x = x - GameParam.MjCardW
        end
        y = -h * GameParam.MjCardTH
        return x,y,z 
    else
        for i = 1,total_count -1,1 do
            x = x - GameParam.MjCardW
        end
        return x,y,z  
    end
end

function M:GetLastDrawCard()
    return self.lastDrawCard
end

function M:GetLastOutCard()
    return self.lastOutCard
end

function M:UpdateHandIndex()
    for _, card in ipairs(self.privateList) do
        card:SetIndexOfSet(_)        
    end
end



function M:MoveToPublic(removeList,actionType)

    if actionType == EMjActionType.ActionAnGang then
        GameHelper.SortAnGangCards(removeList, true)
    end



    for _, card in ipairs(removeList) do
        card:KillTweens()
        local publicCount = #self.publicList
        card:SetParent(self.publicNode)
        card:ChangeToLockView(false)
        --碰的牌朝向上出牌的玩家
        local isHorizontal = false
        if card == self.lastOutCard then
            isHorizontal = true
            self.lastOutCard:SetIsHorizontal(true)
        end

        local x, y, z = self:GetCurPublicPos(isHorizontal)
        if actionType == EMjActionType.ActionAnGang then
            --第一张和最后一张都要翻过来
            if _ == 1 or _ == 4 then
                card:SetLocalAngles(cache_vec3:Set(-180, 0, 0))
                card:UpdateCardNode(EMjTileNode.Public, true)
            else
                card:UpdateCardNode(EMjTileNode.Public)
            end
        else
            card:UpdateCardNode(EMjTileNode.Public)
        end
        card:ChangeToSmallTex()
        card:SetPos(cache_vec3:Set(x, y, z))
        table.insert(self.publicList, card)
    end
    table.insert(self.groupList, {action = actionType, cards = removeList, out_card = self.lastOutCard})
end

function M:GetTingList()
    return self.ting_list
end

function M:SetTingList(list)
    self.ting_list = list
    if self.isLook then
        Event.Brocast(InternalEvt.on_skillmahjong_tinglist,self.ting_list)  
    end
end


--理牌
function M:SortCard()
    
end

function M:GetIsLizhi()
    return self.isLizhi
end

function M:SetIsLizhi(flag)
    self.isLizhi = flag
end

function M:GetItems()
    return self.items
end

function M:SetItems(items)
    self.items = items
end

--推牌
function M:PullCard()
    

end


function M:GetCardByIdx(idx)

    return self.privateList[idx]
end

function M:GetCardByType(flag_type)
    local res = {}
    for k, card in pairs(self.privateList or {}) do
        local mty = card:GetFlagType()
        if mty == flag_type then
            table.insert(res,card)
        end
    end
    return res
end

function M:GetCardInPublic(flag)
    for i = #self.discardList ,1 -1 do
        local card = self.discardList[i]
        if card:GetFlag() == flag then
            return card
        end
    end
    return nil
end

function M:GetPrivateNum()
    return #self.privateList
end

function M:SetInitScore(score)
    self.init_score = score
end

function M:GetInitScore()
    return self.init_score
end

function M:SetCurScore(score)
    self.cur_score = score
end

function M:GetCurScore()
    return self.cur_score
end

function M:GetHasGangCondition()
    local flag = false
    local flag_list = {}
    for k,card in pairs(self.privateList or {}) do
        local real_flag = card:GetRealFlag()
        if flag_list[real_flag] == nil then
            flag_list[real_flag] = 1
        else
            flag_list[real_flag] = flag_list[real_flag] + 1
            if flag_list[real_flag] >= 3 then
                flag = true
                break
            end
        end
    end
    return flag
end


function M:RefreshBaoPaiLight(bao_list)
    
    if self.isLook then
        for k,card in pairs(self.privateList or {}) do
            local is_bao_pai = false
            for _,bao_card in pairs(bao_list or {}) do
                if card:GetRealFlag() == bao_card then
                    is_bao_pai = true
                    break
                end
            end

            if is_bao_pai then
                card:ShowBaoPaiLight()
                if card.lightGo ~= nil then
                    GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                end
            else
                local flag = card:GetFlag()
                if flag~= 0 and GameHelper.IsChiBaoPai(flag) then
                    card:ShowBaoPaiLight()
                    if card.lightGo ~= nil then
                        GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                    end
                end
            end
        end
    end
   
    for k,card in pairs(self.discardList or {}) do
        local is_bao_pai = false
        for _,bao_card in pairs(bao_list or {}) do
            if card:GetRealFlag() == bao_card then
                is_bao_pai = true
                break
            end
        end
        if is_bao_pai then
            card:ShowBaoPaiLight()
            if card.lightGo ~= nil then
                GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
            end
        else
            local flag = card:GetFlag()
            if flag~= 0 and GameHelper.IsChiBaoPai(flag) then
                card:ShowBaoPaiLight()
                if card.lightGo ~= nil then
                    GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                end
            end
        end
    end

    for k,card in pairs(self.ziMoList or {}) do
        local is_bao_pai = false
        for _,bao_card in pairs(bao_list or {}) do
            if card:GetRealFlag() == bao_card then
                is_bao_pai = true
                break
            end
        end
        if is_bao_pai then
            card:ShowBaoPaiLight()
            if card.lightGo ~= nil then
                GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
            end
        else
            local flag = card:GetFlag()
            if flag ~= 0 and GameHelper.IsChiBaoPai(flag) then
                card:ShowBaoPaiLight()
                if card.lightGo ~= nil then
                    GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                end
            end
        end
    end

    for k, item in pairs(self.groupList or {}) do
        if item.action == EMjActionType.ActionAnGang then

            local list = {item.cards[2],item.cards[3]}
            for _,card in pairs(list or {}) do
                local  is_bao_pai = false
                for _,bao_card in pairs(bao_list or {}) do
                    if card:GetRealFlag() == bao_card then
                        is_bao_pai = true
                        break
                    end
                end

                    if is_bao_pai then
                        card:ShowBaoPaiLight()
                        if card.lightGo ~= nil then
                            GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                        end
                    else
                        local flag = card:GetFlag()
                        if flag ~= 0 and GameHelper.IsChiBaoPai(flag) then
                        card:ShowBaoPaiLight()
                        if card.lightGo ~= nil then
                            GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                        end
                    end
                end
            end
        end
    end
end

function M:UpdateAllTileWG()
    
    for _, card in ipairs(self.privateList or {}) do
        card:UpdateTileWG()
    end
    for _, card in ipairs(self.publicList or {}) do
        card:UpdateTileWG()
    end

    for _, card in ipairs(self.discardList or {}) do
        card:UpdateTileWG()
    end

    for _, card in ipairs(self.ziMoList or {}) do
        card:UpdateTileWG()
    end
end


function M:Release()
    
    for _, card in ipairs(self.privateList) do
        card:Release()
    end
    for _, card in ipairs(self.publicList) do
        card:Release()
    end

    for _, card in ipairs(self.discardList) do
        card:Release()
    end

    for _, card in ipairs(self.ziMoList) do
        card:Release()
    end
    self.privateList = {}
    self.publicList  = {}
    self.discardList = {}
    self.ziMoList    = {}
end

function M:Reset()
    
    
end

function M:Destroy()    
end

return M
