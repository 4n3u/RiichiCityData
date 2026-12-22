--[[    Copyright(c) LanwuGame
    Creator     : lgb
    Date        : 5/23/2020 6:26:23 PM
    Comment: 处理活动时间或日期的计算
]]
DateUtil = {}

--[[
    服务器所在的时区日本,如果用标准的utc 则为0
]]
local ServerTimeZone = 3600 * 9

-- 获取客户端本地时区
function DateUtil.GetLocalTimeZone()
    local now = os.time()
    local localTimeZone = os.difftime(now, os.time(os.date("!*t", now)))
    local isdst = os.date("*t", now).isdst
    --正在使用夏令时
    if isdst then
        localTimeZone = localTimeZone + 3600 
    end
    return localTimeZone
end

function DateUtil.GetLocalTime(time)
    
    local localTimeZone = os.difftime(time, os.time(os.date("!*t", time)))
    local isdst = os.date("*t", time).isdst
    --正在使用夏令时
    if isdst then
        localTimeZone = localTimeZone + 3600 
    end
    return localTimeZone
end

function DateUtil.GetJPTime(serverTime)
    local now = serverTime+3600;
    return DateUtil.FormatUnixTime2Date(now);
end

function DateUtil.UnixTimeToUTCTime(unixTime)
    local date = os.date("*t",unixTime)
    return date
end

--替换字符串中只有%s的类型
function DateUtil.TransDefaultTime(i18NStr,time1,time2,timeType)
    if not time1 then
        error("TransDefaultTime方法必须传参 time1为nil")
        return ""
    end
    local type = timeType
    if type == nil then
        type = 1
    end
    local timeStr1 = string.format("<#%s#%s#>",time1,type)
    local time1 = DateUtil.TransLocalTimeByStr(timeStr1)
    if time2 then
        local timeStr2 = string.format("<#%s#%s#>",time2,type)
        local time2 = DateUtil.TransLocalTimeByStr(timeStr2)
        return string.format(i18NStr,time1,time2)
    else
        return string.format(i18NStr,time1)
    end
end

--替换字符串中 <#时间戳#样式#> 格式的数据
function DateUtil.TransLocalTimeByStr(str)
    if str == nil or str == "" then
        return str
    end
    local result = ""
    while string.find(str,"<#.-#>") do
        local x,y = string.find(str, "<#.-#>")
        result = result .. string.sub(str, 1, x-1)
        local a = string.sub(str,x+2,y-2)
        result = result .. DateUtil.TransLocalTime(a)
        str = string.sub(str, y+1)
    end
    result = result .. str
    return result
end


function DateUtil.TransLocalTime(str)
    local splitStr = string.split(str, '#')
    local timestamp = splitStr[1]
    local date = DateUtil.FormatUnixTime2Date(timestamp)
    local timeStyle = tonumber(splitStr[2])
    local timeStr = ""
    if timeStyle == 1 then
        --格式1：年-月-日 时：分
        timeStr = date.year.."."..date.month.."."..date.day.." "..date.hour..":"..date.minute
    elseif timeStyle == 2 then
        --格式2：月-日 时：分
        timeStr = date.month.."."..date.day.." "..date.hour..":"..date.minute
    elseif timeStyle == 3 then
        --格式3：年-月-日
        timeStr = date.year.."."..date.month.."."..date.day
    elseif timeStyle == 4 then
        --格式4：月-日
        timeStr = date.month.."."..date.day
    elseif timeStyle == 5 then
        --格式5：时：分：秒
        timeStr = date.hour..":"..date.minute..":"..date.second
    elseif timeStyle == 6 then
        --格式6：时：分
        timeStr = date.hour..":"..date.minute
    elseif timeStyle == 7 then
        --格式7：周几
        timeStr = i18NStr["WEEK_DISPLAY_"..date.week]
    else
        error("时间配置内未配置timeStyle为："..(timeStyle or "nil").."的类型")
    end
    timeStr = LuaUtil.ReplaceSpaceComplete(timeStr)
    return timeStr
end

--[[
 替代os.date函数，忽略本地时区设置，按服务器时区格式化时间
 @param format: 同os.date第一个参数
 @param timestamp:服务器时间戳
]]
function DateUtil.Date(format, timestamp)
    --local timeZoneDiff = ServerTimeZone - DateUtil.GetLocalTimeZone()
    return os.date(format, timestamp)
