--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/8/19 14:47:37
    Comment     : SGGuide
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)

local main_guide = {
    [1] = {
        spr = "mian_pic_1",
        lan = true,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_main_1"
    },
    [2] = {
        spr = "mian_pic_2",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_main_2"
    },
    [3] = {
        spr = "mian_pic_3",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_main_3"
    },
    [4] = {
        spr = "mian_pic_4",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_main_4"
    },
}

local walk_guide = {
    [1] = {
        spr = "mian_pic_1",
        lan = true,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_main_1"
    },
    [2] = {
        spr = "pic_2",
        lan = false,
        des = "sg_activity_tips_exp_1",
        pos = {x = -185,y = 62},
        ex1 = "sg_activity_tips_exp_2",
        ex2 = "sg_activity_tips_exp_3",
    },
    [3] = {
        spr = "pic_3",
        lan = false,
        pos = {x = 0,y = 82},
        des = "sg_activity_tips_exp_3",
        name1 = "sg_activity_tips_exp_5",
        name2 = "sg_activity_tips_exp_6",
        name3 = "sg_activity_tips_exp_7",
        name4 = "sg_activity_tips_exp_8",
        subtip = "sg_activity_tips_exp_9",
    },
    [4] = {
        spr = "pic_4",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_exp_10"
    },
}

local game_guide = {
    [1] = {
        spr = "game_pic_1",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_grab_1"
    },
    [2] = {
        spr = "game_pic_2",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_grab_2"
    },
    [3] = {
        spr = "game_pic_3",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_grab_text_renew",
        infos = {

            {
                pos = {x = -384, y = -53,z = 0},
                name = "sg_activity_grab_tips_name_2",
                score = "sg_activity_grab_tips_score_2",
                reward = "sg_activity_grab_tips_time_2",
                feve = "sg_activity_grab_tips_fever_2",
            },
            {
                pos = {x = -1, y = -53,z = 0},
                name = "sg_activity_grab_tips_name_3",
                score = "sg_activity_grab_tips_score_3",
                reward = "sg_activity_grab_tips_time_3",
                feve = "sg_activity_grab_tips_fever_3",
            },
            {
                pos = {x = 382, y = -53,z = 0},
                name = "sg_activity_grab_tips_name_4",
                score = "sg_activity_grab_tips_score_4",
                reward = "sg_activity_grab_tips_time_4",
                feve = "sg_activity_grab_tips_fever_4",
            }
        }
    },
    [4] = {
        spr = "game_pic_4",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_grab_tips_item_renew",
        infos = {

            {
                pos = {x = -497, y = -53,z = 0},
                name = "sg_activity_grab_tips_name_1",
                score = "sg_activity_grab_tips_score_1",
                reward = "sg_activity_grab_tips_time_1",
                feve = "sg_activity_grab_tips_fever_1",
            },
            {
                pos = {x = -167, y = -53,z = 0},
                name = "sg_activity_grab_tips_name_7",
                score = "sg_activity_grab_tips_score_7",
                reward = "sg_activity_grab_tips_time_7",
                feve = "sg_activity_grab_tips_fever_7",
            },
            {
                pos = {x = 167, y = -53,z = 0},
                name = "sg_activity_grab_tips_name_6",
                score = "sg_activity_grab_tips_score_6",
                reward = "sg_activity_grab_tips_time_6",
                feve = "sg_activity_grab_tips_fever_6",
            },
            {
                pos = {x = 492, y = -53,z = 0},
                name = "sg_activity_grab_tips_name_5",
                score = "sg_activity_grab_tips_score_5",
                reward = "sg_activity_grab_tips_time_5",
                feve = "sg_activity_grab_tips_fever_5",
            }
        }
    },
    [5] = {
        spr = "game_pic_5",
        lan = false,
        pos = {x = 0,y = 58},
        des = "sg_activity_tips_grab_4"
    },
}


function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.dots = {}
    self.cur_idx = 1
    self.maxPage = 0
    self.call_back = nil
    self.guide_type = nil
end

