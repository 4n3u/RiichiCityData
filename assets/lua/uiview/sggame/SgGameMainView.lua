--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local EntryNumber = require "Misc/EntryNumber"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SgGameMainViewBinder
---@field pauseBtn UnityEngine.GameObject
---@field crawlBtn UnityEngine.GameObject
---@field gachaRoot1 UnityEngine.RectTransform
---@field gachaRoot2 UnityEngine.RectTransform
---@field grappleRect UnityEngine.RectTransform
---@field grappleRight UnityEngine.RectTransform
---@field grappleLeft UnityEngine.RectTransform
---@field scoreText UnityEngine.UI.Text
---@field addScoreText UnityEngine.UI.Text
---@field timeText UnityEngine.UI.Text
---@field addTimeText UnityEngine.UI.Text
---@field progressValue UnityEngine.UI.Image
---@field crawText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type SgGameMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local cache_vec3 = Vector3.New(0, 0, 0)
local OrignGameMaxTime = 90
local GrapplePosYMax = 100
local GrapplePosYMin = -230
local GrapplePosXMax = 460
local GrapplePosXMin = -460
local GachaPosOffsetY = 64

--扭蛋配置
local GachaTypeInfoMap = {
    [1] = {gachaId = 1,refershRate = 11,weight = 30,scoreReward = 1000,timeReward = 0,feverReward = 0,icon = "center_upa_gray"},
    [2] = {gachaId = 2,refershRate = 40,weight = 20,scoreReward = 2000,timeReward = 1,feverReward = 10,icon = "center_upa_blue"},
    [3] = {gachaId = 3,refershRate = 20,weight = 30,scoreReward = 5000,timeReward = 2,feverReward = 20,icon = "center_upa_pink"},
    [4] = {gachaId = 4,refershRate = 10,weight = 40,scoreReward = 10000,timeReward = 4,feverReward = 30,icon = "center_upa_yellow"},
    [5] = {gachaId = 5,refershRate = 1,weight = 20,scoreReward = 20000,timeReward = 5,feverReward = 20,icon = "center_icon_pillow"},
    [6] = {gachaId = 6,refershRate = 9,weight = 30,scoreReward = 10000,timeReward = 1,feverReward = 0,icon = "center_icon_figures"},
    [7] = {gachaId = 7,refershRate = 9,weight = 15,scoreReward = 1000,timeReward = 7,feverReward = 0,icon = "center_icon_sugar"},
}

--扭蛋buff的刷新概率
local GachaRefershRateMap = {
    [1] = {[1] = 11,[2] = 40,[3] = 20,[4] = 10,[5] = 1,[6] = 9,[7] = 9,}, --基础概率
    [2] = {[1] = 19,[2] = 50,[3] = 15,[4] = 5,[5] = 1,[6] = 5,[7] = 5,}, --黑心娃娃机概率
    [3] = {[1] = 0,[2] = 56,[3] = 21,[4] = 8,[5] = 1,[6] = 7,[7] = 7,}  --黑心娃娃 + 无空扭蛋机概率
}

local AddMoveSpeedMap = {
    [1] = {startScore = 0,endScore = 300000 ,addScore = 30000,addSpeed = 30},
    [2] = {startScore = 300000,endScore = 600000 ,addScore = 30000,addSpeed = 50},
    [3] = {startScore = 600000,endScore = 999999999 ,addScore = 30000,addSpeed = 80},
}

