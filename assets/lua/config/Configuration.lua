-- 配置表
Configuration = {}

--错误码配置表
require("Config/error_code_config")

--使用时候才会加载的配置表,非常用
local delay_load_configs = {
    --fishrunning_process_config = {"fishrunning_process_config"},
    transformer_card_rule_config = {path = "transformer_card_rule_config", key = "id"},
    music_game_list_config = {path = "music_game_list_config", key = "id"},
    dal_muse_game_config = {path = "dal_muse_game_config", key = "id"},
    chat_config = {path = "chat_config", key = "role_id"},
    chat_txt_config = {path = "chat_txt_config", key = "role_id", unique_key = true},
    product_config = {path = "product_config"},
    title_config = {path = "title_config", key = "id", i18n= {name = "title_name_", source = "title_source_"}, concat_key = "id"},
    item_config = {path = "item_config", key = "id", i18n = {name = "item_name_", des = "item_des_"}, concat_key = "id"},
    role_config = {path = "role_config", key = "id"},
    role_skin_config = {path = "role_skin_config", key = "skin_id"},
    charging_config = {path = "charging_config", key = "level"},
    role_sound_config = {path = "role_sound_config"},
    role_show_config = {path = "role_show_config"},
    hand_config = {path = "hand_config"},
    stage_config = {path = "stage_config"},
    stage_r_config = {path = "stage_r_config"},
    stage_r_tw_config = {path = "stage_r_tw_config"},
    task_jump_config = {path = "task_jump_config", key = "id"},
    activity_task_jump_config = {path = "activity_task_jump_config", key = "id"},
    client_log_config = {path = "client_log_config", key = "key"},
    question_config = {path = "question_config"},
    newbie_question_config = {path = "newbie_question_config"},
    christmas_map_config = {path = "christmas_map_config", key = "id"},
    boss_config = {path = "boss_config"},
    story_config_1 = {path = "story_config_1"},
    story_config_2 = {path = "story_config_2"},
    story_config_3 = {path = "story_config_3"},
    story_config_4 = {path = "story_config_4"},
    story_config_5 = {path = "story_config_5"},
    story_config_6 = {path = "story_config_6"},
    story_config_7 = {path = "story_config_7"},
    story_config_8 = {path = "story_config_8"},
    achievement_config = {path = "achievement_config",key = "id"},
    actorsay_config = {path = "actorsay_config"},
    interact_config = {path = "interact_config",key = "id" ,unique_key = true},
    comeback_story_config = {path = "comeback_story_config"},
    comeback_question_config = {path = "comeback_question_config"},
    new_captain_task_config = {path = "new_captain_task_config"},
    new_captain_task_config_new={path = "new_captain_task_config_new"},
    newbie_area_starter_config = {path = "newbie_area_starter",key = "id"},
    effect_config = {path = "effect_config", key = "id"},
    shining_ladder_gift_config = {path = "shining_ladder_gift_config",key = "itemID"},
    shining_ladder_feed_config = {path = "shining_ladder_feed_config"},
    shining_ladder_wish_config = {path = "shining_ladder_wish_config",key = "roleID"},
    --万圣节剧情配置
    story_800101 = {path = "halloween/story_800101"},
    story_800111 = {path = "halloween/story_800111"},
    story_800112 = {path = "halloween/story_800112"},
    story_800113 = {path = "halloween/story_800113"},
    story_800114 = {path = "halloween/story_800114"},
    story_800115 = {path = "halloween/story_800115"},
    story_800116 = {path = "halloween/story_800116"},

    story_800121 = {path = "halloween/story_800121"},
    story_800122 = {path = "halloween/story_800122"},
    story_800123 = {path = "halloween/story_800123"},
    story_800124 = {path = "halloween/story_800124"},
    story_800125 = {path = "halloween/story_800125"},
    story_800126 = {path = "halloween/story_800126"},
    
    story_800131 = {path = "halloween/story_800131"},
    story_800132 = {path = "halloween/story_800132"},
    story_800133 = {path = "halloween/story_800133"},
    story_800134 = {path = "halloween/story_800134"},
    story_800135 = {path = "halloween/story_800135"},
    story_800136 = {path = "halloween/story_800136"},
    
    story_800141 = {path = "halloween/story_800141"},
    story_800142 = {path = "halloween/story_800142"},
    story_800143 = {path = "halloween/story_800143"},
    story_800144 = {path = "halloween/story_800144"},
    story_800145 = {path = "halloween/story_800145"},
    story_800146 = {path = "halloween/story_800146"},

    story_800151 = {path = "halloween/story_800151"},
    story_800152 = {path = "halloween/story_800152"},
    story_800153 = {path = "halloween/story_800153"},
    story_800154 = {path = "halloween/story_800154"},
    story_800155 = {path = "halloween/story_800155"},
    story_800156 = {path = "halloween/story_800156"},
    
    --二周年-音律华章剧情
    story_800301 = {path = "storyconfig/story_800301"},
    story_800301 = {path = "storyconfig/story_800301"},
    story_800302 = {path = "storyconfig/story_800302"},
    story_800303 = {path = "storyconfig/story_800303"},
    story_800304 = {path = "storyconfig/story_800304"},
    story_800305 = {path = "storyconfig/story_800305"},
    story_800306 = {path = "storyconfig/story_800306"},
    story_800307 = {path = "storyconfig/story_800307"},
    story_800308 = {path = "storyconfig/story_800308"},
    
    --模拟小游戏
    simulated_config = {path = "simulated/simulated_config"},
    magic_realm_story = {path = "story_800201"},
    special_sound_config = {path = "special_sound_config"},
    --Mo联动
    mo_game_config = {path = "simulated/mo_game_config"},
    bgm_loop_config = {path = "bgm_loop_config",key = "res_name"},
    --卡池
    draw_pool_config = {path = "draw_pool_config",key = "pool_type"},
    directive_card_config = {path = "directive_card_config",key = "id"},
    --通行证和头像
    pass_reward_config = {path = "pass_reward_config"},

    dr_music_game_config = {path = "dr_music_game_config"},

    --不间断讨论
    discuss_config = {path = "discuss_config",key = "id"},

    -- 役满动画
    yiman_anim_config = {path = "yiman_anim_config", key = "id"},

    const_config = {path = "const_config", key = "key"},

    -- 合成麻将小游戏
    drop_mj_game_prop_config = {path = "drop_mj_game_prop_config", key = "id", i18n = {name = "activity_2_5anniv_prop_", des = "activity_2_5anniv_description_"}, concat_key = "id"},

    --麻将术语馆
    glossary_config = {path = "glossary_config", key = "id"},

    --货币币值表
    currency_value_config = {path = "currency_value_config", key = "id"},
    
    --SG配置
    sg_face_event_config     = {path = "actsg/sg_face_event_config", key = "ID"},
    sg_task_event_config     = {path = "actsg/sg_task_event_config", key = "eventID"},
    sg_partner_event_config  = {path = "actsg/sg_partner_event_config", key = "eventID"},
    sg_progress_event_config = {path = "actsg/sg_progress_event_config", key = "eventID"},
    sg_reward_event_config   = {path = "actsg/sg_reward_event_config", key = "eventID"},
    sg_map_event_config      = {path = "actsg/sg_map_event_config", key = "eventID"},
    sg_grid_event_config     = {path = "actsg/sg_grid_event_config", key = "eventID"},
    sg_story_event_config    = {path = "actsg/sg_story_event_config", key = "eventID"},
    sg_msg_event_config      = {path = "actsg/sg_msg_event_config", key = "eventID"},

    --路由配置
    router_config            = {path = "router_config", key = "id"},
    shop_banner_config       = {path = "shop_banner_config", key = "id"},
    hall_banner_config       = {path = "hall_banner_config",key = "id"},

    pac_man_const_config    = {path = "pac_man_const_config", key = "key"},
    pac_man_level_config    = {path = "pac_man_level_config", key = "level"},

    --肉鸽武器配置
    rl_revolver_config         = {path = "roguelike/rl_revolver_config", key = "level"},
    rl_colored_balls_config    = {path = "roguelike/rl_colored_balls_config", key = "level"},
    rl_demon_breaking_config   = {path = "roguelike/rl_demon_breaking_config", key = "level"},
    rl_yuzhi_config            = {path = "roguelike/rl_yuzhi_config", key = "level"},
    rl_kuroko_tai_sword_config = {path = "roguelike/rl_kuroko_tai_sword_config", key = "level"},
    rl_lantern_config          = {path = "roguelike/rl_lantern_config", key = "level"},
    rl_yubi_config             = {path = "roguelike/rl_yubi_config", key = "level"},
    rl_yushou_config           = {path = "roguelike/rl_yushou_config", key = "level"},
    rl_boomerang_config        = {path = "roguelike/rl_boomerang_config", key = "level"},
    rl_facemask_config         = {path = "roguelike/rl_facemask_config", key = "level"},
    rl_magatama_config         = {path = "roguelike/rl_magatama_config", key = "level"},
    rl_fireworks_config        = {path = "roguelike/rl_fireworks_config", key = "level"},
    rl_bell_config             = {path = "roguelike/rl_bell_config", key = "level"},
    rl_fan_config              = {path = "roguelike/rl_fan_config", key = "level"},
    rl_charm_config            = {path = "roguelike/rl_charm_config", key = "level"},
    rl_staff_config            = {path = "roguelike/rl_staff_config", key = "level"},
    rl_role_config             = {path = "roguelike/rl_role_config", key = "id"},
    rl_monster_config          = {path = "roguelike/rl_monster_config", key = "id",unique_key = true},
    rl_level_config            = {path = "roguelike/rl_level_config", key = "level",unique_key = true},
    rl_exp_config              = {path = "roguelike/rl_exp_config", key = "level"},
    rl_goods_config            = {path = "roguelike/rl_goods_config", key = "id"},
    rl_attr_config             = {path = "roguelike/rl_attr_config", key = "id",unique_key = true},
    rl_igattr_config           = {path = "roguelike/rl_igattr_config", key = "id",unique_key = true},
    rl_fall_config             = {path = "roguelike/rl_fall_config", key = "level",unique_key = true},
    rl_armup_config            = {path = "roguelike/rl_armup_config", key = "id"},

    --四季灯会配置
    lantern_answer_config = {path ="lantern_answer_config" ,key ="id"},

    --档案室
    aossier_team_config  ={path ="aossier_team_config" ,key ="sort"},
    aossier_team_relation  ={path ="aossier_role_relation" ,key ="ID"},
    aossier_role_combo  ={path ="aossier_role_combo" ,key ="ID"},
    aossier_theme_skin  ={path ="aossier_theme_skin" ,key ="theme_id"},
    aossier_story_reel ={path ="aossier_story_reel" ,key ="sort"},
    story_chapter_link={path ="story_chapter_link" ,key ="chapter_id"},

    --雀道修行
    mahjong_study_fan_config = {path = "mahjong_study_fan_config",key = "id"},

    stick_config = {path = "stick_config",key = "id"},

    -- OV联动
    ov_level_config = {path = "ov_level_config", key= "id"},
    ov_monster_config = {path = "ov_monster_config", key= "id"},
    flappy_bird_config = {path = "flappy_bird_config"},

    --角色音量控制
    role_volume_config = {path = "role_volume_config",key = "role_id",unique_key = true},

    --游戏红点表
    redpoint_config = {path = "redpoint_config", key= "id"},

    --寿司小游戏配置
    sushi_item_config  = {path = "sushi_item_config",key = "id"},
    sushi_rate_config  = {path = "sushi_rate_config",key = "level",unique_key = true},
    sushi_const_config = {path = "sushi_const_config",key = "name"},

    bartending_config = {path = "bartending_config",key = "id"},
    blog_config = {path = "blog_config",key = "blogID"},
    ad_config   = {path = "ad_config",key = "accountID"},
    group_config   = {path = "group_config",key = "channelID"},

    --技能麻将
    skill_map_1 = {path = "skillmahjong/map_1_config"},
    skill_map_2 = {path = "skillmahjong/map_2_config"},
    skill_map_3 = {path = "skillmahjong/map_3_config"},
    skill_map_4 = {path = "skillmahjong/map_4_config"},
    skill_mahjong_config =  {path = "skillmahjong/skill_mahjong_config",key = "id"},
    skill_mahjong_event_config =  {path = "skillmahjong/skill_mahjong_event",key = "id"},

    --4周年剧情
    story_object_config =  {path = "story_object_config",key = "id"},
    story_level_config =  {path = "story_level_config",key = "id"},

}
--[[un_unique:]]
local configs = {
    --{"fish_gain_rank_award_cfg", "room_id", true}
}

