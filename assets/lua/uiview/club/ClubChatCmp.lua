local MsgCmp           = require "UIView/CustomerSystem/MsgCmp"
local EmoticonsPlayCmp = require "UIView/Role/EmoticonsPlayCmp"
local M                = class(MsgCmp)

--消息类型
local MsgType = {
    Normal      = 1, -- 正常聊天
    Emoji = 2, --系统回复
    SystemTip   = 3, --系统提示
}

function M:Init()
    self.head_spr           = nil
    self.nick_name          = nil
    self.customer_nick_name = nil
    self.customer_head_sprs = {}
    self.my_user_id         = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.resourceLoadModel  = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    self.super.Init(self)
end

function M:SetMyChatInfo(nick_name,head_spr)
    self.nick_name = nick_name
    self.head_spr = head_spr
end

function M:GetCustomerHead(data)
   local head = self.customer_head_sprs[data.userId]
   if head then
      return head
   end
   local head =  UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
   self.customer_head_sprs[data.userId] = head
   return head
end

function M:GetItemHeight(data)

    local item_height = 0
    if data.type == MsgType.SystemTip then
        item_height = 80
        data.size = {
            eable_limit = false,
            item_height = item_height 
        }
      
        data.show_msg = data.content
    elseif data.type == MsgType.Emoji then
        item_height = 280
        data.size = {
            eable_limit = false,
            item_height = item_height 
        }
        data.show_msg = data.content
    else
        local checkEle = self.checkEle
        local checkMsgRtf = checkEle.checkMsgRtf
        local msgBgRtf = checkEle.msgBgRtf
        local key = CommonHelper.GetSoundContentName(data.speakerRoleId,data.speakerSkinId,data.speakerModel,data.content)
        checkEle.checkMsg.text = i18NStr[key] 
        csharp.Util.ForceRebuildLayoutImmediate(checkMsgRtf)
        local checkRect = checkMsgRtf.rect
        local eable_limit = checkRect.size.x >= self.max_width
        checkEle.msgBgEle.enabled = eable_limit
        checkEle.msg.text = i18NStr[key] 
        csharp.Util.ForceRebuildLayoutImmediate(msgBgRtf)
        local msgRect = msgBgRtf.rect
        item_height = msgRect.size.y + self.item_space
        data.size = {
            eable_limit = eable_limit,
            item_height = item_height 
        }
       
        data.show_msg = i18NStr[key] 
    end
    return item_height
end

function M:OnInitMsgItem(itemGo)
    local item_info             = {}
    local elemsBinder           = CommonHelper.GetUIElemBinder(itemGo)
    local leftBinder            = CommonHelper.GetUIElemBinder(elemsBinder.left)
    local rightBinder           = CommonHelper.GetUIElemBinder(elemsBinder.right)
    local middleBinder          = CommonHelper.GetUIElemBinder(elemsBinder.middle)
    item_info.itemGo            = itemGo
    item_info.elemsBinder       = elemsBinder
    item_info.leftBinder        = leftBinder
    item_info.rightBinder       = rightBinder 
    item_info.middleBinder      = middleBinder
    UITools.AddSelfClickHandle(self, rightBinder.headBox, self.OnClickHead,item_info)
    UITools.AddSelfClickHandle(self, leftBinder.headBox, self.OnClickHead,item_info)
    return item_info
end

function M:OnDragLoad()
    --开始加载----
    if not self.editor_able then
        return
    end
    local count = #self.datas
    local last_data = self.datas[1]
    if self.load_callback then
        self.load_callback(self.parent,count,last_data.msgId)
    end
end