local GachaRefershPosMap = {
    [4] = {
        [1] = {[1] = {{x = -439,y = -217,rotateZ = -37},{x = -132,y = -230,rotateZ = 50},{x = 403,y = -200,rotateZ = 42}},[2] = {{x = 167,y = -260, rotateZ = -70}}},
        [2] = {[1] = {{x = -435,y = -220,rotateZ = -40},{x = -135,y = -228,rotateZ = 44},{x = 405,y = -202,rotateZ = 22}},[2] = {{x = 177,y = -251, rotateZ = -40}}},
        [3] = {[1] = {{x = -49,y = -258,rotateZ = 18},{x = 437,y = -189,rotateZ = 110}},[2] = {{x = -404,y = -248,rotateZ = -1},{x = 164,y = -278, rotateZ = 21}}},
        [4] = {[1] = {{x = -309,y = -187,rotateZ = 25},{x = -105,y = -240,rotateZ = -2},{x = 437,y = -189,rotateZ = 5}},[2] = {{x = 226,y = -251, rotateZ = -31}}},
        [5] = {[1] = {{x = -296,y = -162,rotateZ = -65},{x = 24,y = -238,rotateZ = 71},{x = 424,y = -194,rotateZ = -22}},[2] = {{x = 221,y = -258, rotateZ = 15}}},
        [6] = {[1] = {{x = -423,y = -222,rotateZ = 23},{x = -149,y = -248,rotateZ = -37},{x = 80,y = -223,rotateZ = -30}},[2] = {{x = 374,y = -235,rotateZ = 0}}},
        [7] = {[1] = {{x = 246,y = -204,rotateZ = -37},{x = -120,y = -205,rotateZ = 12}},[2] = {{x = 417,y = -187,rotateZ = 23},{x = 68,y = -244,rotateZ = 130}}},
        [8] = {[1] = {{x = 280,y = -219,rotateZ = 31},{x = -68,y = -208,rotateZ = 13},{x = -338,y = -146,rotateZ = 22}},[2] = {{x = 101,y = -210,rotateZ = -12}}},
    },
    [5] = {
        [1] = {[1] = {{x = -431,y = -215,rotateZ = 11},{x = -196,y = -197,rotateZ = -31},{x = 419,y = -181,rotateZ = 55}},[2] = {{x = 227,y = -262,rotateZ = 0},{x = 0,y = -250,rotateZ = 0}}},
        [2] = {[1] = {{x = -253,y = -174,rotateZ = 23},{x = -92,y = -241,rotateZ = 50},{x = 375,y = -220,rotateZ = -42}},[2] = {{x = 134,y = -251,rotateZ = -77},{x = -424,y = -244,rotateZ = 7}}},
        [3] = {[1] = {{x = -173,y = -231,rotateZ = 31},{x = 16,y = -236,rotateZ = 110},{x = 419,y = -184,rotateZ = 61},{x = -440,y = -205,rotateZ = 3}},[2] = {{x = 222,y = -241,rotateZ = -70}}},
        [4] = {[1] = {{x = -15,y = -213,rotateZ = -63},{x = -402,y = -234,rotateZ = 31}},[2] = {{x = -208,y = -246,rotateZ = 23},{x = 186,y = -210,rotateZ = -95},{x = 398,y = -231,rotateZ = 61}}},
        [5] = {[1] = {{x = 31,y = -257,rotateZ = -22},{x = -368,y = -146,rotateZ = -5}},[2] = {{x = -201,y = -249,rotateZ = 80},{x = 227,y = -287,rotateZ = -31},{x = 429,y = -186,rotateZ = -5}}},
        [6] = {[1] = {{x = 10,y = -265,rotateZ = 21},{x = -183,y = -212,rotateZ = -11},{x = 223,y = -246,rotateZ = 177},{x = 434,y = -214,rotateZ = 31}},[2] = {{x = -377,y = -261,rotateZ = 14}}},
        [7] = {[1] = {{x = -116,y = -216,rotateZ = -41},{x = 251,y = -219,rotateZ = 37},{x = -338,y = -146,rotateZ = 121}},[2] = {{x = 69,y = -210,rotateZ = -12},{x = 428,y = -182,rotateZ = -31}}},
        [8] = {[1] = {{x = -175,y = -230,rotateZ = 11},{x = 13,y = -234,rotateZ = -41},{x = 414,y = -181,rotateZ = 20},{x = -437,y = -204,rotateZ = -13}},[2] = {{x = 222,y = -241,rotateZ = 0}}},
    },
    [6] = {
        [1] = {[1] = {{x = 74,y = -247,rotateZ = -22},{x = -267,y = -151,rotateZ = -15},{x = 269,y = -249,rotateZ = 12},{x = 453,y = -200,rotateZ = 31}},[2] = {{x = -111,y = -193,rotateZ = 31},{x = -437,y = -233,rotateZ = 0}}},
        [2] = {[1] = {{x = -67,y = -251,rotateZ = -11},{x = 290,y = -189,rotateZ = -44}},[2] = {{x = 123,y = -207,rotateZ = 0},{x = 445,y = -172,rotateZ = 11},{x = -255,y = -224,rotateZ = -5},{x = -448,y = -249,rotateZ = -15}}},
        [3] = {[1] = {{x = 262,y = -180,rotateZ = 33},{x = -91,y = -201,rotateZ = 74}},[2] = {{x = 430,y = -183,rotateZ = 39},{x = -246,y = -232,rotateZ = -77},{x = 82,y = -210,rotateZ = -144},{x = -440,y = -223,rotateZ = 141}}},
        [4] = {[1] = {{x = 269,y = -181,rotateZ = -23},{x = -78,y = -169,rotateZ = 145}},[2] = {{x = 430,y = -183,rotateZ = -10},{x = 86,y = -200,rotateZ = 34},{x = -237,y = -251,rotateZ = 4},{x = -426,y = -215,rotateZ = 7}}},
        [5] = {[1] = {{x = 72,y = -250,rotateZ = 31},{x = -113,y = -190,rotateZ = -12},{x = 435,y = -203,rotateZ = -51}},[2] = {{x = 270,y = -210,rotateZ = 22},{x = -255,y = -275,rotateZ = -5},{x = -440,y = -235,rotateZ = 144}}},
        [6] = {[1] = {{x = -70,y = -253,rotateZ = -1},{x = 293,y = -189,rotateZ = 12}},[2] = {{x = 124,y = -210,rotateZ = 15},{x = 450,y = -175,rotateZ = -51},{x = -265,y = -220,rotateZ = -12},{x = -444,y = -250,rotateZ = 31}}},
        [7] = {[1] = {{x = -88,y = -203,rotateZ = 14},{x = 260,y = -188,rotateZ = 123}},[2] = {{x = 428,y = -180,rotateZ = 0},{x = -245,y = -230,rotateZ = 15},{x = 85,y = -213,rotateZ = 11},{x = -444,y = -225,rotateZ = -20}}},
        [8] = {[1] = {{x = 430,y = -195,rotateZ = 70},{x = -80,y = -170,rotateZ = -51}},[2] = {{x = 270,y = -215,rotateZ = 43},{x = 83,y = -200,rotateZ = 5},{x = -234,y = -253,rotateZ = -31},{x = -427,y = -214,rotateZ = 27}}},
    },
}
--[[
local GachaRefershPosMap = {
    [1] = {x = 454,y = -205,z = 0},
    [2] = {x = 420,y = -227,z = 0},
    [3] = {x = 350,y = -203,z = 0},
    [4] = {x = 300,y = -223,z = 0},
    [5] = {x = 238,y = -217,z = 0},
    [6] = {x = 154,y = -195,z = 0},
    [7] = {x = 84,y = -189,z = 0},
    [8] = {x = 42,y = -202,z = 0},
    [9] = {x = -44,y = -182,z = 0},
    [10] = {x = -155,y = -143,z = 0},
    [11] = {x = -202,y = -143,z = 0},
    [12] = {x = -263,y = -157,z = 0},
    [13] = {x = -332,y = -178,z = 0},

    [14] = {x = -455,y = -249,z = 0},
    [15] = {x = -435,y = -243,z = 0},
    [16] = {x = -399,y = -285,z = 0},
    [16] = {x = -333,y = -277,z = 0},
    [17] = {x = -300,y = -277,z = 0},
    [18] = {x = -270,y = -275,z = 0},
    [19] = {x = -250,y = -275,z = 0},
    [20] = {x = -163,y = -272,z = 0},
    [21] = {x = -73,y = -265,z = 0},
    [22] = {x = 0,y = -265,z = 0},
    [23] = {x = 124,y = -249,z = 0},
    [24] = {x = 180,y = -275,z = 0},
    [25] = {x = 257,y = -281,z = 0},
    [26] = {x = 330,y = -274,z = 0},
}]]

local GrappleState = {}
GrappleState.Move = 1
GrappleState.Down = 2
GrappleState.Up = 3