local function make_un_unique_key(tab, key)
    local new_tab = {}
    for _, cfg_item in ipairs(tab) do
        local key_val = cfg_item[key]
        local sub_tab = new_tab[key_val]
        if sub_tab == nil then
            sub_tab = {}
            new_tab[key_val] = sub_tab
        end

        table.insert(sub_tab, cfg_item)
    end
    return new_tab
end

local function MakeKey(t, key, new, config_info)
    new = new or {}
    for _, v in ipairs(t) do
        new[v[key]] = v
    end
    return new
end

local function MakeI18NKey(t, config_info)
    if config_info.i18n == nil then
        return
    end
    local config_item_meta_tab = {}
    config_item_meta_tab.__index = function(t, key)
        local i18key_1 = config_info.i18n[key]
        if i18key_1 == nil then
            logError("config not exist i18n key %s", key)
            return
        end
        local concat_key = "id"
        if config_info.concat_key ~= nil then
            concat_key = config_info.concat_key
        end
        local i18nkey = i18key_1 .. t[concat_key]
        return i18NStr[i18nkey]
    end
    for _, v in ipairs(t) do
        setmetatable(v, config_item_meta_tab)
    end
end

local function Init()
    -- body
    for _, cfg in ipairs(configs) do
        if cfg[2] then
            if cfg[3] then
                Configuration[cfg[1]] = make_un_unique_key(require("Config/" .. cfg[1]), cfg[2])
            else
                Configuration[cfg[1]] = MakeKey(require("Config/" .. cfg[1]), cfg[2])
            end
            
        else
            Configuration[cfg[1]] = require("Config/static/" .. cfg[1])
        end
    end

    --转换表
    --Configuration.fish_gain_rank_award_cfg = make_un_unique_key(Configuration.fish_gain_rank_award_cfg, "room_id")
    --Configuration.energy_rank_award_cfg = make_un_unique_key(Configuration.energy_rank_award_cfg, "room_id")
    --Configuration.room_boss_rank_award_cfg = make_un_unique_key(Configuration.room_boss_rank_award_cfg, "room_id")
