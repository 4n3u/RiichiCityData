local YuleiComponent = class()

function YuleiComponent:Init()
end

function YuleiComponent:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.CMD_KILL_YULEIFISH, self.OnEvtKillYuleiFish)
    Event.AddSelfListener(self, InternalEvt.CMD_KILL_YULEILANUCH, self.OnEvtKillYuleiLanuch)
    Event.AddSelfListener(self, InternalEvt.CMD_KILL_YULEIFINISHED, self.OnEvtLaunchYuleiFinished)
end

function YuleiComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function YuleiComponent:Release()
end

-- 播放动画
local playAnimator = function(animobj)
    local leiobj = animobj.transform:Find("yulei")
    local animator = leiobj.transform:GetComponent(typeof(UnityEngine.Animator))
    animator:Play("Idle")
end

-- 鱼雷鱼
function YuleiComponent:KillYuleiFish(pos, seat, corlist)
    local player = players[seat]
    -- 切换炮台屏蔽
    if player.choseTurretbtn then
        player.choseTurretbtn.gameObject:SetActive(false)
    end

    if corlist.yulei then
        coroutine.stop(corlist.yulei)
        corlist.yulei = nil
    end

    local factor = 1
    if seat > 2 then
        factor = -1
    end

    -- 保存ui
    local yuleiui = {}
    corlist.yulei =
        coroutine.start(
        function()
            -- 等待鱼播放死亡动画
            coroutine.wait(1)

            --local parent = UIManager.GetCanvasTs(UILAYER.COMBAT)
            --local yuleifly = newObject(AssetsLoader.LoadPrefab(PrefabPathName.Effect.yulei_eff, "effect_feixingyulei"), parent)
            local yuleifly = EffectManager.CreateBattleEffect(PrefabPathName.Effect.yulei_eff, "effect_feixingyulei")
            yuleifly.transform.position = Vector3(pos.x, pos.y, 0)

            -- 设置路径
            local dtp = yuleifly:GetComponent(typeof(DG.Tweening.DOTweenPath))
            local points = Util.OffsetPath(dtp, pos)
            local tween =
                yuleifly.transform:DOPath(points, dtp.duration, dtp.pathType, dtp.pathMode):SetUpdate(
                DG.Tweening.UpdateType.Fixed,
                true
            )
            tween:SetLookAt(0)
            tween:SetEase(Ease.Linear)

            -- 等待鱼雷播放发射动画
            coroutine.wait(1)
            tween:Kill(true)

            -- 播放获取鱼雷 effect_fasheyulei
            local yuleiobj =
                newObject(
                AssetsLoader.LoadPrefab(PrefabPathName.Effect.yulei_eff, "effect_fasheyulei"),
                this.parent_trans
            )
            yuleiobj.transform.position = player.turretFather.position
            local scale = yuleiobj.transform.localScale
            yuleiobj.transform.localScale = Vector3(scale.x, scale.y * factor, scale.z)
            yuleiui.yuleiobj = yuleiobj
            player.yulei = yuleiobj.gameObject

            local turret = player.turret
            turret:Hide()

            local child = {}
            for i = 1, 3 do
                local cobj = yuleiobj.transform:Find(tostring(i))
                local cobjpos = cobj.transform.localPosition
                cobj.transform.localPosition = Vector3(cobjpos.x, cobjpos.x + 1600, cobjpos.z)
                child[i] = cobj
            end
            yuleiui.child = child

            SoundManager.Play("lianhuanyulei_xuli", SoundType.FishBack, false)
            local flyobj = yuleiobj.transform:Find("Yuleideyu")
            yuleiui.flyobj = flyobj
            flyobj.transform:Find("tag").transform.localScale = Vector3(scale.x, scale.y * factor, scale.z)

            child[1].transform:DOLocalMoveY(42, 0.5):SetEase(Ease.OutQuad)
            child[2].transform:DOLocalMoveY(-10, 0.5):SetEase(Ease.OutQuad):SetDelay(0.2)
            child[3].transform:DOLocalMoveY(-10, 0.5):SetEase(Ease.OutQuad):SetDelay(0.4)
            coroutine.wait(0.5)
            playAnimator(child[1])
            flyobj.gameObject:SetActive(true)
            coroutine.wait(0.2)
            playAnimator(child[2])
            coroutine.wait(0.2)
            playAnimator(child[3])

            if Data.yulei.IsPlaying() then
                -- 等待自己输入
                local guide =
                    EffectManager.ShowEffect(PrefabPathName.Effect.yulei_eff, "effect_yindao", EffectType.Effect2D_down)

                guide.transform.localPosition = Vector3.zero
                guide.transform:Find("effect_yindao/Text"):GetComponent("Text").text =
                    "点击屏幕，选择轰炸位置\n还剩<color=#00ff43>3</color>次选择"
                guide.transform:Find("guide").gameObject:SetActive(true)
                yuleiui.guide = guide.gameObject
            end
            Data.yulei.SetGameObject(yuleiui)

            Data.yulei.SetReady(true)
            -- 倒计时10, 在第5秒提示玩家
            coroutine.wait(5)
            local limit =
                EffectManager.ShowEffect(
                PrefabPathName.Effect.guiduizhan_eff,
                "effect_gui_limit",
                EffectType.Effect2D_down
            )
            limit.transform:SetParent(yuleiobj.transform)
            limit.transform.position = child[1].transform.position + Vector3(0, 0.15 * factor, 0)
            yuleiui.limit = limit.gameObject

            -- 倒计时结束发射
            coroutine.wait(5)
            Data.yulei.SetReady(false)

            this.LaunchYulei(corlist)
        end
    )

    player.cor.yulei = corlist.yulei
