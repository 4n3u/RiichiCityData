local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local TimerTable = require "Common/TimerTable"

local FruitType = {
    Normal = 1,
    Bomb = 2,
    Pomegranate = 3
}

function M:ctor(go,spawn_idx,cfg,parent)
    self.cut_score = 0 --切割分
    self.is_boom = false
    self.R = cfg.R
    self.parent = parent
    self.go = go
    self.cfg = cfg
    self.score = cfg.score
    self.type = cfg.type
    self.is_destroy = false
    self.cur_time = 0
    self.change_slow = false --改变重力
    self.spawn_idx = spawn_idx --生成位置的idx
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.rb = self.elemsBinder.rb
    self.cur_velocity = cache_vec3:Set(0,0,0)
    self.cur_angularVelocity = cache_vec3:Set(0,0,0)
    self.cur_knife_pos = self:GetKnifePos()
    FixedUpdateBeat:Add(self.OnUpdate, self)
    --关于特效的
    self.boom_effect = nil 
    self.boom_time = 0.4
    self.cur_effect_time = 0
    self.MAXCUT = self.parent:GetMaxDoraCut()
    self.boom_effect_ele = nil
    self.bef_check_cut_dis = nil
    if self.type  == FruitType.Pomegranate then
        self.timerTable = TimerTable.new()
    end
    self.can_check_next = true
    self.old_pos = Vector3.New(0,0,0)
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:Fly()
    local rb = self.rb
    local v_x = math.random(-2,2) * 0.6
    local v_y = math.random(-3,3) * 0.6
    local v_z = math.random(-4,4) * 0.6

    local dir = -1
    if self.spawn_idx  <= 2 then
        dir = 1
    end
    rb.angularVelocity = cache_vec3:Set(v_x,v_y,v_z)
    if self.type == FruitType.Pomegranate then
        if self.spawn_idx == 1 then
            rb.velocity = cache_vec3:Set(3,0,0.2)
        elseif self.spawn_idx == 2 then
            rb.velocity = cache_vec3:Set(-3,0,0.2)
        else
            local v_y_3 = math.random(500,520) / 100
            local v_x_3 = math.random(40,100) / 100
            rb.velocity = cache_vec3:Set(v_x_3 * dir,v_y_3,0.2)
        end
    else

        local v_y_2 = math.random(500,520) / 100
        local v_x_2 = math.random(40,160) / 100

        rb.angularVelocity = cache_vec3:Set(v_x * 2,v_y * 2,v_z * 2)
        rb.velocity = cache_vec3:Set(v_x_2 * dir,v_y_2,0.2)
    end
    self:PlayFlySound()
end

function M:PlayFlySound()
    local audioClip = nil
    if self.type == FruitType.Bomb then
        audioClip =  SoundManager.LoadSoundWithPath("summerLive", "daohuosuo")
    else
        audioClip =  SoundManager.LoadSoundWithPath("summerLive", "touzhi")
    end
    self.elemsBinder.audioSource:Stop()
    self.elemsBinder.audioSource.clip = audioClip
    self.elemsBinder.audioSource.volume = SoundManager.GetVolume(SoundCtrlType.Audio)
    self.elemsBinder.audioSource:Play()
end

function M:PlayCutSound(go)
    local audioClip = SoundManager.LoadSoundWithPath("summerLive", "daoguang")
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.audioSource:Stop()
    ele.audioSource.clip = audioClip
    ele.audioSource.volume = SoundManager.GetVolume(SoundCtrlType.Audio)
    ele.audioSource:Play()
end

function M:PlayBoomSound(go)
    local audioClip = SoundManager.LoadSoundWithPath("summerLive", "baozha")
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.audioSource:Stop()
    ele.audioSource.clip = audioClip
    ele.audioSource.volume = SoundManager.GetVolume(SoundCtrlType.Audio)
    ele.audioSource:Play()
end