end

local meta_tab = {}
meta_tab.__index = function(t, key)
    local config_info = delay_load_configs[key]
    if config_info ~= nil then
        local cfg
        local config = require("Config/" .. config_info.path)
        MakeI18NKey(config, config_info)

        if config_info.key ~= nil then
            if config_info.unique_key then
                cfg = make_un_unique_key(config, config_info.key, config_info)
            else
                cfg = MakeKey(config, config_info.key, nil, config_info)
            end
        else
            cfg = config
        end
        Configuration[config_info.path] = cfg
        return cfg
    end
end


setmetatable(Configuration, meta_tab)

Init()

--获取聊天表情包信息
local role_emoji_config
function Configuration.GetRoleEmojo(role_id)
    if role_emoji_config == nil then
        role_emoji_config = {}
    end
    if role_emoji_config[role_id] ~= nil then
        return role_emoji_config[role_id]
    end
    local chat_cfg_item = Configuration.chat_config[role_id]
    if chat_cfg_item == nil then
        --还未配置表情包
        return
    end
    local img_datas = {}
    if chat_cfg_item.isSpine then
        for _, anim_info in ipairs(chat_cfg_item.actions) do
            table.insert(img_datas, {atlas_name = chat_cfg_item.role_id, name = anim_info.animation_name, anim_info = anim_info, isSpine = true})
        end
    else
        for _, anim_info in ipairs(chat_cfg_item.imgs) do
            table.insert(img_datas, {atlas_name = chat_cfg_item.role_id, name = anim_info.res_name, anim_info = anim_info, show_idx = anim_info.show_idx or 1})
        end
    end
    role_emoji_config[role_id] = img_datas

    return img_datas