end

--[[
替代os.time函数，忽略本地时区设置，返回服务器时区时间戳
@param timedata: 服务器时区timedate
]]
function DateUtil.Time(timedate)
    --local timeZoneDiff = ServerTimeZone - DateUtil.GetLocalTimeZone()
    return os.time(timedate)
end

--[[
    格式化为2021/07/25 05:37
]]
function DateUtil.FormatServerTime(timestamp)
    return DateUtil.Date("%Y/%m/%d %H:%M", timestamp)
end

function DateUtil.FormatServerTime2(timestamp)
    return DateUtil.Date("%Y/%m/%d %H:%M:%S", timestamp)
end

function DateUtil.FormatServerTime3(timestamp)
    return DateUtil.Date("%Y/%m/%d", timestamp)
end

function DateUtil.FormatServerTime4(timestamp)
    return DateUtil.Date("%Y-%m-%d %H:%M:%S", timestamp)
end

function DateUtil.FormatServerTime5(timestamp)
    return DateUtil.Date("%M:%S", timestamp)
end

function DateUtil.FormatServerTime5RL(timestamp)
    return DateUtil.Date("%M.%S", timestamp)
end

function DateUtil.FormatServerTime6(timestamp)
    return DateUtil.Date("%Y.%m.%d %H:%M", timestamp)
end

function DateUtil.FormatServerTime7(timestamp)
    return DateUtil.Date("%Y.%m.%d", timestamp)
end

function DateUtil.FormatServerTime8(timestamp)
    return DateUtil.Date("%H:%M:%S", timestamp)
end

function DateUtil.FormatServerTime9(timestamp)
    return DateUtil.Date("%m/%d", timestamp)
end

function DateUtil.FormateDateTime(date_time)
    return string.format("%d/%02d/%02d %02d:%02d:%02d", date_time.Year, date_time.Month, date_time.Day, date_time.Hour, date_time.Minute, date_time.Second)
end

function DateUtil.FormatServerTimeHM(timestamp)
    return DateUtil.Date("%H:%M", timestamp)
end


--[[
    格式化为2021/07/25 05:37
]]
function DateUtil.FormatDate(date)
    if date.hour == nil then
        return string.format("%s/%02d/%02d", date.year, date.month, date.day)
    end
    return string.format("%s/%02d/%02d %02d:%02d", date.year, date.month, date.day, date.hour, date.min)
end

-- 时间差
function DateUtil.Timediff(long_time, short_time)
    local n_short_time, n_long_time, carry, diff = os.date("*t", short_time), os.date("*t", long_time), false, {}
    local colMax = {
        60,
        60,
        24,
        os.date("*t", os.time {year = n_short_time.year, month = n_short_time.month + 1, day = 0}).day,
        12,
        0
    }
    n_long_time.hour = n_long_time.hour - (n_long_time.isdst and 1 or 0) + (n_short_time.isdst and 1 or 0) -- handle dst
    for i, v in ipairs({"sec", "min", "hour", "day", "month", "year"}) do
        diff[v] = n_long_time[v] - n_short_time[v] + (carry and -1 or 0)
        carry = diff[v] < 0
        if carry then
            diff[v] = diff[v] + colMax[i]
        end
    end
    return diff
end

-- 分解时间
function DateUtil.Sec2DHMS(sec)
    local day = math.max(0, math.floor(sec / (3600 * 24)))
    local hour = math.max(0, math.floor(sec / 3600) % 24)
    local min = math.max(0, math.floor(sec / 60) % 60)
    local sec = math.max(0, math.floor(sec % 60))

    return {day = day, hour = hour, min = min, sec = sec}
end

function DateUtil.Sec2HMS(sec)
    local hour = math.floor(sec / 3600)
    local min = math.max(0, math.floor(sec / 60) % 60)
    local sec = math.max(0, math.floor(sec % 60))

    return {hour = hour, min = min, sec = sec}
end

function DateUtil.FormateDateBySec(sec)
    local date_time = DateUtil.Sec2DHMS(sec)
    if date_time.day > 0 then
        return LuaUtil.StringFormat(i18NStr.COMMON_D_H_M, date_time.day, date_time.hour, date_time.min)
    else
        return LuaUtil.StringFormat(i18NStr.COMMON_H_M, date_time.min, date_time.sec)
    end
