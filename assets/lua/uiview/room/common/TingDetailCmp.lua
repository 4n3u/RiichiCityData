local M = class()
--ins 听牌详细信息
local ColorGreen = Color.New(169 / 255, 255 / 255, 82 / 255, 1)
local ColorGrey  = Color.New(178 / 255, 178 / 255, 178 / 255, 1)
local ColorRed   = Color.New(255 / 255, 101 / 255, 103 / 255, 1)
local ColorBlack = Color.New(27 / 255,24 / 255,28 / 255,1)
local ColorWhite = Color.New(1,1,1,1)

function M:ctor(go,parent)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(self.go)
    self.certainContainer = nil
    self.certainTmpGo     = nil
    self.sure_go_list     = {}
    self.maybe_go_list    = {}
    self.certainGrid      = nil
    self.mayBeGrid        = nil
    self.game_mode        = 0
    self.ting_list        = nil
    self.has_zhen_ting    = false
    self:Init()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.certainContainer = elemsBinder.certainLayout
    self.certainTmpGo = elemsBinder.certainItem
    self.certainGrid = elemsBinder.certainGrid
    self.mayBeGrid = elemsBinder.mayBeGrid
    self.mayBeContainer = elemsBinder.mayBeLayout
end

function M:SetGameMode(mode)
    self.game_mode = mode
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetData(ting_list,has_zhen_ting)

    self.ting_list = ting_list
    self.has_zhen_ting = has_zhen_ting

    local elemsBinder = self.elemsBinder
    local maybe_list_kv = {}
    local sure_list_kv = {}
    local maybe_list = {}
    local sure_list = {}

    local sure_has_yiman = false
    local sure_has_not_yiman = false
    local maybe_has_yiman = false
    local ting_count = #ting_list
    for _, v in pairs(ting_list or {}) do
        for k,v in pairs(v.may_fang_info or {}) do
            if tonumber(k) ~= EMjFangType.fangTypeBaoPai and tonumber(k) ~= EMjFangType.fangTypeQiBaoPai and tonumber(k) ~= EMjFangType.fangTypeLiBaoPai and tonumber(k) ~= EMjFangType.fangTypePullNorth  then 
    
                local count =  maybe_list_kv[k] and maybe_list_kv[k].count or 0
                maybe_list_kv[k] = {fan_type = k,fan_num = v,count = count + 1 }
               if v >=  GameParam.YiManNum then
                   maybe_has_yiman = true
               end
            end
        end
        for k,v in pairs(v.fang_info or {}) do
            if tonumber(k) ~= EMjFangType.fangTypeBaoPai and tonumber(k) ~= EMjFangType.fangTypeQiBaoPai and tonumber(k) ~= EMjFangType.fangTypeLiBaoPai and tonumber(k) ~= EMjFangType.fangTypePullNorth  then 
                local count = sure_list_kv[k] and sure_list_kv[k].count or 0
                sure_list_kv[k] = {fan_type = k,fan_num = v,count = count + 1}
                if v < GameParam.YiManNum then
                    sure_has_not_yiman = true
                else
                    sure_has_yiman = true
                end
            end
        end
    end
    

    if maybe_has_yiman and sure_has_not_yiman then
        --如果fang_info存在非役满役，may_fang_info存在役满役，确定役不存在，可能役是fang_info+may_fang_info
        for k,v in pairs(sure_list_kv or {}) do
            maybe_list_kv[k] = {fan_type = v.fan_type,fan_num = v.fan_num}
        end
        sure_list_kv = {}
    end

    --处理确定役交集
    local margin_sure_kv = {}
    for k,v in pairs(sure_list_kv or {}) do
        if v.count >= ting_count then
            margin_sure_kv[k] = v
        else
            maybe_list_kv[k] = v
        end
    end

    for k,v in pairs(margin_sure_kv or {}) do
        local item = {fan_type = v.fan_type,fan_num = v.fan_num}
        table.insert(sure_list,item)
    end

    for k,v in pairs(maybe_list_kv or {}) do
        local item = {fan_type = v.fan_type,fan_num = v.fan_num}
        table.insert(maybe_list,item)
    end
    
    --如果确定役为空，添加一个空
    if #sure_list <= 0 then 
        table.insert(sure_list,{fan_type = -1,fan_num = 0})
    end

    table.sort(sure_list,function (a,b)
        if a.fan_num >=  GameParam.YiManNum and b.fan_num < GameParam.YiManNum then
            return true
        end
        if a.fan_num <  GameParam.YiManNum and b.fan_num >= GameParam.YiManNum then
            return false
        end
        if a.fan_num >= GameParam.YiManNum and b.fan_num >= GameParam.YiManNum then
            return  tonumber(a.fan_type) < tonumber(a.fan_type)
        end

        if a.fan_num < GameParam.YiManNum and b.fan_num < GameParam.YiManNum then
            return  tonumber(a.fan_type) < tonumber(a.fan_type)
        end
    end)

    table.sort(maybe_list,function (a,b)
        if a.fan_num >=  GameParam.YiManNum and b.fan_num < GameParam.YiManNum then
            return true
        end
        if a.fan_num <  GameParam.YiManNum and b.fan_num >= GameParam.YiManNum then
            return false
        end
        if a.fan_num >= GameParam.YiManNum and b.fan_num >= GameParam.YiManNum then
            return  tonumber(a.fan_type) < tonumber(a.fan_type)
        end

        if a.fan_num < GameParam.YiManNum and b.fan_num < GameParam.YiManNum then
            return  tonumber(a.fan_type) < tonumber(a.fan_type)
        end
    end)


    local line1 = math.ceil(#sure_list / 6)
    local line2 = math.ceil(#maybe_list / 6)

    local max_x = #maybe_list > #sure_list and #maybe_list or #sure_list
    if max_x >= 6 then
        max_x = 6
    end    
    --确定了最大的宽度
    self.certainGrid.constraintCount = max_x
    self.mayBeGrid.constraintCount = max_x

    for k,go in pairs(self.sure_go_list or {}) do
        go:SetActive(false)
    end
    local suffix = self.game_mode == EnumDefine.GameModeType.TaiWan and "_TW" or ""
    for idx,v in pairs(sure_list or {} ) do
        local go = self:GetOrCreateSureGo(idx)
        local ele = CommonHelper.GetUIElemBinder(go)
        if v.fan_type == -1 then
            --空
            ele.name.text = i18NStr.retention_noyaku_no
            ele.bg.enabled= false
            ele.name.color = ColorGrey
        else
            local yiName = i18NStr["GAME_FANG_NAME_" .. v.fan_type..suffix]
            ele.name.text = yiName
            ele.name.color = ColorBlack
            ele.bg.enabled= true
            if v.fan_num >= GameParam.YiManNum then
                --役满
                ele.bg.color = ColorRed
            else
                ele.bg.color = ColorGreen
            end
        end
    end

    for k,go in pairs(self.maybe_go_list or {}) do
        go:SetActive(false)
    end
    for idx ,v in pairs(maybe_list or  {} ) do
        local go = self:GetOrCreateMayBeGo(idx)
        local yiName = i18NStr["GAME_FANG_NAME_" .. v.fan_type..suffix]
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = yiName
        if v.fan_num >= GameParam.YiManNum then
            --役满
            ele.bg.color = ColorRed
            ele.name.color = ColorBlack
        else
            ele.bg.color = ColorGrey
            ele.name.color = ColorBlack
        end
    end

    local bottom_y = 40
    if #maybe_list <= 0 then
        elemsBinder.myBeTxt.gameObject:SetActive(false)
        bottom_y = 30
    else
        elemsBinder.myBeTxt.gameObject:SetActive(true)
    end

    local myBeRtf = elemsBinder.myBeRtf
    myBeRtf.anchoredPosition = Vector2(30, -1 * (line1 * 40 + line1 * 15 + 40 + 5))

    local x = 140 * max_x + 10 * max_x + 85 + 60
    local y = line1 * 40 + line2 * 40 + line1 * 15 + line2 * 15 + bottom_y
    local offset_y = has_zhen_ting and 30 or 0
    elemsBinder.rtf.sizeDelta = Vector2.New(x,y)
    elemsBinder.rtf.anchoredPosition = Vector2.New(0,offset_y)
end

function M:SetPosY(pos_y)
    local pos = Vector3.New(0,pos_y,0)
    self.elemsBinder.root.anchoredPosition = pos
end

function M:GetOrCreateSureGo(idx)
    local go = self.sure_go_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.certainTmpGo,  self.certainContainer)
        self.sure_go_list[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:GetOrCreateMayBeGo(idx)
    local go = self.maybe_go_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.certainTmpGo,  self.mayBeContainer)
        self.maybe_go_list[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.certainYiText.text =  i18NStr.retention_noyaku_confirmed..":"
    elemsBinder.myBeTxt.text = i18NStr.retention_noyaku_possible..":"
    if self.ting_list then
        self:SetData(self.ting_list,self.has_zhen_ting)
    end
end

function M:Destroy()

end

return M