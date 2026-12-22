--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/10/17 14:47:37
    Comment     : 台麻风位
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"

local M          = class(UIViewBase)


local tab_clolors = {
    Color.New(255 / 255, 255 / 255, 255 / 255, 1),
    Color.New(209 / 255, 225 / 255, 246 / 255, 1),
}

local menus_1 = {
    {
        name = "TAI_MAHJONG_RULES_TITLE1",
        display = {
            {
                content = "TAI_MAHJONG_RULES_TITLE1_TEXT1"
            },
            {
                space = true,
            },
            {
                content = "TAI_MAHJONG_RULES_TITLE1_TEXT2"
            }
        }
    },
    {
        name = "TAI_MAHJONG_RULES_TITLE2",
        display = {
            {
                content = "TAI_MAHJONG_RULES_TITLE2_TEXT1"
            },
            {
                space = true,
            },
            {
                content = "TAI_MAHJONG_RULES_TITLE2_TEXT2"
            },
            {
                space = true,
            },
            {
                content = "TAI_MAHJONG_RULES_TITLE2_TEXT3"
            },
            {
                space = true,
            },
            {
                content = "TAI_MAHJONG_RULES_TITLE2_TEXT4"
            }
        }
    },
    {
        name = "TAI_MAHJONG_RULES_TITLE3",
        display = {
            {
                title = "TAI_MAHJONG_RULES_TITLE3_SUBTITLE1",
                content = "TAI_MAHJONG_RULES_TITLE3_TEXT1"
            },
            {
                space = true,
            },
            {
                title = "TAI_MAHJONG_RULES_TITLE3_SUBTITLE3",
                content = "TAI_MAHJONG_RULES_TITLE3_TEXT3"
            },
        }
    },
    {
        name = "TAI_MAHJONG_RULES_TITLE4",
        display = {
            {
                image = "pic_table_units",
            },
        }
    }
}


local menus_2 = {
    {
        name = "TAI_MAHJONG_TAILIST_TITLE1",
        display = {
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE1",
                mult = {
                    content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT1",
                    desc = "TAI_MAHJONG_TAILIST_TITLE1_TEXT1_1",
                    tb = 2,
                    img = "Wind_disk",
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE2",
                mult = {
                    content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT2",
                    desc = "TAI_MAHJONG_TAILIST_TITLE1_TEXT2_1",
                    tb = 1,
                    img = "Wind_disk"
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE3",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT3",
                    cards = {33,33,34,34,35,35,4,5,6,21,22,23,25,25,113,113,"space",113}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE4",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT4",
                    cards = {"dong",161,169,"space","nan",163,171,"space","xi",165,173,"space","bei",167,175}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE5",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT5",
                    cards = {161,163,165,167,"space",169,171,173,175}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE6",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT6",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE7",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT7",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE8",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT8",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE9",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT9",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE10",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT10",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE11",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT11",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE12",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT12",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE13",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT13",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE1_SUBTITLE14",
                content = "TAI_MAHJONG_TAILIST_TITLE1_TEXT14",
            },
        }
    },
    {
        name = "TAI_MAHJONG_TAILIST_TITLE2",
        display = {
            {
                title = "TAI_MAHJONG_TAILIST_TITLE2_SUBTITLE1",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE2_TEXT1",
                    cards = {33,34,35,"mini_space",97,97,97,"mini_space",24,24,24,"mini_space",3,4,5,"mini_space",20,21,22,"mini_space",1,"mini_space",1}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE2_SUBTITLE2",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE2_TEXT2",
                    cards = {33,33,35,36,37,1,2,3,5,6,7,18,19,20,23,24,"space",25}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE2_SUBTITLE3",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE2_TEXT3",
                    cards = {2,2,35,35,35,39,39,39,6,6,6,17,18,19,24,25,"space",23}
                }
            },
        }
    },
    {
        name = "TAI_MAHJONG_TAILIST_TITLE3",
        display = {
            {
                title = "TAI_MAHJONG_TAILIST_TITLE3_SUBTITLE1",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE3_TEXT1",
                    cards = {33,33,34,34,35,35,4,5,6,129,129,129,145,145,113,113,"space",113}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE3_SUBTITLE2",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE3_TEXT2",
                    cards = {65,65,65,145,145,145,3,4,5,6,6,6,7,7,7,1,"space",1}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE3_SUBTITLE3",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE3_TEXT3",
                    cards = {1,1,2,2,2,81,81,81,"mini_space",24,24,24,"mini_space",35,35,35,"mini_space",17,17,"mini_space",17}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE3_SUBTITLE4",
                content = "TAI_MAHJONG_TAILIST_TITLE3_TEXT4",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE3_SUBTITLE5",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE3_TEXT5",
                    cards = {1,1,2,2,2,81,81,81,24,24,24,35,35,35,"mini_space",17,17,"mini_space",17}
                }
            },
        }
    },
    {
        name = "TAI_MAHJONG_TAILIST_TITLE4",
        display = {
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE1",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT1",
                    cards = {161,163,165,167,169,171,173,175}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE2",
                content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT2",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE3",
                content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT3",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE4",
                content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT4",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE5",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT5",
                    cards = {33,33 ,34,35,36, 34,35,36, 37,38,39, 37,38,39, 41,41, "space",41}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE7",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT7",
                    cards = {97,97,49,49,49,65,65,65,81,81,81,1,1,1,35,36,"space",34}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE8",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT8",
                    cards = {1,1,34,35,36,34,35,36,113,113,113,129,129,129,145,145,"space",145}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE9",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT9",
                    cards = {1,1,34,34,34,36,36,36,22,22,22,5,5,5,113,113,"space",113}
                }
            },
            
        }
    },
    {
        name = "TAI_MAHJONG_TAILIST_TITLE5",
        display = {
            {
                title = "TAI_MAHJONG_TAILIST_TITLE5_SUBTITLE1",
                content = "TAI_MAHJONG_TAILIST_TITLE5_TEXT1",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE5_SUBTITLE2",
                content = "TAI_MAHJONG_TAILIST_TITLE5_TEXT2",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE5_SUBTITLE3",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE5_TEXT3",
                    cards = {1,1,49,49,49,65,65,65,81,81,81,97,97,97,35,36,"space",34}
                }
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE4_SUBTITLE6",
                card_ct = {
                    content = "TAI_MAHJONG_TAILIST_TITLE4_TEXT6",
                    cards = {113,113,49,49,49,65,65,65,81,81,81,129,129,129,145,145,"space",145}
                }
            },
        }
    },
    {
        name = "TAI_MAHJONG_TAILIST_TITLE6",
        display = {
            {
                title = "TAI_MAHJONG_TAILIST_TITLE6_SUBTITLE1",
                content = "TAI_MAHJONG_TAILIST_TITLE6_TEXT1",
            },
            {
                title = "TAI_MAHJONG_TAILIST_TITLE6_SUBTITLE2",
                content = "TAI_MAHJONG_TAILIST_TITLE6_TEXT2",
            },
        }
    }
}