end

function DateUtil.FormateLeftTime(time)
    local date_time = DateUtil.Sec2DHMS(time)
    if date_time.hour > 0 then
        return string.format("%02d:%02d:%02d",date_time.hour, date_time.min, date_time.sec)
    else
        return string.format("%02d:%02d",date_time.min, date_time.sec)
    end
end

function DateUtil.FormateLeftTime2(time)
    local date_time = DateUtil.Sec2DHMS(time)
    if date_time.day > 0 then
        return string.format(i18NStr.TIME_LEFT_D_H,date_time.day, date_time.hour)
    else
        return string.format(i18NStr.SHOP_LESS_TIME_2,date_time.hour, date_time.min)
    end
end

function DateUtil.FormateLeftTime3(time)
    local date_time = DateUtil.Sec2DHMS(time)
    if date_time.day > 0 then
        return string.format(i18NStr.SHINING_LADDER_day_hour,date_time.day, date_time.hour)
    elseif date_time.hour > 0 then
        return string.format(i18NStr.SHINING_LADDER_hour_minute,date_time.hour, date_time.min)
    else
        return string.format(i18NStr.SHINING_LADDER_minute_second,date_time.min, date_time.sec)
    end
end

function DateUtil.FormatUnixTime2Date(unixTime)
    unixTime = tonumber(unixTime)
    if unixTime and unixTime >= 0 then
        local tb = {}
        tb.year = tostring(os.date("%Y", unixTime))
        tb.month = tostring(os.date("%m", unixTime))
        tb.day = tostring(os.date("%d", unixTime))
        tb.week = tostring(os.date("%w", unixTime))
        tb.hour = tostring(os.date("%H", unixTime))
        tb.minute = tostring(os.date("%M", unixTime))
        tb.second = tostring(os.date("%S", unixTime))
        return tb
    end

    return {}
end

function DateUtil.FormatTime2HMS(sec)
    local tmpHMS = DateUtil.Sec2HMS(sec)
    
    if tmpHMS.hour <= 0 then
        return string.format("%02d:%02d", tmpHMS.min, tmpHMS.sec)
    end

    return string.format("%02d:%02d:%02d", tmpHMS.hour, tmpHMS.min, tmpHMS.sec)
end


function DateUtil.FormatTime2HMS2(sec)
    local tmpHMS = DateUtil.Sec2HMS(sec)

    if tmpHMS.hour <= 0 then
        return string.format("00:%02d:%02d", tmpHMS.min, tmpHMS.sec)
    end
    return string.format("%02d:%02d:%02d", tmpHMS.hour, tmpHMS.min, tmpHMS.sec)
end


function DateUtil.FormatTime2HMBySec(sec)
    local tmpHMS = DateUtil.Sec2HMS(sec)
    if tmpHMS.hour <= 0 then
        return string.format("00:%02d", tmpHMS.min)
    end

    return string.format("%02d:%02d", tmpHMS.hour, tmpHMS.min)
end

function DateUtil.FormatTime2MSBySec(sec)
    local m = math.floor(sec / 60)
    local s = math.max(0, sec % 60)

    return string.format("%02d:%02d", m, s)
end

--nTime 剩余时间  szSplit 间隔符号
function DateUtil.TimeToString(nTime, szSplit)
    if nTime == nil or nTime < 0 then
        nTime = 0
    end
    if szSplit == nil then
        szSplit = ""
    end

    local h, m, s
    h = math.floor(nTime / 3600)
    m = nTime - 3600 * h
    m = math.floor(m / 60)
    s = nTime - 3600 * h - m * 60

    return string.format("%02d%s%02d%s%02d", h, szSplit, m, szSplit, s), nTime
end

--nTime 剩余时间  szSplit 间隔符号
function DateUtil.TimeToStringChina(nTime)
    if nTime == nil or nTime < 0 then
        nTime = 0
    end
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m

    if d == 0 then
        if h == 0 then
            return string.format("%d分%02d秒", m, s), nTime
        end
        return string.format("%d时%02d分%02d秒", h, m, s), nTime
    else
        return string.format("%d天%02d时%02d分", d, h, m), nTime
    end
end

