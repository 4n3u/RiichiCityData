local KJGameConst = require "UIView/KJGame/KJGameConst"

---@class PurgatoryRoomHealthBinder
---@field go UnityEngine.GameObject
---@field greenSlider UnityEngine.UI.Image
---@field orangeSlider UnityEngine.UI.Image
---@field redSlider UnityEngine.UI.Image

---@class PurgatoryRoomCpuBinder
---@field chipCpu UnityEngine.GameObject
---@field mahjongCpu UnityEngine.GameObject

---@class PurgatoryPlayerInfo
local M = class()

-- 缓存牌桌玩家新增节点的 binder，普通头像由原牌桌继续维护。
---@param healthNode UnityEngine.GameObject
---@param cpuNode UnityEngine.GameObject
function M:ctor(healthNode, cpuNode)
    ---@type PurgatoryRoomHealthBinder
    self.healthBinder = CommonHelper.GetUIElemBinder(healthNode)
    ---@type PurgatoryRoomCpuBinder
    self.cpuBinder = CommonHelper.GetUIElemBinder(cpuNode)
    ---@type UnityEngine.GameObject
    self.cpuNode = cpuNode
    self:Reset()
end

-- 每次重建座位和离开牌桌时清空玩法专属显示，避免复用到其他玩法。
function M:Reset()
    self.healthBinder.go:SetActive(false)
    self.healthBinder.greenSlider.gameObject:SetActive(false)
    self.healthBinder.orangeSlider.gameObject:SetActive(false)
    self.healthBinder.redSlider.gameObject:SetActive(false)
    self.cpuBinder.chipCpu:SetActive(false)
    self.cpuBinder.mahjongCpu:SetActive(false)
    self.cpuBinder.mirrorCpu:SetActive(false)
    self.cpuNode:SetActive(false)
end

-- 真人轮显示血条，专用头像按后端座位类型选择，镜像保留原头像。
---@param roundType number PurgatoryRoundType
---@param robotType number PurgatoryRobotType
---@param points number 牌桌实时点数
function M:Refresh(roundType, robotType, points)
    local types = KJGameConst.PurgatoryRoundType
    local robots = KJGameConst.PurgatoryRobotType
    local chipCpu = robotType == robots.PurgatoryRobotChipCpu
    local mahjongCpu = robotType == robots.PurgatoryRobotMjCpu
    local mirrorCpu = robotType == robots.PurgatoryRobotMirror
    local specialHead = chipCpu or mahjongCpu or mirrorCpu
    self.cpuNode:SetActive(specialHead)
    self.cpuBinder.chipCpu:SetActive(chipCpu)
    self.cpuBinder.mahjongCpu:SetActive(mahjongCpu)
    self.cpuBinder.mirrorCpu:SetActive(mirrorCpu)
    if mirrorCpu then  self.cpuBinder.mirrorCpuText.text = i18NStr.Kj_Game_Table_Icon_Text  end
    local showHealth = roundType == types.PurgatoryRoundReal
    self.healthBinder.go:SetActive(showHealth)
    if showHealth then
        local model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
        local health = model:GetPlayerHealth({ points = points })
        local images = { green = self.healthBinder.greenSlider, orange = self.healthBinder.orangeSlider, red = self.healthBinder.redSlider }
        for color, image in pairs(images) do
            image.gameObject:SetActive(health.color == color)
            image.fillAmount = health.fill
        end
    end
end

return M
