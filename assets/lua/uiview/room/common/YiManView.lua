local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local YiManCard = require "UIView/Room/Common/YiManCard"
local M = class(UIViewBase)

local MahjongCutType = {
    Fixed = 0, -- 固定数量
    DynamicLeft = 1, -- 动态数量，从左开始删
    DynamicRight = 2, -- 动态数量，从右开始删
}

function M:ctor()
    self.cardPool = {}
    self.cards = {}
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    Event.Brocast(InternalEvt.yiman_load_finish,viewGo)

    -- 3D模型部分要缩放为世界坐标系下的1
    self.mjRTScale = 1 / viewGo.transform.lossyScale.x

    self.videoPlayerRT = UnityEngine.RenderTexture.GetTemporary(2520, 1080, 24)
    self.mjRT = UnityEngine.RenderTexture.GetTemporary(2337, 1080, 24)
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.start_play_yiman, self.StartPlayYiMan)
    Event.AddSelfListener(self, InternalEvt.on_result_view_open, self.Close)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnShow(yiManInfos, end_type)
    self.isClose = false
    self.yiManInfos = yiManInfos
    self.end_type = end_type
    self.curIndex = 0
    self:Perload()
    GameHelper.StopRankBGMTimer()
end

function M:Perload()
    self:DestroyPerloadYiManFlow()

    local info = self.yiManInfos[self.curIndex + 1]

    if info == nil then
        return
    end

    local fangList = {}
    for i, v in ipairs(info.fang_info) do
        table.insert(fangList, v.fang_type)
    end

    local fang_type = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel):GetFanTypeByFanList(fangList)
    local conf = Configuration.yiman_anim_config[fang_type]

    if conf == nil then
        return
    end

    local video = string.gsub(conf.flow,"_Flow", "_Video")
    local videoPrefab = self.prefabLoader:Load(EResType.YiManFlow, video)
    self.perloadVideoName = video
    self.perloadVideoGo = FunctionUtil.newObject(videoPrefab, self.uiElemsBinder.videoPerloadRoot)

    local elemsBinder = CommonHelper.GetUIElemBinder(self.perloadVideoGo)

    local videoPlayer = elemsBinder.videoPlayer
    videoPlayer.targetTexture = self.videoPlayerRT
    videoPlayer:Prepare()

    local flowPrefab = self.prefabLoader:Load(EResType.YiManFlow, conf.flow)
    self.perloadFlowName = conf.flow
    self.perloadFlowGo = FunctionUtil.newObject(flowPrefab, self.uiElemsBinder.flowPerloadRoot)
end

function M:StartPlayYiMan()
    Event.Brocast(InternalEvt.SET_TABLE_ACTIVE, false)
    self:TryPlayNext()
end

function M:TryPlayNext()
    if self.curIndex > 0 then
        self.uiElemsBinder.mask:SetActive(true)
    end

    self.curIndex = self.curIndex + 1
    local info = self.yiManInfos[self.curIndex]
    if info == nil then
        Event.Brocast(InternalEvt.end_play_yiman)
        return
    end

    local fangList = {}
    for i, v in ipairs(info.fang_info) do
        table.insert(fangList, v.fang_type)
    end

    local fang_type = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel):GetFanTypeByFanList(fangList)
    local conf = Configuration.yiman_anim_config[fang_type]
    if conf == nil then
        logError("not yiman anim type %s", fang_type)
        self:TryPlayNext()
        return
    end

    self:DestroyYiManFlow()

    self.curFlowName = self.perloadFlowName
    self.curFlowGo = self.perloadFlowGo
    self.curFlowGo.transform.parent = self.uiElemsBinder.flowRoot
    self.curFlowGo.transform.localScale = Vector3.one
    self.curFlowGo.transform.localPosition = Vector3.zero

    self.perloadFlowName = nil
    self.perloadFlowGo = nil

    ---@class YiMan_Flow
    ---@field mahjongRTRoot UnityEngine.Transform
    ---@field mahjongRoot UnityEngine.Transform
    ---@field mahjongRTAnimRoot UnityEngine.Animator
    ---@field animEvent AnimEventTrigger
    ---@field videoPlayer UnityEngine.Video.VideoPlayer
    ---@field rootAnim UnityEngine.Animator
    local elemsBinder = CommonHelper.GetUIElemBinder(self.curFlowGo)

    self.curVideoName = self.perloadVideoName
    self.curVideoGo = self.perloadVideoGo
    self.curVideoGo.transform.parent = elemsBinder.videoRoot
    self.curVideoGo.transform.localScale = Vector3.one
    self.curVideoGo.transform.localPosition = Vector3.zero

    self.perloadVideoName = nil
    self.perloadVideoGo = nil

    local videoElemsBinder = CommonHelper.GetUIElemBinder(self.curVideoGo)

    videoElemsBinder.videoPlayer:Play()
    videoElemsBinder.videoImage.texture = self.videoPlayerRT

    elemsBinder.animEvent.luaFunc = function(index)
        self:DoAnimEvent(conf, index)
    end

    elemsBinder.mahjongRT.texture = self.mjRT
    elemsBinder.camera.targetTexture = self.mjRT

    if self.perloadVideo then
        local trans = self.perloadVideo.transform

        trans.parent = elemsBinder.videoRoot
        trans.localScale = Vector3.one
        trans.localPosition = Vector3.zero
    end

    elemsBinder.mahjongRTRoot.localScale = Vector3.one * self.mjRTScale

    self.cardRoots = {}
    local mahjongRoot = elemsBinder.mahjongRoot
    for i = 1, mahjongRoot.childCount do
        local itemGo = mahjongRoot:GetChild(i - 1).gameObject
        local itemInfo = {
            itemGo = itemGo,
            elemsBinder = CommonHelper.GetUIElemBinder(itemGo),
        }
        table.insert(self.cardRoots, itemInfo)
    end
    self:LoadCards(info, conf.mahjong_cut_type)

    local rootAnim = elemsBinder.rootAnim
    local animLength = rootAnim:GetCurrentAnimatorStateInfo(0).length
    rootAnim:Update(0)

    SoundManager.Play(conf.video_bgm, SoundType.UI, false)

    coroutine.wait(animLength)

    if not self.isClose then
        self:TryPlayNext()
    end
