local PrefabLoader = require("Modules/Resource/PrefabLoader")
local BackgroundComponent = class()
InternalEvt.CMD_REPACE_BACKGROUD_2D = "CMD_REPACE_BACKGROUD_2D"

function BackgroundComponent:Init(owner)
    self.componentOwner = owner
    self.prefabLoader = PrefabLoader.new()
    self:InitBackgroud()
end

function BackgroundComponent:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_REPACE_BACKGROUD_2D, self.ReplaceBackgroudImage2D)
end

function BackgroundComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function BackgroundComponent:Release()
    self.prefabLoader:UnLoadAll()
    self.componentOwner = nil
end

-- 初始化背景
function BackgroundComponent:InitBackgroud()
    local tmpRootNodeCmpt = self.componentOwner:GetComponent(EFishingGameCmptType.RootNode)
    -- 背景
    self.background = {}
    local screenRatio = DeviceManager.GetScreenRatio()
    local bgStretch = screenRatio.x > screenRatio.y and screenRatio.x or screenRatio.y
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
    local CurRoomId =  tmpGameRoomModel:GetCurrentRoomID() or 1
    local tmpBg2dRootTrans = tmpRootNodeCmpt:GetBg2DRootTrans()

    local bg1name = Configuration.room[CurRoomId].bgImage1
    if bg1name ~= nil and bg1name ~= "" then
        local bg1prefab = self.prefabLoader:Load(EResType.Room, bg1name)
        local bgGameobj1 = newObject(bg1prefab)
        self.background.bgGameobj1 = bgGameobj1
        bgGameobj1.transform:SetParent(tmpBg2dRootTrans)
        bgGameobj1.transform.localPosition = Vector3.zero
        bgGameobj1.transform.localEulerAngles = Vector3.zero
        bgGameobj1.transform.localScale = Vector3.New(bgStretch, bgStretch, 1)
        bgGameobj1.gameObject:SetActive(true)
    end
    
    -- local bg2name = Configuration.room[CurRoomId].bgImage2
    -- local bg2prefab = self.prefabLoader:Load(EResType.Room, bg2name)
    -- local bgGameobj2 = newObject(bg2prefab)
    -- self.background.bgGameobj2 = bgGameobj2.transform.gameObject
    -- bgGameobj2.transform:SetParent(tmpBg2dRootTrans)
    -- bgGameobj2.transform.localPosition = Vector3.zero
    -- bgGameobj2.transform.localEulerAngles = Vector3.zero
    -- bgGameobj2.transform.localScale = Vector3.New(bgStretch, bgStretch, 1)
    -- bgGameobj2:SetActive(false)
    -- bgGameobj2.transform:SetAsLastSibling()
    
    self.background.complete = true

    CommonHelper.PlayCurrRoomBgm()
end

-- 更换背景图
function BackgroundComponent:ReplaceBackgroudImage2D(bgname)
    if not self.background.complete and not bgname then
        return
    end

    self.background.complete = false

    local currentbg

    if self.background.bgGameobj1.activeSelf then
        self.background.bgGameobj2:SetActive(true)
        currentbg = self.background.bgGameobj1
    else
        self.background.bgGameobj1:SetActive(true)
        currentbg = self.background.bgGameobj2
    end

    if bgname then
        currentbg:SetActive(false)
        currentbg.transform:SetAsLastSibling()
    else
        GameModules.EffectMgr:PlayEffect(EResType.Effect, "effect_guochangqipao", EffectType.Bg_2D, nil, 5)

        self.uiTimerTable:Append(
            function()
                currentbg:SetActive(false)
                currentbg.transform:SetAsLastSibling()
                self.background.complete = true
            end,
            3,
            1
        )
    end
end

return BackgroundComponent