function M:OnInit(viewGo)
    self.timerTable = TimerTable.new()
    self.feverTimerTable = TimerTable.new()
    self.bubbleTimer = TimerTable.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type SgProwlerModel
    self.SgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)



    --buff开关
    self.isFeverEndCD = false --贤者时间效果 是否开启fever结束后cd内不积攒fever值效果
    self.isActiveRadomMoveSpeed = false --是否开启随机速度
    self.isRareDeduce = false --黑心娃娃机效果：是否减少扭蛋稀有度
    self.isGrappleAimLine = false  --是否开启辅助线
    self.isGachaNotNull = false --是否开启不随机到空扭蛋

    --初始数值参数
    self.GrappleMoveSpeed = 180 --初始左右移动速度
    self.GrappleMoveExtraSpeed = 0 --额外左右移动速度
    self.GrappleMoveRadomSpeed = 0 --随机额外左右移动速度
    self.GrappleDownSpeed = 300 --初始下降速度
    self.GrappleExraDownSpeed = 0 --额外下降速度
    self.GrappleUpSpeed = 180 --初始上升速度
    self.GrappleExraUpSpeed = 0 --额外上升速度
    self.GachaFeverValueLimt = 100 --扭蛋fever值上限
    self.GachaFeverMaxTime = 10 --扭蛋fever满值后持续时间
    self.GachaFeverReward = 0  --抓取一个扭蛋额外获得的fever值
    self.GachaTimeReward = 0    --抓取一个扭蛋额外获得的额外时间奖励
    self.GrappleGachaExraWeight = 0    --扭蛋的额外重量
    self.GachaScoreFeverAddRate = 1    --Fever下分数增加系数
    self.GachaScoreBuffAddRate = 1    --buff下分数增加系数

    --游戏运行参数
    self.maxGameTime = EntryNumber.new() --游戏最大时间 可变化
    self.maxGameTime:SetValue(OrignGameMaxTime)
    self.curGameTime = 0    --当前游戏进行时间
    self.isFevering = false --是否fever满值爆发
    self.refershTimerCD = 0 --时间流逝间隔，每秒刷新一次
    self.isStop = false     --游戏暂停
    self.isPlaying = false  --游戏是否进行中

    self.curScoreNum = EntryNumber.new()    --当前分数
    self.curFeverValue = 0  --当前fever值
    self.oldFeverValue = 0  --上一次的fever值
    self.feverTimes = 0     --fever次数
    --BUFF
    self.curBuffList = {} --当前buff列表

    --机械爪
    self.grapplePosX = 0 --机械爪初始位置X
    self.grapplePosY = 0 --机械爪初始位置Y
    self.grappleState = GrappleState.Move --机械爪默认在移动
    self.isRightMove = true  --机械爪默认从左到右
    self.isCrawling = false  --机械爪是否正在播放抓取动画
    self.gachaDropDownTime = 0.5 --扭蛋掉下来所需要的时间
    self.curDrawGachaIndex = nil --当前抓取的扭蛋id

    self.gachaBinderList = {}
    for i,v in pairs(self.uiElemsBinder.gachaList) do
        local bidner = CommonHelper.GetUIElemBinder(v)
        table.insert(self.gachaBinderList,bidner)
    end

    UpdateBeat:Add(self.OnUpdate, self)
end

function M:OnShow()
    self:GameReady(true)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.pauseBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.crawlBtn, self.OnDownCrawlBtnClick)

    Event.AddSelfListener(self, NetEvt.sgGameResult, self.OnGameEnd)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnUpdate()
    if (self.isPlaying and self.curGameTime >= self.maxGameTime:GetValue() + 0.5) or self.curScoreNum:GetValue() >= 999999999 or self.curGameTime >= 259200 then
        self:RefershGameData()
        self:GameOver()
        return
    end

    if self:IsGamePause() or not self.isPlaying then
        return
    end

    --时间流逝
    self.curGameTime = self.curGameTime + Time.deltaTime
    self.refershTimerCD = self.refershTimerCD + Time.deltaTime
    if self.refershTimerCD >= 1 then
        self:RefershGameData()
        self.refershTimerCD = 0
        --self:RefershGmText()
    end
    self:RefershFeverOff()
    --移动爪子
    self:GrappleMove()

    if csharp.Input.GetKeyDown(csharp.KeyCode.Space) or csharp.Input.GetKeyDown(csharp.KeyCode.DownArrow) then
        self:OnDownCrawlBtnClick()
    end
end

--移动爪子
function M:GrappleMove()
    if self.isCrawling then --正在抓取动画，则不移动
        return
    end
    local grapplAanchoredPosition = self.uiElemsBinder.grappleRect.anchoredPosition
    if self.grappleState == GrappleState.Move then
        local moveSpeed = self:GetGrappleSpeed(GrappleState.Move)
        if grapplAanchoredPosition.x + moveSpeed * Time.deltaTime > GrapplePosXMax then
            self.isRightMove = false
        elseif grapplAanchoredPosition.x + moveSpeed * Time.deltaTime < GrapplePosXMin then
            self.isRightMove = true
        end
        self.uiElemsBinder.grappleRect.anchoredPosition = cache_vec3:Set(grapplAanchoredPosition.x + moveSpeed * Time.deltaTime,grapplAanchoredPosition.y,0)
    elseif self.grappleState == GrappleState.Down then
        local downSpeed = self:GetGrappleSpeed(GrappleState.Down)
        if grapplAanchoredPosition.y - downSpeed * Time.deltaTime <= GrapplePosYMin then
            self:ChangeGrappleState(GrappleState.Up)
        else
            self.uiElemsBinder.grappleRect.anchoredPosition = cache_vec3:Set(grapplAanchoredPosition.x,grapplAanchoredPosition.y - downSpeed * Time.deltaTime,0)
            self:CheckCrawlGacha()
        end
    elseif self.grappleState == GrappleState.Up then
        local upSpeed = self:GetGrappleSpeed(GrappleState.Up)
        if grapplAanchoredPosition.y + upSpeed * Time.deltaTime >= GrapplePosYMax then
            --若是有奖励，那么加分数
            if self.curDrawGachaIndex then
                self:AddGachaReward()
            end
            self:ChangeGrappleState(GrappleState.Move)
        end
        self.uiElemsBinder.grappleRect.anchoredPosition = cache_vec3:Set(grapplAanchoredPosition.x,grapplAanchoredPosition.y + upSpeed * Time.deltaTime,0)
    end
end

--检测是否抓取到扭蛋
function M:CheckCrawlGacha()
    if not self.curDrawGachaIndex and not self.twistGachaIndex then
        return
    end

    local drawGachaIndex = self.curDrawGachaIndex or self.twistGachaIndex
    local drawGachaBinder = self.gachaBinderList[drawGachaIndex]
    if drawGachaBinder == nil then
        return
    end
    local grapplAanchoredPosition = self.uiElemsBinder.grappleRect.anchoredPosition
    local gachaAanchoredPosition = drawGachaBinder.gachaIconTrans.anchoredPosition

    if grapplAanchoredPosition.y < (gachaAanchoredPosition.y + GachaPosOffsetY) then
        --twistGachaIndex
        if self.curDrawGachaIndex then
            --抓到爪心
            drawGachaBinder.gachaIconTrans.gameObject.transform.parent = self.uiElemsBinder.crawGachaRoot.transform
            drawGachaBinder.gachaIconTrans.anchoredPosition = cache_vec3:Set(0, 0,0)
            self:ChangeGrappleState(GrappleState.Up)
        elseif self.twistGachaIndex then
            --扭蛋扭一扭
            local gachaLocalRotation = drawGachaBinder.gachaIconTrans.transform.localEulerAngles
            local realRotationZ = TableUtil.DeepCopy(gachaLocalRotation.z)
            local seq = csharp.DOTween.Sequence()
            seq:SetAutoKill(true)
            local act1 = drawGachaBinder.gachaIconTrans.gameObject.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, realRotationZ + 30), 0.3)
            local act2 = drawGachaBinder.gachaIconTrans.gameObject.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, realRotationZ - 30), 0.3)
            local act3 = drawGachaBinder.gachaIconTrans.gameObject.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, realRotationZ), 0.15)
            seq:Append(act1)
            seq:Append(act2)
            seq:Append(act3)
            self.twistGachaIndex = nil
        end
    end
