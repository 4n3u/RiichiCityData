--相机 player cmp 
local Cloud    = require "UIView/MiniGame/SkillMahjong/Cloud"
local ObjectGo = require "UIView/MiniGame/SkillMahjong/ObjectGO"
local M        = class()

function M:ctor(camera,uiResLoaderCmptCache,parent)
    self.camera                = camera
    self.transform             = camera.transform
    self.follow_player         = nil
    self.parent                = parent   
    self.offset                = nil
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.skillMahjongModel     = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.is_pc                 = not csharp.Application.isMobilePlatform
    self.dragSensitivity       = 1
    self.limitCameraBounds     = false
    self.minX                  = 0
    self.maxX                  = 0
    self.minY                  = 0
    self.maxY                  = 0
    self.is_drag               = false
    self.lastTouchPos          = nil
    self.drag_toggle           = true
    self.map_tiles             = nil
    self.can_see_tiles         = {}
    self.seeRect               = nil
    self.uiCamera              = nil
    self.cloundGoTmp           = nil
    self.tileTmp               = nil
    self.free_cloud_list       = {}                                                           --空闲的云                                                         --忙碌的云
    self.id_2_camera_see_tiles = {}                                                           --id 2 相机可见块
    self.player_can_see_ids    = {}
    self.pass_gate_id          = nil
    self.refesh_onces          = false
    self.free_objects_list     = {} 
    self.boss_go               = nil
    self.merchant_go           = nil
    self.tileContainer         = nil

    self.in_preview_cor        = false ---预览流程里面
    self.is_preview_gate       = false
    self.gate_world_pos        = nil
    self.preview_time          = 2
    self.cur_time              = 0
    self.is_preview_back       = false
    self.is_follow_player      = false
    self.is_first_preview      = false
    self:Init()
    self:InitEvent()
end

function M:SetCloudGoTemp(go)
    self.cloundGoTmp = go
end

function M:SetTileGoTemp(go)
    self.tileTmp = go
end

function M:SetBossGo(go)
    self.boss_go = go
end

function M:SetMerchantGo(go)
    self.merchant_go = go
end

function M:SetTileContainer(root)
    self.tileContainer = root
end

--是否在预览流程里面
function M:GetIsInPreviewCor()
    return self.in_preview_cor
end

function M:InitCloudAndTilePool()
    
    for i = 1,30 do
        local cloud_go = FunctionUtil.newObject(self.cloundGoTmp,nil)
        local cloud = Cloud.new(cloud_go,self)
        table.insert(self.free_cloud_list,cloud)
    end

    for i = 1,40 do
        local go = FunctionUtil.newObject(self.tileTmp,self.tileContainer)
        local obj = ObjectGo.new(go,self.uiResLoaderCmptCache,self)
        obj:SetActive(false)
        table.insert(self.free_objects_list,obj)
    end
end

function M:SetFollowPlayer(player)
    self.follow_player = player
    self.offset = Vector3.New(0,0,0)
end

function M:SetSeeRect(rect)
    self.seeRect = rect
end

function M:SetMapTiles(tiles)
    self.map_tiles = tiles
end

function M:Init()
    self.uiCamera = GameModules.UIMgr:GetCamera()
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:InitEvent()
    
end

