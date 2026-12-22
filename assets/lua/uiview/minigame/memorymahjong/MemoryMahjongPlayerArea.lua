local TimerTable = require "Common/TimerTable"
local EmoticonsPlayCmp = require "UIView/Role/EmoticonsPlayCmp"

local M = class()

-- 玩家头像区域组件，只读取 enter_room_data.players[].user 中已确认存在的字段。
function M:ctor(rootGo, uiResLoaderCmptCache, playIdx)
    self.rootGo = rootGo
    self.elems = CommonHelper.GetUIElemBinder(rootGo)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.playIdx = playIdx or 1
    self.timerTable = TimerTable.new()
    self.chatTimer = nil
    self.zimoTimer = nil
    if self.elems.offlineBg then
        self.elems.offlineBg:SetActive(false)
    end
    self:HideZimo()
    self:HideChat()
end

-- 刷新玩家头像、头像框、名字牌、称号和记牌道具剩余数量。
function M:SetData(playerData, itemNum)
    self.playerData = playerData
    self.itemNum = itemNum or 0

    local user = playerData and playerData.user
    if user == nil then
        return
    end

    self.elems.head:SetActive(true)
    self.elems.headImg.sprite = UIHelper.LoadHeadSimple(user.role_id, user.skin_id, user.model, self.uiResLoaderCmptCache)

    self.elems.frame:SetActive(true)
    CommonHelper.SetAvatarFrame(user.profile_frame_id, self.elems.frame.transform)

    local nickName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game, user, playerData.identity)
    self.elems.commNameShow:SetActive(true)
    UIHelper.SetCommNameTagShow(self.elems.commNameShow, self.uiResLoaderCmptCache, nickName, user.user_tag, EnumDefine.NameTagLayoutType.Mid)

    local title_id = user.title_id or 0
    self.elems.titleImg.gameObject:SetActive(title_id > 0)
    if title_id > 0 then
        self.elems.titleImg.sprite = self.uiResLoaderCmptCache:LoadTitle(title_id)
        self.elems.titleImg:SetNativeSize()
    end

    self.elems.itemRemainText.text = tostring(self.itemNum)
end

-- 注册道具按钮点击事件。
function M:SetItemButtonClick(owner, handler)
    if self.elems.itemButton then
        UITools.AddSelfButtonClick(owner, self.elems.itemButton, handler)
    end
end

-- 注册头像点击事件，用于打开通用玩家详情。
function M:SetHeadClick(owner, handler)
    if self.elems.head then
        UITools.AddSelfClickHandleSafe(owner, self.elems.head, handler, self)
    end
end

-- 设置道具按钮状态，Normal 表示可用，Gray 表示不可用。
function M:SetItemButtonState(canUse)
    if self.elems.lian and self.elems.hui then
        self.elems.lian:SetActive(canUse)
        self.elems.hui:SetActive(not canUse)
       --[[ local state = canUse and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
        self.elems.itemButton:SetState(state)]]
    end
end

function M:GetUserId()
    return self.playerData and self.playerData.user and self.playerData.user.user_id
end

function M:GetUser()
    return self.playerData and self.playerData.user
end

-- 显示或隐藏玩家掉线遮罩；在线状态以 cmd_online_state 协议为准。
function M:SetIsOffline(isOffline)
    if self.elems.offlineBg then
        self.elems.offlineBg:SetActive(isOffline == true)
    end
end

-- 清理当前玩家区域内的聊天气泡、表情动画和隐藏计时器。
function M:HideChat()
    self:StopChatTimer()
    if self.elems.chatTxtBg then
        self.elems.chatTxtBg:SetActive(false)
    end
    if self.elems.chatImgBg then
        self.elems.chatImgBg:SetActive(false)
    end
    if self.emoticonsPlayCmp then
        self.emoticonsPlayCmp:OnActionEnd()
        self.emoticonsPlayCmp = nil
    end
end

function M:StopChatTimer()
    if self.chatTimer then
        self.chatTimer:Stop()
        self.chatTimer = nil
    end
end

function M:StopZimoTimer()
    if self.zimoTimer then
        self.zimoTimer:Stop()
        self.zimoTimer = nil
    end
end

-- 雀头凑成时显示自摸提示，1 秒后自动隐藏。
function M:ShowZimo()
    self:StopZimoTimer()
    self.elems.zimoImg:SetActive(true)
    self.zimoTimer = self.timerTable:Append(function()
        self.elems.zimoImg:SetActive(false)
        self.zimoTimer = nil
    end, 1.5, 1, false)
end

function M:HideZimo()
    self:StopZimoTimer()
    self.elems.zimoImg:SetActive(false)
end

