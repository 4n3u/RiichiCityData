local M = class()
local RectTransformUtility = UnityEngine.RectTransformUtility
local DRWord  = require "UIView/MiniGame/Discussion/DRWord"
local cache_vec3 = Vector3.New(0, 0, 0)

--instane:DR 台词

function M:ctor(go,uiResLoaderCmptCache,uiCamera,parent)
    self.go = go
    self.uiCamera = uiCamera
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.elemBinder = nil
    self.say_cfg = nil
    self.tracks = {}
    self.use_tracks = {}
    self.bind_focus_call = nil
    self.hander = nil
    self.can_check = false
    self.speed = 1
    self.sayAnimtor = nil
    self.max_size_x_idx = 1
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.sayAnimtor = self.elemBinder.animator
    self.elemBinder.sayNodeEvent.luaFunc = function(event_idx)
        if self.bind_focus_call then
            self.bind_focus_call(self.hander,event_idx)
        end
    end
end

function M:BinderTxtFocusEvent(call_back,hander)
    self.bind_focus_call = call_back
    self.hander = hander
end

function M:PlayAnimation(anim_name)
    self.sayAnimtor:Play(anim_name)
end

--拆成一个个词
function M:SayWord(cfg)
    local elemBinder = self.elemBinder
    if cfg == nil then
        elemBinder.sayTrack.gameObject:SetActive(false)
        return
    end
    self.say_cfg = cfg
    local content = i18NStr[cfg.say]
    local char = self:GetWord(content)
    local line_x = 0
    local line_y = 0
    self.use_tracks = {}
    local max_h = 0

    --隐藏没用到的字
    for idx = #char,#self.tracks,1 do
        local word = self.tracks[idx]
        word:SetActive(false)
    end

    local max_x = -1000
    local max_
    for idx,c in pairs(char or {}) do
        if self:HasEnter(c) then
            line_y = line_y + max_h / 2 + 20
            line_x = 0
            max_h = 0
            c = ""
        end
        local word = self.tracks[idx]
        if word == nil then
            word = self:CreateWord()
            self.tracks[idx] = word
        end
        word:Reset()
        word:SetActive(true)
        word:SetText(c)
        local rect = word:GetRect()
        local pos = cache_vec3:Set(line_x + rect.width / 2,-line_y,0)

        if pos.x > max_x then
            max_x = pos.x
            self.max_size_x_idx = idx
        end
        word:SetPosition(pos)
        line_x = line_x + rect.width
        if rect.height > max_h then
            max_h = rect.height
        end
        table.insert(self.use_tracks,word)
    end
    elemBinder.sayTrack.gameObject:SetActive(true)
    self.can_check = true
end

function M:HasEnter(char)
    if string.find(char, "\n") then
        return true
    end
    return false
end

--拆词
function M:GetWord(content)
    if content == nil then
        return
    end
    local color_msg_list = {}
    local pattern_color = "<color=(.-)>(.-)</color>"
    for color, value in string.gmatch(content,pattern_color) do
         local item = {color = color,content = value}
         table.insert(color_msg_list,item)
    end
     --替换
    local result_ec_color = string.gsub(content,pattern_color,"✿")
    local size_msg_list = {}
    local pattern_size = "<size=(.-)>(.-)</size>"
    for size,value in string.gmatch(result_ec_color,pattern_size) do
        local item = {size = size,content = value}
        table.insert(size_msg_list,item)
    end
    local result_ec_size = string.gsub(result_ec_color,pattern_size,"✪")
    local color_idx = 0
    local size_idx = 0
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
                    table.insert(back_list,show_str)
                end
             end
         else
            table.insert(back_list,item.char)
         end
    end
    return back_list
end

function M:CreateWord()
   local elemBinder = self.elemBinder
   local word_go = FunctionUtil.newObject(elemBinder.wordGo, elemBinder.sayTrack)
   local word = DRWord.new(word_go,self)
   return word
end

function M:WorldBoom()
    local elemBinder = self.elemBinder
    for idx,word in pairs(self.use_tracks or {}) do
        if word:GetIsActive() then
            if idx == #self.use_tracks then
                word:Boom(function()
                    self:ResetTrack()
                end,elemBinder.canvas)
            else
                word:Boom()
            end
        end
    end
end

function M:ResetTrack()
    for idx,word in pairs(self.use_tracks or {}) do
        word:Reset()
    end
end

--简单检测
function M:IsOverLabPoint(check_point)
    if not self.can_check then
        return false
    end
    local n = #self.use_tracks
    if n <= 0 then
        return false
    end
    if self.max_size_x_idx == nil then
        self.max_size_x_idx = n
    end
    local w1 = self.use_tracks[1]
    local wn = self.use_tracks[n]
    local wx = self.use_tracks[self.max_size_x_idx]
    local p1 = w1:GetLTP()
    local pn = wn:GetRBWP()
    local pn2 = wx:GetRBWP()
    if check_point.x >= p1.x and check_point.x <= pn2.x  and check_point.y <= p1.y and check_point.y >= pn.y then
        return true
    end
    return false
end

function M:SetAccelerate(speed)
    self.sayAnimtor.speed = speed or 1
    self.speed = speed or 1
end

function M:GetIsFlaw()
    if self.say_cfg == nil then
        return false
    end
    return self.say_cfg.nature == 1
end

function M:FadeOut(time)
    local elemBinder = self.elemBinder
    local canvas = elemBinder.canvas
    csharp.Util.DOTweenFloatTo(function(x)
        FunctionUtil.SetCanvasGroupAlpha(canvas,x)
    end,1,0,time)
end

function M:FadeIn(time)
    local elemBinder = self.elemBinder
    local canvas = elemBinder.canvas
    csharp.Util.DOTweenFloatTo(function(x)
        FunctionUtil.SetCanvasGroupAlpha(canvas,x)
    end,0,1,time)
end

function M:SetPos(x,y)
    if x == nil or y == nil then
        return
    end
    local new_pos = cache_vec3:Set(x,y,0)
    self.elemBinder.rtf.anchoredPosition = new_pos
end

function M:GetSpeed()
    return self.speed
end


function M:Reset()
    self.say_cfg = nil
    self.can_check = false
end


function M:Destroy()

end

return M