end

function M:RefershExtraSpeed()
    local finalAddSpeed = 0
    for i=1,#AddMoveSpeedMap do
        local data = AddMoveSpeedMap[i]
        local curScoreNum = self.curScoreNum:GetValue()
        if curScoreNum > data.startScore and curScoreNum <= data.endScore then
            local addNum = (curScoreNum - data.startScore) // data.addScore
            local curLvAddSpeed = data.addSpeed * addNum
            finalAddSpeed = finalAddSpeed + curLvAddSpeed
        elseif curScoreNum > data.endScore then
            local addNum = (data.endScore  - data.startScore) // data.addScore
            local curLvAddSpeed = data.addSpeed * addNum
            finalAddSpeed = finalAddSpeed + curLvAddSpeed
        end
    end
    self.GrappleMoveExtraSpeed = finalAddSpeed
end

function M:RefershGameData()
    --刷新时间
    local remainTime = math.ceil(self.maxGameTime:GetValue() - self.curGameTime)
    local colorStr = remainTime > 10 and "ffffff" or "FF0909"

    local gameTimeCount = self.SgProwlerModel:GetGameTimeCount(remainTime,true)
    self.uiElemsBinder.timeText.text = string.format("<<color=#%s>%s</color>>",colorStr,gameTimeCount)

    --刷新分数
    self.uiElemsBinder.scoreText.text = self:FormatNumberThousands(self.curScoreNum:GetValue())
end

function M:FormatNumberThousands(num)
    local formatted = tostring(tonumber(num) or 0)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        print(formatted,k)
        if k == 0 then
            break
        end
    end
    return formatted
end


--刷新fever值
function M:RefershFever()
    local curFeverSliderValue = self.curFeverValue / self.GachaFeverValueLimt
    local orignFeverSliderValue = self.uiElemsBinder.progressValue.fillAmount
    self.uiElemsBinder.progressValue.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameMain", self.isFevering and "center_grapple_laser" or "center_progress_progress_bar")
    if self.curFeverValue ~= self.oldFeverValue then
        if not self.feverTimer then
            --触发fever值变化
            self.feverPercValue = 0.01
            self.feverTimer = self.timerTable:Append(function()
                self.feverPercValue = self.feverPercValue + 0.03
                self.uiElemsBinder.progressValue.fillAmount = orignFeverSliderValue + (curFeverSliderValue - orignFeverSliderValue) * self.feverPercValue
                if self.feverPercValue >= 1 then
                    if self.feverTimer then
                        self.feverTimer:Stop()
                        self.feverTimer = nil
                    end
                    if self.uiElemsBinder.progressValue.fillAmount >= 1 and not self.isFevering then
                        self:StartFever()
                        self.feverPercValue = 0.01
                    end
                end
            end,0.01,-1)
        end
    end
end

function M:RefershFeverOff()
    if self.isFevering and self.feverTimeIng then
        if self.feverTimeIng <= 0 then
            self:StopFever()
        end
        self.feverTimeIng = self.feverTimeIng - Time.deltaTime
    end
end

function M:StartFever()
    SoundManager.PlayWithPath("actsg", "se_graze_fever", SoundType.UI)
    self.isFevering = true
    self.GrappleGachaExraWeight = self.GrappleGachaExraWeight - 30
    self.GrappleExraUpSpeed = self.GrappleExraUpSpeed + 100
    self.GrappleExraDownSpeed = self.GrappleExraDownSpeed + 100
    self.GachaTimeReward = self.GachaTimeReward + 5
    self.GachaScoreFeverAddRate = 1.5
    self.uiElemsBinder.progressValue.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameMain", "center_grapple_laser")

    self.feverTimeIng = TableUtil.DeepCopy(self.GachaFeverMaxTime)
    --[[self.feverTimerTable:Append(function()
        self:StopFever()
    end,self.GachaFeverMaxTime,1)]]
    self.feverTimes = self.feverTimes + 1
    self.uiElemsBinder.feverFX:SetActive(true)
end

function M:StopFever()
    self.isFevering = false
    self.curFeverValue = 0
    self.GrappleGachaExraWeight = self.GrappleGachaExraWeight + 30
    self.GrappleExraUpSpeed = self.GrappleExraUpSpeed - 100
    self.GrappleExraDownSpeed = self.GrappleExraDownSpeed - 100
    self.GachaTimeReward = self.GachaTimeReward - 5
    self.GachaScoreFeverAddRate = 1
    self.uiElemsBinder.progressValue.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameMain", "center_progress_progress_bar")
    for i,buffId in pairs(self.curBuffList) do
        if buffId == EnumDefine.SgGameBuffType.Type302 then
            self.isFeverEndCD = true
            self.timerTable:Append(function()
                self.isFeverEndCD = false
            end,5,1)
            break
        end
    end
    self:RefershFever()
    self.uiElemsBinder.feverFX:SetActive(false)
end

function M:InitGameParam()
    --buff开关
    self.isFeverEndCD = false --贤者时间效果 是否开启fever结束后cd内不积攒fever值效果
    self.isActiveRadomMoveSpeed = false --是否开启随机速度
    self.isRareDeduce = false --黑心娃娃机效果：是否减少扭蛋稀有度
    self.isGrappleAimLine = false  --是否开启辅助线
    self.isGachaNotNull = false --是否开启不随机到空扭蛋

    --初始数值参数
    self.GrappleMoveSpeed = 600 --初始左右移动速度
    self.GrappleMoveExtraSpeed = 0 --额外左右移动速度
    self.GrappleMoveRadomSpeed = 0 --随机额外左右移动速度
    self.GrappleDownSpeed = 300 --初始下降速度
    self.GrappleExraDownSpeed = 0 --额外下降速度
    self.GrappleUpSpeed = 180 --初始上升速度
    self.GrappleExraUpSpeed = 0 --额外上升速度
    self.GachaFeverValueLimt = 100 --扭蛋fever值上限
    self.GachaFeverMaxTime = 10 --扭蛋fever满值后持续时间
    self.GachaFeverReward = 0  --抓取一个扭蛋额外获得的fever值
    self.GachaTimeReward = 0    --抓取一个扭蛋额外获得的额外时间奖励
    self.GrappleGachaExraWeight = 0    --扭蛋的额外重量
    self.GachaScoreFeverAddRate = 1    --Fever下分数增加系数
    self.GachaScoreBuffAddRate = 1    --buff下分数增加系数

    --游戏运行参数
    self.maxGameTime:SetValue(OrignGameMaxTime) --游戏最大时间 可变化
    self.curGameTime = 0    --当前游戏进行时间
    self.isFevering = false --是否fever满值爆发
    self.refershTimerCD = 0 --时间流逝间隔，每秒刷新一次

    self.curScoreNum:SetValue(0)    --当前分数
    self.curFeverValue = 0  --当前fever值
    self.oldFeverValue = 0  --上一次的fever值
    self.feverTimes = 0     --fever次数

    self.curBuffList = {} --当前buff列表

    --机械爪
    self.grapplePosX = 0 --机械爪初始位置X
    self.grapplePosY = 0 --机械爪初始位置Y
    self.grappleState = GrappleState.Move --机械爪默认在移动
    self.isRightMove = true  --机械爪默认从左到右
    self.isCrawling = false  --机械爪是否正在播放抓取动画
    self.gachaDropDownTime = 0.5 --扭蛋掉下来所需要的时间
    self.curDrawGachaIndex = nil --当前抓取的扭蛋id

    self.uiElemsBinder.grappleRect.anchoredPosition = cache_vec3:Set(GrapplePosXMin,GrapplePosYMax,0)
    self.uiElemsBinder.progressValue.fillAmount = 0

    self.uiElemsBinder.feverFX:SetActive(false)
