local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    -- 预设带全屏遮罩，飘分期间仍需允许玩家点击牌桌。
    viewGo:GetComponent(typeof(UnityEngine.UI.GraphicRaycaster)).enabled = false
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.on_enter_room, self.Close)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.Close)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

---@param scoreTextBySeat table<number, string> 屏幕座位对应的带符号分差，含 +0 和 -0
function M:OnShow(scoreTextBySeat)
    for seat, scoreGo in ipairs(self.uiElemsBinder.scores) do
        local scoreText = scoreTextBySeat[seat]
        scoreGo:SetActive(scoreText ~= nil)
        if scoreText then
            local score = CommonHelper.GetUIElemBinder(scoreGo)
            local isGain = scoreText:sub(1, 1) == "+"
            score.scoreGold.gameObject:SetActive(isGain)
            score.scoreRed.gameObject:SetActive(not isGain)
            local label = isGain and score.scoreGold or score.scoreRed
            label.text = scoreText
            score.animator:Play("ScoreNodeAnim", 0, 0)
        end
    end
    self.closeTimer = Timer.New(self.Close, 1.5, 1, false, self):Start()
end

-- 窗口还在显示时，按新分差重播，并从这一次开始计时。
function M:OnRefresh(scoreTextBySeat)
    self.closeTimer:Stop()
    self:OnShow(scoreTextBySeat)
end

function M:OnClose()
    self.closeTimer:Stop()
end

return M