end

-- 发射鱼雷
function YuleiComponent:LaunchYulei(corlist)
    SoundManager.Stop("lianhuanyulei_xuli", true)

    if corlist.yulei then
        coroutine.stop(corlist.yulei)
        corlist.yulei = nil
    end

    if corlist.yulei_guard then
        coroutine.stop(corlist.yulei_guard)
        corlist.yulei_guard = nil
    end

    if not Data.yulei.KillStatus() then
        return
    end

    corlist.yulei_guard =
        coroutine.start(
        function()
            -- 确保炮台显示正常
            coroutine.wait(5)
            Event.Brocast(InternalEvt.CMD_KILL_YULEIFINISHED)
        end
    )

    local data = Data.yulei.GetData()
    local uiobj = data.uiobj

    if not IsNil(uiobj.guide) then
        uiobj.guide.transform:Find("effect_yindao").gameObject:SetActive(false)
    end

    if not IsNil(uiobj.limit) then
        destroy(uiobj.limit)
    end

    if not IsNil(uiobj.flyobj) then
        local animator = uiobj.flyobj.transform:GetComponent(typeof(UnityEngine.Animator))
        animator:Play("Over")
        uiobj.flyobj.transform:Find("tag").gameObject:SetActive(false)
    end

    local child = uiobj.child
    local child1 = child[1]
    local child2 = child[2]
    local child3 = child[3]
    corlist.yulei_launch =
        coroutine.start(
        function()
            SoundManager.Play("lianhuanyulei_fashe", SoundType.FishBack, false)
            for i = 1, 3 do
                child[i].transform:Find("effect").gameObject:SetActive(true)
            end

            child1.transform:DOLocalMoveY(1722, 0.5):SetEase(Ease.OutQuad)
            child2.transform:DOLocalMoveY(1670, 0.5):SetEase(Ease.OutQuad):SetDelay(0.2)
            child3.transform:DOLocalMoveY(1670, 0.5):SetEase(Ease.OutQuad):SetDelay(0.4)

            -- 发射鱼雷
            coroutine.wait(1)
            local lchpos = {
                this.parent_trans:Find("yuleipos/1").transform.position,
                this.parent_trans:Find("yuleipos/2").transform.position,
                this.parent_trans:Find("yuleipos/3").transform.position
            }

            local expos = Data.yulei.GetPositions()
            expos[1] = expos[1] or Vector3.zero
            expos[2] = expos[2] or Vector3.zero
            expos[3] = expos[3] or Vector3.zero

            -- local scale = uiobj.yuleiobj.transform.localScale
            if not IsNil(uiobj.yuleiobj) then
                uiobj.yuleiobj.transform.localScale = Vector3.one
            end

            local direct1 = Vector3.Normalize(expos[1] - lchpos[1])
            child1.transform.position = lchpos[1]
            child1.transform.localRotation = Quaternion.FromToRotation(Vector3.up, direct1)

            local direct2 = Vector3.Normalize(expos[2] - lchpos[2])
            child2.transform.position = lchpos[2]
            child2.transform.localRotation = Quaternion.FromToRotation(Vector3.up, direct2)

            local direct3 = Vector3.Normalize(expos[3] - lchpos[3])
            child3.transform.position = lchpos[3]
            child3.transform.localRotation = Quaternion.FromToRotation(Vector3.up, direct3)

            local hasGuide = uiobj.guide
            local node

            SoundManager.Play("lianhuanyulei_baozha", SoundType.FishBack, false)
            -- 爆炸特效
            child1.transform:DOMove(expos[1] - direct1 * 0.25, 0.3):SetEase(Ease.Linear)
            coroutine.wait(0.31)
            child1.transform.gameObject:SetActive(false)
            this.PlayYuleiExplode(expos[1])
            if hasGuide then
                node = uiobj.guide.transform:Find("1")
                if not IsNil(node) then
                    node.gameObject:SetActive(false)
                end
            end
            coroutine.wait(0.2)

            child2.transform:DOMove(expos[2] - direct2 * 0.25, 0.3):SetEase(Ease.Linear)
            coroutine.wait(0.31)
            child2.transform.gameObject:SetActive(false)
            this.PlayYuleiExplode(expos[2])
            if hasGuide then
                node = uiobj.guide.transform:Find("2")
                if not IsNil(node) then
                    node.gameObject:SetActive(false)
                end
            end
            coroutine.wait(0.2)

            child3.transform:DOMove(expos[3] - direct3 * 0.25, 0.3):SetEase(Ease.Linear)
            coroutine.wait(0.31)
            destroy(uiobj.yuleiobj)
            this.PlayYuleiExplode(expos[3])
            if hasGuide then
                destroy(uiobj.guide)
            end
            -- 等待效果播放
            coroutine.wait(0.3)

            if Data.yulei.IsPlaying() then
                -- 通知服务器鱼雷爆炸
                Event.Brocast(InternalEvt.CMD_KILL_YULEIEXPLOAD)
            end
        end
    )
