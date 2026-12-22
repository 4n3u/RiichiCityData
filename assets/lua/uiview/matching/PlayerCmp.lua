--匹配界面 player cmp 
local M = class()


local frame_red        = "main_1_frame_role_red"
local frame_cover_red  = "main_1_information_bg_red"
local frame_blue       = "main_2_frame_role_blue"
local frame_cover_blue = "main_2_information_bg_blue"

function M:ctor(go,uiResLoaderCmptCache,idx,parent)
    self.go                   = go
    self.idx                  = idx
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.data                 = nil
    self.animator             = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    self.animator = self.elemsBinder.animator
    -- FunctionUtil.SetKeepAnimatorStateOnDisable(self.animator,true)
end

function M:InitEvent()
    
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetMyFrameBg(flag)
    local elemsBinder = self.elemsBinder
    local spr_name = frame_blue
    local conver_name = frame_cover_blue
    if flag then
        spr_name = frame_red
        conver_name = frame_cover_red
    end
    elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingLoading",spr_name)
    elemsBinder.conver.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingLoading",conver_name) 
end

--总体的设置
---@param displayName string|nil 有专用显示名时使用，其他玩家按原有规则取昵称
function M:SetDisplayData(player_data, player_count, displayName)

    self.player_data = player_data
    local elemsBinder = self.elemsBinder
    if player_data == nil then
        elemsBinder.notEmpty:SetActive(false)
        elemsBinder.empty:SetActive(true)
    else
        elemsBinder.notEmpty:SetActive(true)
        elemsBinder.empty:SetActive(false)
        --皮肤lv
        self:SetSkinLevel(player_data.user.skin_id)
        --信誉captain
        self:SetCaptain(player_data.user.is_medal)
        local mortal_module=nil
        if player_data.mortal_module ~= nil then
            mortal_module=player_data.mortal_module
        else
            mortal_module=player_data.mortalModule
        end

        local robot_level = player_data.robot_level
        local nick_name = displayName or CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity,mortal_module,robot_level)
        self:SetNickName(nick_name,player_data.user.user_tag)
        --ai隐藏段位
        local hideRank=player_data.identity==2
        local isLeisure = CommonHelper.IsLeisureGamePlay(player_data.user.gameplay)
        local level = isLeisure and player_data.user.game_level or player_data.user.stage_level
        self:SetRank(level,player_count,hideRank,player_data.user.gameplay)
        self:SetTitle(player_data.user.title_id)
        self:SetRolePoster(player_data.user.user_id,player_data.user.role_id, player_data.user.skin_id,player_data.user.model)
    end
end

function M:SetEmpyDisplay(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.notEmpty:SetActive(not flag)
    elemsBinder.empty:SetActive(flag)
end

function M:SetNickName(nick_name,user_tag)
    local elemsBinder = self.elemsBinder
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,nick_name,user_tag,EnumDefine.NameTagLayoutType.Mid)
end

function M:SetTitle(title_id)
    local elemsBinder = self.elemsBinder
    if title_id == nil then
        elemsBinder.title.gameObject:SetActive(false)
    else
        elemsBinder.title.gameObject:SetActive(true)
        CommonHelper.LoadTitle(elemsBinder.title, title_id, self.uiResLoaderCmptCache)
    end
end

function M:SetRank(stage_level,player_count,hide,gameplay)
    local elemsBinder = self.elemsBinder
    if stage_level == nil or stage_level == 0 or hide then
        elemsBinder.rank.gameObject:SetActive(false)
        return
    end
    local isLeisure = CommonHelper.IsLeisureGamePlay(gameplay)
    if isLeisure then
        if stage_level == nil or stage_level == 0 or hide then
            elemsBinder.rank.gameObject:SetActive(false)
        else
            elemsBinder.rank.gameObject:SetActive(true)
            local commRankShowBinder = CommonHelper.GetUIElemBinder(elemsBinder.rank)
            UIHelper.LoadLeisureRankedIcon(commRankShowBinder.rankIcon,gameplay, stage_level,self.uiResLoaderCmptCache)
        end
    else
        if stage_level == nil or stage_level == 0 or hide then
            elemsBinder.rank.gameObject:SetActive(false)
        else
            elemsBinder.rank.gameObject:SetActive(true)
            UIHelper.LoadRankedIcon(elemsBinder.rank,stage_level, player_count,self.uiResLoaderCmptCache,gameplay == EnumDefine.GamePlayType.TaiWanRank)
        end
    end
end

function M:SetCaptain(captain)
    local elemsBinder = self.elemsBinder
    elemsBinder.captain.gameObject:SetActive(captain) 
end

function M:SetSkinLevel(skin_id)
    local elemsBinder = self.elemsBinder
    local skin_flag = self.uiResLoaderCmptCache:LoadSkinLevelFlag(skin_id)
    if skin_flag then
        elemsBinder.skinLevel.gameObject:SetActive(true)
        elemsBinder.skinLevel.sprite = skin_flag
        elemsBinder.skinLevel:SetNativeSize()
    else
        elemsBinder.skinLevel.gameObject:SetActive(false)
    end
end

function M:SetRolePoster(user_id,role_id,skin_id,model)
    --地铁模式
    skin_id = CommonHelper.TrySetSubWaySkinId(user_id,skin_id)
    local elemsBinder = self.elemsBinder
    UIHelper.LoadRoleImg(role_id,skin_id,model, self.uiResLoaderCmptCache, elemsBinder.role,EnumDefine.ShowRolePanel.MatchingLoading)
end

function M:PlayEnterAnim()
    local animator = self.animator
    local anim_name = string.format("Player%s_DirectComplete",self.idx)
    animator:Play(anim_name,0,0)
end

function M:PlayWaitAnim()
    local animator = self.animator
    local anim_name = string.format("Player%s_Waiting_Into",self.idx)
    animator:Play(anim_name,0,0)
end

function M:PlayExitAnim()
    local animator = self.animator
    local anim_name = string.format("Player%s_Waiting_Exit",self.idx)
    animator:Play(anim_name,0,0)
end

function M:UpdateLanguage()
  
end

function M:Destroy()

end

return M
