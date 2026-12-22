local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local DOTween = csharp.DOTween

local ex_skeleton_name = {
    "robot",
    "white",
}

--instane:演员
local lightColor = Color.New(1, 1, 1, 1)   
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1) 

local face_2_spine = {
    ["normal"]  = "Normal",
    ["smile"]   = "WEIXIAO",
    ["happy"]   = "KAIXIN",
    ["however"] = "WUNAI",
    ["angry"]   = "SHENGQI",
    ["shy"]     = "HAIXIU",
}

function M:ctor(go,cfg,role_go,custom_head)
    self.go = go
    --基本信息
    self.role_go = role_go
    self.role = cfg.role
    self.role_id = cfg.role_id
    self.skin_id = cfg.skin_id
    self.model = cfg.model
    self.sex = cfg.sex
    self.name = cfg.name
    self.virtual = cfg.virtual
    self.head = cfg.head
    self.scale = cfg.scale
    self.offset = cfg.offset
    self.custom_head  = custom_head
    self.loop  = cfg.loop
    self.animation = cfg.animation
    --表情
    self.state     = ""
    self.ex_state  = nil
    self.highlight = true
    self.bubble    = ""
    self.skeleton  = nil
    self.skeleton_ex = nil
    self.pos       = nil --坐标信息
    self.bubblePos = cfg.bubblePos --气泡坐标
    self.sayColor  = Color.New(1,1,1,1)
    self.cur_color = nil
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.isShow = true
    self.ins_img  = nil
    self.bef_state = nil
    self:Init()
end

function M:Init()

    local elemsBinder = self.elemsBinder 
    --微调
    if elemsBinder.roleNode then
        elemsBinder.roleNode.localScale = self.scale  
    end
    if elemsBinder.roleNode then
        local origon = elemsBinder.roleNode.localPosition
        elemsBinder.roleNode.localPosition = cache_vec3:Set(origon.x + self.offset.x,origon.y +self.offset.y,0)
    end

    --自定義頭像
    if self.custom_head then
        if elemsBinder.head then
            self.head = elemsBinder.head.sprite    
        end
    end


    local role_go = self.role_go
    if role_go then
        if self.elemsBinder.skeleton then
            self.skeleton = self.elemsBinder.skeleton
        end

        for k,v in pairs(ex_skeleton_name or {}) do
            local go = self.elemsBinder[v]
            if go then
                local ele = CommonHelper.GetUIElemBinder(go)
                self.skeleton_ex = ele.skeleton
                break
            end
        end

        if self.skeleton == nil then
            local ele2 = CommonHelper.GetUIElemBinder(role_go)
            if ele2 then
                self.skeleton = ele2.skeleton
            else
                self.skeleton = role_go:GetComponent("Spine.Unity.SkeletonGraphic")
            end
        end
        
        if self.skeleton_ex == nil and role_go  then
            local rootBinder = CommonHelper.GetUIElemBinder(role_go)
            if rootBinder then 
                for k,v in pairs(ex_skeleton_name or {}) do
                    local go = rootBinder[v]
                    if go then
                        local ele = CommonHelper.GetUIElemBinder(go)
                        self.skeleton_ex = ele.skeleton
                        break
                    end
                end
            end
        end
        
        if self.skeleton_ex then
            self.skeleton_ex.timeScale = 1000
            self.skeleton_ex.startingLoop = false
            self.skeleton_ex:Initialize(true)
        end
        
        --控制初始化动画数据
        if self.skeleton then
            if self.animation then
                if self.loop then
                    self.skeleton.timeScale = 1
                    self.skeleton.startingLoop = true
                    self.skeleton.initialSkinName =  self.animation
                    self.skeleton:Initialize(true)
                else
                    self.skeleton.timeScale = 1000
                    self.skeleton.startingLoop = false
                    self.skeleton.initialSkinName =  self.animation
                    self.skeleton:Initialize(true)
                end
            else

                self.skeleton.timeScale = 1000
                self.skeleton.startingLoop = false
                self.skeleton:Initialize(true)
            end
            return
        end

        --自动创建角色
        local elemsBinder = self.elemsBinder
        if elemsBinder.roleImg then
            self.ins_img = elemsBinder.roleImg
        end
        --头像资源
        if elemsBinder.head then
            self.head = elemsBinder.head.sprite
        end
    end
