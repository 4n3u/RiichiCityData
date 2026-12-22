LocalizationUtil = {}
local M = LocalizationUtil

local ugui_txt_type = typeof(UnityEngine.UI.Text)
local ugui_image_type = typeof(UnityEngine.UI.Image)
local ugui_rawimg_type = typeof(UnityEngine.UI.RawImage)
local get_unity_type_func = System.Type.GetType
local Application = csharp.Application
local SystemLanguage = csharp.SystemLanguage
local RuntimePlatform = UnityEngine.RuntimePlatform
local CryptoPrefs = csharp.CryptoPrefs
local type = type
local i18NStrCache

local cur_language = tostring(Application.systemLanguage)
local cur_wg_tag = 0
local cur_chang_tag = 0
local cur_resolution = ""
local cur_full_screen = 0
local cur_tipai_tag = 0

local cur_language_save_key = "cur_language_save_key"
local wg_save_key = "wg_save_key"
local chang_save_key = "chang_save_key"
local resolution_save_key = "resolution_save_key"
local fullscreen_save_key = "fullscreen_save_key"
local tipai_save_key = "tipai_save_key"

InternalEvt.CHANGE_LANGUAGE = "CHANGE_LANGUAGE"
InternalEvt.ON_CHANGE_TILE_WG = "ON_CHANGE_TILE_WG"
InternalEvt.ON_CHANGE_CHANG_TYPE = "ON_CHANGE_CHANG_TYPE"
LanguageType = {
    Afrikaans = "ChineseTraditional", --0,
    Arabic = "Arabic", --1,
    Basque = "Basque", --2,
    Belarusian = "Belarusian", --3,
    Bulgarian = "Bulgarian", --4,
    Catalan = "Catalan", --5,
    Chinese = "Chinese", --6,
    Czech = "Czech", --7,
    Danish = "Danish", --8,
    Dutch = "Dutch", --9,
    English = "English", --10,
    Estonian = "Estonian", --11,
    Faroese = "Faroese", --12,
    Finnish = "Finnish", --13,
    French = "French", --14,
    German = "German", --15,
    Greek = "Greek", --16,
    Hebrew = "Hebrew", --17,
    Hugarian = "Hugarian", --18,
    Hungarian = "Hungarian", --18,
    Icelandic = "Icelandic", --19,
    Indonesian = "Indonesian", --20,
    Italian = "Italian", --21,
    Japanese = "Japanese", --22,
    Korean = "Korean", --23,
    Latvian = "Latvian", --24,
    Lithuanian = "Lithuanian", --25,
    Norwegian = "Norwegian", --26,
    Polish = "Polish", --27,
    Portuguese = "Portuguese", --28,
    Romanian = "Romanian", --29,
    Russian = "Russian", --30,
    --Serbo-Croatian.
    SerboCroatian = "SerboCroatian", --31,
    Slovak = "Slovak", --32,
    Slovenian = "Slovenian", --33,
    Spanish = "Spanish", --34,
    Swedish = "Swedish", --35,
    Thai = "Thai", --36,
    Turkish = "Turkish", --37,
    Ukrainian = "Ukrainian", --38,
    Vietnamese = "Vietnamese", --39,
    ChineseSimplified = "ChineseSimplified", --40,
    ChineseTraditional = "ChineseTraditional", --41,
    Unknown = "Unknown", --42,
}

local steamLanguage = 
{
    arabic="Arabic",
    bulgarian="Bulgarian",
    schinese="ChineseSimplified",
    tchinese="ChineseTraditional",
    czech="Czech",
    danish="Danish",
    dutch="Dutch",
    english="English",
    finnish="Finnish",
    french="French",
    german="German",
    greek="Greek",
    hungarian="Hungarian",
    italian="Italian",
    japanese="Japanese",
    koreana="Korean",
    norwegian="Norwegian",
    polish="Polish",
    portuguese="Portuguese",
    brazilian="Brazilian",
    romanian="Romanian",
    russian="Russian",
    spanish="Spanish",
    latam="Latam",
    swedish="Swedish",
    thai="Thai",
    turkish="Turkish",
    ukrainian="Ukrainian",
    vietnamese="Vietnamese",
}

SpriteStrategy = {
    Default = 1, --
    CNUseJP = 2, --缺少中文，中文的使用日语

}