function M:OnUpdate()
    if self.is_boom == false then
        --判断是否切中
        local new_knife_pos = self:GetKnifePos()
        local orgin_pos = self:GetPos()
        local is_check_cut = self.parent:GetIsCheckCut()
        local cut_dir = self:GetCutDir(self.old_pos,new_knife_pos)
        self.old_pos = new_knife_pos

        if is_check_cut and self.cut_score <= self.MAXCUT and self.is_boom == false then
            local is_cut = self:CheckDistanceFromPoint2Line(orgin_pos,new_knife_pos,self.cur_knife_pos)            
            if is_cut == false  then
                self.can_check_next = true
            end
            if is_cut then
           
               
                if self.type == FruitType.Normal then
                    --如果切的是普通水果
                    self:Boom(cut_dir)
                    self:AddScore()
                elseif self.type == FruitType.Pomegranate then
                    --如果切的是石榴
                    self.cut_score = self.cut_score + 1
                    --切第一刀的时候
                    if self.cut_score == 1 then
                        local pos = self:GetPos()
                        self.parent:CameraFcore(pos)
                        self:ResetVelocity()
                        self:DoScaleAnim()
                    else
                        self.parent:CameraShakeBig()
                    end
                    self:AddScore()
                    self:CutEffect(cut_dir)
                    self.parent:DaleyResetGravity()
                    if self.cut_score >= self.MAXCUT then
                        --等待爆炸
                        self:PlayPomegranateBoom()
                        self:DisGravity()
                        self:DestroySelf(0.8)
                        self.parent:ReSetGravity()
                        self.parent:SetGameOver()
                    end
                elseif self.type == FruitType.Bomb then
                    --如果切的是炸弹，清空屏幕
                    self:ZaDanBoom()
                    self.parent:SetBoomAfter()
                    self.parent:ClearAllItem()
                    self.parent:CameraShakeSmall()
                    self:AddScore()
                end
            end
        end

        if is_check_cut == false then
            self.cur_knife_pos = nil
        else
            self.cur_knife_pos = new_knife_pos
        end
        --计算时间
        self.cur_time = self.cur_time + Time.deltaTime
        if self.cur_time >= 3 and self.type ~= FruitType.Pomegranate then
            self:DestroySelf()
            self:StopTimer()
        end
        
        if self.type == FruitType.Pomegranate and self.cur_time >= 2 then
            local sp_pos = self.parent:GetPomegranateDesPos()
            if orgin_pos.y <= sp_pos.y then
                self:DestroySelf()
                self:StopTimer()
                self.parent:ReSetGravity()
                self.parent:SetGameOver()
            end
        end

    else
        if self.boom_effect ~= nil then
            self.cur_effect_time =  self.cur_effect_time + Time.deltaTime
            if self.cur_effect_time >= self.boom_time then
                FixedUpdateBeat:Remove(self.OnUpdate, self)
                self.boom_effect = nil
            else
              local img =  self.boom_effect_ele.bloom3
              local alpha = img.color.a
              local mar1 = self.boom_effect_ele.liquidBloom1.material
              local mar2 = self.boom_effect_ele.liquidBloom2.material
              local mar3 = self.boom_effect_ele.liquidBloom3.material
              local mar4 = self.boom_effect_ele.liquidBloom4.material
              mar1:SetFloat("_DissolveIntensityCustom1z",alpha)
              mar2:SetFloat("_DissolveIntensityCustom1z",alpha)
              mar3:SetFloat("_DissolveIntensityCustom1z",alpha)
              mar4:SetFloat("_DissolveIntensityCustom1z",alpha)
            end
        end
    end
end

--判断是否切到了
function M:CheckDistanceFromPoint2Line(p,p1,p2)

    if p == nil or p1 == nil or p2 == nil then
        return false
    end

    local p2pDistance = Vector3.Distance(p2, p)
    local p2p1 = p2 - p1
    local p2p = p2 - p
    local dotResult = Vector3.Dot(p2p1, p2p)
    local seitaRad = Mathf.Acos(dotResult / (p2p1.magnitude * p2pDistance))
    local distance = p2pDistance * Mathf.Sin(seitaRad)
    local dis_p_s = Vector3.Distance(p1,p)
    local dis_p_p = Vector3.Distance(p1,p2)
    local dis_p1 = Vector3.Distance(p1,p)
    local dis_p2 = Vector3.Distance(p2,p)

    if self.type == FruitType.Pomegranate then 
        if distance <= self.R and (dis_p_s <= dis_p_p) and  self.bef_check_cut_dis ~= distance and self.can_check_next  then
            self.bef_check_cut_dis = distance
            self.can_check_next = false
            return true
        end
    else
        if distance <= self.R  and ( (dis_p_s <= dis_p_p) or (dis_p1 <= self.R or dis_p2 <= self.R)) then
            return true
        end
    end

    return false
end

function M:DisGravity()
    self.rb.useGravity = false
end

function M:GetCutDir(p1,p2)
    local dir = Vector3.Normalize( p2 - p1)
    return dir
end

function M:GetPos()
    local pos = self.go.transform.position
    pos.z = 0
    return pos
end

function M:GetRotate()
    return self.go.transform.rotation
end

function M:GetKnifePos()
    local pos = self.parent:GetKnifePos()
    pos.z = 0
    return pos
end

--减速
function M:ResetVelocity()
    self.cur_angularVelocity = self.rb.angularVelocity
    self.cur_velocity = self.rb.velocity
    self.rb.angularVelocity = cache_vec3:Set(self.cur_angularVelocity.x,self.cur_angularVelocity.y,0)
    self.rb.velocity = cache_vec3:Set(self.cur_velocity.x * 0.2,self.cur_velocity.y * 0.1,0)