end

function M:GetHead()
    return self.head
end

function M:IsShow()
    return self.isShow
end

function M:GetRoleId()
    return self.role_id
end

--设置名字
function M:SetName(name)
    self.name = name
end

--获取名字
function M:GetName()
    return self.name
end

--播放动画
function M:SetAnimation(animtion_name,loop)

    if self.skeleton == nil then
        return
    end
    self.skeleton.timeScale = 1
    self.skeleton.AnimationState:SetAnimation(0,animtion_name,loop)
end

--设置表情
function M:SetState(state)
    if self.state ~= state then
        self.state = state
        if self.skeleton then
            local skin_name = face_2_spine[state]
            if skin_name then
                self.skeleton.Skeleton:SetSkin(skin_name)
                self.skeleton.Skeleton:SetSlotsToSetupPose()
            else
                self.skeleton.Skeleton:SetSkin(state)
                self.skeleton.Skeleton:SetSlotsToSetupPose()
            end
        else
            if self.bef_state then
                self.bef_state.gameObject:SetActive(false)
            end
            local state_img = self.elemsBinder[state]
            if state_img then
                local newColor = Color.New(1,1,1,1)
                state_img.color = newColor
                state_img.gameObject:SetActive(true)
                self.bef_state = state_img
            end
        end
    end
end

--扩展表情
function M:SetExState(state)
    if self.ex_state ~= state then
        self.ex_state = state
        if self.skeleton_ex then
            local skin_name = face_2_spine[state]
            if skin_name then
                self.skeleton_ex.Skeleton:SetSkin(skin_name)
                self.skeleton_ex.Skeleton:SetSlotsToSetupPose()
            else
                self.skeleton_ex.Skeleton:SetSkin(state)
                self.skeleton_ex.Skeleton:SetSlotsToSetupPose()
            end
        end
    end
end

function M:SetMultState(normalSkinName,aimRobotSkin)
    
    normalSkinName = normalSkinName or "Normal"
    local robotSkin = aimRobotSkin
    if normalSkinName == "Normal" then
        robotSkin = "JIQIREN/Normal"
    end
    --设置待机状态
    local skinList = {}
    table.insert(skinList,normalSkinName)
    table.insert(skinList,robotSkin)
    local skeletonGraphic = self.skeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()
end


--获取表情
function M:GetState()
    return self.state
end

function M:GetExState()
    return self.ex_state
end

--设置高亮
function M:SetHighLight(highlight)
    self.highlight = highlight
    if self.skeleton then
        if highlight then
            self.skeleton.color = lightColor
        else
            self.skeleton.color = greyColor
        end
    end

    if self.skeleton_ex then
        if highlight then
            self.skeleton_ex.color = lightColor
        else
            self.skeleton_ex.color = greyColor
        end
    end

    if self.ins_img then 
        if highlight then
            self.ins_img.color = lightColor
            if self.bef_state then
                self.bef_state.color = lightColor
            end
        else
            self.ins_img.color = greyColor
            if self.bef_state then
                self.bef_state.color = greyColor
            end
        end
    end
end

--获取高亮状态
function M:GetHighLight()
    return self.highlight
end

--设置情绪
function M:SetBubble(bubble)
    if bubble == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    local go = elemsBinder[bubble]
    if go then
        go:SetActive(false)
        go:SetActive(true)
    end
end

--获取skeleton组件
function M:GetSkelenton()
    return self.skeleton 
end

function M:GetSkeletonEx()
    return self.skeleton_ex
end

--获取img组件
function M:GetImg()
    return self.ins_img
end

--移动
function M:MoveTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    local sacle = go.transform.localScale
    go.transform:DOMove(pos,time):OnComplete(function()
        --移动完成要做什么
    end)
end

--跳到
function M:JumpTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    go.transform:DOJump(pos,0.5,1,time)
end