function DateUtil.TimeToDMS( nTime,isAbs)
    if nTime == nil then
        nTime = 0
    end
    local d=0;
    local h=0;
    local m=0;
    local s=0;
    local remainTime = nTime - CommonHelper.GetCurrSrvTime()
    if isAbs == true and remainTime < 0 then
        remainTime = math.abs(remainTime);
    end
    if remainTime < 0 then
        remainTime = 0
        return d,h,m,s;
    end
    
    d = math.floor(remainTime / 3600 / 24)
    remainTime = remainTime - 3600 * 24 * d
    h = math.floor(remainTime / 3600)
    remainTime = remainTime - 3600 * h
    m = math.floor(remainTime / 60)
    remainTime = remainTime - 60 * m
    s = remainTime;
    return d,h,m,s;
end


function DateUtil.TimeTransToDate(remainTime,isAbs)
    if remainTime == nil then
        remainTime = 0
    end
    local d=0;
    local h=0;
    local m=0;
    local s=0;
    local remainTime = remainTime
    if isAbs == true and remainTime < 0 then
        remainTime = math.abs(remainTime);
    end
    if remainTime < 0 then
        remainTime = 0
        return d,h,m,s;
    end

    d = math.floor(remainTime / 3600 / 24)
    remainTime = remainTime - 3600 * 24 * d
    h = math.floor(remainTime / 3600)
    remainTime = remainTime - 3600 * h
    m = math.floor(remainTime / 60)
    remainTime = remainTime - 60 * m
    s = remainTime;
    return d,h,m,s;
end

-- 相比当前剩余时间
function DateUtil.GetRemainTime(nTime, szSplit)
    if nTime == nil then
        nTime = 0
    end
    local remainTime = nTime - CommonHelper.GetCurrSrvTime()
    if remainTime < 0 then
        remainTime = 0
    end

    local sz = DateUtil.TimeToString(remainTime, szSplit)
    return sz, remainTime
end

-- 相比当前剩余时间
function DateUtil.GetRemainTimeChina(nTime)
    if nTime == nil then
        nTime = 0
    end
    local remainTime = nTime - CommonHelper.GetCurrSrvTime()
    if remainTime < 0 then
        remainTime = 0
    end

    local sz = DateUtil.TimeToStringChina(remainTime)
    return sz, remainTime
end

--[[
    获取当前月的天数
]]
function DateUtil.GetMonthDayNum(year, month)
    local last_day
    if month == 12 then
        last_day = os.date("%d", os.time({year = year + 1, month = 1 , day = 0}))
    else
        last_day = os.date("%d",os.time({year = year, month = month + 1 , day = 0}))
    end
    
    return tonumber(last_day)
end

--[[
    比较2个date格式的tab
]]
function DateUtil.CompareDate(t_a, t_b)
    if t_a.year > t_b.year then
        return true
    elseif t_a.year < t_b.year then
        return false
    else
        if t_a.month > t_b.month then
            return true
        elseif t_a.month > t_b.month then
            return false
        else
            if t_a.day > t_b.day then
                return true
            elseif t_a.day < t_b.day then
                return false
            else
                return false
            end
        end
    end
end

--[[
    大于返回1，小于为-1等于为0
]]
function DateUtil.CompareDateYMDHM(t_a, t_b)
    if t_a.year > t_b.year then
        return 1
    elseif t_a.year < t_b.year then
        return -1
    else
        if t_a.month > t_b.month then
            return 1
        elseif t_a.month > t_b.month then
            return 0
        else
            if t_a.day > t_b.day then
                return 1
            elseif t_a.day < t_b.day then
                return -1
            else
                if t_a.hour > t_b.hour then
                    return 1
                elseif t_a.hour < t_b.hour then
                    return -1
                else
                    if t_a.min > t_b.min then
                        return 1
                    elseif t_a.min < t_b.min then
                        return -1
                    else
                        return 0
                    end
                end
            end
        end
    end
end

--[[
    0:==
    1 >
    -1 <
]]
function DateUtil.CompareYearAndMonth(t_a, t_b)
    if t_a.year > t_b.year then
        return 1
    elseif t_a.year < t_b.year then
        return -1
    else
        if t_a.month > t_b.month then
            return 1
        elseif t_a.month < t_b.month then
            return -1
        else
            return 0
        end
    end
end

function DateUtil.PrintCurDate()
    return os.date("%Y-%m-%d%H-%M-%S", os.time())