end

--掉落扭蛋
function M:DropGachas()
    --先随机扭蛋数量,随机规则1 必定会有至少两个乌帕，扭蛋数量是4~6个，先随机A区（下面 id：6~16）一个再随机一个B区（上面id：1~8）
    local gachaTypeInfoMap = TableUtil.DeepCopy(GachaTypeInfoMap)
    local cachaIdList = {}
    for i=1,2 do
        local cachaInfo = self:RandomByRate({gachaTypeInfoMap[2],gachaTypeInfoMap[3],gachaTypeInfoMap[4]})
        table.insert(cachaIdList,cachaInfo)
        math.randomseed(tostring(os.time()):reverse():sub(1, 7))
    end
    local cachaNum = math.random(2, 4)
    local normalRadomList = gachaTypeInfoMap
    if self.isGachaNotNull then
        local list = {}
        for i=2,7 do
            table.insert(list,gachaTypeInfoMap[i])
        end
        normalRadomList = list
    end
    for i=1,cachaNum do
        local cachaInfo = self:RandomByRate(normalRadomList)
        table.insert(cachaIdList,cachaInfo)
    end
    self.cachaInfoList = cachaIdList

    --随机完扭蛋了，随机位置，随机位置的时候注意筛选掉过近的位置
    local cachaCount = #self.cachaInfoList
    local posList = self:RandomCachaPos(cachaCount)
   --[[ for i,data in pairs(self.cachaInfoList) do
        data.pos = posList[i]
    end]]
    self.curGachaPosList = posList

    self.isStop = true
    --初始化扭蛋信息和位置
    for i,binder in pairs(self.gachaBinderList) do
        binder.gachaIconTrans.gameObject:SetActive(false)
        if i > cachaCount then
            binder.gachaIconTrans.gameObject.transform.anchoredPosition = cache_vec3:Set(0,500,0)
        else
            local pos = self.curGachaPosList[i]
            local info = self.cachaInfoList[i]
            binder.gachaIconTrans.transform.localRotation = Quaternion.Euler(0, 0, pos.rotateZ)
            binder.gachaIconTrans.gameObject.transform.anchoredPosition = cache_vec3:Set(pos.x,pos.y,0)
            local finalPos = binder.gachaIconTrans.transform.localPosition
            binder.gachaIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameMain", info.icon)
            binder.gachaIcon:SetNativeSize()
            local delayTime = math.random()
            --开始扭蛋下落
            self.timerTable:Append(function()
                binder.gachaIconTrans.gameObject.transform.anchoredPosition = cache_vec3:Set(pos.x,500,0)
                binder.gachaIconTrans.gameObject:SetActive(true)
                local seq = csharp.DOTween.Sequence()
                seq:SetAutoKill(true)
                local act1 = binder.gachaIconTrans.gameObject.transform:DOLocalMove(finalPos,self.gachaDropDownTime):SetEase(csharp.Ease.InCubic)
                local act2 = binder.gachaIconTrans.gameObject.transform:DOLocalMove(cache_vec3:Set(finalPos.x, finalPos.y + 80, 0), 0.12)--:SetEase(csharp.Ease.OutQuat)
                local act3 = binder.gachaIconTrans.gameObject.transform:DOLocalMove(cache_vec3:Set(finalPos.x, finalPos.y, 0), 0.08)--:SetEase(csharp.Ease.InCubic)
                seq:Append(act1)
                seq:Append(act2)
                seq:Append(act3)
            end,delayTime,1)
        end
    end
    self.timerTable:Append(function()
        self.isStop = false
    end,1.2,1)
end


--加载buff
function M:LoadBuff()
    self.isActiveRadomMoveSpeed = false
    self.isRareDeduce = false
    self.isFeverEndCD = false
    self.isGrappleAimLine = false
    self.isGachaNotNull = false
    self.curBuffList = self.SgProwlerModel:GetBuffIds()
    local curBuffRate = 1
    for i,buffId in pairs(self.curBuffList) do
        self:LoadBuffById(buffId)
        local BuffRateInfoMap = self.SgProwlerModel:GetBuffRateInfoMap()
        curBuffRate = curBuffRate + BuffRateInfoMap[buffId] / 100
    end
    self.GachaScoreBuffAddRate = curBuffRate
end

function M:ChangeGrappleState(state)
    local seq = csharp.DOTween.Sequence()
    seq:SetAutoKill(true)
    local act1,act2
    if self.grappleState == GrappleState.Move and state == GrappleState.Down then
        act1 = self.uiElemsBinder.grappleLeft.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, -8), 0.3)
        act2 = self.uiElemsBinder.grappleRight.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 8), 0.3)
        seq:Append(act1)
        seq:Join(act2)
    elseif self.grappleState == GrappleState.Down and state == GrappleState.Up then
        act1 = self.uiElemsBinder.grappleLeft.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), 0.3)
        act2 = self.uiElemsBinder.grappleRight.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), 0.3)
        seq:Append(act1)
        seq:Join(act2)
    elseif self.grappleState == GrappleState.Up and state == GrappleState.Move then
        act1 = self.uiElemsBinder.grappleLeft.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 3), 0.3)
        act2 = self.uiElemsBinder.grappleRight.transform:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, -3), 0.3)
        seq:Append(act1)
        seq:Join(act2)
    end
    self.grappleState = state
    self:SetGrappleAimLine()
end