end

-- 鱼雷结束
function YuleiComponent:LaunchYuleiFinished()
    local isplaying = false
    local auto = false
    if Data.yulei.KillStatus() then
        local data = Data.yulei.GetData()
        local player = players[data.seat]

        -- 恢复切换炮台
        local myseat = ViewDataMode.GetMySeatID()
        if data.seat == myseat and player.choseTurretbtn then
            player.choseTurretbtn.gameObject:SetActive(true)
        end

        local turret = player.turret
        if turret then
            turret:Show()
        end

        isplaying = Data.yulei.IsPlaying()
        auto = Data.yulei.GetAutoStatus()

        -- 恢复自动发射
        if isplaying then
            isAutomatic = auto
        end
    --else
    --	log("yulei finished")
    end
    Data.yulei.Clear()

    return isplaying, auto
end

-- 播放鱼雷爆炸效果
function YuleiComponent:PlayYuleiExplode(pos)
    local explode =
        EffectManager.ShowEffect(
        PrefabPathName.Effect.yulei_eff,
        "effect_yuleibaozhalanseban",
        EffectType.Effect2D_down
    )
    explode.transform.position = pos

    SoundManager.Play("gdz_03boom", SoundType.Fish, false)
    Event.Brocast(InternalEvt.CMD_SHAKE_CAMERA, 2, 1)
end

-- 更新鱼雷爆炸范围
function YuleiComponent:UpdateYuleiExplodeRange(pos)
    local model = Data.yulei
    local data = model.GetData()
    local guideobj = data.uiobj.guide

    local position = model.GetPositions()
    local cnt = #position
    if cnt < 3 then
        local content = string.format("点击屏幕，选择轰炸位置\n还剩<color=#00ff43>%d</color>次选择", (3 - cnt))
        guideobj.transform:Find("effect_yindao/Text"):GetComponent("Text").text = content
    else
        guideobj.transform:Find("effect_yindao").gameObject:SetActive(false)
    end

    guideobj.transform:Find("guide").gameObject:SetActive(false)
    local child = guideobj.transform:Find("node")
    local obj = newObject(child.gameObject, guideobj.transform)
    obj.name = tostring(cnt)
    obj.transform.position = pos
end



function YuleiComponent:OnEvtKillYuleiFish(pos, seat)
    if not Data.yulei.KillStatus() then
        return
    end

    -- 自己处于连环鱼雷状态
    if Data.yulei.IsPlaying() then
        -- 自动+锁定
        local status = ViewDataMode.IsAuto()
        local lock = SkillModel.IsSkillPlaying(SkillModel.skillEnum.lock)

        if lock == true then
            status = SkillModel.autoShot
        end

        Data.yulei.SetAutoStatus(status)
        ViewDataMode.SetAutShot(false)
    end

    self:KillYuleiFish(pos, seat, self.uiCorounts)
end

function YuleiComponent:OnEvtKillYuleiLanuch()
    self:LaunchYulei(self.uiCorounts)
end

function YuleiComponent:OnEvtLaunchYuleiFinished()
    local isplaying = Data.yulei.IsPlaying()
    local auto = Data.yulei.GetAutoStatus()
    self:LaunchYuleiFinished()

    -- 恢复自动发射
    if isplaying then
        ViewDataMode.SetAutShot(auto)
    end
end

return YuleiComponent