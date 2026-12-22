--[[
    底盘动画
    每个玩家最多显示2个底盘动画
    都挂在玩家的UI节点上 award one/two
]]

--Vector3重用
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_color = Color.New(1, 1, 1, 1)
local TimerTable = require "Common/TimerTable"
local timer_table = TimerTable.new()
local SpriteLoader = require "Modules/Resource/SpriteLoader"
local sprLoader = SpriteLoader.new()
local ilist = ilist
--特效节点的缓存 effect_name -> list
local effect_cache_tab = {}

local M = class()
--静态方法

local function GetEffectCache(key)
    local cache_list = effect_cache_tab[key]
    if cache_list == nil then
        return
    end
    return cache_list:pop()
end

local function SetEffectCache(key, info)
    local cache_list = effect_cache_tab[key]
    if cache_list == nil then
        cache_list = list:new()
        effect_cache_tab[key] = cache_list
    end
    cache_list:push(info)
end

-- 4个座位玩家的爆大奖 位置节点，每个玩家又2个
local seat_2_awardnode
local is_init = false
local function GetAwardNode(seat)
    if not is_init then
        local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
        local player_award_nodes = battleCtrl:GetPlayersAwardNodes()
        seat_2_awardnode = {}
        for i = 1, 4 do
            local info = {}
            seat_2_awardnode[i] = info
            info.nodes = { [1] = player_award_nodes[i].one, [2] = player_award_nodes[i].two}
            --记录两个节点的使用情况
            info.use_tab = {[1] = 0, [2] = 0}
        end
    end

    local info = seat_2_awardnode[seat]
    if info == nil then
        logError("PlateEffectHandler GetAwardNode info is nil")
        return
    end
    
    if info.use_tab[1] == 0 then
        return info, 1
    end

    if info.use_tab[2] == 0 then
        return info, 2
    end

    --跟进数量平均分配
    if info.use_tab[1] <= info.use_tab[2] then
        return info, 1
    else
        return info, 2
    end
end

local function ReduceAwardNode(info ,idx)
    -- body
    info.use_tab[idx] = info.use_tab[idx] - 1
    if info.use_tab[idx] < 0 then
        logError("ReduceAwardNode < 0 idx = %s, num = %s", idx, info.use_tab[idx])
        info.use_tab[idx] = 0
    end
end

local function InitEffectInfo(effect_trans, effectID)
    -- body
    local effect_info = {}
    effect_info.trans = effect_trans
    effect_info.num_txt = effect_trans:Find("xingzhuanpan/Text"):GetComponent("Text")
    --有的字体可能需要设置阴影
    local txt_shadow = effect_trans:Find("xingzhuanpan/Text2")
    if txt_shadow ~= nil then
        effect_info.num_txt_shadow = txt_shadow:GetComponent("Text")
    end
    local fish_image_trans = effect_trans:Find("xingzhuanpan/fish")
    effect_info.fish_image = fish_image_trans:GetComponent("Image")
    effect_info.fish_image_rt = fish_image_trans

    local baoji_trans = effect_trans:Find("baoji")
    effect_info.baoji_trans = baoji_trans
    effect_info.baoji_txt = baoji_trans:Find("baojishuzhi"):GetComponent("Text")
    effect_info.effectID = effectID

    return effect_info
end



function M:ctor(data)

end

local function OnPlayCor(self)
    local crit_num = self.crit_num
    local show_num = self.show_num
    local effect_info = self.effect_info

    if crit_num ~= nil and crit_num > 0 then
        local total = show_num
        local src_gold = show_num - crit_num
        effect_info.baoji_trans.gameObject:SetActive(true)
        local ratestr = string.format("%.1f", total / src_gold)
        ratestr = string.gsub(ratestr, ".0", "")
        effect_info.baoji_txt.text = "x" .. ratestr
        coroutine.wait(2)
        csharp.Util.RollText(src_gold, total, 0.7, effect_info.num_txt, false)
    end

    coroutine.wait(2)
    effect_info.trans:DOScale(cache_vec3:Set(0, 0, 0), 0.5)
    coroutine.wait(0.3)

    --放进缓存
    effect_info.trans.gameObject:SetActive(false)
    SetEffectCache(self.cache_name, effect_info)

    self:OnHandleEnd()