function M:OnShow(guide_type,call_back)
    local uiElemsBinder = self.uiElemsBinder
    self.guide_type = guide_type
    self.call_back = call_back
    if guide_type == 1 then
        self.guide_list_view:UpdateListData(main_guide)
        self.maxPage = #main_guide
        CommonHelper.GameFlowLog("activity_sg_cpm_info_display")
    elseif guide_type == 2 then
        self.guide_list_view:UpdateListData(walk_guide)
        self.maxPage = #walk_guide
        CommonHelper.GameFlowLog("activity_sg_cpm_grid_info_display")
    else
        self.guide_list_view:UpdateListData(game_guide)
        self.maxPage = #game_guide
        CommonHelper.GameFlowLog("activity_sg_cpm_game_info_display")
    end
    uiElemsBinder.title.text = string.format(i18NStr.sg_activity_tips_game_title,self.cur_idx)
    self:RefreshInfo()
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)

    self.guide_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitGuide, self.OnUpdateGuide, self)
    self.guide_list_view:SetCenterOnFun(uiElemsBinder.swip, self.OnCenterOn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    Event.Brocast(InternalEvt.discuss_game_guide_close)

    if self.guide_type == 1 then
        CommonHelper.GameFlowLog("activity_sg_cpm_info_close")
    elseif self.guide_type == 2 then
        CommonHelper.GameFlowLog("activity_sg_cpm_grid_info_close") 
    elseif self.guide_type == 3 then
        CommonHelper.GameFlowLog("activity_sg_cpm_game_info_close") 
    end

end

function M:OnCenterOn(item_info, idx)
    self.cur_idx = idx
    self:RefreshInfo()
end


function M:OnInitGuide(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    return item_info
end

function M:OnUpdateGuide(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.lan then
        elemsBinder.poster.sprite = LocalizationUtil.GetLanSprite(data.spr,"ActivitySgTip", self.uiResLoaderCmptCache)
    else
        elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgTip",data.spr)
    end
    elemsBinder.poster:SetNativeSize()
    if data.name1 then
        elemsBinder.name1.text = i18NStr[data.name1]
    else
        elemsBinder.name1.text = ""
    end

    if data.name2 then
        elemsBinder.name2.text = i18NStr[data.name2]
    else
        elemsBinder.name2.text = ""
    end
    
    if data.name3 then
        elemsBinder.name3.text = i18NStr[data.name3]
    else
        elemsBinder.name3.text = ""
    end

    if data.name4 then
        elemsBinder.name4.text = i18NStr[data.name4]
    else
        elemsBinder.name4.text = ""
    end

    if data.ex1 then
        elemsBinder.exContent1.text = i18NStr[data.ex1]
    else
        elemsBinder.exContent1.text = ""
    end

    if data.ex2 then
        elemsBinder.exContent2.text = i18NStr[data.ex2]
    else
        elemsBinder.exContent2.text = ""
    end

    if data.subtip then
        elemsBinder.subTip.text = i18NStr[data.subtip]
    else
        elemsBinder.subTip.text = ""
    end
    if data.pos then
        local pos = Vector2.New(data.pos.x,data.pos.y)
        elemsBinder.posterRtf.anchoredPosition = pos
    else
        local pos = Vector2.New(0,58)
        elemsBinder.posterRtf.anchoredPosition = pos
    end


    if data.infos then
        for idx,go in pairs(elemsBinder.infos or {}) do

            local info_data = data.infos[idx]
            if info_data then
                go:SetActive(true)
                local ele =  CommonHelper.GetUIElemBinder(go)
                local pos = info_data.pos
                ele.rtf.anchoredPosition = Vector3.New(pos.x,pos.y,pos.z)
                ele.name.text = i18NStr[info_data.name]
                ele.score.text = i18NStr[info_data.score]
                ele.reward.text = i18NStr[info_data.reward]
                ele.feve.text = i18NStr[info_data.feve]
            else
               go:SetActive(false)
            end
        end

    else
        for k,go in pairs(elemsBinder.infos or {}) do
            go:SetActive(false)
        end
    end


    elemsBinder.content.text = i18NStr[data.des]
end

function M:OnClickLeft()
    if self.cur_idx >= 1  then
        self.cur_idx = self.cur_idx - 1
    end
    self.guide_list_view:SmoothScrollTo(self.cur_idx)
    self:RefreshInfo()
end

function M:OnClickRight()

    if self.cur_idx < self.maxPage then
        self.cur_idx = self.cur_idx + 1
    end
    self.guide_list_view:SmoothScrollTo(self.cur_idx)
    self:RefreshInfo()
end

function M:RefreshInfo()
    local uiElemsBinder = self.uiElemsBinder
    --刷新点
    if #self.dots <= 0 then
        for _, go in ipairs(uiElemsBinder.dots or {}) do
            if _ <= self.maxPage then
                go:SetActive(true)
                local ele = CommonHelper.GetUIElemBinder(go)
                table.insert(self.dots,ele)
            else
                go:SetActive(false)
            end
        end
    end

    for _, ele in pairs(self.dots or {}) do
        ele.select:SetActive(_ == self.cur_idx)
        ele.normal:SetActive(_ ~= self.cur_idx)
    end

    if self.cur_idx >= self.maxPage then
        uiElemsBinder.rightBtn:SetActive(false)
    else
        uiElemsBinder.rightBtn:SetActive(true)
    end

    if self.cur_idx <= 1 then
        uiElemsBinder.leftBtn:SetActive(false)
    else
        uiElemsBinder.leftBtn:SetActive(true)
    end
    uiElemsBinder.title.text = string.format(i18NStr.sg_activity_tips_game_title_2,self.cur_idx,self.maxPage)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
