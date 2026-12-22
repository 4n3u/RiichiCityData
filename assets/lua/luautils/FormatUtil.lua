--[[    Copyright(c) LanwuGame
    Creator     : 
    Date        : 5/23/2020 6:26:23 PM
    Comment: 格式化工具。格式通用的数值或文本显示问题
]]
FormatUtil = {}
local this = FormatUtil

-- utf-8 字符串格式化
local utf8 = utf8

-- 数值合并
function FormatUtil.MergeNumber(number, divNumber)
    local numberLength = 6
    -- 数值最多显示6位
    local interger, decimal = math.modf(number / divNumber)
    local len = numberLength - #tostring(interger) + 1
    -- 小数部分长度
    -- 取小数前len位的值
    local decimalFormat = string.format("%.10f", decimal)
    -- 零界点会自动四舍五入 ，需要将小数点后延长几位
    decimal = tonumber(string.sub(tostring(decimalFormat), 1, len))
    -- print("decimal format: "..decimalFormat)
    local total = interger
    if (decimal > 1e-5) then
        total = total + decimal
    -- 确保小数结果最后一位不为0
    end

    local result = tostring(total)
    result = string.sub(result, 1, numberLength)
    return result
end

-- 数值格式化
function FormatUtil.NumberFormat(number)
    if number == nil then
        logError("number format error :" .. tostring(number))
    end
    number = number or 0
    if (number < 10000) then
        return tostring(number)
    elseif (number < 100000000) then
        return this.MergeNumber(number, 10000) .. "万"
    elseif (number < 999999999999) then
        return this.MergeNumber(number, 100000000) .. "亿"
    else
        return "9999.9亿"
    end
end

-- 如果str的长度超过len，就取前len个字符在加上后缀suffix
-- str : 字符串
-- len : 限制长度
-- suffix ：添加后缀
function FormatUtil.StringFormat(str, len, suffix)
    len = len or 6
    suffix = suffix or "..."

    local result = str
    if utf8.len(str) > len then
        result = utf8.sub(str, 1, len) .. suffix
    end

    return result
end

--amount：数量
--places: 小数位数(默认2位)
--symbol: 数量前符号 如类似 +23 或 x23 或 *23
--suffix1：万单位符号 如类似 23万 或 23w 或 23wan
--suffix2: 亿单位符号 如类似 23亿 或 23y 或 23yi
--onlyWan: true:只显示以万为单位 如类似55万 或 555555.55万
function FormatUtil.NewFormatAmout(amount, suffix1, suffix2, places, prefix, onlyWan)
    prefix = prefix or ""
    suffix1 = suffix1 or ""
    suffix2 = suffix2 or ""
    local msg = ""
    local count = tonumber(amount) or 0
    if onlyWan then
        if math.abs(count) >= 10000 then
            msg = string.format("%s", (math.floor(count / 100)) / 100)
        else
            msg = tostring(count)
        end
    else
        if math.abs(count) >= 100000000 then
            msg = string.format("%s", (math.floor(count / 1000000)) / 100)
        elseif math.abs(count) >= 10000 then
            msg = string.format("%s", (math.floor(count / 100)) / 100)
        else
            msg = tostring(count)
        end
    end
    --处理小数部分
    if places and string.find(msg, "%.", 1) then
        local len = string.len(msg)
        local index = string.find(msg, "%.", 1)
        if index + places <= len then
            if places <= 0 then
                msg = string.sub(msg, 0, index - 1)
            else
                msg = string.sub(msg, 0, index + places)
            end
        end
    end
    --后缀 数量单位符号
    local suffix = ""
    if onlyWan then
        suffix = math.abs(count) >= 10000 and suffix1 or ""
    else
        suffix = math.abs(count) >= 100000000 and suffix2 or (math.abs(count) >= 10000 and suffix1 or "")
    end
    msg = string.format("%s%s%s", prefix, msg, suffix)
    return msg
end