local language_code = {
    Japanese = "ja",
    ChineseTraditional = "zh-hk",
    Unknown = "ja",
    Chinese = "zh",
    ChineseSimplified = "zh",
    English = "en",
    Korean = "ko"
}

local language_code2 = {
    Japanese = "ja_JP",
    ChineseTraditional = "zh_TW",
    Unknown = "ja_JP",
    Chinese = "zh_TW",
    ChineseSimplified = "zh_CN",
    English = "en_US",
    Korean = "ko_KR"
}

--[[
    当前用用的语言配置文件,名字同Application.systemLanguage
]]
local language_cfg_files = 
{
    Japanese = "Config/Japanese",
    ChineseTraditional = "Config/ChineseTraditional",
    Unknown = "Config/Japanese",
    Chinese = "Config/ChineseTraditional",
    ChineseSimplified = "Config/ChineseSimplified",
    English = "Config/English",
    Korean = "Config/Korean"
    --其他地区都是使用英语
}

local languate_sprite_paths = {}
local languate_music_paths = {}
local localization_root_path = "Localization"
local function InitPaths()
    for key, path in pairs(LanguageType) do
        languate_sprite_paths[key] = string.format("%s/%s/Sprite", localization_root_path, path)
        languate_music_paths[key] = string.format("%s/%s/Music", localization_root_path, path)
        --log("languate_dir_names[key] %s", languate_dir_names[key])
    end
end
InitPaths()
--前缀
local language_prefixs = {
    [LanguageType.Japanese] = "",
    [LanguageType.ChineseTraditional] = "_cn",
    [LanguageType.ChineseSimplified] = "_chs",
    [LanguageType.English] = "_en",
    [LanguageType.Korean] = "_ko",
}
local is_first_startup
--[[
    启动的时候初始化
]]
function M.Init()
    --if AppInfo.Channel == "stove" then
    --    CryptoPrefs.SetString(cur_language_save_key, LanguageType.Korean)
    --    cur_language = LanguageType.Korean
    --end
    local sys_language = tostring(Application.systemLanguage)
    if AppInfo.Channel == "steam" and SteamManager.Instance then
        local _sys_language = steamLanguage[SteamManager.Instance:GetCurrentGameLanguage()];
        if _sys_language ~= nil then
            sys_language = _sys_language;
        end
    end
    log("sys_language %s", tostring(sys_language))
    is_first_startup = not CryptoPrefs.HasKey(cur_language_save_key)
    cur_language = CryptoPrefs.GetString(cur_language_save_key, "")
    if cur_language == "" then--第一次启动游戏
        --cur_language = sys_language
        if sys_language == LanguageType.Japanese then
            cur_language = sys_language
        elseif sys_language == LanguageType.ChineseSimplified then
            cur_language = sys_language
        elseif sys_language == LanguageType.ChineseTraditional then
            cur_language = sys_language
        elseif sys_language == LanguageType.Korean then
            cur_language = LanguageType.Korean
        else
            cur_language = LanguageType.English
        end
        CryptoPrefs.SetString(cur_language_save_key, cur_language)
        csharp.PlayerPrefs.SetInt(PrefsKey.Mo_QIE_TIPS, 1)--保存第一次 默认开启模切
    end
    cur_chang_tag = CryptoPrefs.GetInt(chang_save_key, 1)

    cur_wg_tag = CryptoPrefs.GetInt(wg_save_key, 0)

    cur_resolution = CryptoPrefs.GetString(resolution_save_key, UnityEngine.Screen.width.."x"..UnityEngine.Screen.height)
    cur_full_screen = CryptoPrefs.GetInt(fullscreen_save_key, 0)
    cur_tipai_tag = CryptoPrefs.GetInt(tipai_save_key, 1)
    LocalizationUtil.SetTiPaiTag(cur_tipai_tag);
    --fullscreen_save_key
    --cur_language = LanguageType.Japanese
    log("cur_language %s", cur_language)
    --cur_language = LanguageType.English
    local cfg_file = language_cfg_files[cur_language]
    if cfg_file == nil then
    logError("Localizationutil Init cfg_file is nil cur_language = %s", cur_language)
    end
    require(cfg_file)
    i18NStrCache = i18NStr
    if cur_wg_tag == 1 then
        GameParam.ShowMjTileWG = true
    else
        GameParam.ShowMjTileWG = false
    end
    GameParam.TiPaiAudioTag = cur_tipai_tag;