end

function M:DoAnimEvent(conf, index)
    if index == 1 then
        SoundManager.Play(conf.video_audio, SoundType.Extension2, false)
    elseif index == 2 then
        local transition_audio = conf.transition_audio
        if transition_audio ~= nil and transition_audio ~= "" then
            SoundManager.Play(conf.transition_audio, SoundType.Extension)
        end
    elseif index == 3 then
        SoundManager.Play(conf.spine_audio, SoundType.Extension2, false)
    elseif index == 4 then
        SoundManager.Play(conf.mahjong_audio, SoundType.GameAct)
    elseif index == 5 then
        SoundManager.Play(conf.name_audio, SoundType.Extension)
        self:Perload()
    end
end

function M:GetCard()
    local poolCnt = #self.cardPool
    local card = nil
    if poolCnt > 0 then
        card = self.cardPool[poolCnt]
        self.cardPool[poolCnt] = nil
    else
        card = YiManCard.new()
    end
    return card
end

function M:CacheCard(card)
    card:Unload()
    table.insert(self.cardPool, card)
end

function M:LoadCards(info, cutType)
    self:UnloadCards()

    local cards = {}

    for i, flag in ipairs(info.user_cards) do
        table.insert(cards, flag)
    end

    if not FunctionUtil.IsLuaNil(info.group_cards) then
        for _, group_info in ipairs(info.group_cards) do
            table.insert(cards, group_info.flag)
        end
    end

    if self.end_type ~= EMjGameEndType.ZiMo then
        table.insert(cards, info.hu_card)
    end

    local sortMap = GameHelper.GetSortTable(1)

    table.sort(cards, function(a, b)
        return sortMap[a] < sortMap[b]
    end)

    local removeCnt, offset
    if cutType == MahjongCutType.Fixed then
        removeCnt = 0
        offset = 0
    else
        removeCnt = #self.cardRoots - #cards

        if cutType == MahjongCutType.DynamicLeft then
            offset = math.ceil(removeCnt * 0.5)
        else
            offset = math.floor(removeCnt * 0.5)
        end
    end

    for i, v in ipairs(cards) do
        self:InnerLoadCard(v, i + offset)
    end
end

function M:InnerLoadCard(flag, index)
    local itemInfo = self.cardRoots[index]
    local card = self:GetCard()
    card:Load(flag, itemInfo.elemsBinder.mjTileRoot)
    self.cards[index] = card
end

function M:UnloadCards()
    for _, card in ipairs(self.cards) do
        self:CacheCard(card)
    end
    self.cards = {}
end

function M:DestroyYiManFlow()
    if self.curFlowGo then
        FunctionUtil.destroy(self.curFlowGo)
        self.curFlowGo = nil
        if self.perloadFlowName ~= self.curFlowName then
            self.prefabLoader:UnLoad(EResType.YiManFlow, self.curFlowName)
            self.curFlowName = nil
        end
    end

    if self.curVideoGo then
        FunctionUtil.destroy(self.curVideoGo)
        self.curVideoGo = nil
        if self.perloadVideoName ~= self.curVideoName then
            self.prefabLoader:UnLoad(EResType.YiManFlow, self.curVideoName)
            self.curVideoName = nil
        end
    end
end

function M:DestroyPerloadYiManFlow()
    if self.perloadFlowGo then
        FunctionUtil.destroy(self.perloadFlowGo)
        self.perloadFlowGo = nil
        if self.perloadFlowName ~= self.curFlowName then
            self.prefabLoader:UnLoad(EResType.YiManFlow, self.perloadFlowName)
            self.perloadFlowName = nil
        end
    end

    if self.perloadVideoGo then
        FunctionUtil.destroy(self.perloadVideoGo)
        self.perloadVideoGo = nil
        if self.perloadVideoName ~= self.curVideoName then
            self.prefabLoader:UnLoad(EResType.YiManFlow, self.perloadVideoName)
            self.perloadVideoName = nil
        end
    end
end

function M:OnClose()
    self.isClose = true

    SoundManager.StopAudioByType(SoundType.UI)
    SoundManager.StopAudioByType(SoundType.GameAct)
    SoundManager.StopAudioByType(SoundType.Extension)
    SoundManager.StopAudioByType(SoundType.Extension2)

    UnityEngine.RenderTexture.ReleaseTemporary(self.videoPlayerRT)
    UnityEngine.RenderTexture.ReleaseTemporary(self.mjRT)
    self.videoPlayerRT = nil;
    self.mjRT = nil;
    self:UnloadCards()
    self:DestroyYiManFlow()
    self:DestroyPerloadYiManFlow()

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end

    UnityEngine.Resources.UnloadUnusedAssets()
    Event.Brocast(InternalEvt.SET_TABLE_ACTIVE, true)
end

return M