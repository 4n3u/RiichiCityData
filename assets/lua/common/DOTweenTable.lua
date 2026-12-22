-- DOTween储存表，统一管理和销毁
-- View.lua文件中，在OnCreate()进行创建，在OnHide()进行所有销毁。
--------------------------------------------------
--DoTween有2种存储和销毁方式
--方法一：
--若存储DOTween    -->>  local t1 = msgObj.transform:DOLocalMoveX(600, 30):SetEase(Ease.Linear)
--则销毁是    -->>  t1:Kill()
--方法二：
--若存储组件对象    -->>  msgObj.transform:DOLocalMoveX(600, 30):SetEase(Ease.Linear)
--则销毁是通过组件.transform    -->>  msgObj.transform:DOKill()
--------------------------------------------------

local DoTweenTable = class()
DoTweenTable.__index = DoTweenTable

--创建储存表
function DoTweenTable:ctor()
    self.list = {}
end

--存储DOTween    -->>  local t1 = msgObj.transform:DOLocalMoveX(600, 30):SetEase(Ease.Linear)
--则销毁是    -->>  t1:Kill()
function DoTweenTable:Append(doTween)
    if not doTween then
        return
    end
    for i = #self.list, 1, -1 do
        local IsPlaying = self.list[i]:IsPlaying()
        if not IsPlaying then
            table.remove(self.list, i)
        end
    end
    table.insert(self.list, doTween)
    return doTween
end

function DoTweenTable:Remove(tween)
    for i = #self.list, 1, -1 do
        if self.list[i] == tween then
            table.remove(self.list, i)
            return
        end
    end
end

--销毁指定DoTween
function DoTweenTable:Kill(tween)
    if tween ~= nil then
        tween:Kill()
    end
end

--销毁所有DoTween
function DoTweenTable:KillAll()
    for i, doTween in ipairs(self.list) do
        if doTween ~= nil then
            doTween:Kill()
        end
    end
    self.list = {}
end

return DoTweenTable
