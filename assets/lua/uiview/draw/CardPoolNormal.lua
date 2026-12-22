
local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)

function M:SetActive(flag)
   if not flag then
        local elemsBinder = self.elemsBinder
        if elemsBinder.rootAnim then
            elemsBinder.rootAnim:Update(9)
        end
    end
    self.go:SetActive(flag)
    if flag then
        GameHelper.PlayPoolDefaultBGM()
    end
end

function M:TryPlayAim()
    local config = self.config
    if config.display_animation then
        local is_play_ald = csharp.PlayerPrefs.GetInt(config.cacheKey,0)
        if is_play_ald == 0 then
            self.elemsBinder.rootAnim:Play(config.display_animation)
            csharp.PlayerPrefs.SetInt(config.cacheKey,1)
            local is_top = config.is_top
            if is_top then
                local parent_root = self.parent:GetRoot()
                if parent_root then
                    self.go.transform.parent = parent_root
                end
            end
            self.timerTable:Append(function()
                if is_top then
                    self:AimPlayDoneInTop()
                else
                    self:AimPlayDone()
                end
            end,config.aim_time,1)
            return true
        else
            return false
        end
    end
    return false
end

function M:Release()

end

return M