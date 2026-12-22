
--简单的盒子(非常鸡肋)
local DragonGirlCmp = require "UIView/Role/DragonGirlCmp"
local RuYueLiShaCmp = require "UIView/Role/RuYueLiShaCmp"
local GeminiCmp = require "UIView/Role/GeminiCmp"
local WeileCmp = require "UIView/Role/WeiLeCmp"
local CuiXiaoLinCmp = require "UIView/Role/CuiXiaoLinCmp"
local LuoLeiLaiCmp = require "UIView/Role/LuoLeiLaiCmp"
local BuPoMiXiaoCmp = require "UIView/Role/BuPoMiXiaoCmp"
local QiongXianCmp = require "UIView/Role/QiongXianCmp"
local LuoQiYaCmp = require "UIView/Role/LuoQiYaCmp"
local YuXiuEnCmp = require "UIView/Role/YuXiuEnCmp"

local M = class()

function M:ctor(uiElemsBinder,parent,usetype)
    self.parent = parent
    self.uiElemsBinder = uiElemsBinder
    self.insCmps = {}
    self:Init(usetype)
end

function M:Init(usetype)
    local uiElemsBinder = self.uiElemsBinder
    local dragonGirlCmp = uiElemsBinder.switchNode and DragonGirlCmp.new(uiElemsBinder.switchNode,self,usetype)
    local ruyueLiShaCmp = uiElemsBinder.switchNodeRuYue and RuYueLiShaCmp.new(uiElemsBinder.switchNodeRuYue,self,usetype)
    local geminiCmp     = uiElemsBinder.switchNodeGemini and GeminiCmp.new(uiElemsBinder.switchNodeGemini,self,usetype)
    local weileCmp      = uiElemsBinder.switchNodeWeiLe and WeileCmp.new(uiElemsBinder.switchNodeWeiLe,self,usetype)
    local cuixiaolinCmp = uiElemsBinder.switchNodeCuiXiaoLin and CuiXiaoLinCmp.new(uiElemsBinder.switchNodeCuiXiaoLin,self,usetype)
    local luoLeiLaiCmp  = uiElemsBinder.switchNodeLuoLeiLai and LuoLeiLaiCmp.new(uiElemsBinder.switchNodeLuoLeiLai,self,usetype)
    local bupoMiXiaoCmp  = uiElemsBinder.switchNodeBuPoMiXiao and BuPoMiXiaoCmp.new(uiElemsBinder.switchNodeBuPoMiXiao,self,usetype)
    local qiongXianCmp = uiElemsBinder.switchNodeCuiXiaoLin and QiongXianCmp.new(uiElemsBinder.switchNodeQiongXian,self,usetype)
    local luoqiyaCmp      = uiElemsBinder.switchNodeLuoQiYa and LuoQiYaCmp.new(uiElemsBinder.switchNodeLuoQiYa,self,usetype)
    local yuxiuenCmp      = uiElemsBinder.switchNodeYuXiuEn and YuXiuEnCmp.new(uiElemsBinder.switchNodeYuXiuEn,self,usetype)
    --所有机制cmp
    self.insCmps = {
        [EnumDefine.SpecialRole.LongGirl]   = dragonGirlCmp,
        [EnumDefine.SpecialRole.RuYueLiSha] = ruyueLiShaCmp,
        [EnumDefine.SpecialRole.Gemini]     = geminiCmp,
        [EnumDefine.SpecialRole.WeiLe]      = weileCmp,
        [EnumDefine.SpecialRole.CuiXiaoLin] = cuixiaolinCmp,
        [EnumDefine.SpecialRole.LuoLeiLai]  = luoLeiLaiCmp,
        [EnumDefine.SpecialRole.MiXiao]  = bupoMiXiaoCmp,
        [EnumDefine.SpecialRole.QiongXian] = qiongXianCmp,
        [EnumDefine.SpecialRole.LuoQiYa]      = luoqiyaCmp,
        [EnumDefine.SpecialRole.YuXiuEn]      = yuxiuenCmp,
    }
end

function M:Refresh(role_info, ignore, recentSkinId)
    if role_info == nil then
        return
    end
    local roleId = role_info.roleID
    local aim_cmp = nil
    for id,cmp in pairs(self.insCmps or {}) do
        if id == roleId then
            aim_cmp = cmp
        else
            cmp:Refresh(role_info, ignore)
        end
    end
    
    if aim_cmp then
        aim_cmp:Refresh(role_info, ignore , recentSkinId)
    end
end

function M:UpdateRoleInfo(role_info)
    self.parent:UpdateRoleInfo(role_info)
end

function M:GetPlaySoundSkinId(roleID,skinId,model)
    local cmp = self.insCmps[roleID]
    if cmp then
        if cmp.GetSoundModel then
            model = cmp:GetSoundModel(model)
        end
        return cmp:GetSoundSkinId(), model
    else
        return skinId, model
    end
end

function M:GetDesCfgId(roleID)
    local cmp = self:GetComponent(roleID)
    if cmp and cmp.GetCurDesCfgId then
        return cmp:GetCurDesCfgId()
    end
    return roleID
end

function M:GetIntro(roleID)
    local cmp = self:GetComponent(roleID)
    if cmp and cmp.GetCurIntro then
        return cmp:GetCurIntro()
    end
    return i18NStr["role_intro_" .. roleID]
end

function M:GetComponent(roleId)
    local cmp = self.insCmps[roleId]
    return cmp
end

function M:Destroy()
    for k,cmp in pairs(self.insCmps or {}) do
        cmp:Destroy()
    end
end

function M:UpdateLanguage()
    for k,cmp in pairs(self.insCmps or {}) do
        cmp:UpdateLanguage()
    end
end


return M