end

function M.CheckConfigByLangauge()
    if cur_language == LanguageType.English then --英语默认开角标
        CryptoPrefs.SetInt(wg_save_key, 1);
        cur_wg_tag = 1;
        GameParam.ShowMjTileWG = true

        cur_chang_tag = 2
        CryptoPrefs.SetInt(chang_save_key, cur_chang_tag)
    end
end

---获取当前使用的的语言
function M.GetLanguage()
   return cur_language;
--    M.ChangeLanguage(CryptoPrefs.GetString(cur_language_save_key, ""))
--     return CryptoPrefs.GetString(cur_language_save_key, "")
end

function M:IsFirstStartUp()
    return is_first_startup
end

function M.GetLanguageCode()
    return language_code[cur_language]
end

function M.GetLanguageCode2()
    return language_code2[cur_language]
end

function M.SetChangType(tag)
    cur_chang_tag = tag
    CryptoPrefs.SetInt(chang_save_key, cur_chang_tag)
    Event.Brocast(InternalEvt.ON_CHANGE_CHANG_TYPE)
end

function M.GetChangTag()
    return cur_chang_tag
end

function M.SetTiPaiTag(tag)
    cur_tipai_tag = tag
    CryptoPrefs.SetInt(tipai_save_key, cur_tipai_tag)
    GameParam.TiPaiAudioTag = cur_tipai_tag;
end

function M.GetWGTag()
    return cur_wg_tag
end

function M.SetWGTag(tag)
    cur_wg_tag = tag
    CryptoPrefs.SetInt(wg_save_key, cur_wg_tag)
    if cur_wg_tag == 1 then
        GameParam.ShowMjTileWG = true
    else
        GameParam.ShowMjTileWG = false
    end
    Event.Brocast(InternalEvt.ON_CHANGE_TILE_WG)
end

function M.GetResolution()
    return cur_resolution
end

function M.SetResolution(resolutionStr)
    if not resolutionStr or resolutionStr == "" then
        return
    end
    cur_resolution = resolutionStr
    CryptoPrefs.SetString(resolution_save_key, cur_resolution)
    local strs = string.split(resolutionStr,"x")
    local isFullScreen = (cur_full_screen == 1) and true or false
    local width = tonumber(strs[1])
    local height = tonumber(strs[2])
    -- WindowsStretch.Instance:SetScreenResolution(width,height)
    UnityEngine.Screen.SetResolution(width,height,isFullScreen)
end

function M.GetFullScreen()
    return cur_full_screen
end

function M.SetFullScreen(isFullScreen)
    cur_full_screen = isFullScreen and 1 or 0
    CryptoPrefs.SetInt(fullscreen_save_key, cur_full_screen)

    local maxScreen
    if isFullScreen then
        local datas = CommonHelper.GetResolutions()
        maxScreen = datas[1]
        maxScreen.width = M:TransIntNum(maxScreen.width)
        maxScreen.height = M:TransIntNum(maxScreen.height)
    else
        local strs = CryptoPrefs.GetString(resolution_save_key, UnityEngine.Screen.width.."x"..UnityEngine.Screen.height)
        local strs = string.split(strs,"x")
        maxScreen = {}
        maxScreen.width = M:TransIntNum(strs[1])
        maxScreen.height = M:TransIntNum(strs[2])
    end
    -- WindowsStretch.Instance:SetScreenResolution(maxScreen.width,maxScreen.height)
    UnityEngine.Screen.SetResolution(maxScreen.width,maxScreen.height,isFullScreen)
end

function M.SetCurrentRadio( ... )
    if Application.platform ~= RuntimePlatform.Android and Application.platform ~= RuntimePlatform.IPhonePlayer then
        local resolution = CryptoPrefs.GetString(resolution_save_key, "")
        local full_screen = CryptoPrefs.GetInt(fullscreen_save_key, 0)
        if resolution ~= "" then
            LocalizationUtil.SetFullScreen(full_screen==1);
        end
    end
end

