
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class()

local ActionConfig = {

    [EMjActionType.ActionCheck] = { --跳过
        color = Color.New(104 / 255,152 / 255,188 / 255,1),
        name = "ai_study_review_ai_pass",
        card = 0,
    },
    [EMjActionType.ActionOutCard] = {--打牌
        color = Color.New(104 / 255,152 / 255,188 / 255,1),
        name = "ai_study_review_ai_discard",
        card = 1,
    },
    [EMjActionType.ActionYouChi] = {--右吃
        color = Color.New(30 / 255,187 / 255,83 / 255,1),
        name = "ai_study_chi",
        card = 2,
    },
    [EMjActionType.ActionZhongChi] = {--中吃
        color = Color.New(30 / 255,187 / 255,83 / 255,1),
        name = "ai_study_chi",
        card = 2,
    },
    [EMjActionType.ActionZuoChi] = {--左吃
        color = Color.New(30 / 255,187 / 255,83 / 255,1),
        name = "ai_study_chi",
        card = 2,
    },
    [EMjActionType.ActionPeng] = {--碰
        color = Color.New(9 / 255,178 / 255,234 / 255,1),
        name = "ai_study_peng",
        card = 2,
    },
    [EMjActionType.ActionAnGang] = { --暗杠
        color = Color.New(182 / 255,104 / 255,255 / 255,1),
        name = "ai_study_gang",
        card = 1,
    },
    [EMjActionType.ActionMingGang] = {--明杠
        color = Color.New(182 / 255,104 / 255,255 / 255,1),
        name = "ai_study_gang",
        card = 1,
    },
    [EMjActionType.ActionBuGang] = { --补杠
        color = Color.New(182 / 255,104 / 255,255 / 255,1),
        name = "ai_study_gang",
        card = 1,
    },
    [EMjActionType.ActionChiHu] = { --荣和
        color = Color.New(252 / 255,100 / 255,175 / 255,1),
        name = "ai_study_overview_title1_table_ron",
        card = 1,
    },
    [EMjActionType.ActionZiMo] = { --自摸
        color = Color.New(252 / 255,100 / 255,175 / 255,1),
        name = "ai_study_overview_title1_table_Tsumo",
        card = 1,
    },
    [EMjActionType.ActionLiZhi] = { --立直
        color = Color.New(250 / 255,180 / 255,1 / 255,1),
        name = "ai_study_overview_title1_table_riichi",
        card = 0,
    },
    [EMjActionType.ActionEndGame] = { --九种九牌
        color = Color.New(104 / 255,152 / 255,188 / 255,1),
        name = "ai_study_overview_title1_table_ryuukyoku",
        card = 0,
    },
    [EMjActionType.ActionPullNorth] = { --拔北
        color = Color.New(252 / 255,100 / 255,175 / 255,1),
        name = "study_lexicon_title_dictionary_9",
        card = 1,
    },
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.cur_action = nil
    self.is_pc = not csharp.Application.isMobilePlatform
    self.card_face_id = 26001
    self.list_data = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.action_list_view = SimpleListView.new(elemsBinder.content, elemsBinder.actionItem, self.OnInitActionItem, self.OnUpdateActionItem, self)
end

function M:InitEvent()
    
end

function M:SetCardFaceId(id)
    self.card_face_id = id
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetCurActionType()
    return self.cur_action
end


function M:OnInitActionItem(item_info)
   local elemsBinder = item_info.elemsBinder

   if self.is_pc then
      UITools.AddSelfOnPointerEnterHandle(self, elemsBinder.go, self.OnClickActionItem,item_info)
      UITools.AddSelfOnPointerExitHandle(self, elemsBinder.go, self.OnClickExitItem,item_info)

   else
      UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickActionItem, item_info)
   end
end

function M:OnUpdateActionItem(item_info, data, data_idx)
    local cfg = ActionConfig[data.actionType]
    if cfg == nil then
        return
    end
    local elemsBinder = item_info.elemsBinder
    local lan_name = i18NStr[cfg.name] and i18NStr[cfg.name] or cfg.name
    elemsBinder.actionName.text = lan_name
    elemsBinder.actionName.color = cfg.color
    for k,img in pairs(elemsBinder.flags or {}) do
        if cfg.card >= k then
            local flag = data.cards[k]
            if flag then
                img.transform.parent.gameObject:SetActive(true)
                --加载牌
                if GameHelper.IsBaiBan(flag) then
                    img.gameObject:SetActive(false)
                else
                    img.gameObject:SetActive(true)
                    local path = EnumDefine.AtlasName.Cards.."/card_"..self.card_face_id
                    img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag))
                end
            else
                img.transform.parent.gameObject:SetActive(false)
            end
            
        else
            img.transform.parent.gameObject:SetActive(false)
        end
    end
    elemsBinder.bg:SetActive(data_idx % 2 == 0)
    elemsBinder.actionNum.text = data_idx    
end

function M:OnClickActionItem(go,item_info)
    local data = item_info.data
    local elemsBinder = self.elemsBinder
    local pos = go.transform.position
    local aim_trans =  elemsBinder.rcNode.transform
    aim_trans.position = pos
    local acpos = elemsBinder.rcNodeRtf.anchoredPosition
    acpos.x = acpos.x - 160
    elemsBinder.rcNodeRtf.anchoredPosition = acpos
    elemsBinder.rcNode:SetActive(true)
    elemsBinder.rcVal.text = data.pValue
end

function M:OnClickExitItem()
    local elemsBinder = self.elemsBinder
    elemsBinder.rcNode:SetActive(false)
end

function M:HideRecNode()
    local elemsBinder = self.elemsBinder
    elemsBinder.rcNode:SetActive(false)
end

function M:UpdateActions(actions,target_idx,is_same)
    self.list_data = actions
    self.action_list_view:UpdateListData(actions)
    --设置Top
    local elemsBinder = self.elemsBinder
    if #actions > 0 then
        local color = is_same and "52fa0b" or "faf10b" 
        elemsBinder.stepTxt.text = string.format("<color=#%s>#%s</color>/%s",color,target_idx,#actions)
    else
        elemsBinder.stepTxt.text = "--"
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = i18NStr.ai_study_review_my_choice_among_ai
    if self.list_data  then
        self.action_list_view:ReloadDatas()
    end
end

function M:Destroy()

end

return M