function M:SetGrappleAimLine()
    if self.isGrappleAimLine then
        self.uiElemsBinder.aimLine:SetActive(self.grappleState == GrappleState.Move or self.grappleState == GrappleState.Down)
    else
        self.uiElemsBinder.aimLine:SetActive(false)
    end
end

function M:AddGachaReward()
    local gachaInfo = self.cachaInfoList[self.curDrawGachaIndex]

    local scoreReward = math.floor(gachaInfo.scoreReward * self.GachaScoreFeverAddRate * self.GachaScoreBuffAddRate)
    local feverReward = gachaInfo.feverReward + self.GachaFeverReward
    local timeReward = gachaInfo.timeReward + self.GachaTimeReward
    if timeReward < 0 then
        timeReward = 0
    end
    if feverReward < 0 then
        feverReward = 0
    end

    self.maxGameTime:AddValue(timeReward)
    self.curScoreNum:AddValue(scoreReward)
    self.oldFeverValue = self.curFeverValue
    if not self.isFeverEndCD and not self.isFevering then
        self.curFeverValue = self.curFeverValue + feverReward
    end
    self.uiElemsBinder.addScoreText.text = "+" .. scoreReward
    self.uiElemsBinder.addTimeText.text = "+" .. timeReward
    self.uiElemsBinder.addScoreBubble:SetActive(true)
    self.uiElemsBinder.addTimeBubble:SetActive(true)
    self.bubbleTimer:Append(function()
        self.uiElemsBinder.addScoreBubble:SetActive(false)
        self.uiElemsBinder.addTimeBubble:SetActive(false)
    end,1,1)

    --将扭蛋隐藏然后移动到原来的位置去
    local drawGachaBinder = self.gachaBinderList[self.curDrawGachaIndex]
    drawGachaBinder.gachaIconTrans.gameObject:SetActive(false)
    drawGachaBinder.gachaIconTrans.gameObject.transform.parent = self.grappleRoot.transform
    drawGachaBinder.gachaIconTrans.gameObject.transform:SetSiblingIndex(0)
    if gachaInfo.gachaId == 4 or gachaInfo.gachaId == 5 then
        self.uiElemsBinder.effGachaEffSpecial:SetActive(false)
        self.uiElemsBinder.effGachaEffSpecial:SetActive(true)
        SoundManager.PlayWithPath("actsg", "se_graze_get_rare", SoundType.UI)
    else
        self.uiElemsBinder.effGachaEffNormal:SetActive(false)
        self.uiElemsBinder.effGachaEffNormal:SetActive(true)
        SoundManager.PlayWithPath("actsg", "se_graze_get_normal", SoundType.UI)
    end
    self.grappleRoot = nil
    self.curDrawGachaIndex = nil

    self:RefershGameData()
    self:RefershFever()
    self:RefershExtraSpeed()

    --检测是否抓完所有的乌帕了，抓完了就更新扭蛋
    local wupaNum = 0
    for index,binder in pairs(self.gachaBinderList) do
        if binder.gachaIconTrans.gameObject.activeInHierarchy then
            local gachaInfo = self.cachaInfoList[index]
            if gachaInfo.gachaId == 2 or gachaInfo.gachaId == 3 or gachaInfo.gachaId == 4 then
                wupaNum = wupaNum + 1
            end
        end
    end
    if wupaNum <= 0 then
        --重开
        self:DropGachas()
    end
end

function M:GetGrappleSpeed(grappleState)
    local finalSpeed
    if grappleState == GrappleState.Move then
        finalSpeed = self.GrappleMoveSpeed + self.GrappleMoveExtraSpeed + self.GrappleMoveRadomSpeed --移动速度可能受到buff影响
        if not self.isRightMove then
            finalSpeed = -finalSpeed
        end
    elseif grappleState == GrappleState.Down then
        finalSpeed = self.GrappleDownSpeed + self.GrappleExraDownSpeed --下降速度可能受到buff影响
    elseif grappleState == GrappleState.Up then
        local gachaWeight = 0
        if self.curDrawGachaIndex then
            local gachaInfo = self.cachaInfoList[self.curDrawGachaIndex]
            gachaWeight = gachaInfo.weight + self.GrappleGachaExraWeight
        end
        --上升速度可能受到buff影响
        finalSpeed = self.GrappleUpSpeed + self.GrappleExraUpSpeed - gachaWeight
    end
    return finalSpeed
end

function M:IsGamePause()
    return self.isStop
end

function M:GameReady(isStart)
    SoundManager.StopAudioByType(SoundType.back)
    self.uiElemsBinder.gameReday:SetActive(true)
    local timeNum = isStart and 4 or 1.5
    self.uiElemsBinder.gameRedayAnimator:Play(isStart and "GameReday_Start" or "GameReday_Finish")
    local soundStr = isStart and "se_game_start" or "se_game_end"
    SoundManager.PlayWithPath("actsg", soundStr, SoundType.UI)
    self.redayTimer = self.timerTable:Append(function()
        self.uiElemsBinder.gameReday:SetActive(false)
        if isStart then
            SoundManager.PlayWithPath("storyBgm", "bgm_game_center", SoundType.back,true)
            self:GameStart()
        else
            self:GameEnd()
        end
    end,timeNum,1)
--[[
    self.timeCountDown = isStart and 4 or 1
    local finalStr = isStart and "countdown_start" or "countdown_finish"
    self.redayTimer = self.timerTable:Append(function()
        if self.timeCountDown > 1 then
            self.uiElemsBinder.countdownImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameComm", "countdown_"..self.timeCountDown - 1)
        elseif self.timeCountDown == 1 then
            self.uiElemsBinder.countdownImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameComm", finalStr)
        else
            self.redayTimer:Stop()
            self.redayTimer = nil
            self.uiElemsBinder.gameReday:SetActive(false)
            if isStart then
                self:GameStart()
            else
                self:GameEnd()
            end
        end
        self.timeCountDown = self.timeCountDown - 1
    end,1,-1,nil,nil,true)]]
end

function M:GameStart()
    self.isStop = false
    self.isPlaying = true
    self:InitGameParam()
    self:LoadBuff()
    self:RefershGameData()
    self:DropGachas()
    self:SetGrappleAimLine()
end

function M:GameOver(resultData)
    self.isPlaying = false
    self:ChangeGrappleState(GrappleState.Move)
    self:GameReady()
    --self.sgActivityModel:mjTetrisResult(true, self.round, resultData)
end