--跃到
function M:RushTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    local orign = go.transform.position
    local offset_pos = cache_vec3:Set(pos.x - orign.x,pos.y - orign.y,pos.z - orign.z)
    local mid_pos = orign + offset_pos * (2/3)
    local act1 = go.transform:DOJump(mid_pos,0.5,1,time*( 2 / 3))
    local act2 = go.transform:DOJump(pos,0.2,1,time*( 1 / 3))
    local seq = DOTween.Sequence()
    seq:SetAutoKill(true)
    seq:Append(act1)
    seq:Append(act2)
end

function M:RunTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    go.transform:DOMove(pos,time):SetEase(csharp.Ease.OutExpo)
end

--翻转
function M:FlipX(direction)
    local elemsBinder = self.elemsBinder
    if elemsBinder.roleNode == nil then
        return
    end
    local go = elemsBinder.roleNode
    if go == nil then
        return
    end
    local scale = go.transform.localScale
    go.transform.localScale = cache_vec3:Set( direction * scale.x,scale.y,scale.z)
end

--渐入
function M:FadeIn(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    local canvas = self.elemsBinder.canvas
    if canvas == nil then
        return
    end
    if pos then
        go.transform.position = pos
    end
    local origin_color = nil
    local aim_cmp = nil
    local aim_cmp_ex = nil
    if self.skeleton then
        origin_color = self.skeleton.color
        aim_cmp = self.skeleton
    end

    if self.skeleton_ex then
        aim_cmp_ex = self.skeleton_ex
    end

    if self.ins_img then
        origin_color = self.ins_img.color
        aim_cmp = self.ins_img

        if self.bef_state then
            aim_cmp_ex = self.bef_state
        end
    end

    csharp.Util.DOTweenFloatTo(function(x)
        FunctionUtil.SetCanvasGroupAlpha(canvas,x)
        if aim_cmp then
            local color = Color.New(origin_color.r,origin_color.g,origin_color.b,x)
            aim_cmp.color = color
            if aim_cmp_ex then
                aim_cmp_ex.color = color
            end
        end
    end,0,1,time)
    self.isShow = true
end

--渐出
function M:FadeOut(time)
    local go = self.go
    if go == nil then
        return
    end
    local canvas = self.elemsBinder.canvas
    if canvas == nil then
        return
    end
    local origin_color = nil
    local aim_cmp = nil
    local aim_cmp_ex = nil
    if self.skeleton then
        origin_color = self.skeleton.color
        aim_cmp = self.skeleton
    end
    if self.skeleton_ex then
        aim_cmp_ex = self.skeleton_ex
    end

    if self.ins_img then
        origin_color = self.ins_img.color
        aim_cmp  = self.ins_img

        if self.bef_state then
            aim_cmp_ex = self.bef_state
        end
    end

    csharp.Util.DOTweenFloatTo(function(x)
        if aim_cmp then
            local color = Color.New(origin_color.r,origin_color.g,origin_color.b,x)
            aim_cmp.color = color
            if aim_cmp_ex then
                aim_cmp_ex.color = color
            end
        end
        FunctionUtil.SetCanvasGroupAlpha(canvas,x)
    end,1,0,time)
    self.isShow = false
end

--角色播放语音
function M:PlayVoice(voice)
    local role_id = self.role_id
    local skin_id = self.skin_id
    local model = self.model
    local len = 0
    if role_id > 0 then
        SoundManager.StopAudioByType(SoundType.Voice)
        len = SoundManager.PlayWithRole(role_id,skin_id,model,voice,SoundType.Voice)
    end
    return len
end

--抖动
function M:Shake(count,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOShakePosition(time,10,count,0)
end

function M:Jump(count,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    local orign = self.go.transform.position
    go.transform:DOJump(orign,0.25,count,time)
end

function M:Squat(count,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    local orign = self.go.transform.position
    go.transform:DOJump(orign,-0.25,count,time)
end

function M:GetActorCfg()
    local cfg = {
        role    = self.role,
        role_id = self.role_id,
        skin_id = self.skin_id,
        model   = self.model,
        sex     = self.sex,
        name    = self.name,
        head    = self.head,
        virtual = self.virtual,
    }
    return cfg
end

--到最上层
function M:PopTop()
    local go = self.go
    if go == nil then
        return
    end
    self.go.transform:SetAsLastSibling()
end

function M:Destroy()
    self:StopVoice()
end

function M:StopVoice()
    SoundManager.StopAudioByType(SoundType.Voice)
end

return M