function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.taiwanMahjongModel = GameModules.ModelMgr:GetModel(EModelType.TaiwanMahjongModel)
    self.header_tabs =  MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.tab_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.tabItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self)
    self.select_idx = 1
    self.select_tab = 0
    self.content_tmp_go = uiElemsBinder.contentTmp
    self.title_tmp_go = uiElemsBinder.titleTmp
    self.container = uiElemsBinder.container
    self.space_tmp_go = uiElemsBinder.spaceTemp
    self.img_tmp_go = uiElemsBinder.imageTmp
    self.mult_tmp_go = uiElemsBinder.multContentTmp
    self.card_ct_tmp_go = uiElemsBinder.cardContentTmp
    self.card_tmp_go = uiElemsBinder.cardTemp
    self.card_space_tmp_go = uiElemsBinder.cardSpaceTmp
    self.feng_tmp_go  = uiElemsBinder.fengTemp
    self.mini_space_tmp_go = uiElemsBinder.miniSpaceTemp

    self.select_color = Color.New(88 / 255,140 / 255,191 / 255,1)
    self.default_color = Color.New(1,1,1,1) 
    self.title_list = {}
    self.content_list = {}
    self.space_list = {}
    self.img_list = {}
    self.mult_list = {}
    self.card_list = {}
    self.card_space_list = {}
    self.card_ct_list = {}
    self.feng_list = {}
    self.mini_space_list = {}
end


function M:OnShow(way)

    if way == 1 then
        CommonHelper.GameFlowLog("tai_mahjong_homepage_information_click")
    else
        CommonHelper.GameFlowLog("tai_mahjong_game_information_click")
    end
    local root_idx,_ = self.taiwanMahjongModel:GetCache()
    self:OnTabChange(root_idx)

    local show_config = menus_1
    if root_idx == 2 then
        show_config = menus_2
    end
    self.header_tabs:SetSelect(root_idx)
    self.tab_list:UpdateListData(show_config)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil 
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnTabChange(idx,pre_idx)
    if self.select_tab == idx then
        return
    end

    if idx == 1 then
        CommonHelper.GameFlowLog("tai_mahjong_information_rules_click")
    else
        CommonHelper.GameFlowLog("tai_mahjong_information_tai_click")
    end
    self.select_tab = idx
    local menu_list = idx == 1 and menus_1 or menus_2
    local root_idx,sub_idx = self.taiwanMahjongModel:GetCache()

    if root_idx == idx then
        self.select_idx = sub_idx
    else
        self.select_idx = 1
    end  
    self.taiwanMahjongModel:SetCache(idx,self.select_idx)
    self.tab_list:UpdateListData(menu_list)
    self:RefreshContent()
