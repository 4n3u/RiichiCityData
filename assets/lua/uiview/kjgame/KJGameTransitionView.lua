local UIViewBase = require "Modules/UIView/UIViewBase"
local KJGameConst = require "UIView/KJGame/KJGameConst"
local M = class(UIViewBase)

local transitionDuration = 2

-- 复用 LoadingPanel 的画廊背景和进度条，不触发场景加载。
function M:OnInit()
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

-- 监听首次匹配的加载完成响应和阶段切换。
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.purgatoryLoaded, self.OnLoaded)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_phase_change, self.OnPhaseChange)
    Event.AddSelfListener(self, NetEvt.CMDInGame, self.OnRoomReconnectPending)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 两秒场外转场期间收到正式房间通知时，立即让公共牌桌流程接管。
function M:OnRoomReconnectPending(data)
    if self.isReconnect and not FunctionUtil.IsLuaNil(data.room_id) then
        self:Close()
    end
end

-- 首次匹配在转场中拉快照；重连已确认在场外，仅播放两秒转场。
---@param gameId string
---@param isReconnect boolean
function M:OnShow(gameId, isReconnect)
    self.gameId = gameId
    self.isReconnect = isReconnect
    self.loadingComplete = false
    self.loaded = false
    self.phaseChanged = false
    local galleryBgId = self.bagpackModel:GetEquipID(EnumDefine.ItemType.Gallery)
    galleryBgId = CommonHelper.GetRandomGalleryId(galleryBgId)
    if Configuration.item_config[galleryBgId] == nil then
        galleryBgId = 38001
    end
    local galleryBg = self.uiResLoaderCmptCache:LoadPrefab(EResType.Gallery, string.format("gallery_%s", galleryBgId))
    self.galleryBg = FunctionUtil.newObject(galleryBg, self.uiElemsBinder.galleryBg.transform)
    local galleryBinder = CommonHelper.GetUIElemBinder(self.galleryBg.gameObject)
    LocalizationUtil.UpdateUILanguage(galleryBinder)
    local ui = self.uiElemsBinder
    ui.loadingSlider.interactable = false
    ui.loadingSlider.value = 0
    ui.loadingProgress.text = "0%"
    ui.tipsTxt.gameObject:SetActive(false)
    ui.progressRect.sizeDelta = Vector2(ui.loadingSlider.transform.rect.width, ui.progressRect.sizeDelta.y)
    self.startedAt = UnityEngine.Time.realtimeSinceStartup
    UpdateBeat:Add(self.Update, self)
end

-- 首次匹配进度完成后拉取数据，登录恢复则直接进入主界面。
function M:Update()
    if self.loadingComplete then
        return
    end
    local progress = math.min((UnityEngine.Time.realtimeSinceStartup - self.startedAt) / transitionDuration, 1)
    self.uiElemsBinder.loadingSlider.value = progress
    self.uiElemsBinder.loadingProgress.text = tostring(math.floor(progress * 100)) .. "%"
    if progress >= 1 then
        self.loadingComplete = true
        self.uiElemsBinder.tipsTxt.gameObject:SetActive(true)
        self.uiElemsBinder.tipsTxt.text = i18NStr.Kj_Game_Entrance_Wait
        if self.isReconnect then
            self:FinishLoading()
        else
            self.model:purgatoryGetGame(self.gameId, true)
        end
    end
end

-- loaded 成功和阶段切换不保证先后，两个事件都收到后进入主界面。
function M:OnLoaded(data, request)
    if not self.isReconnect and request.gameId == self.gameId then
        self.loaded = true
        self:TryFinishLoading()
    end
end

function M:OnPhaseChange(data)
    if not self.isReconnect and data.gameId == self.gameId and data.roundIdx > 0
        and data.phase ~= KJGameConst.PurgatoryPhase.PurgatoryPhaseLoading then
        self.phaseChanged = true
        self:TryFinishLoading()
    end
end

function M:TryFinishLoading()
    if self.loaded and self.phaseChanged then
        self:FinishLoading()
    end
end

function M:FinishLoading()
    local fromLoading = not self.isReconnect
    UIHelper.HideView(UIViewDef.KJGameEnter)
    self:Close()
    -- 转场期间房间通知可能先到，交给大厅已有的牌桌重连。
    if not fromLoading and GameModules.ModelMgr:GetModel(EModelType.Room):IsInGameData() then
        return
    end
    UIHelper.ShowView(UIViewDef.KJGameMain, fromLoading)
end

-- 关闭或场景切换时停止更新并释放背景，避免旧回调打开新场次。
function M:OnClose()
    UpdateBeat:Remove(self.Update, self)
    if self.galleryBg then
        FunctionUtil.destroy(self.galleryBg)
        self.galleryBg = nil
    end
end

return M