end

function Configuration.GetForceSkillVoiceType(role_id, skin_id)
    if skin_id == nil or skin_id == 0 then
        local role_cfg = Configuration.role_config[role_id]
        return role_cfg and role_cfg.base_force_skill_voice_type or 0
    end

    local skin_cfg = Configuration.role_skin_config[skin_id]
    return skin_cfg and skin_cfg.force_skill_voice_type or 0
end

function Configuration.GetStoryConfig(file_name)
    local path = "storyconfig/" .. file_name
    local cfg = Configuration[path]
    if not cfg then
        cfg = require("Config/"..path)
        Configuration[path] = cfg
    end
    return cfg
end

function Configuration.GetLinkConfig(link_name)
    local path = "links/"..link_name
    local cfg = Configuration[path]
    if not cfg then
        cfg = require("Config/"..path)
        Configuration[path] = cfg
    end
    return cfg
end


function Configuration.SortEmojiList(data, skin_info_list, is_awake)
    for k, v in ipairs(data) do
        v.unlock = 1
        if v.anim_info.skin_id ~= nil then
            local is_get = false
            for _, skin_data in ipairs(skin_info_list) do
                if skin_data.skinID == v.anim_info.skin_id then
                    is_get = skin_data.ownemoticon
                    break
                end
            end
            if not is_get then
                v.unlock = 0
            end
        end
        if v.anim_info.is_awake and not is_awake then
            v.unlock = 0
        end
    end
    
    table.sort(data, function(a, b)
        if a.unlock == b.unlock then
            return a.anim_info.idx < b.anim_info.idx
        else
            if a.unlock == 0 then
                return false
            else
                return true
            end
        end
    end)
end

function Configuration.GetI18NTxt()
end

