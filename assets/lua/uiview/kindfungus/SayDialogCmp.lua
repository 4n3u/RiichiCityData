local Word  = require "UIView/KindFungus/Word"
local WdSpr = require "UIView/KindFungus/WdSpr"
local M     = class()
local cache_vec3 = Vector3.New(0, 0, 0)
--instane:对话框

function M:ctor(root,parent,uiResLoaderCmptCache)
    self.root                 = root
    self.cur_saydialog_name   = "DefaultSayDialog"
    self.go                   = nil
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = nil
    self.cur_content_str      = ""
    self.cur_print_type       = nil
    self.print_text_cor       = nil
    self.print_spr_cor        = nil
    self.say_dialog_display   = nil
    self.contentWithSprRtf    = nil
    self.tmpTxtGo             = nil
    self.tmpSprGo             = nil
    self.sprCanvas            = nil
    self.print_type           = 1
    self.txt_temp_list        = {}
    self.spr_temp_list        = {}
    self.use_spr_list         = {}
    self.default_head         = nil
    self:CreateDialog()
end

function M:CreateDialog()
    if self.go then
        csharp.GameObject.Destroy(self.go)
    end
    local say_name = self.cur_saydialog_name
    local say_go = GameModules.ResMgr:LoadPrefab(EResType.UI,say_name) 
    if say_go == nil then
       return 
    end
    self.go = FunctionUtil.newObject(say_go,self.root.transform)
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.contentWithSprRtf = self.elemsBinder.contentWithSpr
    self.tmpTxtGo = self.elemsBinder.wordTmp
    self.tmpSprGo = self.elemsBinder.sprTmp
    self.sprCanvas = self.elemsBinder.sprCanvas
    self.go:SetActive(false)
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    self.say_dialog_display = flag
end

function M:SetSayDialog(saydialog_name)
    if saydialog_name == self.cur_saydialog_name then   
        return
    end
    self.cur_saydialog_name = saydialog_name
    self:CreateDialog()
end

function M:SetFontSize(fontSize)
    local elemsBinder = self.elemsBinder
    if fontSize then
        elemsBinder.content.fontSize = fontSize
    else
        elemsBinder.content.fontSize = 36
    end
end

function M:Clean()
    self:StopPrintSprCor()
    self:StopPrintTextCor()
    local elemsBinder = self.elemsBinder
    elemsBinder.roleName.text = ""
    elemsBinder.content.text = ""
    if self.default_head == nil then
        self.default_head =  self.uiResLoaderCmptCache:LoadAtlasSpr("StoryInterpretation","common_img_role_29")
    end
    elemsBinder.roleHead.sprite = self.default_head
end

function M:Say(actor,content_str,print_type,voice_time,connect,print_speed)

    print_speed = print_speed or 0.02
    --是否是连接
    local orgin_content = ""
    if connect then
        orgin_content = self.cur_content_str
    end

    self.cur_content_str = content_str
    self.cur_print_type = print_type
    if  not self.say_dialog_display then
        self.go:SetActive(true) 
    end

    local elemsBinder = self.elemsBinder
    if elemsBinder.roleName then
        local name = actor:GetName()
        elemsBinder.roleName.text = name
    end
    if elemsBinder.roleHead then
        local head = actor:GetHead()
        elemsBinder.roleHead.sprite = head
    end
    if print_type == "none" then --没有效果
        self:SetContentDone()
        self.parent:SetPrintIngText(false)
        return
    end
    if print_type == "all" then  --一定要播完才能下一步
        self.parent:SetFoucePrint(true)
    end
    --是否采用spr的方式
    local has_spr_tag = string.find(content_str, "<sprite>")
    self:StopPrintSprCor()
    self:StopPrintTextCor()
    if has_spr_tag then
        elemsBinder.content.text = ""
        self:GenWordList(content_str)
        self.print_spr_cor = coroutine.start(self.PrintStoryContentSpr,self,content_str)
    else
        if self.sprCanvas then
            FunctionUtil.SetCanvasGroupAlpha(self.sprCanvas,0)
        end
        self.print_text_cor = coroutine.start(self.PrintStoryContent,self,orgin_content,content_str,print_speed)
    end
end

function M:SetContentDone()

    local elemsBinder = self.elemsBinder
    local has_spr_tag = string.find(self.cur_content_str, "<sprite>")
    if has_spr_tag then
        elemsBinder.content.text = ""
        self:GenWordList(self.cur_content_str,true)
    else
        if self.sprCanvas then
            FunctionUtil.SetCanvasGroupAlpha(self.sprCanvas,0)
        end
        elemsBinder.content.text = self.cur_content_str
    end
    self:ActiveNextArrow(true)
end

function M:ActiveNextArrow(flag)
    local elemsBinder = self.elemsBinder
    if elemsBinder.nextArrow == nil then
        return
    end
    elemsBinder.nextArrow:SetActive(flag)
end

function M:StopPrintTextCor()
    if self.print_text_cor then
        coroutine.stop(self.print_text_cor)
        self.print_text_cor = nil
    end
end

function M:StopPrintSprCor()
    if self.print_spr_cor then
        coroutine.stop(self.print_spr_cor)
        self.print_spr_cor = nil
    end
end

