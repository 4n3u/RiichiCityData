---@class ProceManager
local ProceManager = class()

function ProceManager:Init()
    self.type2Proce = {}
    self.waitExcuteCMDs = {};
    self.waitExcuteFUNs = {};
end

function ProceManager:Update()
    if self.currProce and self.currProce.Update then
        self.currProce:Update()
    end
end

function ProceManager:LateUpdate()
    if self.currProce and self.currProce.LateUpdate then
        self.currProce:LateUpdate()
    end
end

function ProceManager:Release()
    for _, v in pairs(self.type2Proce) do
        if v.Release then
            v:Release()
        end
    end

    self.type2Proce = {}
end

function ProceManager:LoadingComplete( ... )
   if #self.waitExcuteFUNs >= 1 then
        local cmd = self.waitExcuteCMDs[1];
        local fun = self.waitExcuteFUNs[1];
        table.remove(self.waitExcuteFUNs,1);
        table.remove(self.waitExcuteCMDs,1);
        fun(cmd)
   end
end

--场景加载完后的指令执行
function ProceManager:SetWaitExcuteCMD(excuteFuns,datas)
    self.waitExcuteCMDs = datas;
    self.waitExcuteFUNs = excuteFuns;
end

function ProceManager:ChangeProce(proceType, ...)
    local tmpNxProce = self.type2Proce[proceType]
    self.readyProce = proceType;
    if not tmpNxProce then
        local tmpProceTableType = require(proceType)

        if not tmpProceTableType then
            logError("can not find proce by -> " .. proceType)
            return
        end

        tmpNxProce = tmpProceTableType.new()
        self.type2Proce[proceType] = tmpNxProce

        if tmpNxProce.Init then
            xpcall_w(tmpNxProce.Init, logError, tmpNxProce)
            --tmpNxProce:Init()
        end
    end
    if self.currProce and self.currProce.OnExit then
        xpcall_w(self.currProce.OnExit, logError, self.currProce)
        --self.currProce:OnExit()
    end

    if tmpNxProce and tmpNxProce.OnEnter then
        xpcall_w(tmpNxProce.OnEnter, logError, tmpNxProce,...)
        --tmpNxProce:OnEnter(...)
    end

    self.currProce = tmpNxProce
    self.currProceType = proceType
end

function ProceManager:GetCurrProceType()
    return self.currProceType
end

function ProceManager:GetCurrProce()
    return self.currProce
end

return ProceManager