function M:OnUpdate()

    if self.is_preview_gate then

        self.cur_time = self.cur_time + Time.deltaTime
        if self.cur_time >= self.preview_time then
            self.is_preview_back = true
            self.is_preview_gate = false
            self.is_first_preview  = false
            self:BackToPlayer()
            self.cur_time = 0
        end
        local ids = self.skillMahjongModel:GetPassIds()
        self:UpdatePlayerVisable(ids)

    elseif self.is_preview_back then

        local ids = self.skillMahjongModel:GetPassIds()
        self:UpdatePlayerVisable(ids)

    elseif self.is_follow_player then

        if self.follow_player == nil then
            return
        end

        if self.parent.wait_select_gird then
            self.lastTouchPos = nil
            return
        end

        --视角重新回到玩家身上
        if self.drag_toggle then
            if self.is_pc then
                if csharp.Input.GetMouseButton(0) then
                    if not csharp.Util.IsPointerOverUIObject() then 
                        local currentMousePos = csharp.Input.mousePosition
                        if csharp.Input.GetMouseButtonDown(0) then 
                            self.lastTouchPos = currentMousePos
                            return
                        end
                        
                        if self.is_drag == false then
                            if self.lastTouchPos == nil or currentMousePos == nil then
                                return
                            end
                            local distance = Vector3.Distance(self.lastTouchPos,currentMousePos)
                            if distance < 15 then
                                return
                            end
                        end
                        
                        self.is_drag = true
                        local screenOffset = self.lastTouchPos - currentMousePos;
                        local worldOffset = self.camera:ScreenToWorldPoint(screenOffset) - self.camera:ScreenToWorldPoint(Vector3.zero)
                        worldOffset.z = 0
                        self.transform:Translate(worldOffset * self.dragSensitivity, UnityEngine.Space.World)
                        self.lastTouchPos = currentMousePos
                        if self.limitCameraBounds then
                            self:ClampCameraPosition()
                        end
                    end
                end


                if self.is_drag then
                    if csharp.Input.GetMouseButtonUp(0) then
                        self.refesh_onces = true
                        self.is_drag = false
                    end
                end
    
            else
                if csharp.Input.touchCount > 0 then
                    if not csharp.Util.IsPointerOverUIObject() then 
                        local touch = csharp.Input.GetTouch(0)
                        if touch.phase == TouchPhase.Began then
                            self.lastTouchPos = touch.position
                        end
                        if touch.phase == TouchPhase.Moved then
                            local currentTouchPos = touch.position
                            if self.is_drag == false then

                                if self.lastTouchPos == nil  or currentTouchPos == nil then
                                    return
                                end

                                local distance = Vector2.Distance(self.lastTouchPos,currentTouchPos)
                                if distance < 15 then
                                    return
                                end
                            end
                            
                            self.is_drag = true
                            local screenOffset = self.lastTouchPos - currentTouchPos
                            local worldOffset = self.camera:ScreenToWorldPoint(screenOffset) - self.camera:ScreenToWorldPoint(Vector3.zero)
                            worldOffset.z = 0
                            self.transform:Translate(worldOffset * self.dragSensitivity, UnityEngine.Space.World)
                            self.lastTouchPos = currentTouchPos
                            if self.limitCameraBounds then
                                self:ClampCameraPosition()
                            end
                        end
    
                        if touch.phase == TouchPhase.Ended or  touch.phase == TouchPhase.Canceled then
                            self.lastTouchPos = Vector3.zero
                            if self.is_drag then
                                self.refesh_onces = true
                            end
                            self.is_drag = false
                        end
                    end
                end
            end
        end

        if not self.is_drag then
            local new_pos = self.follow_player:GetWorldPos() + self.offset
            new_pos.z = -10
            self.transform.position = new_pos
        end

        if self.is_drag then
            local ids = self.skillMahjongModel:GetPassIds()
            self:UpdatePlayerVisable(ids)
        else
            if self.refesh_onces then
                local ids = self.skillMahjongModel:GetPassIds()
                self:UpdatePlayerVisable(ids)
                self.refesh_onces = false
            else
                self:UpdateTileSeeAble()
            end
        end
    end
end

function M:BackToPlayer()
    local player_pos = self.follow_player:GetWorldPos()
    self.transform:DOMove(player_pos,0.8):SetEase(csharp.Ease.InSine):OnComplete(function ()
        self.is_preview_back = false
        self.is_follow_player = true
        self.in_preview_cor  = false
        local ids = self.skillMahjongModel:GetPassIds()
        self:UpdatePlayerVisable(ids)
        Event.Brocast(InternalEvt.skill_mahjong_gate_preview_done)
    end)
end

function M:DoPreivewGate(flag,time,is_first_preview)
    local tile = self.map_tiles[self.pass_gate_id]
    if tile then
        local tile_pos = tile:GetVrPos()
        self.gate_world_pos  = Vector3.New(tile_pos.x,tile_pos.y,-10) 

        if flag then
            self.transform.position = self.gate_world_pos
            self.preview_time = time
            self.is_first_preview = is_first_preview  --第一次预览
            local ids = self.skillMahjongModel:GetPassIds()
            self:UpdatePlayerVisable(ids,true)
            self.in_preview_cor = flag
        end
        self.is_preview_gate = flag
        self.is_preview_back  = false
        self.is_follow_player = false
        self.cur_time = 0
    end