end

function M:OnInitMenuItem(item_info)
    
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickMenuTab, item_info)
end


function M:OnUpdateMenuItem(item_info, data)
    local elemsBinder = item_info.elemsBinder
    local is_select = self.select_idx == item_info.data_idx
    elemsBinder.select:SetActive(is_select)
    local color = is_select and self.select_color or self.default_color
    elemsBinder.name_txt.color = color
    elemsBinder.name_txt.text = i18NStr[data.name]
end

function M:OnClickMenuTab(go,item_info)
    self.select_idx = item_info.data_idx
    self.tab_list:ReloadDatas()
    self:RefreshContent()
    self.taiwanMahjongModel:SetCache(self.select_tab,self.select_idx)
end



function M:RefreshContent()
    --
    local uiElemsBinder = self.uiElemsBinder
    local empty_suffix = "       "
    for k,v in pairs(self.title_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.content_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.space_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.img_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.mult_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.card_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.card_space_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.card_ct_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.feng_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.mini_space_list or {}) do
        v.transform.parent = uiElemsBinder.free
        v:SetActive(false)
    end

    local configs = self.select_tab == 1 and menus_1 or menus_2
    local show_config = configs[self.select_idx]
    if show_config == nil then
        return
    end

    --显示
    local title_idx = 0
    local content_idx = 0
    local space_idx = 0
    local img_idx = 0
    local mult_idx = 0
    local card_ct_idx = 0
    local card_idx = 0
    local card_sp_idx = 0
    local feng_idx = 0 
    local mini_sp_idx = 0
    for k,item in ipairs(show_config.display or {}) do

        if item.title then
           title_idx = title_idx + 1
           local go = self:GetOrCreateTitle(title_idx)
           local ele = CommonHelper.GetUIElemBinder(go)
           ele.content.text = i18NStr[item.title]
           go.transform.parent = self.container
           go:SetActive(true)
        end
        if item.content then
            content_idx = content_idx + 1
            local go = self:GetOrCreateContent(content_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.content.text = i18NStr[item.content]..empty_suffix
            go.transform.parent = self.container
            go:SetActive(true)

            local rtf = go:GetComponent("RectTransform")
            csharp.Util.ForceRebuildLayoutImmediate(rtf)
        end

        if item.space then
            space_idx = space_idx + 1
            local go = self:GetOrCreateSpace(space_idx)
            go.transform.parent = self.container
            go:SetActive(true)
        end

        if item.image then
            img_idx = img_idx + 1
            local go = self:GetOrCreateImage(img_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            local sprite = LocalizationUtil.GetLanSprite(item.image, "TaiwanGameEnter", self.uiResLoaderCmptCache)
            ele.image.sprite = sprite
            ele.image:SetNativeSize()
            go.transform.parent = self.container
            go:SetActive(true)
        end

        if item.mult then
            mult_idx = mult_idx + 1
            local go = self:GetOrCreateMultContent(img_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            go.transform.parent = self.container
            ele.content.text = i18NStr[item.mult.content]

            if item.mult.tb == 1 then
                ele.gametb:SetActive(true)
                ele.gametb2:SetActive(false)
                ele.desc.text = i18NStr[item.mult.desc]
            else
                ele.gametb2:SetActive(true)
                ele.gametb:SetActive(false)
                ele.desc2.text = i18NStr[item.mult.desc]
            end

            if item.mult.img then
                local spr =  LocalizationUtil.GetLanSprite(item.mult.img,"TaiwanGameEnter", self.uiResLoaderCmptCache)
                ele.image.sprite =spr
                ele.image2.sprite =spr
            end

            go:SetActive(true)

            local rtf = go:GetComponent("RectTransform")
            csharp.Util.ForceRebuildLayoutImmediate(rtf)
        end

        if item.card_ct then
            local cfg = item.card_ct
            card_ct_idx = card_ct_idx + 1
            local go = self:GetOrCreateCardContent(card_ct_idx)
            local elemsBinder = CommonHelper.GetUIElemBinder(go)
            go.transform.parent = self.container
            go:SetActive(true)
            elemsBinder.content.text = i18NStr[cfg.content]
            local rtf = elemsBinder.handsRoot
            for _,flag in pairs(cfg.cards or {}) do
                if flag == "space" then
                            --space 
                    card_sp_idx = card_sp_idx + 1
                    local card_space = self:GetOrCreateCardSpace(card_sp_idx)
                    card_space:SetActive(true)
                    card_space.transform.parent = rtf

                elseif flag == "mini_space" then
                    mini_sp_idx = mini_sp_idx + 1
                    local mini_space = self:GetOrCreateMiniSpace(mini_sp_idx)
                    mini_space:SetActive(true)
                    mini_space.transform.parent = rtf

                elseif flag == "dong" or flag == "nan" or flag == "xi" or flag == "bei" then
                    feng_idx = feng_idx + 1
                    local feng = self:GetOrCreateFeng(feng_idx)
                    local ele = CommonHelper.GetUIElemBinder(feng)
                    local sprite = LocalizationUtil.GetLanSprite("bao_changfeng_"..flag, "TaiwanTable", self.uiResLoaderCmptCache)
                    ele.image.sprite = sprite
                    feng:SetActive(true)
                    feng.transform.parent = rtf
                else
                    card_idx = card_idx + 1
                    local card = self:GetOrCreateCard(card_idx)
                    card.transform.parent = rtf
                    card:SetActive(true)
                    UIHelper.ShowCardFlag(card, flag, self.uiResLoaderCmptCache,14001,26001)
                end
            end
            local rtf = go:GetComponent("RectTransform")
            csharp.Util.ForceRebuildLayoutImmediate(rtf)
        end
    end
    uiElemsBinder.contentView.verticalNormalizedPosition = 1
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.container)
end



function M:GetOrCreateTitle(idx)

    local uiElemsBinder = self.uiElemsBinder
    local aim_go = self.title_list[idx]
    if aim_go == nil then
        aim_go = FunctionUtil.newObject(self.title_tmp_go, self.container)
        table.insert(self.title_list,aim_go)
    end
    return aim_go
end


function M:GetOrCreateContent(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.content_list[idx]
    if aim_go == nil then
        aim_go = FunctionUtil.newObject(self.content_tmp_go, self.container)
        table.insert(self.content_list,aim_go)
    end
    return aim_go
end


function M:GetOrCreateSpace(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.space_list[idx]
    if aim_go == nil then
        aim_go = FunctionUtil.newObject(self.space_tmp_go, self.container)
        table.insert(self.space_list,aim_go)
    end
    return aim_go
end

function M:GetOrCreateImage(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.img_list[idx]
    if aim_go == nil then
        aim_go = FunctionUtil.newObject(self.img_tmp_go, self.container)
        table.insert(self.img_list,aim_go)
    end
    return aim_go
end

function M:GetOrCreateMultContent(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.mult_list[idx]
    if aim_go == nil then
        aim_go = FunctionUtil.newObject(self.mult_tmp_go, self.container)
        table.insert(self.mult_list,aim_go)
    end
    return aim_go
end

function M:GetOrCreateCardContent(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.card_ct_list[idx]
    if aim_go == nil then
        aim_go = FunctionUtil.newObject(self.card_ct_tmp_go, self.container)
        table.insert(self.card_ct_list,aim_go)
    end
    return aim_go
end

function M:GetOrCreateCard(idx)

    local uiElemBinder = self.uiElemsBinder
   local aim_go = self.card_list[idx]
   if aim_go == nil then
       aim_go = FunctionUtil.newObject(self.card_tmp_go, self.container)
       table.insert(self.card_list,aim_go)
   end
   return aim_go
end

function M:GetOrCreateCardSpace(idx)
   local uiElemBinder = self.uiElemsBinder
   local aim_go = self.card_space_list[idx]
   if aim_go == nil then
       aim_go = FunctionUtil.newObject(self.card_space_tmp_go, self.container)
       table.insert(self.card_space_list,aim_go)
   end
   return aim_go
end

function M:GetOrCreateFeng(idx)

    local uiElemBinder = self.uiElemsBinder
   local aim_go = self.feng_list[idx]
   if aim_go == nil then
       aim_go = FunctionUtil.newObject(self.feng_tmp_go, self.container)
       table.insert(self.feng_list,aim_go)
   end
   return aim_go
end

function M:GetOrCreateMiniSpace(idx)
    
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.mini_space_list[idx]
    if aim_go == nil then
        aim_go = FunctionUtil.newObject(self.mini_space_tmp_go, self.container)
        table.insert(self.mini_space_list,aim_go)
    end
    return aim_go
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    self.header_tabs:UpdateName({
        i18NStr.TAI_MAHJONG_RULES_TAB,
        i18NStr.TAI_MAHJONG_TAILIST_TAB
    })
end

return M