function M:GameEnd()
    local verify = ""
    local buffStr = ""
    local activityId = 250001
    local maxGameTime = math.ceil(self.curGameTime)
    local formatStr = "%s_%s_%s_%s_%s_%s_RF1g36A0yPK5wXZowMPD"
    local buffList = {}
    for i,buffId in pairs(self.curBuffList) do
        if i == #self.curBuffList then
            buffStr = buffStr .. buffId
        else
            buffStr = buffStr .. buffId ..","
        end
        table.insert(buffList,buffId)
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local playerId = playerModel:GetUserID()
    local curScoreNum = self.curScoreNum:GetValue()
    verify = string.format(formatStr,playerId,activityId,curScoreNum,self.feverTimes,buffStr,maxGameTime)
    verify = csharp.Util.md5(verify)
    self.SgProwlerModel:sgGameResult(250001,curScoreNum,verify,self.feverTimes,buffList,maxGameTime)
end

function M:OnGameEnd()
    local curScoreNum = self.curScoreNum:GetValue()
    local scoreNum = self:FormatNumberThousands(curScoreNum)
    local curGameTime = self.SgProwlerModel:GetGameTimeCount(math.ceil(self.curGameTime))
    self.SgProwlerModel:SetCurRankNum(scoreNum,curGameTime,curScoreNum)
    UIHelper.ShowView(UIViewDef.ActivitySgGameRank,nil,function()
        UIHelper.HideView(UIViewDef.SgGameMain)
        Event.Brocast(InternalEvt.on_sg_page_router,2)
    end,true)
end

function M:GameRestart()
    --开始
    self:GameReady(true)
end



function M:OnClickClose()
    if self.isStop then
        return
    end
    CommonHelper.GameFlowLog("activity_sg_game_play_btn_stop_click")
    self.isStop = true
    UIHelper.ShowView(UIViewDef.SgGamePause, function()
        self:GameOver()
    end,function()
        --重新开始
        self:GameRestart()
    end, function()
        self.isStop = false
    end)
end

function M:OnDownCrawlBtnClick()
    if self.grappleState ~= GrappleState.Move or self.isStop then
        return
    end
    CommonHelper.GameFlowLog("activity_sg_game_play_btn_grab_click")
    --点击的一瞬间就能检测到是否会抓住某个扭蛋了,缓存这个扭蛋的信息
    self.curDrawGachaIndex = nil
    local curDrawList = {}
    local twistGachaList = {}
    local grapplAanchoredPosition = self.uiElemsBinder.grappleRect.anchoredPosition
    local curGrapplePosX = grapplAanchoredPosition.x
    local cachaCount = #self.cachaInfoList
    for i=1,cachaCount do
        local binder = self.gachaBinderList[i]
        if binder and binder.gachaIconTrans.gameObject.activeInHierarchy then
            if i <= cachaCount then
                local pos = self.curGachaPosList[i]
                local info = self.cachaInfoList[i]
                local offsetX = math.abs(curGrapplePosX - pos.x)
                if offsetX <= 45 then
                    --抓住
                    table.insert(curDrawList,i)
                elseif offsetX <= 90 then
                    table.insert(twistGachaList,i)
                end
            end
        end
    end
    local maxPosY = -500
    local finalDrawIndex,finalTwistIndex
    for i,index in pairs(curDrawList) do
        local pos = self.curGachaPosList[index]
        if pos.y > maxPosY then
            maxPosY = pos.y
            finalDrawIndex = index
        end
    end
    self.curDrawGachaIndex = finalDrawIndex

    --如果啥都抓不到，那么看看是否有接近的，让扭蛋扭一扭
    if not self.curDrawGachaIndex then
        maxPosY = -500
        for i,index in pairs(twistGachaList) do
            local pos = self.curGachaPosList[index]
            if pos.y > maxPosY then
                maxPosY = pos.y
                finalTwistIndex = index
            end
        end
        self.twistGachaIndex = finalTwistIndex
    else
        self.twistGachaIndex = nil
    end
    local gachaRoot = self.uiElemsBinder.gachaRoot2
    if self.curDrawGachaIndex then
        --gachaRoot = self.uiElemsBinder.gachaRoot1
        local drawGachaBinder = self.gachaBinderList[self.curDrawGachaIndex]
        gachaRoot = drawGachaBinder.gachaIconTrans.transform.parent
    end
    self.grappleRoot = gachaRoot
    self.uiElemsBinder.grappleRect.transform.parent = self.grappleRoot.transform
    self.uiElemsBinder.grappleRect.transform:SetSiblingIndex(self.grappleRoot.transform.childCount - 1)
    self:ChangeGrappleState(GrappleState.Down)
end



function M:LoadBuffById(buffId)
    if buffId == EnumDefine.SgGameBuffType.Type100 then
        self.isActiveRadomMoveSpeed = true
        self:ActiveRadomMoveSpeedBuff()
    elseif buffId == EnumDefine.SgGameBuffType.Type101 then
        self.GrappleDownSpeed = 250
    elseif buffId == EnumDefine.SgGameBuffType.Type102 then
        self.GrappleDownSpeed = 200
    elseif buffId == EnumDefine.SgGameBuffType.Type103 then
        self.GrappleExraUpSpeed = self.GrappleExraUpSpeed - 25
        self.GrappleGachaExraWeight = self.GrappleGachaExraWeight + 10
    elseif buffId == EnumDefine.SgGameBuffType.Type104 then
        self.GrappleExraUpSpeed = self.GrappleExraUpSpeed - 50
        self.GrappleGachaExraWeight = self.GrappleGachaExraWeight + 10
    elseif buffId == EnumDefine.SgGameBuffType.Type200 then
        self.maxGameTime:SetValue(60)
    elseif buffId == EnumDefine.SgGameBuffType.Type201 then
        self.GrappleGachaExraWeight = self.GrappleGachaExraWeight + 20
    elseif buffId == EnumDefine.SgGameBuffType.Type202 then
        self.isRareDeduce = true
    elseif buffId == EnumDefine.SgGameBuffType.Type203 then
        self.GachaTimeReward = self.GachaTimeReward - 2
    elseif buffId == EnumDefine.SgGameBuffType.Type300 then
        self.GachaFeverReward = self.GachaFeverReward - 5
    elseif buffId == EnumDefine.SgGameBuffType.Type301 then
        self.GachaFeverMaxTime = 6
    elseif buffId == EnumDefine.SgGameBuffType.Type302 then

    elseif buffId == EnumDefine.SgGameBuffType.Type900 then
        self.isGrappleAimLine = true
    elseif buffId == EnumDefine.SgGameBuffType.Type901 then
        self.GachaFeverValueLimt = 60
    elseif buffId == EnumDefine.SgGameBuffType.Type902 then
        self.GachaTimeReward = self.GachaTimeReward + 1
    elseif buffId == EnumDefine.SgGameBuffType.Type903 then
        self.isGachaNotNull = true
    end


end

