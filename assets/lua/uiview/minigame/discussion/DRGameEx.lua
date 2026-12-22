local M = class()

--instane:DR 扩展

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.elemBinder = nil
    self.show_poster_table = "none"
    self.show_poster_plate = "none"
    self.exAnimator = nil
    self.last_show_type = 0
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.exAnimator = self.elemBinder.animator
end

function M:SetActiveTable(flag)
    local elemBinder = self.elemBinder
    elemBinder.gameTable:SetActive(flag)
    elemBinder.gameDirection:SetActive(false)
end

function M:SetActiveDirection(flag)
    local elemBinder = self.elemBinder
    elemBinder.gameDirection:SetActive(flag)
    elemBinder.gameTable:SetActive(false)
end

function M:SetDisplay(cfg)
    if cfg == nil then
        self:SetActiveTable(false)
        self:SetActiveDirection(false)
        return
    end
    local elemBinder = self.elemBinder
    local src_name = cfg.poster
    if src_name == "" then
        self:SetActiveTable(false)
        self:SetActiveDirection(false)
        self.last_show_type = 0
        self.exAnimator:Play("GameExNode_Exit")
        self.exAnimator:Update(0)
        return
    end

    if self.last_show_type == 0 then        
        self.exAnimator:Play("GameExNode_Into")  
        self.exAnimator:Update(0)
    end

    if string.find(src_name, "plate_") then
        if src_name ~= self.show_poster_plate then
            local lan_code = LocalizationUtil.GetLanguageCode()
            if lan_code == "en" or lan_code == "ko" then
                src_name = src_name.."_"..lan_code
            else
                src_name = src_name.."_chscnjp"
            end
            elemBinder.gameDirectionImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DiscusstionPoster",src_name)
            self.show_poster_plate = src_name
        end
        self.last_show_type = 1
        self:SetActiveDirection(true)
    else
        if src_name ~= self.show_poster_table then
            local lan_code = LocalizationUtil.GetLanguageCode()
            if lan_code == "en" or lan_code == "ko" then
                src_name = src_name.."_2D_"..lan_code
            else
                src_name = src_name.."_2D_chscnjp"
            end
            elemBinder.gameTableImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DiscusstionPoster",src_name)
            self.show_poster_table = src_name
        end
        self.last_show_type = 2
        self:SetActiveTable(true)
    end
end

function M:SetRoles(cfg)
    local elemBinder = self.elemBinder
    if cfg.east then
       self:RefreshRoles(elemBinder.tableRoles,cfg)
       self:RefreshRoles(elemBinder.dirRoles,cfg)
    else
        for idx,go in pairs(elemBinder.tableRoles or {}) do
            go:SetActive(false)
        end
        for idx,go in pairs(elemBinder.dirRoles or {}) do
            go:SetActive(false)
        end
    end
end

function M:RefreshRoles(binder,cfg)
    local last_idx = cfg.east - 1
    for i = 0,3 do
        last_idx = last_idx + 1
        if last_idx > 4 then
            last_idx = 1
        end
        local go = binder[last_idx]
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.head.sprite = UIHelper.LoadHeadSimple(cfg.seat[i + 1],0,0, self.uiResLoaderCmptCache)
    end
end

function M:Destroy()

end

return M