function M:OnUpdateMsgItem(item_info, data, data_idx)

    local msg_type = data.type 
    local aimBinder = nil
    local leftBinder = item_info.leftBinder
    local rightBinder = item_info.rightBinder
    local middleBinder = item_info.middleBinder
    local show_nick_name = nil
    local show_head_spr = nil
    local is_me = data.userId == self.my_user_id 
    if msg_type == MsgType.SystemTip then 
        leftBinder.go:SetActive(false)
        rightBinder.go:SetActive(false)
        middleBinder.go:SetActive(true)    
        aimBinder = middleBinder
        aimBinder.msg.text = data.show_msg
    elseif msg_type == MsgType.Emoji then
        local pos = 3
        if not is_me then
            leftBinder.go:SetActive(true)
            leftBinder.emojiBg:SetActive(true)
            leftBinder.msgBg:SetActive(false)
            rightBinder.go:SetActive(false)
            middleBinder.go:SetActive(false)
            aimBinder = leftBinder
            show_head_spr =  self:GetCustomerHead(data)
            show_nick_name = data.nickname
            pos = 1
        else
            rightBinder.emojiBg:SetActive(true)
            rightBinder.msgBg:SetActive(false)
            rightBinder.go:SetActive(true)
            leftBinder.go:SetActive(false)
            middleBinder.go:SetActive(false)
            aimBinder = rightBinder 
            show_nick_name = self.nick_name
            show_head_spr = self.head_spr
        end
        local belong_role_id = 10001
        if data.speakerRoleId > 0 then
            belong_role_id = data.speakerRoleId
        end
        self:LoadEmoji(aimBinder,belong_role_id,tonumber(data.show_msg),pos)
    else
        if not is_me then
            --对方
            leftBinder.emojiBg:SetActive(false)
            leftBinder.msgBg:SetActive(true)
            leftBinder.go:SetActive(true)
            rightBinder.go:SetActive(false)
            middleBinder.go:SetActive(false)
            aimBinder = leftBinder
            show_head_spr =  self:GetCustomerHead(data)
            show_nick_name = data.nickname
       else
            rightBinder.emojiBg:SetActive(false)
            rightBinder.msgBg:SetActive(true)
            rightBinder.go:SetActive(true)
            leftBinder.go:SetActive(false)
            middleBinder.go:SetActive(false)
            aimBinder = rightBinder 
            show_nick_name = self.nick_name
            show_head_spr = self.head_spr
       end
       aimBinder.msg.text = data.show_msg
    end

    log("the data is %s",TableUtil.ToString(data))
    if aimBinder.msgEle then
        aimBinder.msgEle.enabled = data.size.eable_limit
    end
    --頭像和暱稱
    if show_head_spr then
        aimBinder.head.sprite = show_head_spr
        CommonHelper.SetAvatarFrame(data.profileFrameID,aimBinder.avatar.transform)
    end
    if show_nick_name then
        aimBinder.nickName.text = show_nick_name
    end
    --时间
    if aimBinder.time then
        local offset = CommonHelper.GetCurrSrvTime() - data.sendTime
        aimBinder.time.text = DateUtil.GetTimeOffset(offset)
        if aimBinder.time2 then
            aimBinder.time2.text = DateUtil.GetTimeOffset(offset) 
        end
    end
end

function M:LoadEmoji(binder,roleId,id,pos)

    local emojo_data = nil
    if id > 1000 then
        local item_cfg = Configuration.item_config[id]
        local emoji_id = tonumber(item_cfg.poster_folder)
        local emojo_datas = Configuration.GetRoleEmojo(emoji_id)
        for _, v in ipairs(emojo_datas) do
            if v.name == item_cfg.anim_name then
                emojo_data = v
                break
            end
        end
    else
        local emojo_datas = Configuration.GetRoleEmojo(roleId)
        for _, v in ipairs(emojo_datas) do
            if v.anim_info.idx == id then
                emojo_data = v
                break
            end
        end
    end

 
    if emojo_data == nil then
        return
    end

    if binder.emoticonsPlayCmp then
        binder.emoticonsPlayCmp:OnActionEnd()
        binder.emoticonsPlayCmp = nil
    end

    if emojo_data.isSpine then

        binder.emoticonsPlayCmp = EmoticonsPlayCmp.new(emojo_data,binder.chatSpineRoot,self.uiResLoaderCmptCache,EnumDefine.EmoticonType.Room,pos)
        binder.emoticonsPlayCmp:Paly(true)
        binder.maskFrame:SetActive(false)
        binder.emoticonsPlayCmp:SetClubDisplay()
        return
    end

    local bundle_name = "atlas_gif_"..roleId
    if self.resourceLoadModel:CheckResNeedLoad(bundle_name) then
        self.resourceLoadModel:LoadBaseRes({bundle_name},function (success)
            if success then
              self:TryReLoadMsg()
            end         
        end,false);
    else
        self:LoadGif(binder,emojo_data)
    end
    
end

function M:LoadGif(binder,emojo_data)
    
    local t = 0
    local times = {}
    local sprites = {}
    binder.maskFrame:SetActive(true)
    for i, frame in ipairs(emojo_data.anim_info.frames) do
        local spriteName = emojo_data.name .. "_" .. frame[2]
        sprites[i] = self.uiResLoaderCmptCache:LoadAtlasSpr("Gif/" .. emojo_data.atlas_name, spriteName)
        if sprites[i] == nil then
            return
        end
        t = t + frame[1]
        times[i] = t
    end
    binder.imageAnimation:ReAddSprites(sprites, times)
end


function M:TryReLoadMsg()
    
    self.msg_list_view:ReloadDatas()
end

function M:OnClickHead(go,item_info)
    local data = item_info.data
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
    log("the back data is %s",TableUtil.ToString(data))
end

function M:Destroy()
    for i, item_info in pairs(self.msg_list_view.item_go_2_data or {}) do
        local leftBinder = item_info.leftBinder
        local rightBinder = item_info.rightBinder
        if leftBinder.emoticonsPlayCmp then
            leftBinder.emoticonsPlayCmp:Destroy()
            leftBinder.emoticonsPlayCmp = nil
        end
        if rightBinder.emoticonsPlayCmp then
            rightBinder.emoticonsPlayCmp:Destroy()
            rightBinder.emoticonsPlayCmp = nil
        end
    end
end


return M
