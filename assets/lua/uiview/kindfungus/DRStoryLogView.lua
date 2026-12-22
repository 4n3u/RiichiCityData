--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/10/16 14:24:23
    Comment: 
]]
local Word  = require "UIView/KindFungus/Word"
local WdSpr = require "UIView/KindFungus/WdSpr"
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView.Common.UIListView"


local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.story_log_view = UIListView.new(uiElemsBinder.content, self.OnInitStoryItem, self.OnUpdateStoryItem, self)
    self.tmpTxtGo = uiElemsBinder.wordTmp
    self.tmpSprGo = uiElemsBinder.sprTmp
    self.story_config = nil
    self.word_list = {}
    self.spr_list = {}
end

function M:OnShow(story_config)
    self.story_config = story_config
    self.story_log_view:UpdateListData(self.story_config)
    self.story_log_view:ScrollTo(#self.story_config)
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

function M:OnDestroy()
 
end

function M:OnInitStoryItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateStoryItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local actor = data.actor_cfg
    local target_go = nil
    elemsBinder.grilNode:SetActive(false)
    elemsBinder.boyNode:SetActive(false)
    if actor.sex == 1 then
        target_go = elemsBinder.grilNode
    else
        target_go = elemsBinder.boyNode
    end
    local aimBinder = CommonHelper.GetUIElemBinder(target_go)
    aimBinder.go:SetActive(true)
    aimBinder.roleName.text = actor.name
    aimBinder.headIcon.sprite = actor.head
    if data.story_cfg then
        local cfg = data.story_cfg
        local content_str = i18NStr[cfg.say]
        content_str = string.gsub(content_str,"a2d2ff","000000")
        local has_spr_tag = string.find(content_str, "<sprite>")
        if has_spr_tag then
            aimBinder.content.text = ""
            aimBinder.contentWithSpr.gameObject:SetActive(true)
            local maxh = self:GenWordList(content_str,aimBinder.contentWithSpr,aimBinder.go)
            if maxh + 60 >= 90 then
                aimBinder.contentBgSmall:SetActive(false)
                aimBinder.contentBgBig:SetActive(true)
            else
                aimBinder.contentBgSmall:SetActive(true)
                aimBinder.contentBgBig:SetActive(false)
                target_go.transform.localPosition = cache_vec3:Set(0,-20,0)
            end
        else
            aimBinder.contentWithSpr.gameObject:SetActive(false)
            aimBinder.content.text = content_str
            csharp.Util.ForceRebuildLayoutImmediate(aimBinder.contentRtf)
            local rect = aimBinder.contentRtf.rect
            if rect.height >= 90 then
                aimBinder.contentBgSmall:SetActive(false)
                aimBinder.contentBgBig:SetActive(true)
            else
                aimBinder.contentBgSmall:SetActive(true)
                aimBinder.contentBgBig:SetActive(false)
                target_go.transform.localPosition = cache_vec3:Set(0,-20,0)
            end
        end
    else
        aimBinder.content.text = ""
    end
end

function M:GetWord(content)
    if content == nil then
        return
    end 
    local spr_name_list = {}
    local spr_tag = "<sprite>(.-)</sprite>"
    for spr,val in string.gmatch(content,spr_tag) do
        local item = { spr = spr }
        table.insert(spr_name_list,item)
    end

    local spr_content = string.gsub(content,spr_tag,"☢")
    local color_msg_list = {}
    local pattern_color = "<color=(.-)>(.-)</color>"
    for color, value in string.gmatch(spr_content,pattern_color) do
         local item = {color = color,content = value}
         table.insert(color_msg_list,item)
    end
     --替换
    local result_ec_color = string.gsub(spr_content,pattern_color,"✿")
    local size_msg_list = {}
    local pattern_size = "<size=(.-)>(.-)</size>"
    for size,value in string.gmatch(result_ec_color,pattern_size) do
        local item = {size = size,content = value}
        table.insert(size_msg_list,item)
    end
    local result_ec_size = string.gsub(result_ec_color,pattern_size,"✪")
    local color_idx = 0
    local size_idx = 0
    local spr_idx = 0
    local tb = {}
    for char in string.gmatch(result_ec_size,"[%z\1-\127\194-\244][\128-\191]*") do
         local item = {}
         if char == "✿" then
            item = {type = 1,fm = nil, char_list = {},child_list = nil}
             color_idx = color_idx + 1
             local color_item = color_msg_list[color_idx]
             local col_fm = "<color="..color_item.color..">%s</color>"
             local sub_size_list = {}
             --提取size
            for size,value in string.gmatch(color_item.content,pattern_size) do
                local size_item = {size = size,content = value}
                table.insert(sub_size_list,size_item)
            end
            --插入size的信息
            item.child_list = sub_size_list
            item.fm = col_fm
            --排除size
            local sub_ec_size_str = string.gsub(color_item.content,pattern_size,"✪")
            local sub_size_idx = 0
            for color_char in string.gmatch(sub_ec_size_str,"[%z\1-\127\194-\244][\128-\191]*") do
                local char_item = {char = nil,child_idx = nil,fm_type = 2}
                if color_char == "✪" then
                    sub_size_idx = sub_size_idx + 1
                    char_item.char = color_char
                    char_item.child_idx = sub_size_idx
                    table.insert(item.char_list,char_item)
                else
                    char_item.char = color_char
                    table.insert(item.char_list,char_item)
                end
             end
         elseif char == "✪" then
            item = {type = 2,fm = nil, char_list = {},child_list = nil}
            size_idx = size_idx + 1
            local size_item = size_msg_list[size_idx]
            local size_fm = "<size="..size_item.size..">%s</size>"
            local sub_color_list = {}
            --提取color
            for color,value in string.gmatch(size_item.content,pattern_color) do
                local color_item = {color = color,content = value}
                table.insert(sub_color_list,color_item)
            end
            if #sub_color_list <= 0 then
                local get_idx = 0 
                for get_chair in string.gmatch(size_item.content,"[%z\1-\127\194-\244][\128-\191]*") do
                    if get_chair == "✿" then
                        get_idx = get_idx + 1
                        table.insert(sub_color_list,color_msg_list[get_idx])
                    end
                end
            end
            --插入color的信息
            item.child_list = sub_color_list
            item.fm = size_fm
            --排除color
            local sub_ec_color_str = string.gsub(size_item.content,pattern_color,"✿")
            local sub_color_idx = 0
            for size_chair in string.gmatch(sub_ec_color_str,"[%z\1-\127\194-\244][\128-\191]*") do
                local char_item = {char = nil,child_idx = nil,fm_type = 1}
                if size_chair == "✿" then
                    sub_color_idx = sub_color_idx + 1
                    char_item.char = size_chair
                    char_item.child_idx = sub_color_idx
                    table.insert(item.char_list,char_item)
                else
                    char_item.char = size_chair
                    table.insert(item.char_list,char_item)
                end
             end
         elseif char == "☢" then
            spr_idx = spr_idx + 1
            item = {spr = true,spr_name = spr_name_list[spr_idx].spr}
         else
             item = { char = char }
         end
         table.insert(tb,item)
     end

     --拆成一个个单字
     local back_list = {}
     for _,item in pairs(tb) do
         if item.fm then
             for k,sub_item in pairs(item.char_list or {}) do
                if sub_item.child_idx then
                    local child_item = item.child_list[sub_item.child_idx]
                    local sub_fm = ""
                    if sub_item.fm_type == 1 then
                        sub_fm = "<color="..child_item.color..">%s</color>"
                    elseif sub_item.fm_type == 2 then
                        sub_fm = "<size="..child_item.size..">%s</size>"
                    end
                    for sub_char in string.gmatch(child_item.content,"[%z\1-\127\194-\244][\128-\191]*") do
                        local sub_res = string.format(sub_fm,sub_char)
                        local show_str = string.format(item.fm,sub_res)
                        table.insert(back_list,show_str)
                    end
                else
                    local show_str = string.format(item.fm,sub_item.char)
                    table.insert(back_list,{char = show_str})
                end
             end
         elseif item.spr then
            table.insert(back_list,{spr_name = item.spr_name})
         else
            table.insert(back_list,{char = item.char})
         end
    end
    return back_list
end

function M:GenWordList(content,contentWithSpr,go)
    local word_list = self:GetWord(content)
    local wd_idx = 0
    local spr_idx = 0
    local max_x = -1000    
    local line_x = 0
    local line_y = 0
    local max_h = 0

   
    local cur_list = self.word_list[go]
    for k,v in pairs(cur_list or {}) do
        v:SetActive(false)
    end
    local cur_list2 = self.spr_list[go]
    for k,v in pairs(cur_list2 or {}) do
        v:SetActive(false)
    end

    for idx,item in ipairs(word_list or {}) do
        if item.char then
            wd_idx = wd_idx + 1
            if self:HasEnter(item.char) then
                line_x = 0
                line_y = line_y + max_h - 8
            end
            local char = self:GetOrCreateTxtTmp(go,wd_idx,contentWithSpr)
    
            char:SetActive(true)
            char:SetText(item.char)
            char:SetActive(true)
            local w,h = char:GetWH()
            if line_x >= 1158 then
                --换行
                line_x = 0
                line_y = line_y + max_h - 8
            end
            if h >= max_h then
                max_h = h
            end
            char:SetPos(cache_vec3:Set(line_x,-line_y,0))          
            line_x = line_x + w
        elseif item.spr_name then
            spr_idx = spr_idx + 1
            local spr = self:GetOrCreateSprTmp(go,spr_idx,contentWithSpr)
            spr:SetActive(true)
            spr:SetSpr(self:GetSpr(item.spr_name))
            local w,h = spr:GetWH()
            if line_x >= 1158 then
                --换行
                line_x = 0
                line_y = line_y + max_h - 8
            end
            if h >= max_h then
                max_h = h
            end
            spr:SetPos(cache_vec3:Set(line_x,-line_y,0))
            line_x = line_x + w + 2
        end
    end
    return line_y
end

function M:HasEnter(char)
    if string.find(char, "\n") then
        return true
    end
    return false
end

function M:GetOrCreateTxtTmp(go,idx,rtf)

    if self.word_list[go] == nil then
        self.word_list[go] = {}
    end
    local aim_list = self.word_list[go]
    local tmp = aim_list[idx]
    if tmp == nil then
        local uiElemsBinder = self.uiElemsBinder
        local word_go = FunctionUtil.newObject(self.tmpTxtGo, rtf)
        tmp = Word.new(word_go)
        table.insert(aim_list,tmp)
    end
    return tmp
end

function M:GetOrCreateSprTmp(go,idx,rtf)
    
    if self.spr_list[go] == nil then
        self.spr_list[go] = {}
    end
    local aim_list = self.spr_list[go]
    local tmp = aim_list[idx]
    if tmp == nil then
        local uiElemsBinder = self.uiElemsBinder
        local spr_go = FunctionUtil.newObject(self.tmpSprGo,rtf)
        tmp = WdSpr.new(spr_go,self)
        table.insert(aim_list,tmp)
    end
    return tmp
end

function M:GetSpr(spr_name)
    local spr = self.uiResLoaderCmptCache:LoadSaySpr(spr_name)
    return spr
end


function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.story_window_log_title
end

return M