-- 格式化显示数量
function FormatUtil.FormatAmout(text, amount)
    local msg = FormatUtil.NewFormatAmout(amount, "万", "亿", 2)
    text.text = msg
end

-- 格式化显示数量
function FormatUtil.FormatAmout2(text, amount, symbol)
    local msg = FormatUtil.NewFormatAmout(amount, "万", "亿", 2, symbol)
    text.text = msg
end

-- 输出 格式化显示数量 xx万/xx亿
function FormatUtil.FormatAmout3(num)
    local msg = FormatUtil.NewFormatAmout(num, "万", "亿", 1)
    return msg
end

function FormatUtil.FormatAmout4(num)
    local msg = FormatUtil.NewFormatAmout(num, "n", "i", 1)
    return msg
end

-- 输出 格式化显示数量 xx万
function FormatUtil.FormatAmout5(num, is_chinese)
    local flag = is_chinese and "万" or "w"
    local msg = FormatUtil.NewFormatAmout(num, flag, flag, 1, nil, true)
    return msg
end

-- 格式化显示数量 font_roommoney_0
function FormatUtil.FormatCount(text, amount)
    local msg = FormatUtil.NewFormatAmout(amount, "wan", "yi", 1)
    text.text = msg
end

-- 新显示规则
-- 100000（十万/个位变化）
-- 100.00万（百万/百位变化）
-- 1000.00万（千万/百位变化）
-- 10000.0万（亿/千位变化）
-- 100000.0万（十亿/千位变化）
-- 1000000万（百亿/万位变化）
-- 10000000万（千亿/万位变化）
function FormatUtil.FormatAmout7(num)
    if num < 100000 then
        return num
    elseif num < 1000000 then
        return string.format("%sK", math.floor(num / 1000))
        --小于百亿 最多保留1位小数
    elseif num < 1000000000 then
        local num = num / 1000000
        local res = num - num % 0.01
        return string.format("%sM", res)
    else
        local num = num / 1000000000
        local res = num - num % 0.01
        return string.format("%sB",res)
    end
end

function FormatUtil.FormatAmout8(num)
    if num < 1000000 then
        return num
    elseif num < 10000000 then
        return string.format("%sK", math.floor(num / 1000))
        --小于百亿 最多保留1位小数
    elseif num < 1000000000 then
        local num = num / 1000000
        local res = num - num % 0.01
        return string.format("%sM", res)
    else
        local num = num / 1000000000
        local res = num - num % 0.01
        return string.format("%sB",res)
    end
end