end

function M:OnStartPlay()
    local effect_info = GetEffectCache(self.cache_name)
    if effect_info == nil then
        local effectMgr = GameModules.GetModule(EGameModuleType.EffectMgr)
        local effectID = effectMgr:PlayEffect(self.effect_path, self.effect_name, EffectType.UI)
        local effect_trans = effectMgr:GetEffectTrans(effectID)
        effect_info = InitEffectInfo(effect_trans, effectID)
    else
        effect_info.trans.gameObject:SetActive(true)
    end

    self.effect_info = effect_info
    local effect_trans = effect_info.trans

    --选择放置的节点
    local node_info, node_idx = GetAwardNode(self.seat)
    self.node_info = node_info
    self.node_idx = node_idx

    effect_trans:SetParent(node_info.nodes[node_idx])
    effect_trans.localPosition = cache_vec3:Set(0, 0, 0)
    effect_trans.localScale = cache_vec3:Set(0, 0, 0)
    effect_trans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    
    effect_info.fish_image.sprite = sprLoader:Load(self.sprite_bundle, self.sprite_name)
    effect_info.fish_image:SetNativeSize()
    if self.image_size then
        effect_info.fish_image_rt.sizeDelta = self.image_size
    end

    effect_info.num_txt.text = self.show_num
    if effect_info.num_txt_shadow ~= nil then
        effect_info.num_txt_shadow.text = self.show_num
    end

    effect_info.baoji_trans.gameObject:SetActive(false)
    

    self.baoji_cor = coroutine.start(OnPlayCor, self)

    --todo:音效
    --SoundManager.Play("ui_reward_s", SoundType.Prop, false)
    --SoundManager.Play("ui_star", SoundType.UI, false)
end

local function OnDelayTimer(self)
    self.delay_timer = nil
    self:OnStartPlay()
end

--[[
    image_size有的情况要控制图片的大小。
    killbybomb
]]
function M:Play(delay_time, effect_path, effect_name, seat, sprite_bundle, sprite_name, show_num, image_size, crit_num, cb_fun, cb_param)
    self.effect_path = effect_path
    self.effect_name = effect_name
    self.cache_name = effect_name
    self.seat = seat
    self.cb_fun = cb_fun
    self.cb_param = cb_param
    self.sprite_bundle = sprite_bundle
    self.sprite_name = sprite_name
    self.image_size = image_size
    self.show_num = show_num
    self.crit_num = crit_num

    if delay_time ~= nil and delay_time > 0 then
        self.delay_timer = timer_table:Append(OnDelayTimer, delay_time, 1, self)
    else
        self:OnStartPlay()
    end
    
end

function M:OnHandleEnd()
    if self.cb_fun ~= nil then
        self.cb_fun(self.cb_param)
        self.cb_fun = nil
    end

    --做资源释放
    self:Destroy()
end


function M:Destroy()
    if self.baoji_cor ~= nil then
        coroutine.stop(self.baoji_cor)
        self.baoji_cor = nil
    end

    if self.delay_timer ~= nil then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end

    if self.sprite_bundle ~= nil then
        sprLoader:UnLoad(self.sprite_bundle, self.sprite_name)
    end
end


--统一清理方法
local function Clear()
    is_init = false
    seat_2_awardnode = nil
    sprLoader:UnLoadAll()

    for _, cache_list  in pairs(effect_cache_tab) do
        for __, info in ilist(cache_list) do
            local effectMgr = GameModules.GetModule(EGameModuleType.EffectMgr)
        effectMgr:DestroyEffect(info.effectID)
        end
    end

    effect_cache_tab = {}
end
return {new = M.new, Clear = Clear}