--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.level          = nil
    self.random_list    = {}
    self.itemEles       = {}
    self.refresh_times  = 0
    self.refresh_items  = false
    for _,go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.itemEles,ele)
    end
    self.total_arms = {}
    self.total_attrs = {}
    self.greyMat = uiElemsBinder.greyImg.material
end

function M:OnShow(level,random_list,refresh_count,total_arms,total_attrs)

    self.level  = level
    self.random_list = random_list 
    self.refresh_times = refresh_count
    self.total_attrs = total_attrs
    self.total_arms = total_arms
    self:RefreshTimes()
    self:RefreshItems()
end

function M:OnRefresh(level,random_list,refresh_count)
    self.random_list = random_list
    self:RefreshItems()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.refreshBtn, self.OnClickRefresh)
    UITools.AddSelfClickHandle(self, uiElemsBinder.menuBtn, self.OnClickMenu)
    for k,ele in pairs(self.itemEles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItem,k)
    end 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshTimes()
    local uiElemsBinder = self.uiElemsBinder
    if self.refresh_times <= 0 then
        uiElemsBinder.refreshNum.gameObject:SetActive(false)
        uiElemsBinder.refreshBtnImg.material = self.greyMat
        uiElemsBinder.icon.material = self.greyMat
        uiElemsBinder.refreshBtn:SetActive(false)
    else
        uiElemsBinder.refreshNum.text = math.floor(self.refresh_times)
        uiElemsBinder.refreshBtnImg.material = nil
        uiElemsBinder.icon.material = nil
        uiElemsBinder.refreshBtn:SetActive(true)
    end
end

function M:GetAttrInArms(attr_id)
    local res = {}
    for k,v in pairs(self.total_arms or {}) do
        if v.evo == attr_id then
            table.insert(res,v.id)
        end
    end
    return res
end

function M:GetArmInAttrs(evo)
    local back_list = {}
    for k,v in pairs(self.total_attrs or {}) do
        if v.id == evo then
            table.insert(back_list,v.id)
        end
    end
    return back_list
end

function M:RefreshItems()

    for i = #self.random_list + 1,#self.itemEles do
        local ele = self.itemEles[i]
        ele.go:SetActive(false)
    end

    for idx,v in pairs(self.random_list or {} ) do
        local ele = self.itemEles[idx]
        if v.type == 2 then
            --属性
            local sm = RogueLikeHelper.GetAttrSm(v.val)
            if sm then
                local sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(v.val)
                ele.icon.sprite = sprite
                ele.name.text = i18NStr[sm.name]
                ele.desc.text = i18NStr[sm.desc]
                ele.arrow:SetActive(true)
                ele.valOld.text = v.old_val
                ele.valNew.text = v.new_val
            end             
            
            ele.frameImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item1_image_tips_red_frame")
            ele.nameBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item1_image_lv_frame_blue")
            ele.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item1_image_frame_prop")
            local arm_ids = self:GetAttrInArms(v.val)
            if #arm_ids > 0 then
                for i = 1,5 do
                    local go = ele.items[i]
                    local img = ele.ups[i]
                    local id = arm_ids[i]
                    if id then
                        go:SetActive(true)
                        img.sprite = self.uiResLoaderCmptCache:LoadRogueLikeArmIcon(id)
                    else
                        go:SetActive(false)
                    end
                end    
                ele.frame:SetActive(true)
            else
                ele.frame:SetActive(false)
            end

            if v.is_new then
                ele.subName.text = "New"
            else
                ele.subName.text = "Lv."..v.level
            end

            local color = Color.New(122 / 255,131 / 255,173 / 255,1)
            ele.desc.color = color
            ele.line2:SetActive(false)
            ele.line:SetActive(true)

            ele.upTag2:SetActive(false)
            ele.upTag:SetActive(false)

        elseif v.type == 1 then
            --武器    
            local sprite = self.uiResLoaderCmptCache:LoadRogueLikeArmIcon(v.val)
            local arm_name,arm_des =  RogueLikeHelper.GetArmNameAndDesc(v.val)
            ele.icon.sprite = sprite
            if v.evoup then
                ele.upTag2:SetActive(true)
                ele.upTag:SetActive(true)
            else
                ele.upTag2:SetActive(false)
                ele.upTag:SetActive(false)
            end
            ele.frameImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item2_image_tips_red_frame")

            ele.nameBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item2_image_lv_frame_red")
            ele.desc.text = arm_des
            ele.name.text = arm_name
            ele.valOld.text = ""
            ele.valNew.text = ""
            ele.arrow:SetActive(false)
            if v.is_new then
                ele.subName.text = "New"
            else
                ele.subName.text = "Lv."..v.level
            end
            ele.line2:SetActive(true)
            ele.line:SetActive(false)
            local attr_ids = self:GetArmInAttrs(v.evo)

            if #attr_ids > 0 then
                ele.frame:SetActive(true)
                for i = 1,5 do
                    local go = ele.items[i]
                    local img = ele.ups[i]
                    local id = attr_ids[i]
                    if id then
                        go:SetActive(true)
                        img.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(id)
                    else
                        go:SetActive(false)
                    end
                end
            else
                ele.frame:SetActive(false)
            end

            local color = Color.New(155 / 255,134 / 255,152 / 255,1)
            ele.desc.color = color



            ele.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item2_image_frame_weapon")
        else
            
            local name,desc = RogueLikeHelper.GetGoodsNameAndDes(v.val)
            ele.frameImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item1_image_tips_red_frame")
            ele.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item1_image_frame_prop")
            local sprite = self.uiResLoaderCmptCache:LoadRogueLikeGoodsIcon(v.val)
            ele.nameBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeGoodsSelect","center_item1_image_lv_frame_blue")
            ele.icon.sprite = sprite
            ele.frame:SetActive(false)
            ele.name.text = name
            ele.desc.text = desc
            ele.subName.text = v.count
            ele.attNode:SetActive(false)
            ele.line2:SetActive(false)
            ele.line:SetActive(true)
            ele.upTag2:SetActive(false)
            ele.upTag:SetActive(false)
        end
    end
end

function M:OnClickRefresh()
    if self.refresh_times <= 0 then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    self.refresh_times = self.refresh_times - 1
    self:RefreshTimes()
    Event.Brocast(InternalEvt.roguelike_select_refresh)
end

function M:OnClickMenu()
    UIHelper.ShowView(UIViewDef.RogueLikeGameArmUp)
end

--function M:OnClickClose()
--    Event.Brocast(InternalEvt.roguelike_keep_going)
--    self:Close()
--end

function M:OnClickItem(go,idx)
    local data = self.random_list[idx]
    Event.Brocast(InternalEvt.roguelike_select_item,data)
    Event.Brocast(InternalEvt.roguelike_keep_going)
    self.refresh_items = true
    self:Close()
end

function M:OnClose()
    if self.refresh_items then
        Event.Brocast(InternalEvt.roguelike_arm_update)
    end
end

--界面销毁
function M:OnDestroy()

end

return M