end

--[[
    当前是否在某个日期内,本地时间比较
]]
function DateUtil.IsInDaySpan(start_m, start_d, end_m, end_d)
    local curDateTime = csharp.DateTime.Now
    local Day = curDateTime.Day
    if start_m == end_m then
        return Day >= start_d and Day <= end_d
    else
        local Month = curDateTime.Month
        local is_in_month = false
        if start_m < end_m then
            is_in_month = Month >= start_m and Month <= end_m
        else
            is_in_month = Month >= start_m or Month <= end_m
        end
        if not is_in_month then
            return false
        end
        if Month == start_m then
            return Day >= start_d
        end
        if Month == end_m then
            return Day <= end_d
        end
        return true
    end
end

function DateUtil.IsInDay(month, day)
    local curDateTime = csharp.DateTime.Now
    return curDateTime.Month == month and curDateTime.Day == day
end

function DateUtil.IsInLunarDay(month, day)
    local wCurYear, wCurMonth, wCurDay = DateUtil.GetCurLunarDate()
    if wCurMonth == month and wCurDay == day then
        return true
    end
    return false -- 修改 
end
--12.24 -1.5
function DateUtil.IsInChristmas()
    local curDateTime = csharp.DateTime.Now
    local Month = curDateTime.Month
    if Month == 12 then
        if curDateTime.Day >= 24 then
            return true
        end
    elseif Month == 1 then
        if curDateTime.Day <= 5 then
            return true
        end
    end

    return false
end

--天干名称
local cTianGan = {"甲","乙","丙","丁","戊","己","庚","辛","壬","癸"}
--地支名称
local cDiZhi = {"子","丑","寅","卯","辰","巳","午", "未","申","酉","戌","亥"}
--属相名称
local cShuXiang = {"鼠","牛","虎","兔","龙","蛇", "马","羊","猴","鸡","狗","猪"}
--农历日期名
local cDayName =
{
    "*","初一","初二","初三","初四","初五",
    "初六","初七","初八","初九","初十",
    "十一","十二","十三","十四","十五",
    "十六","十七","十八","十九","二十",
    "廿一","廿二","廿三","廿四","廿五",
    "廿六","廿七","廿八","廿九","三十"
}
--农历月份名
local cMonName = {"*","正","二","三","四","五","六", "七","八","九","十","十一","腊"}

function DateUtil.GetLunarStr(wCurYear, wCurMonth, wCurDay)
    local szNongli, szNongliDay,szShuXiang
    --生成农历天干、地支、属相 ==> wNongli--
    szShuXiang = cShuXiang[(((wCurYear - 4) % 60) % 12) + 1]
    szShuXiang = cShuXiang[(((wCurYear - 4) % 60) % 12) + 1];
    szNongli = szShuXiang .. '(' .. cTianGan[(((wCurYear - 4) % 60) % 10)+1] .. cDiZhi[(((wCurYear - 4) % 60) % 12) + 1] .. ')年'
    --szNongli,"%s(%s%s)年",szShuXiang,cTianGan[((wCurYear - 4) % 60) % 10],cDiZhi[((wCurYear - 4) % 60) % 12]);
 
    --生成农历月、日 ==> wNongliDay--*/
    if wCurMonth < 1 then
        szNongliDay =  "闰" .. cMonName[(-1 * wCurMonth) + 1]
    else
        szNongliDay = cMonName[wCurMonth+1]
    end
 
    szNongliDay =  szNongliDay .. "月" .. cDayName[wCurDay+1]
    return szNongli .. szNongliDay
end