end

--跟踪玩家
function M:SetIsFollowPlayer(flag)
    self.is_follow_player = flag
end


function M:ClampCameraPosition()
    local clampedPos = self.transform.position
    clampedPos.x = Mathf.Clamp(clampedPos.x, self.minX, self.maxX)
    clampedPos.y = Mathf.Clamp(clampedPos.y, self.minY, self.maxY)
    self.transform.position = clampedPos
end

function M:SetActive(flag)
    self.camera.gameObject:SetActive(flag)
end

function M:SetPassGateId(id)
    self.pass_gate_id = id
end

function M:GetPassGateId()
    return self.pass_gate_id
end

--刷新格子的可见程度
function M:UpdateTileSeeAble()
    local id_2_camera_see_tiles = {}
    for k,v in pairs(self.map_tiles or {}) do
        local wpos = v:GetVrPos()
        local screen_pos = self.camera:WorldToScreenPoint(wpos)
        local b,localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.seeRect,screen_pos)
        if b then
            local in_see = self.seeRect.rect:Contains(localPos)
            if in_see then
                local id = v:GetId()
                v:SetCameraIsVisiable(true)
                -- 暂时还不知道要不要补获一朵云，后面在判断
                id_2_camera_see_tiles[id] = v
            else
                v:SetCameraIsVisiable(false)
                if v:CheckNeedFreeClound() then
                    local clound_go = v:DoFreeCloud() --释放云
                    if clound_go then
                        clound_go:SetActive(false)
                        table.insert(self.free_cloud_list,clound_go)
                    end
                end
            end
        end
    end


    --回收所有空闲的块
    for k, v in pairs(self.map_tiles or {}) do
        local id = v:GetId()
        if not id_2_camera_see_tiles[id] then
            if v:CheckNeedFreeObject() then
               local ins = v:DoFreeObjectGo()
               ins:SetActive(false)
               ins:Reset()
               table.insert(self.free_objects_list,ins)
            end
        end
    end

    --补充可见块
    for k,v in pairs(id_2_camera_see_tiles or {}) do 
        if v:CheckNeedCatchObject() then
            local obj_ins = self:GetOrCreateFreeObjectGo()
            v:DoCatchObjectGo(obj_ins)
            obj_ins:Refresh(v)
            obj_ins:SetActive(true)
        end
    end

    return id_2_camera_see_tiles
end

function M:UpdatePlayerVisable(pass_ids,not_inset_gate_id)
    self.id_2_camera_see_tiles = self:UpdateTileSeeAble()
    local wait_check_rang_ids = {}
    local pass_gate = false

    for k,id in pairs(pass_ids or {}) do
        --不检测相机视野，防止可见区域不完整
        -- if self.id_2_camera_see_tiles[id] then
            table.insert(wait_check_rang_ids,id)
            if id == self.pass_gate_id then
                pass_gate = true
            end
        -- end
    end

    if not not_inset_gate_id then --不插入传送门坐标
        if (not pass_gate) and self.pass_gate_id ~= nil then
            --把传送门加进去
            table.insert(wait_check_rang_ids,self.pass_gate_id)
        end
    end


    self.player_can_see_ids = {}
    --当前相机视野内，经过的格子
    for k,id in pairs(wait_check_rang_ids or {}) do
        --这里会取得相机范围内的可见的格子
        self:CheckPlayerSeeRangeFromId(id)
    end

    --先把看得见的可见区域的云释放出来
    for id,tile in pairs(self.id_2_camera_see_tiles or {}) do
        if self.player_can_see_ids[id] then
            --玩家能看到的地方
            if tile:CheckNeedFreeClound() then
                local clound = tile:DoFreeCloud() --释放云

                if self.in_preview_cor then
                    if self.is_first_preview then
                        if clound then
                            clound:Display()
                        end
                    else
                        clound:SetActive(false)
                        table.insert(self.free_cloud_list,clound)
                    end
                else
                    if self.is_drag or self.refesh_onces then
                        clound:SetActive(false)
                        table.insert(self.free_cloud_list,clound)
                    else
                        if clound then
                            clound:Display()
                        end
                    end
                end
                
            end    
            tile:SetPlayerIsVisiable(true)                 
        end
    end

    --再把看得不见的可见区域的云盖上去
    for id,tile in pairs(self.id_2_camera_see_tiles or {}) do
        if not self.player_can_see_ids[id] then
            --玩家不能能看到的地方
            if tile:CheckNeedCatchCloud() then
                local clound = self:GetOrCreateFreeCloud()
                local w_pos = tile:GetVrPos()
                local order_idx = tile:GetCloudSortOrder()
                tile:DoCatchCloud(clound) --补获云  
                clound:SetSortOrder(order_idx)
                clound:SetActive(true)
                clound:Reset()
                clound:SetWorldPos(w_pos)
            end
            tile:SetPlayerIsVisiable(false)                            
        end
    end
