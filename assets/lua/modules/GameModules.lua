require "Modules/Tree/TreeRequire"

EGameModuleType = {
    ResMgr = "Modules/Resource/ResourceManager",
    ResLoadInBackstageMgr = "Modules/Resource/ResourceLoadManagerInBackstage",
    ModelMgr = "Modules/Model/ModelManager",
    ProceMgr = "Modules/Proce/ProceManager",
    CtrlMgr = "Modules/Controller/ControllerManager",
    UIMgr = "Modules/UIView/UIManager",
    EffectMgr = "Modules/Effect/EffectManager",
    GraphicMgr = "Modules/Graphic/GraphicMgr",
    ResMgrAsync = "Modules/Resource/ResourceManagerAsync",
    TreeCtrl = "Modules/Tree/CTreeCtrl",
}
---@class GameModules
GameModules = {}
local this = GameModules

function GameModules.Init()
    this.type2Module = {}

    for k, v in pairs(EGameModuleType) do
        local tmpModuleTableType = require(v)
        local tmpModule = tmpModuleTableType.new()

        this.type2Module[v] = tmpModule
    end
    ---@type ResourceManager
    this.ResMgr = this.type2Module[EGameModuleType.ResMgr]
    ---@type ResourceLoadManagerInBackstage
    this.ResLoadInBackstageMgr = this.type2Module[EGameModuleType.ResLoadInBackstageMgr]
    ---@type ModelManager
    this.ModelMgr = this.type2Module[EGameModuleType.ModelMgr]
    ---@type ProceManager
    this.ProceMgr = this.type2Module[EGameModuleType.ProceMgr]
    ---@type ControllerManager
    this.CtrlMgr = this.type2Module[EGameModuleType.CtrlMgr]
    ---@type UIManager
    this.UIMgr = this.type2Module[EGameModuleType.UIMgr]
    ---@type EffectManager
    this.EffectMgr = this.type2Module[EGameModuleType.EffectMgr]
    ---@type GraphicMgr
    this.GraphicMgr = this.type2Module[EGameModuleType.GraphicMgr]
    ---@type ResourceManagerAsync
    this.ResMgrAsync = this.type2Module[EGameModuleType.ResMgrAsync]

    this.TreeCtrl = this.type2Module[EGameModuleType.TreeCtrl]
    
    this.moduleList = {this.ResMgr, this.ModelMgr, this.ProceMgr, this.CtrlMgr, this.UIMgr, this.EffectMgr, this.GraphicMgr, this.TreeCtrl}

    for _, v in ipairs(this.moduleList) do
        if v.Init then
            v:Init()
        end
    end

    this.InitMisc()
end

function GameModules.GetModule(moduleType)
    local tmpModule = this.type2Module[moduleType]
    return tmpModule
end

function GameModules.Update()
    for _, v in ipairs(this.moduleList) do
        if v.Update then
            v:Update()
        end
    end
end

function GameModules.LateUpdate()
    for _, v in ipairs(this.moduleList) do
        if v.LateUpdate then
            v:LateUpdate()
        end
    end
end

function GameModules.Release()
    for _, v in ipairs(this.moduleList) do
        if v.Release then
            v:Release()
        end
    end
end

function GameModules.InitMisc()
    -- uiview 加载方法
    UIViewHelper.SetLoadViewHandle(this.ResMgr.LoadPrefab)
    UIViewHelper.SetUnLoadViewHandle(this.ResMgr.UnLoadPrefab)

    -- 实例化一些数据模块
    local tmpEarlyInitModelsType = require "Models/ModelDefine"

    if tmpEarlyInitModelsType then
        for _, v in pairs(tmpEarlyInitModelsType) do
            this.ModelMgr:GetModel(v)
        end
    end

    -- 设置UI的特效信息
    this.EffectMgr:SetEffectLayerAndParentByType(EffectType.UI, GameLayer.Layer_UI, this.UIMgr:GetNodeTransByLayer(UILAYER.DEFUALT))
    this.EffectMgr:SetEffectLayerAndParentByType(EffectType.UI_COMBAT, GameLayer.Layer_UI, this.UIMgr:GetNodeTransByLayer(UILAYER.UI_COMBAT))
    this.EffectMgr:SetEffectLayerAndParentByType(EffectType.UI_FISHCOMBAT, GameLayer.Layer_UI, this.UIMgr:GetNodeTransByLayer(UILAYER.UI_FISHCOMBAT))
    this.EffectMgr:SetEffectLayerAndParentByType(EffectType.TOP, GameLayer.Layer_UI, this.UIMgr:GetNodeTransByLayer(UILAYER.TOP))
end

-- 重登录
function GameModules.ReLogin()
    this.ModelMgr:Release()

    -- 实例化一些数据模块
    local tmpEarlyInitModelsType = require "Models/ModelDefine"

    if tmpEarlyInitModelsType then
        for _, v in pairs(tmpEarlyInitModelsType) do
            this.ModelMgr:GetModel(v)
        end
    end

    this.CtrlMgr:Release()