--[[
    更换语言
]]
function M.ChangeLanguage(to_language)
    log("有地方修改了 %s", to_language)
    if cur_language == to_language then
        return
    end
    if to_language == nil then
        logError("ChangeLanguage is nil")
        return
    end

    --检查是否有语言文件配置
    local cfg_file = language_cfg_files[to_language]
    if cfg_file == nil then
        logWarn("ChangeLanguage cfg_file is nil %s", to_language)
        return
    end
    local pre_language = cur_language
    cur_language = to_language
    i18NStrCache = require(cfg_file)
    i18NStr = i18NStrCache
    CryptoPrefs.SetString(cur_language_save_key, cur_language)
    -- local pre_show_tile_wg = GameParam.ShowMjTileWG
    -- if cur_language == LanguageType.English then
    --     GameParam.ShowMjTileWG = true
    -- else
    --     GameParam.ShowMjTileWG = false
    -- end
    GameModules.UIMgr:OnUpdateLanguage()
    GameModules.ModelMgr:GetModel(EModelType.SDK):OnUpdateLanguage()
    Event.Brocast(InternalEvt.CHANGE_LANGUAGE, to_language, pre_language)
    
end

function M.GetLanSpritePath(strategy, ab_name)
    local use_lan = cur_language
    if strategy == SpriteStrategy.CNUseJP then
        if cur_language == LanguageType.ChineseTraditional then
            use_lan = LanguageType.Japanese
        end
    end
    if ab_name ~= nil then
        local prefix = language_prefixs[use_lan]
        if prefix ~= nil then
            return ab_name, prefix
        else
            return ab_name
        end
    end
    return languate_sprite_paths[use_lan]
end

function M.LoadSingleLanSprite(lan_key, atlasname, resLoad,showLoading,image)
    local use_lan = cur_language
    if atlasname ~= nil then
        local prefix = language_prefixs[use_lan]
        if prefix ~= nil then
            local newLanSpriteName = lan_key .. prefix
            return resLoad:LoadSingleSprite(atlasname, newLanSpriteName,showLoading,image)
        end
    else
        logError("atlasname is nil !!!")
    end
end

function M.GetLanMusicPath()
    return languate_music_paths[cur_language]
end

function M.GetLanDirName()
    return cur_language
end

function M.GetLanPrefix()
    local use_lan = cur_language
    return language_prefixs[use_lan]
end

function M.GetLanByKey(lan_key)
    local lan_str = i18NStrCache[lan_key]
    if lan_str == nil then
        logError("language not config %s, %s", lan_key, cur_language)
        --只报错一次
        i18NStrCache[lan_key] = lan_key
        return lan_key
    else
        return lan_str
    end
end

local function GetLanSpriteByKey(lan_key, strategy, ab_name, resLoad)
    local sprite_path, prefix = M.GetLanSpritePath(strategy, ab_name)
    local res_name = lan_key
    if prefix ~= nil then
        res_name = lan_key .. prefix
    end
    if resLoad ~= nil and prefix ~= nil then
        return resLoad:LoadSprite(sprite_path, res_name)
    end
    return csharp.ResourceMgr:LoadSprite(sprite_path, res_name, ab_name == nil)
end

--[[
    外部调用
]]
function M.GetLanSprite(lan_key, atlasname, resLoad, strategy)
    return GetLanSpriteByKey(lan_key, strategy, "Atlas/" .. atlasname, resLoad)
end

function M.UpdateCompLanguage(ugui_comp, lan_key, ab_name, resLoad)
    local comp_type = ugui_comp:GetType()--get_unity_type_func(ugui_comp)
    if comp_type == ugui_txt_type then
        ugui_comp.text = M.GetLanByKey(lan_key)
    elseif comp_type == ugui_image_type then
        if ab_name == nil then
            return;
        end
        --图片的处理方式
        local sprite = GetLanSpriteByKey(lan_key, SpriteStrategy.Default, ab_name, resLoad)
        if sprite ~= nil then
            -- logError("lan_key------"..lan_key);
            ugui_comp.sprite = sprite
            ugui_comp:SetNativeSize()
        else
            logError("UpdateCompLanguage sprite is nil lan_key %s,%s", lan_key, ab_name)
        end
    elseif comp_type == ugui_rawimg_type then
        if ab_name == nil then
            return;
        end
        local sprite = GetLanSpriteByKey(lan_key, SpriteStrategy.Default, ab_name, resLoad)
        if sprite ~= nil then
            ugui_comp.texture = sprite.texture
        else
            logWarn("%s sprite is nil %s", lan_key, ab_name)
        end
    end
end