--根据组件长度设置文本，超出用“..”代替 (_Text:Text组件  content：内容)
function FormatUtil.LimitTextWithWidth(_Text, content)
    _Text.text = content
    local limitWidth = _Text.transform.rect.width
    local limitHeight = _Text.transform.rect.height
    if (_Text.preferredWidth > limitWidth and _Text.preferredHeight > limitHeight) then
        local tmp_str = ""
        local i = 1
        local last_c = ""
        while true do
            local c = string.sub(content, i, i)
            local b = string.byte(c)
            if (b > 128) then
                c = string.sub(content, i, i + 2)
                i = i + 3
            else
                i = i + 1
            end
            _Text.text = tmp_str .. c            
            if (_Text.preferredWidth >= limitWidth and _Text.preferredHeight >= limitHeight) then
                tmp_str = string.sub(tmp_str, 1, #tmp_str - #last_c) .. ".."
                break
            else
                tmp_str = tmp_str .. c
                last_c = c
            end
        end
        return tmp_str
    end
    return content
end

--格式化字符串
--inputstr  :输入的字符串
--maxlen    :支持最大的长度
--nCN       :支持最大的中文数，默认8个汉字
--nEN       :支持最大的英文数，默认12个小写英文字母
function FormatUtil.FormatStringLength(inputstr, maxlen, nCN, nEN)
    if not inputstr or type(inputstr) ~= "string" or #inputstr <= 0 then
        return ""
    end
    local resMsg = ""
    local resLeg = 0
    local length = 0
    local nCnNum = nCN or 8
    local nEnNum = nEN or 12
    local i = 1
    while true do
        local curByte = string.byte(inputstr, i)
        local byteCount = 1
        if (curByte >= 35 and curByte <= 38) or (curByte >= 60 and curByte <= 90) then
            byteCount = 1
            resLeg = resLeg + 3
            nCnNum = nCnNum - 1
        elseif curByte > 239 then
            byteCount = 4
            resLeg = resLeg + 4
            nCnNum = nCnNum - 1
        elseif curByte > 223 then
            byteCount = 3
            resLeg = resLeg + 3
            nCnNum = nCnNum - 1
        elseif curByte > 128 then
            byteCount = 2
            resLeg = resLeg + 2
            nEnNum = nEnNum - 1
        else
            byteCount = 1
            resLeg = resLeg + 1.5
            nEnNum = nEnNum - 1
        end

        local char = string.sub(inputstr, i, i + byteCount - 1)
        if (resLeg > maxlen) or (nCnNum == 0) or (nEnNum == 0) then
            resMsg = resMsg .. ".."
            break
        else
            resMsg = resMsg .. char
        end
        i = i + byteCount
        length = length + 1
        if i > #inputstr then
            break
        end
    end
    return resMsg
end

function FormatUtil.SubStringGetByteCount(str, index)
    local curByte = string.byte(str, index)
    local byteCount = 1
    if curByte == nil then
        byteCount = 0
    elseif curByte > 0 and curByte <= 127 then
        byteCount = 1
    elseif curByte >= 192 and curByte <= 223 then
        byteCount = 2
    elseif curByte >= 224 and curByte <= 239 then
        byteCount = 3
    elseif curByte >= 240 and curByte <= 247 then
        byteCount = 4
    end
    return byteCount
end

--字符串长度
function FormatUtil.SubStringGetTotalIndex(str)
    local curIndex = 0
    local i = 1
    local lastCount = 1
    repeat
        lastCount = FormatUtil.SubStringGetByteCount(str, i)
        i = i + lastCount
        curIndex = curIndex + 1
    until (lastCount == 0)
    return curIndex - 1
end

--字符串截取处理
function FormatUtil.SubStringForNum(nickname, len)
    if nickname == nil then
        return ""
    end
    local lengthUTF_8 = #(string.gsub(nickname, "[\128-\191]", ""))
    if lengthUTF_8 <= len then
        return nickname
    else
        local matchStr = "^"
        for var = 1, len do
            matchStr = matchStr .. ".[\128-\191]*"
        end
        local str = string.match(nickname, matchStr)
        return string.format("%s..", str)
    end
end

-- 去除字符串两边的空格
function FormatUtil.Trim(s)
    return (string.gsub(s, "^%s*(.-)%s*$", "%1"))
end



--字符串分割 StringSplit("1,2,3", ",")
function FormatUtil.StringSplit(str, pat)
    local words = {}
    local pattern = string.format("[^%s]+", pat or "%s")
    for word in string.gmatch(str, pattern) do
        table.insert(words, word)
    end
    return words
end

function FormatUtil.FormatScore(score)
    if score > 0 then
        return string.format("+%s", score)
    else
        return tostring(score)
    end
end

--[[
    三个数字， 英文货币模式
]]
function FormatUtil.FormatThreeNum(num)
    local str = tostring(tonumber(num))
    local str_len = string.len(str)

    local split_count = math.floor(str_len / 3)
    local left_num = str_len - (split_count * 3)
    local result_str = ""
    if left_num > 0 then
        result_str = string.sub(str, 1, left_num)
    end
    for i = 1, split_count do
        if result_str ~= "" then
            result_str = result_str .. ","
        end
        result_str = result_str .. string.sub(str, left_num + 1, left_num + 3)
        left_num = left_num + 3
    end

    return result_str
end

return FormatUtil