end

function M:ZaDanBoom()
    local parent = self.parent:GetParent()   
    local baoza_go = self.parent:GetZaDanEffect()
    local dis_go = self.parent:GetDisBoomGo()
    local baoza = FunctionUtil.newObject(baoza_go,parent)
    local disRed = FunctionUtil.newObject(dis_go,parent)
    local spawn_pos = self:GetPos()
    local spawn_rotate = self:GetRotate()

    self:PlayBoomSound(baoza)
    disRed.transform.position = spawn_pos
    baoza.transform.position = spawn_pos
    baoza.transform.rotation = spawn_rotate
    csharp.GameObject.Destroy(baoza,1)
    csharp.GameObject.Destroy(disRed,0.6)
end

--爆炸
function M:Boom(dir)
    local ele = self.elemsBinder
    ele.go:SetActive(false)
    --生成两半
    local boom_go = self.parent:GetBoomGo(self.cfg)
    local baoza_go = self.parent:GetFruitBoomEffect()
    local knife_cut_go = self.parent:GetKnifeCutGo()
    local parent = self.parent:GetParent()   
    local spawn_pos = self:GetPos()
    local spawn_rotate = self:GetRotate()

    if boom_go then
        local boom = FunctionUtil.newObject(boom_go,parent)
        local baoza = FunctionUtil.newObject(baoza_go,parent)
        local knife_cut = FunctionUtil.newObject(knife_cut_go,parent)
        local boom_ele = CommonHelper.GetUIElemBinder(boom)
        baoza.transform.position = spawn_pos
        baoza.transform.rotation = spawn_rotate
        boom_ele.go.transform.position = spawn_pos
        boom_ele.go.transform.rotation = spawn_rotate
        knife_cut.transform.position = spawn_pos

        self.boom_effect_ele = CommonHelper.GetUIElemBinder(baoza)
        self.boom_effect = baoza

        self:PlayCutSound(baoza)

        local pos = Vector3.New(1,0,0)
        local angle =  Vector3.Angle(pos, dir)
        local yinzi = 1
        if dir.y <= 0 then
            yinzi = -1
        end

        knife_cut.transform.rotation = Quaternion.Euler(0,0,angle * yinzi)

        local f1 = -dir * math.random(400,600) / 1000
        LuaUtil.UpdateRandomSeed()
        local f2 = dir *  math.random(5000,6000) / 10000
        boom_ele.leftRb:AddForce(f1)
        boom_ele.rightRb:AddForce(f2)
        csharp.GameObject.Destroy(boom,5)
        csharp.GameObject.Destroy(baoza,1)
        csharp.GameObject.Destroy(knife_cut,0.4)
    end
    self:DestroySelf()
    self:StopTimer()
end

function M:CutEffect(dir)
    local parent = self.parent:GetParent()
    local spawn_pos = self:GetPos()
    local knife_cut_go = self.parent:GetKnifeCutGo()
    local knife_cut = FunctionUtil.newObject(knife_cut_go,parent)
    knife_cut.transform.position = spawn_pos
    local pos = Vector3.New(1,0,0)
    local angle =  Vector3.Angle(pos, dir)
    local yinzi = 1
    if dir.y <= 0 then
        yinzi = -1
    end
    knife_cut.transform.rotation = Quaternion.Euler(0,0,angle * yinzi)

    csharp.GameObject.Destroy(knife_cut,0.4)
    self:PlayCutSound(knife_cut)
end

--是否准备爆炸
function M:GetIsBoom()
    return self.is_boom 
end

function M:AddScore()
    --执行加分操作
    self.parent:AddScore(self.score,self.type,self.cut_score)
end

function M:DestroySelf(t)
    if self.is_boom == false and self.go then
        self.is_boom = true
        t = t or 0
        csharp.GameObject.Destroy(self.go,t)
        self.go = nil
    end
    if self.boom_effect == nil then
         FixedUpdateBeat:Remove(self.OnUpdate, self)
    end
end

function M:DoScaleAnim()
    local scale = cache_vec3:Set(1.1,1.1,1.1)
    self.go.transform:DOScale(scale,0.4)
end

function M:PlayPomegranateBoom()
    local baoza_go = self.parent:GetFruitBoomEffectBig()
    local parent = self.parent:GetParent()   
    local baoza = FunctionUtil.newObject(baoza_go,parent)
    local spawn_pos = self:GetPos()
    local spawn_rotate = self:GetRotate()

    baoza.transform.position = spawn_pos
    baoza.transform.rotation = spawn_rotate
    self.pomegranate_boom_go = baoza 

    self.timerTable:Append(function()
        self:PlayBoomSound(baoza) --放在Updat里面
    end,0.5,1)
    csharp.GameObject.Destroy(baoza,2.3)
end

function M:StopTimer()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end



return M