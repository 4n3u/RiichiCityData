--[[
    胡牌特效特殊表现脚本的基类，默认什么都不做
    ctx：由调用方填充的上下文，公共字段
        scene         --见 HuEffectScene
        effect_go     --特效实例
        world_pos     --胡牌的世界坐标
        timerTable    --调用方的计时器（脚本里要延迟做的事挂这里，随调用方一起清理）
    预览额外字段：view / aim_go / uiElemsBinder / sceneEleBinder / cameraAnimator
    局内额外字段：component / componentOwner / card_go / hu_card / camera_effect / action
                  player / is_big_hu（满贯以上）

    ctx 只放“这次播放的现场对象 + 所有特效都可能关心的播放属性”，
    某个特效专有的业务数据（番数、役种、段位……）不要往 ctx 加，
    用 HuEffectHelper 自己去取，这样 ctx 字段不会随需求膨胀，调用点也不用改。
]]
---@class HuEffectBase
local M = class()

function M:ctor(effect_id, ctx)
    self.effect_id = effect_id
    self.ctx = ctx or {}
    self:Init()
end

function M:Init()

end

--特效实例创建出来之后
function M:OnCreated()

end

--自己控制音效时返回 true，调用方就不再播默认音效
function M:OnPlayAudio()
    return false
end

--需要延长/缩短调用方等待特效的时间时返回偏移秒数
function M:GetWaitOffset()
    return 0
end

--特效播放结束、销毁之前（还原镜头、还原牌的父节点等）
function M:OnFinish()

end

--没播完就被打断（切场次、退出牌桌、重开预览）
--默认按正常结束处理，保证 OnCreated 里改过的全局状态（镜头、隐藏的牌桌等）一定会还原
--如果某个特效中断时要做不一样的事，覆写这个方法
function M:OnInterrupt()
    self:OnFinish()
end

--清理（挂在特效上的回调一定要在这里断掉，否则会漏引用）
function M:Release()
    self.ctx = nil
    self.effect_id = nil
end

return M