end


function M:CheckPlayerSeeRangeFromId(start_id)
    --3个格子范围内
    local start_tile = self.map_tiles[start_id]
    local start_links = start_tile:GetNeighborsId()

    --添加id遍历记录，减少计算量
    local level_1_ids = {}
    local level_2_ids = {}
    local level_3_ids = {}

    for k,id1 in pairs(start_links or {}) do
        if self.id_2_camera_see_tiles[id1] ~= nil and level_1_ids[id1] == nil then
            self.player_can_see_ids[id1] = id1
            level_1_ids[id1] = id1
            local tile1 = self.map_tiles[id1]
            local links = tile1:GetNeighborsId()
            for k,id2 in pairs(links or {}) do
                if self.id_2_camera_see_tiles[id2] ~= nil and level_2_ids[id2] == nil then
                    self.player_can_see_ids[id2] = id2
                    level_2_ids[id2] = id2
                    local tile2 = self.map_tiles[id2]
                    local link2 = tile2:GetNeighborsId()
                    for k,id3 in pairs(link2 or {}) do
                        if self.id_2_camera_see_tiles[id3] ~= nil and level_3_ids[id3] == nil then
                            self.player_can_see_ids[id3] = id3
                            level_3_ids[id3] = id3
                        end
                    end
                end
            end
        end
    end   
end

function M:GetOrCreateFreeCloud()
    local clound = self.free_cloud_list[1]
    if clound == nil then
       local cloud_go = FunctionUtil.newObject(self.cloundGoTmp,nil)
       clound = Cloud.new(cloud_go,self)
    
    else
        table.remove(self.free_cloud_list,1)
    end
    return clound
end

function M:GetOrCreateFreeObjectGo()
    local object_go = self.free_objects_list[1]
    if object_go == nil then
        local game_go = FunctionUtil.newObject(self.tileTmp,self.tileContainer)
        object_go = ObjectGo.new(game_go,self.uiResLoaderCmptCache,self)
    else
        table.remove(self.free_objects_list,1)
    end
    return object_go
end

function M:ReleaseAllCloud()
    for k,v in pairs(self.map_tiles or {}) do
        if v:CheckNeedFreeClound() then   
            local clound = v:DoFreeCloud() --释放云
            if clound then
                clound:SetActive(false)
                table.insert(self.free_cloud_list,clound)
            end
        end
    end 
end

function M:ReleaseAllObject()
    for k,v in pairs(self.map_tiles or {}) do
        if v:CheckNeedFreeObject() then --释放go
            local objectGo = v:DoFreeObjectGo()
            if objectGo then
                objectGo:SetActive(false)
                table.insert(self.free_objects_list,objectGo)
            end
        end
    end
end

function M:FreeCloud(cloud)
    table.insert(self.free_cloud_list,cloud)
end

function M:FreeObjectGo(obj_go)
    table.insert(self.free_objects_list,obj_go)
end

function M:GetBossGo()
    return self.boss_go
end

function M:GetMerchantGo()
    return self.merchant_go
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M