-- 显示快捷文字并播放对应角色语音，表现逻辑参考 RoomPlayerInfoView。
function M:ShowChatTxt(data)
    local user = self:GetUser()
    if data == nil or user == nil then
        return
    end

    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    if normal:CheckIsSlience(user.user_id) then
        return
    end

    local txtKey = CommonHelper.GetSoundContentName(user.role_id, user.skin_id, user.model, data.sound)
    self:StopChatTimer()
    self.elems.chatImgBg:SetActive(false)
    self.elems.chatTxtBg:SetActive(true)
    self.elems.chatTxt.text = i18NStr[txtKey]

    local len = SoundManager.PlayWithRole(user.role_id, user.skin_id, user.model, data.sound, SoundType.Chat)
    if len == nil then
        len = 2
    end
    self.chatTimer = self.timerTable:Append(function()
        self.elems.chatTxtBg:SetActive(false)
        self.chatTimer = nil
    end, len, 1, false)
end

-- 显示普通表情或 Spine 表情，表现逻辑参考 RoomPlayerInfoView。
function M:ShowChatImg(data)
    local user = self:GetUser()
    if data == nil or user == nil then
        return
    end

    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    if normal:CheckIsSlience(user.user_id) then
        return
    end

    self:StopChatTimer()
    self.elems.chatTxtBg:SetActive(false)

    if data.name == nil then
        logError("MemoryMahjongPlayerArea ShowChatImg name is nil %s", data.atlas_name or "")
        self.elems.chatImgBg:SetActive(false)
        return
    end

    if data.isSpine then
        self.elems.chatImgBg:SetActive(false)
        if self.emoticonsPlayCmp then
            self.emoticonsPlayCmp:OnActionEnd()
            self.emoticonsPlayCmp = nil
        end
        self.emoticonsPlayCmp = EmoticonsPlayCmp.new(data, self.elems.chatSpineRoot, self.uiResLoaderCmptCache, EnumDefine.EmoticonType.Room, self.playIdx)
        self.emoticonsPlayCmp:Paly()
        return
    end

    local sprites = {}
    local times = {}
    local totalTime = 0
    for idx, frame in ipairs(data.anim_info.frames) do
        local spriteName = data.name .. "_" .. frame[2]
        sprites[idx] = self.uiResLoaderCmptCache:LoadAtlasSpr("Gif/" .. data.atlas_name, spriteName)
        if sprites[idx] == nil then
            logError("MemoryMahjongPlayerArea ShowChatImg sprite is nil %s", spriteName)
            self.elems.chatImgBg:SetActive(false)
            return
        end
        totalTime = totalTime + frame[1]
        times[idx] = totalTime
    end

    if data.anim_info.loop == 0 then
        totalTime = 2
    else
        totalTime = totalTime * data.anim_info.loop
    end

    self.elems.chatImgBg:SetActive(true)
    self.elems.imageAnimation:ReAddSprites(sprites, times)
    self.chatTimer = self.timerTable:Append(function()
        self.elems.chatImgBg:SetActive(false)
        self.chatTimer = nil
    end, totalTime, 1, false)
end

-- 根据服务端聊天协议显示文字、普通表情或自定义表情。
function M:ShowSendSymbol(data)
    local user = self:GetUser()
    local dataIdx = data and data.SymbolID
    if user == nil or dataIdx == nil then
        logError("MemoryMahjongPlayerArea ShowSendSymbol data error %s", TableUtil.ToString(data))
        return
    end

    if data.Type == EnumDefine.ChatType.Img then
        local emojiData = nil
        for _, cfg in ipairs(Configuration.GetRoleEmojo(user.role_id) or {}) do
            if cfg.anim_info.idx == dataIdx then
                emojiData = cfg
                break
            end
        end
        self:ShowChatImg(emojiData)
    elseif data.Type == EnumDefine.ChatType.CustomerEmoji then
        local itemCfg = Configuration.item_config[dataIdx]
        if itemCfg == nil then
            logError("MemoryMahjongPlayerArea CustomerEmoji item config nil %s", tostring(dataIdx))
            return
        end
        local emojiData = nil
        local emojiId = tonumber(itemCfg.poster_folder)
        for _, cfg in ipairs(Configuration.GetRoleEmojo(emojiId) or {}) do
            if cfg.name == itemCfg.anim_name then
                emojiData = cfg
                break
            end
        end
        self:ShowChatImg(emojiData)
    else
        local chatTxtCfg = Configuration.chat_txt_config[user.role_id]
        self:ShowChatTxt(chatTxtCfg and chatTxtCfg[dataIdx])
    end
end

-- 释放 Lua 引用。
function M:Release()
    self:HideChat()
    self:HideZimo()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.rootGo = nil
    self.elems = nil
    self.uiResLoaderCmptCache = nil
    self.playerData = nil
    self.chatTimer = nil
    self.zimoTimer = nil
    self.playIdx = nil
end

return M