--[[
variable binder 只支持一层list, list里面再嵌套list是不支持的
]]
function M.UpdateListLanguate(comp_list, key_tab, lan_ab_tab, resLoad)
    for idx, lan_key in pairs(key_tab) do
        if lan_key ~= nil then
            local ab_name
            if lan_ab_tab ~= nil then
                ab_name = lan_ab_tab[idx]
            end
            local comp = comp_list[idx]
            local v_type_name = type(comp)
            if v_type_name == "userdata" then
                M.UpdateCompLanguage(comp, lan_key, ab_name, resLoad)
            end
        end
    end
end

function M.UpdateUILanguage(uiElemBinder, resLoad)
    if uiElemBinder ~= nil then
        for key, value in pairs(uiElemBinder) do
            local lan_name = string.format("_language_%s", key)
            local lan_key = uiElemBinder[lan_name]
            if lan_key ~= nil then
                local lan_ab_name = string.format("_language_ab_%s", key)
                local lan_ab = uiElemBinder[lan_ab_name]
                --配置了多语言key的才需要设置
                local v_type_name = type(value)
                if v_type_name == "table" then
                    --list
                    M.UpdateListLanguate(value, lan_key, lan_ab, resLoad)
                elseif v_type_name == "userdata" then
                   M.UpdateCompLanguage(value, lan_key, lan_ab, resLoad)
                end
            end
            
        end
    end
end

local font_index = {
    ["SourceHanSansJP-Bold"]=1,
    ["GenShin_Bold"] = 1,
    ["SourceHanSansCN-Bold"] = 1,
    ["SourceHanSansKR-Bold"] = 1,
    ["SourceHanSansSC-Bold-2"]=1,

    ["SourceHanSansJP-Heavy"]=2,
    ["GenShin_Heavy"] = 2,
    ["SourceHanSansCN-Heavy"] = 2,
    ["SourceHanSansKR-Heavy"] = 2,
    ["SourceHanSansSC-Heavy-2"] = 2,

    ["SourceHanSansJP-Medium"]=3,
    ["GenShin_Medium"] = 3,
    ["SourceHanSansCN-Medium"] = 3,
    ["SourceHanSansKR-Medium"] = 3,
    ["SourceHanSansSC-Medium-2"] = 3,
}

function M.UpdateFont(go,uiElemsBinder)
    local curlan = M.GetLanguage()
    if curlan == LanguageType.Unknown then
        return;
    end
    local txt_comps = go.transform:GetComponentsInChildren(typeof(UnityEngine.UI.Text),true)
    local font_res = "FontPefabs";
    if curlan ~= LanguageType.Korean then
        font_res = "FontPefabs_"..curlan;
    end
    local lan_prefabs = GameModules.ResMgr:LoadPrefab(EResType.Localization,font_res)
    local elemsBinder = CommonHelper.GetUIElemBinder(lan_prefabs)
    local IsNil = FunctionUtil.IsNil
    if txt_comps then
        for idx = 1, txt_comps.Length do
            local item = txt_comps[idx - 1]
            local isReplace = true;
            if uiElemsBinder ~= nil and uiElemsBinder.fixFonts ~= nil then--固定使用的字体
                for _k,_txt in pairs(uiElemsBinder.fixFonts) do
                    if _txt == item then
                        isReplace = false;
                        break;
                    end
                end
            end
            if isReplace == true then
                if not IsNil(item.font) and item.font.name then
                    local font_name = item.font.name
                    local fontIndex = font_index[font_name];
                    if fontIndex ~= nil then
                        local lan_list = elemsBinder.font_list;
                        if lan_list ~= nil then
                            local newFont = lan_list[fontIndex].font;
                            if newFont ~= nil and newFont.name ~= font_name then
                                item.font = newFont;
                            end
                        end
                    end
                elseif IsNil(item.font) then
                    local fontIndex = 3;
                    local lan_list = elemsBinder.font_list;
                    if lan_list ~= nil then
                        local newFont = lan_list[fontIndex].font;
                        if newFont ~= nil then
                            item.font = newFont;
                        end
                    end
                end
            end
        end
    end

end


function M:TransIntNum(num)
    local i,j,q,temp
    i = tostring(num)
    j= string.find(i,"%.",1)
    if j~=nil and j~=1 then
        temp = string.sub(num,1,j-1)
    else
        temp = i
    end
    return tonumber(temp)
end

return M