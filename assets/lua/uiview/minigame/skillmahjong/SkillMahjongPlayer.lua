--ins player
local VamAvatar  = require "UIView/Avatar/VamAvatar"
local AvatarBase = require "UIView/Avatar/AvatarBase"
local M          = class()

local INS_CLASS = {
    [30428] = VamAvatar
}
local cache_vec3     = Vector3.New(0.67,0.67, 0.67)

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.player_data          = nil
    self.avatar_ins_list      = {}
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

--设置头像，昵称，头像框，称号...
function M:SetDisplay(data)
    local player_data  = data
    self.player_data = data
    local elemsBinder = self.elemsBinder
    
    if elemsBinder.frame ~= nil then
        --头像资源
        local avatar_id = player_data.profileFrameId
        local user_id = player_data.userId
        local avatar_ins = self.avatar_ins_list[user_id]
        if avatar_ins then
            avatar_ins:SetParentRoot(elemsBinder.frame.transform)
            avatar_ins:ReSizeGameTable()
        else
            local go = CommonHelper.SetAvatarFrame(avatar_id,elemsBinder.frame.transform,nil,cache_vec3)
            local ins_class = INS_CLASS[avatar_id] or AvatarBase
            avatar_ins = ins_class.new(go,avatar_id)
            avatar_ins:InitPlayer(0,user_id)    
            self.avatar_ins_list[user_id] = avatar_ins
            avatar_ins:ReSizeGameTable()
        end
    end
    
    if self.my_user_id == player_data.userId then
        elemsBinder.headImg.sprite = UIHelper.LoadHeadSimpleInTable(player_data.roleId,player_data.skinId,player_data.model or 0,false,self.uiResLoaderCmptCache)
    else
        elemsBinder.headImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongHandBuild","head_02")
    end

    local nick_name = player_data.nickname
    self:SetPlayerName(elemsBinder,nick_name,player_data)
end

function M:SetPlayerName(binder,playerName,user)
    local userTag = UIHelper.GetSpecialUserTag(user.userId,user.user_tag,false,false,self.my_user_id)
    UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,playerName,userTag)
end

function M:SetIsOffLine(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.offlineBg:SetActive(flag)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()    
    for k,v in pairs(self.avatar_ins_list or {}) do
        v:Destroy()
    end
end

return M
