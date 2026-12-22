--地块  cmp 
local M          = class()

local ColorRed   = Color.New(1,0,0,1)
local ColorWhite = Color.New(1,1,1,1)

local tile2Coord = {
    ["liulanghan"] = 0.6,
    ["heiying"] = 0.4,
    ["tile_56"] = 1.5,
    ["tile_57"] = 1.5,
    ["tile_49"] = 1.5,
    ["tile_62"] = 1.5,
    ["tile_76"] = 2,
    ["tile_71"] = 2,
}

local event2Icon = {
    [2]  = "tile_48",
    [14] = "tile_56",
    [15] = "tile_62",
    [16] = "tile_49",
    [17] = "tile_57",
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go              = go
    self.parent          = parent
    self.transform       = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder     = CommonHelper.GetUIElemBinder(go)
    self.make_sure_cover = false
    self.boss_go         = nil
    self.merchant_go     = nil
    self.cover_go        = nil
    self:Init()
end

function M:Init()

    local elemsBinder = self.elemsBinder
    self.cover_go = elemsBinder.cover.gameObject
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetWorldPos(pos)
    self.go.transform.position = pos
end

function M:Reset()

    local elemsBinder = self.elemsBinder
    elemsBinder.select.gameObject:SetActive(false)
    if self.merchant_go then
        self.merchant_go:SetActive(false)
    end

    if self.boss_go then
        self.boss_go:SetActive(false)
    end
    self.boss_go         = nil
    self.merchant_go     = nil
    self.make_sure_cover = false
end

function M:Refresh(tile)
    --根据这个tile数据区刷新自身
    local elemsBinder = self.elemsBinder  
    local id = tile:GetId()
    local cfg = tile:GetCfg()
    elemsBinder.id = id
    --设置显示
    elemsBinder.sprite.sprite = self:LoadTile(cfg.src)
    elemsBinder.textMesh.text = ""

    --设置位置
    local vr_wpos = tile:GetVrPos()
    self.go.transform.position = vr_wpos

    if cfg.cover ~= "" and cfg.cover ~= "player" then
        --如果是随机的格子，那么先不显示图标
        if cfg.eventId == -1 then
            elemsBinder.cover.gameObject:SetActive(false)
            self.make_sure_cover = false
        elseif cfg.cover == "heiying" then
            --boss的位置
            local boss_go = self.parent:GetBossGo()
            boss_go:SetActive(true)
            boss_go.transform.parent = self.transform
            boss_go.transform.localPosition = Vector3.New(0,0.3,0)
            elemsBinder.cover.gameObject:SetActive(false)
            self.make_sure_cover = true
            self.boss_go = boss_go

        elseif cfg.cover == "liulanghan" then

            local merchant_go = self.parent:GetMerchantGo()
            merchant_go:SetActive(true)
            merchant_go.transform.parent = self.transform
            merchant_go.transform.localPosition = Vector3.New(0,0.7,0)
            elemsBinder.cover.gameObject:SetActive(false)
            self.make_sure_cover = true
            self.merchant_go = merchant_go
        else
            elemsBinder.cover.gameObject:SetActive(true)
            elemsBinder.cover.sprite = self:LoadTile(cfg.cover)
            self.make_sure_cover = true
            local scale = tile2Coord[cfg.cover]
            if scale then
                elemsBinder.cover.transform.localScale = Vector3.New(scale,scale,scale)
            else
                elemsBinder.cover.transform.localScale = Vector3.New(1,1,1)
            end
        end
    else
        elemsBinder.cover.gameObject:SetActive(false)
    end

    --设置层级
    local sorting_order = tile.sorting_order
    elemsBinder.sprite.sortingOrder = sorting_order

    -- --设置cover层级
    local cover_order = tile.cover_order
    if self.boss_go then
        local ele = CommonHelper.GetUIElemBinder(self.boss_go)
        ele.mesh.sortingOrder = cover_order

    elseif self.merchant_go then
        local ele = CommonHelper.GetUIElemBinder(self.merchant_go)
        ele.mesh.sortingOrder = cover_order
    else
        local elemsBinder = self.elemsBinder
        elemsBinder.cover.sortingOrder = cover_order
    end

    -- --设置text order_idx
    local mesh_order = tile.mesh_text_order
    -- elemsBinder.mesh.sortingOrder = mesh_order
    -- elemsBinder.textMesh.text = id

    local is_ready_select = tile:GetIsReadySelect()
    self:SetReadySelect(is_ready_select)

    if not is_ready_select then
        local is_can_jump = tile:GetCanJump()
        self:SetCanJump(is_can_jump)
    end

    --刷新事件带来的
    self:RefreshTileEventShow(tile)

end

function M:RefreshTileEventShow(tile)
     --事件相关的显示
     local elemsBinder = self.elemsBinder
     local is_walk_able = tile:GetWalkAble()
     local cfg = tile:GetCfg()
     if is_walk_able then
         local is_all_done = tile:GetIsAllDoneEvent()
         if is_all_done then
             self.cover_go:SetActive(false)
             if self.boss_go then
                 self.boss_go:SetActive(false)
             end
 
             if self.merchant_go then
                 self.merchant_go:SetActive(false)
             end
         else
             local event_list_data = tile:GetEventListData()
             if cfg.eventId == -1 and self.make_sure_cover == false then
                 local one_data = event_list_data[1]
                 if one_data then
                     local eventId = one_data.eventId
                     local event_cfg = Configuration.skill_mahjong_config[eventId]
                     if event_cfg and event_cfg.war then
                         elemsBinder.cover.sprite = self:LoadTile("tile_48")
                         elemsBinder.cover.gameObject:SetActive(true)
                         elemsBinder.cover.transform.localScale = Vector3.New(1,1,1)
                     else
                         elemsBinder.cover.sprite = self:LoadTile(cfg.cover)
                         elemsBinder.cover.gameObject:SetActive(true)
                         elemsBinder.cover.transform.localScale = Vector3.New(1,1,1)
                     end
                 else
                     elemsBinder.cover.gameObject:SetActive(false)   
                 end
                 self.make_sure_cover = true
                 --上面是随机事件
             else 
                 --下面是物资相关的东西
                 if cfg.eventId == 0 and self.make_sure_cover == false then
                     local one_data = event_list_data[1]
                     if one_data then
                         local eventId = one_data.eventId
                         local icon = event2Icon[eventId]
                         elemsBinder.cover.sprite = self:LoadTile(icon)
                         elemsBinder.cover.gameObject:SetActive(true)
                         local scale = tile2Coord[icon]
                         if scale then
                             elemsBinder.cover.transform.localScale = Vector3.New(scale,scale,scale)
                         else
                             elemsBinder.cover.transform.localScale = Vector3.New(1,1,1)
                         end
                     else
                         elemsBinder.cover.gameObject:SetActive(false)      
                     end
                     self.make_sure_cover = true
                 end
             end
         end
     end
end


function M:LoadTile(tile_name)
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongTile",tile_name)
    return spr
end

function M:SetReadySelect(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.select.gameObject:SetActive(flag)
end

function M:SetMeshText(text)
    local elemsBinder = self.elemsBinder
    elemsBinder.textMesh.text = text
end

function M:SetWorldPos(pos)
    self.go.transform.position = pos
end

function M:SetCanJump(flag,cover_order)
    local elemsBinder = self.elemsBinder
    elemsBinder.select.gameObject:SetActive(flag)
end


function M:SetCameraIsVisiable(flag)
    local elemsBinder = self.elemsBinder
    if flag then
        elemsBinder.sprite.color = ColorRed 
    else
        elemsBinder.sprite.color = ColorWhite 
    end
end

function M:Destroy()
 
end

return M