------------农历转换函数--------------
--公历每月前面的天数
local wMonthAdd = {0,31,59,90,120,151,181,212,243,273,304,334}
-- 农历数据
local wNongliData = {
    2635,333387,1701,1748,267701,694,2391,133423,1175,396438,    --- 1921--1930
    3402,3749,331177,1453,694,201326,2350,465197,3221,3402,    --- 1931--1940
    400202,2901,1386,267611,605,2349,137515,2709,464533,1738,    --- 1941--1950
    2901,330421,1242,2651,199255,1323,529706,3733,1706,398762,    --- 1951--1960
    2741,1206,267438,2647,1318,204070,3477,461653,1386,2413,    --- 1961--1970
    330077,1197,2637,268877,3365,531109,2900,2922,398042,2395,    ---1971--1980
    1179,267415,2635,661067,1701,1748,398772,2742,2391,330031,    --- 1981--1990
    1175,1611,200010,3749,527717,1452,2742,332397,2350,3222,     --- 1991--2000
    268949,3402,3493,133973,1386,464219,605,2349,334123,2709,    --- 2001--2010
    2890,267946,2773,592565,1210,2651,395863,1323,2707,265877,   --- 2011--2020
    1706,2773,133557,1206,398510,2638,3366,335142,3411,1450,     --- 2021 -- 2030
    200042,2413,723293,1197,2637,399947,3365,3410,334676,2906    --- 2031 -- 2040
}
function DateUtil.GetCurLunarDate()
    local curDateTime = csharp.DateTime.Now
    local wCurYear,wCurMonth,wCurDay
    local nTheDate,nIsEnd,m,k,n,i,nBit

    ---取当前公历年、月、日---
    wCurYear = curDateTime.Year
    wCurMonth = curDateTime.Month
    wCurDay = curDateTime.Day
    ---计算到初始时间1921年2月8日的天数：1921-2-8(正月初一)
    nTheDate = (wCurYear - 1921) * 365 + (wCurYear - 1921) / 4 + wCurDay + wMonthAdd[wCurMonth] - 38
    if (((wCurYear % 4) == 0) and (wCurMonth > 2)) then
        nTheDate = nTheDate + 1
    end
 
    --计算农历天干、地支、月、日---
    nIsEnd = 0
    m = 0
    while nIsEnd ~= 1 do
        if wNongliData[m+1] < 4095 then
            k = 11
        else
            k = 12
        end
        n = k
        while n>=0 do
            --获取wNongliData(m)的第n个二进制位的值
            nBit = wNongliData[m+1]
            for i=1,n do
                nBit = math.floor(nBit/2)
            end
            nBit = nBit % 2
            if nTheDate <= (29 + nBit) then
                nIsEnd = 1
                break
            end
            nTheDate = nTheDate - 29 - nBit
            n = n - 1
        end
        if nIsEnd ~= 0 then
            break
        end
        m = m + 1
    end
 
    wCurYear = 1921 + m
    wCurMonth = k - n + 1
    wCurDay = math.floor(nTheDate)
    if k == 12 then
        if wCurMonth == wNongliData[m+1] / 65536 + 1 then
            wCurMonth = 1 - wCurMonth;
        elseif wCurMonth > wNongliData[m+1] / 65536 + 1 then
            wCurMonth = wCurMonth - 1;
        end
    end
    
    log("GetCurLunarDate %s,%s,%s", wCurYear, wCurMonth, wCurDay)
    return wCurYear, wCurMonth, wCurDay
end

--获取即时时间间隔->example: 刚刚, 1分钟前 ，2小时前...
function DateUtil.GetTimeOffset(time)
    --刚刚
    if time < 60 then
        return i18NStr.FR_TIME_NOW
    end
    -- x分前
    if time < 60 * 60 then
        local min = math.floor(time / 60)
        return string.format(i18NStr.FR_TIME_MIN,min)
    end
    --x小时前
    if time < 60 * 60 * 24 then
        local hour = math.floor(time / (60 * 60))
        return string.format(i18NStr.FR_TIME_HOUR,hour)
    end
    --x天前
    local day = math.floor(time / (60 * 60 * 24))
    return string.format(i18NStr.FR_TIME_DAY,day)
end

--返回 天，时，分，秒
function DateUtil.GetTimeStep(nTime)

    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s   
end

function DateUtil.GetNextWeekDayTimeStamp(idx,time_stamp)   
    local names = {
        [1] = "Monday",
        [2] = "Tuesday",
        [3] = "Wednesday",
        [4] = "Thursday",
        [5] = "Friday",
        [6] = "Saturday",
        [7] = "Sunday",
    }
    local name = names[idx]
    local cur_time_stamp = time_stamp or os.time()
    for i = 1, 9 do
        if os.date('%A',cur_time_stamp + 24 * 3600 * i) == name then
            local time_stamp = cur_time_stamp + 24 * 3600 * i 
            local date = os.date("*t", time_stamp)
            return os.time({year = date.year, month = date.month, day = date.day, hour = 0, min = 0,second = 0})
        end
    end
end
 


return DateUtil