function M:ActiveRadomMoveSpeedBuff()
    if not self.isActiveRadomMoveSpeed then
        return
    end
    local radomTime = math.random(3, 8)
    self.radomMoveSpeedTimer = self.timerTable:Append(function()
        local radomSpeed = math.random(-300, 400)
        self.GrappleMoveRadomSpeed = radomSpeed
        self.radomMoveSpeedTimer:Stop()
        self.radomMoveSpeedTimer = nil
        self:ActiveRadomMoveSpeedBuff()
    end,radomTime,-1)
end


function M:RandomByWeight(t)
    -- 总权重.
    local totalWeight = 0
    for i, item in ipairs(t) do
        local p = item.refershRate
        totalWeight = totalWeight + p
    end
    -- 权重随机值.
    local r = math.random() * totalWeight
    totalWeight = 0
    for i, item in ipairs(t) do
        local p = item.refershRate
        totalWeight = totalWeight + p
        if totalWeight >= r then
            return item
        end
    end
end

function M:GetGachaRefershRate(gachaId)
    local rateMap = {}
    if self.isGachaNotNull and self.isRareDeduce then
        rateMap = GachaRefershRateMap[3]
    elseif self.isRareDeduce then
        rateMap = GachaRefershRateMap[2]
    else
        rateMap = GachaRefershRateMap[1]
    end
    return rateMap[gachaId]
end

function M:RandomByRate(list)
    local listCount = #list
    local maxRange = 0
    local radomMap = {}
    for i=1, listCount do
        local item = list[i]
        local refershRate = self:GetGachaRefershRate(item.gachaId)
        local data = {}
        if i == 1 then
            data.form = 0
            data.to = refershRate
        else
            data.form = radomMap[i-1].to
            data.to = radomMap[i-1].to + refershRate
        end
        if data.to > maxRange then
            maxRange = data.to
        end
        radomMap[i] = data
    end
    local randomNum = math.random(0, maxRange)
    for i,data in pairs(radomMap) do
        if randomNum >= data.form and randomNum <= data.to then
            return list[i]
        end
    end
    logError("not radom sure value !!")
    return list[1]
end

function M:RandomCachaPos(radomNum)
    local radomPosMap = TableUtil.DeepCopy(GachaRefershPosMap)

    local radomIndex = math.random(1,#radomPosMap[radomNum])
    local radomPos = radomPosMap[radomNum][radomIndex]
    local gachaIndex = 1
    local posMap = {}
    for i,v in pairs(radomPos) do
        local parentRoot
        if i == 1 then
            --A面 上面
            parentRoot = self.uiElemsBinder.gachaRoot1
        elseif i == 2 then
            --B面 下面
            parentRoot = self.uiElemsBinder.gachaRoot2
        end
        for _,pos in pairs(v) do
            posMap[gachaIndex] = pos
            local binder = self.gachaBinderList[gachaIndex]
            binder.gachaIconTrans.transform.parent = parentRoot
            gachaIndex = gachaIndex + 1
        end
    end
    return posMap
--[[
    local radomPosCount = #GachaRefershPosMap
    local radomPosMap = TableUtil.DeepCopy(GachaRefershPosMap)
    local selectPosList = {}
    for i=1,radomNum do
        local isRemovePos = false
        local notRadomIdList = {}
        for radomPosMapIndex,pos in pairs(radomPosMap) do
            for k,selectPos in pairs(selectPosList) do
                if math.abs(selectPos.x-pos.x) <= 120 then --若是距离相差不超过120，那么这个位置拉黑，不再随机到
                    notRadomIdList[radomPosMapIndex] = true
                    isRemovePos = true
                end
            end
        end
        if isRemovePos then
            local newRadomMap = {}
            for i,v in pairs(radomPosMap) do
                if not notRadomIdList[i] then
                    table.insert(newRadomMap,v)
                end
            end
            radomPosMap = newRadomMap
        end
        if #radomPosMap <= 0 then
            logError("pos is not enough ！！")
        end
        local radomPosCount = #radomPosMap
        local randomIndex = math.random(1, radomPosCount)
        table.insert(selectPosList,radomPosMap[randomIndex])
    end
    return selectPosList]]
end


function M:OnClose()
    self:OnClearParams()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.feverTimerTable then
        self.feverTimerTable:Clear()
        self.radomMoveSpeedTimer = nil
    end
    if self.radomMoveSpeedTimer then
        self.radomMoveSpeedTimer:Stop()
        self.radomMoveSpeedTimer = nil
    end
    if self.bubbleTimer then
        self.bubbleTimer:Clear()
        self.bubbleTimer = nil
    end
    UpdateBeat:Remove(self.OnUpdate, self)
    SoundManager.PlayWithPath("actsg", "bgm_game_graze", SoundType.back,true)
end

function M:OnClearParams()
    self.curGameTime = 0
    self.curScoreNum:SetValue(0)

    --buff开关
    self.isFeverEndCD = false
    self.isActiveRadomMoveSpeed = false
    self.isRareDeduce = false
    self.isGrappleAimLine = false
    self.isGachaNotNull = false --是否开启不随机到空扭蛋

    --初始数值参数
    self.GrappleMoveSpeed = 100 --初始左右移动速度
    self.GrappleMoveExtraSpeed = 0
    self.GrappleMoveRadomSpeed = 0
    self.GrappleDownSpeed = 250 --初始下降速度
    self.GrappleUpSpeed = 150 --初始上升速度
    self.GrappleExraUpSpeed = 0 --额外上升速度
    self.GrappleExraDownSpeed = 0 --额外下降速度
    self.GachaFeverValueLimt = 100 --扭蛋fever值上限
    self.GachaFeverMaxTime = 10 --扭蛋fever满值后持续时间
    self.GachaFeverReward = 0  --抓取一个扭蛋额外获得的fever值
    self.GachaTimeReward = 0    --抓取一个扭蛋额外获得的额外时间奖励
    self.GrappleGachaExraWeight = 0    --扭蛋的额外重量
    self.GachaScoreFeverAddRate = 1    --Fever下分数增加系数
    self.GachaScoreBuffAddRate = 1    --buff下分数增加系数

    self.curBuffList = {}
end

--GM测试显示
function M:RefershGmText()
    self.uiElemsBinder.gmTestText.text = "真实左右速度："..self:GetGrappleSpeed(GrappleState.Move) ..
                                         "\n真实下降速度："..self:GetGrappleSpeed(GrappleState.Down) ..
                                         "\n真实上升速度："..self:GetGrappleSpeed(GrappleState.Up) ..
                                         "\nFever额外值：："..self.GachaFeverReward ..
                                         "\n扭蛋重量额外值：："..self.GrappleGachaExraWeight ..
                                         "\n扭蛋时间额外值：："..self.GachaTimeReward ..
                                         "\n分数Fever增益值：："..self.GachaScoreFeverAddRate ..
                                         "\n分数Buff增益值：："..self.GachaScoreBuffAddRate
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