--过滤掉不存在的道具
function Configuration.filter_item_list(item_list,needTitle)
    local item_config = Configuration.item_config
    local EnumDefine = EnumDefine

    if item_list ~= nil then
        for idx = #item_list, 1, -1 do
            local item_data = item_list[idx]
            local itemID = item_data.itemID
            if itemID == nil then
                itemID = item_data.itemId
            end
            
            local itemCategory = item_data.category
            if needTitle == true and itemCategory == EnumDefine.Category.Title then
                if Configuration.title_config[itemID] == nil then
               
                    table.remove(item_list, idx)
                end
            else
                local filterIdx
                if itemCategory == EnumDefine.Category.Item then
                    if item_config[itemID] == nil then
                        log("remove itemId %s",itemID)
                        filterIdx = idx
                    end
                elseif itemCategory == EnumDefine.Category.Skin then
                    if Configuration.role_skin_config[itemID] == nil then
                        filterIdx = idx
                    end
                elseif itemCategory == EnumDefine.Category.Title then
                    if Configuration.title_config[itemID] == nil then
                        filterIdx = idx
                    end
                end
                if filterIdx then
                    table.remove(item_list, filterIdx)
                    logError("filter_item_list not exist item %s, %s", itemID, AppInfo.GetFullVersion())
                end
                --[[if item_config[itemID] == nil and Configuration.title_config[itemID] == nil and Configuration.role_skin_config[itemID] == nil then
                    table.remove(item_list, idx)
                    logError("filter_item_list not exist item %s, %s", itemID, AppInfo.GetFullVersion())
                end]]
            end

        end
    end
end

function Configuration.filter_title_list(title_list, default_id)
    local title_config = Configuration.title_config
    if title_list ~= nil then
        for idx = #title_list, 1, -1 do
            local title_data = title_list[idx]
            if title_data.titleID ~= 0 and title_config[title_data.titleID] == nil then
                logError("filter_title_list not exist title %s, %s", title_data.titleID, AppInfo.GetFullVersion())
                if default_id ~= nil then
                    title_data.titleID = default_id
                else
                    table.remove(title_list, idx)
                end
            end
        end
    end
end

function Configuration.filter_role_list(role_list, default_id)
    local role_config = Configuration.role_config
    if role_list ~= nil then
        for idx = #role_list, 1, -1 do
            local role_data = role_list[idx]
            if role_config[role_data.roleID] == nil then
                logError("filter_role_list not exist title %s, %s", role_data.roleID, AppInfo.GetFullVersion())
                if default_id ~= nil then
                    role_data.roleID = default_id
                else
                    table.remove(role_list, idx)
                end
            end
        end
    end
end

function Configuration.filter_skin_list(skin_list, default_id)
    local role_skin_config = Configuration.role_skin_config
    if skin_list ~= nil then
        for idx = #skin_list, 1, -1 do
            local skin_data = skin_list[idx]
            if skin_data.skinID ~= 0 and role_skin_config[skin_data.skinID] == nil then
                logError("filter_skin_list not exist skinID %s, %s", skin_data.skinID, AppInfo.GetFullVersion())
                if default_id ~= nil then
                    skin_data.skinID = default_id
                else
                    table.remove(skin_list, idx)
                end
            elseif default_id == nil and SkinReviewFilter.IsHidden(skin_data.skinID) then
                -- 送审期屏蔽。带 default_id 的调用方(排行榜)处理的是玩家行而非皮肤列表, 不参与。
                table.remove(skin_list, idx)
            end
        end
    end
end

function Configuration.fix_version_role(role_data, key)
    local role_config = Configuration.role_config
    local key = key or "roleID"
    local roleID = role_data[key]
    if role_config[roleID] == nil then
        logError("fix_version_role not exist title %s, %s", roleID, AppInfo.GetFullVersion())
        role_data[key]= 10001
    end
end

function Configuration.fix_version_skin(skin_data, key)
    local role_skin_config = Configuration.role_skin_config
    local key = key or "skinID"
    local skinID = skin_data[key]
    if skinID ~= 0 and role_skin_config[skinID] == nil then
        logError("fix_version_skin not exist title %s, %s", skinID, AppInfo.GetFullVersion())
        skin_data[key] = 0
    end
end

function Configuration.fix_version_role_and_skin(data, role_key, skin_key)
    local role_key = role_key or "roleID"
    local skin_key = skin_key or "skinID"
    if data[role_key] ~= nil then
        Configuration.fix_version_role(data, role_key)
    end
    if data[skin_key] ~= nil then
        Configuration.fix_version_skin(data, skin_key)
    end
end