end

function GameModules.AddUIUpdate(self, func)
    UpdateBeat:Add(func, self)
end

function GameModules.RemoveUIUpdate(self, func)
    UpdateBeat:Remove(func, self)
end

--region-----------一些公用方法-----------
function GameModules.CheckErrorCodeOK(errorCode)
    if errorCode == 0 then
        return true
    end
end

function GameModules.ErrorCodeMsg(code)
    local msg = i18NStr["error_code_" .. code]
    if msg == nil then
        return string.format("http error_code not config:%s", code)
    end
    return msg
end

function GameModules.CheckHttpReq(request, showErrorTips)
    if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError then
        if showErrorTips then
            CommonHelper.ShowTips(i18NStr.SDK_CONNECT_SRV_FAILED)
        end
        return false
    end

    return true
end

function GameModules.CheckHttpCode(ret_data, showErrorTips)
    if ret_data.code ~= nil and ret_data.code == 0 then
        return true
    else
        --
        if showErrorTips and ret_data.code ~= 8 and ret_data.code ~= 9 and ret_data.code ~= 133 and ret_data.code ~= 134 then
            --local tipsStr = string.format("get session failed %s, code:%s", ret_data.message, ret_data.code)
            --logError(tipsStr)
            --todo:后面code 统一通过配置表映射到提示文本
            local msg = i18NStr["error_code_" .. ret_data.code]
            if msg ~= nil then
                CommonHelper.ShowTips(msg)
            elseif ret_data.code ==360 then
                CommonHelper.ShowTips(i18NStr.ai_study_challenge_toast3)
            elseif ret_data.code == 20005 then--牌桌异常断线重连
                --add
                UIHelper.HideView(UIViewDef.TournamentOfficeDetail)
                ServerConnecter.StopConnect()
                ServerConnecter.ReconnectGame()
            else
                --704 conditions not met 可能是重复点击造成， 不用上传log
                if ret_data.code ~= 704 then
                    logError("http_error_code_cfg is nil ret_data:%s", TableUtil.ToStr(ret_data))
                else
                    logWarn("http_error_code_cfg is nil ret_data:%s", TableUtil.ToStr(ret_data))
                end
            end
        end

        return false
        
    end
end

function GameModules.ProcessStopSeverCode(ret_data)
    local code = ret_data.code
    if code == 8 or code == 9 then
        local msg = i18NStr["error_code_" .. ret_data.code]
        if code == 9 then
            msg = string.format(msg, DateUtil.FormatServerTime(ret_data.start_time), DateUtil.FormatServerTime(ret_data.end_time))
        end
        CommonHelper.ShowMessageBoxBtn1(msg, function()
            if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Login and code == 9 then
                GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
            end
        end)
        return true
    else
        return false
    end
end

function GameModules.CheckProtocolLegality(ret_data,json)
    if FunctionUtil.IsReleaseAndroid() or UnityEngine.Application.platform==UnityEngine.RuntimePlatform.IPhonePlayer then
        return true
    end
    if FunctionUtil.IsLuaNil(json) then
        return true
    end
    --local special_char = string.match(json, ':%s*\"(([,]+):+([,]+)\",%s*');
    --print("special_char ",special_char);
    local orinjson = json;
    json = string.gsub(json, "\"%s*:%s*", "\":")
    json = string.gsub(json, "%s*,%s*\"", ",\"")
    local checkString =  csharp.Util.md5(ret_data.analysis_data);
    local jsonData = "";
    local match_value = string.match(json, '\"data\":%{(.-)%},"message"')
   -- print("a= ", match_value,json);
    if FunctionUtil.IsLuaNil(match_value) then
        match_value = string.match(json, '\"data\":\"(.-)\"')
        if not FunctionUtil.IsLuaNil(match_value) then
            jsonData = "{\"data\":\""..match_value.."\"}";
            --print("a2= ", jsonData,csharp.Util.md5(jsonData));
            jsonData = csharp.Util.md5(jsonData)
        else
            local temp_check = string.match(json, '\"data\":%{(.-)%}')
            if temp_check and not FunctionUtil.IsLuaNil(ret_data.data) then
                logError("CheckProtocolLegalityMatch_value error: orinjson = %s, json = %s",orinjson, temp_check);
            end
        end
    else
        jsonData = "{\"data\":{"..match_value.."}}";
      --  print("a3= ", jsonData,csharp.Util.md5(jsonData));
        jsonData = csharp.Util.md5(jsonData)
    end
    --print("checkString = ", checkString, "jsonData = ", jsonData,"json = ", json,checkString==jsonData);
    if not FunctionUtil.IsLuaNil(match_value) and not FunctionUtil.IsLuaNil(ret_data.data) then
        if checkString ~= jsonData then
            logError("CheckProtocolLegality error: orinjson = %s, json = %s",orinjson, json);
            return false;
        end
    elseif FunctionUtil.IsLuaNil(match_value) then
        return false;
    end
    return true;
end
--endregion-

return GameModules