function M:PrintStoryContentSpr()

    self.parent:SetPrintIngText(true)
    self:ActiveNextArrow(false)
    for k,v in pairs(self.use_spr_list or {}) do
        v:SetActive(true)
        coroutine.wait(0.02)
    end
     --播放完成
     self.parent:SetPrintIngText(false)
     self:ActiveNextArrow(true)
     coroutine.wait(0.8 + 1)
     self.parent:PrintDone()
end

--添加简单鸡肋的富文本处理 (同类型的不可相互嵌套 plan 1)
function M:PrintStoryContent(orgin_content,content,print_speed)
    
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

    self.parent:SetPrintIngText(true)
    self:ActiveNextArrow(false)
    --开始输出
     local str = ""
     for _,item in pairs(tb) do
         if item.fm then
             local get_str = ""
             local res = ""
             for k,sub_item in pairs(item.char_list or {}) do
                if sub_item.child_idx then
                    local child_item = item.child_list[sub_item.child_idx]
                    local sub_fm = ""
                    if sub_item.fm_type == 1 then
                        sub_fm = "<color="..child_item.color..">%s</color>"
                    elseif sub_item.fm_type == 2 then
                        sub_fm = "<size="..child_item.size..">%s</size>"
                    end
                    local sub_str = ""
                    local sub_res = ""
                    for sub_char in string.gmatch(child_item.content,"[%z\1-\127\194-\244][\128-\191]*") do
                        sub_str = sub_str..sub_char
                        sub_res = string.format(sub_fm,sub_str)
                        local show_str = str..string.format(item.fm,get_str .. sub_res)
                        self.elemsBinder.content.text = orgin_content..show_str
                        coroutine.wait(print_speed)
                    end
                    get_str = get_str..sub_res
                else
                    get_str = get_str .. sub_item.char
                    res = string.format(item.fm,get_str)
                    self.elemsBinder.content.text = orgin_content..str..res
                    coroutine.wait(print_speed)
                end
             end
             str = str..res
         else
             str = str..item.char
             self.elemsBinder.content.text = orgin_content..str
             coroutine.wait(print_speed)
         end
    end
    --播放完成
    self.parent:SetPrintIngText(false)
    self:ActiveNextArrow(true)
    coroutine.wait(0.8 + 1)
    self.parent:PrintDone()
end

function M:GenWordList(content,at_once)
    local word_list = self:GetWord(content)
    local wd_idx = 0
    local spr_idx = 0
    local max_x = -1000    
    local line_x = 0
    local line_y = 0
    local max_h = 0

    for k,v in pairs(self.txt_temp_list or {}) do
        v:SetActive(false)
    end
    for k,v in pairs(self.spr_temp_list or {}) do
        v:SetActive(false)
    end
    self.use_spr_list = {}
    FunctionUtil.SetCanvasGroupAlpha(self.sprCanvas,0)
    for idx,item in ipairs(word_list or {}) do
        if item.char then
            wd_idx = wd_idx + 1
            if self:HasEnter(item.char) then
                line_x = 0
                line_y = line_y + max_h - 2
            end
            local char = self:GetOrCreateTxtTmp(wd_idx)
            char:SetActive(true)
            char:SetText(item.char)
            local w,h = char:GetWH()

            if line_x >= 1440 then
                --换行
                line_x = 0
                line_y = line_y + max_h - 2
            end
            if h >= max_h then
                max_h = h
            end
            char:SetPos(cache_vec3:Set(line_x,-line_y,0))
            if not at_once then
                char:SetActive(false)
            end
          
            line_x = line_x + w
            table.insert(self.use_spr_list,char)
        elseif item.spr_name then
            spr_idx = spr_idx + 1
            local spr = self:GetOrCreateSprTmp(spr_idx)
            spr:SetActive(true)
            spr:SetSpr(self:GetSpr(item.spr_name))
            local w,h = spr:GetWH()
            if line_x >= 1440 then
                --换行
                line_x = 0
                line_y = line_y + max_h - 2
            end
            if h >= max_h then
                max_h = h
            end
            spr:SetPos(cache_vec3:Set(line_x,-line_y,0))
            line_x = line_x + w + 2
            if not at_once then
                spr:SetActive(false)
            end
            table.insert(self.use_spr_list,spr)
        end
    end
    FunctionUtil.SetCanvasGroupAlpha(self.sprCanvas,1)
end

function M:HasEnter(char)
    if string.find(char, "\n") then
        return true
    end
    return false
end

function M:GetSpr(spr_name)
    local spr = self.uiResLoaderCmptCache:LoadSaySpr(spr_name)
    return spr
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

function M:PrintCardSay()

end

function M:GetOrCreateTxtTmp(idx)
    local tmp = self.txt_temp_list[idx] 
    if tmp == nil then
        local elemBinder = self.elemBinder
        local word_go = FunctionUtil.newObject(self.tmpTxtGo, self.contentWithSprRtf)
        tmp = Word.new(word_go)
        self.txt_temp_list[idx] = tmp
    end
    return tmp
end

function M:GetOrCreateSprTmp(idx)
    local tmp = self.spr_temp_list[idx] 
    if tmp == nil then
        local elemBinder = self.elemBinder
        local spr_go = FunctionUtil.newObject(self.tmpSprGo, self.contentWithSprRtf)
        tmp = WdSpr.new(spr_go,self)
        self.spr_temp_list[idx] = tmp
    end
    return tmp
end

function M:Destroy()
    self:StopPrintTextCor()
    self:StopPrintSprCor()
end

return M