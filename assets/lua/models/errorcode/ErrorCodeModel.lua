--[[
    错误码数据模块
--]]

local ErrorCodeModel = class()
local error = Configuration.errorCode

function ErrorCodeModel:ctor()
end

function ErrorCodeModel:Init()
end

-- code时候是100000
function ErrorCodeModel:IsOK(code)
    return code and code == 100000
end

-- 错误码是不是name
function ErrorCodeModel:IsCode(code, name)
    local errcode = error[code]

    if errcode and name then
        return errcode.name == name
    end
end

-- 错误信息
function ErrorCodeModel:Message(code)
    local ret = nil
    if AppInfo.Environment ~= EnvType.PROD then
        ret = "未知错误：" .. tostring(code)
    end

    local errmsg = error[code]
    if errmsg then
        ret = errmsg.msg
    end
    return ret
end

function ErrorCodeModel:Release()
end

return ErrorCodeModel
