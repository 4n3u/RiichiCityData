--[[
    爆奖流程处理
    所有的爆奖都是从此handler 入口。
    所有爆奖都是有Play, OnHandleEnd (播放结束调用), Destroy(清理掉资源).
]]

local coroutine = coroutine

--step1:金币数字跳动的动画时长
local jump_text_scale_time = 0.4
--跳动后向上移动
--local jump_text_move_time = 0.5
local jump_text_move_time = 1.5
--step3:金币动画缩放的时长
local coin_eff_scale_time = 1.3
--step4:缩放后移动的时长
local coin_eff_move_time = 0.3
--step5: 金币增加数字动画移动时长
local increase_text_move_time = 0.6


local TextJumpHandler = require "Modules/Explosion/TextJumpHandler"
local SingleCoinHandler = require "Modules/Explosion/SingleCoinHandler"
local TextIncreaseHandler = require "Modules/Explosion/TextIncreaseHandler"

local BigAwardEffectHandler = require "Modules/Explosion/BigAwardEffectHandler"
local PlateEffectHandler = require "Modules/Explosion/PlateEffectHandler"

local M = class()

function M:ctor(owner, id)
    self.owner = owner
    self.id = id
end


local function PlayIncreaseTxtCallBack(self)
    self.increase_txt_handler = nil
    self:OnHandleEnd()
end


--[[
    播放正常的 金币爆奖效果
    step1: 在死鱼的地方播放获得数字表现效果.
    step2: 播放金币跳动-》 飞向玩家位置
    step3: 在玩家位置播放 金币增加效果
]]
local function PlayTxtAndCoinEffCor(self, data, cb_fun)
    local coin_count = data.coin_count
    if coin_count == nil or coin_count == 0 then
        logError("PlayTxtAndCoinEff coinCount = %s", coin_count)
        if self.cb_fun ~= nil then
            self.cb_fun(self.owner, self.id)
        end
        return
    end

    --数字跳动
    local jump_txt_handler = TextJumpHandler.new()
    jump_txt_handler:Play(data.jump_txt_name, data.jump_txt_str, data.jump_txt_color, data.src_pos_2d, data.show_baoji, data.jump_txt_scale_vec3, data.jump_txt_move_y, jump_text_scale_time, jump_text_move_time)
    self.jump_txt_handler = jump_txt_handler

    coroutine.wait(jump_text_scale_time)

    --播放金币跳动-》 飞向玩家位置
    self.coin_handler_tab = {}
    for i = 1, coin_count do
        coroutine.wait(0.1 * i)
        local handler = SingleCoinHandler.new()
        handler:Play(data.src_pos_2d, data.dst_pos, data.coin_eff_path, data.coin_eff, coin_eff_scale_time, coin_eff_move_time)
        table.insert(self.coin_handler_tab, handler)
    end

    coroutine.wait(coin_eff_scale_time + coin_eff_move_time)

    self.coin_handler_tab = nil

    --目前只有自己的玩家才显示金币增加下过
    if data.is_increase_txt then
        --金币数字增加动画，在玩家的金币栏位置
        -- self.increase_txt_handler = TextIncreaseHandler.new()
        -- self.increase_txt_handler:Play(data.increase_txt_str, data.src_pos, data.increase_txt_move_y, increase_text_move_time)
        self:CreateIncreaseTxt(data.increase_txt_str, data.text_src_pos, data.increase_txt_move_y)
        --coroutine.wait(increase_text_move_time)
    else
        --确保正确 做一次回收
        self:OnHandleEnd()
    end
    
end

function M:CreateIncreaseTxt(increase_txt_str, src_pos, increase_txt_move_y)
    self.increase_txt_handler = TextIncreaseHandler.new()
    self.increase_txt_handler:Play(increase_txt_str, src_pos, increase_txt_move_y, increase_text_move_time, PlayIncreaseTxtCallBack, self)
end

--处理结束
function M:OnHandleEnd()
    if self.cb_fun ~= nil then
        self.cb_fun(self.owner, self.id)
        self.owner = nil
        self.cb_fun = nil
    end

    self:Destroy()
end

--做资源释放
function M:Destroy()
    if self.jump_txt_handler ~= nil then
        self.jump_txt_handler:Destroy()
        self.jump_txt_handler = nil
    end

    if self.coin_handler_tab ~= nil then
        for _, handler in ipairs(self.coin_handler_tab) do
            handler:Destroy()
        end
        self.coin_handler_tab = nil
    end

    if self.increase_txt_handler ~= nil then
        self.increase_txt_handler:Destroy()
        self.increase_txt_handler = nil
    end

    if self.plate_handler ~= nil then
        self.plate_handler:Destroy()
        self.plate_handler = nil
    end

    if self.big_award_handler ~= nil then
        self.big_award_handler:Destroy()
        self.big_award_handler = nil
    end

    if self.cor ~= nil then
        coroutine.stop(self.cor)
        self.cor = nil
    end

end

function M:PlayTxtAndCoinEff(data, cb_fun)
    self.cb_fun = cb_fun
    self.data = data
    self.cor = coroutine.start(PlayTxtAndCoinEffCor, self, data, cb_fun)
end

local function OnPlayPlateCallBack(self)
    self.plate_handler = nil
    --是否需要展示增加金币效果
    if self.data.is_increase_txt then
        self:CreateIncreaseTxt(self.data.increase_txt_str, self.data.text_src_pos, self.data.increase_txt_move_y)
    else
        self:OnHandleEnd()
    end
    
end


local function OnPlayBigAwardCallBack(self)
    self.big_award_handler = nil
    --还有底盘动画
    if self.data.plate_reward == 1 then
        self:PlayPlateEff(self.data, self.cb_fun)
    else
        if self.data.is_increase_txt then
            self:CreateIncreaseTxt(self.data.increase_txt_str, self.data.text_src_pos, self.data.increase_txt_move_y)
        else
            self:OnHandleEnd()
        end
        
    end
end

--[[
    播放爆大奖动画 配置表里面配置了RewardType, plateReward
    plate_data PlateEffectHandler里面需要用到的参数
    is_increase_txt: 是否有增加金币效果
]]
function M:PlayBigAwardEff(data, cb_fun)
    self.cb_fun = cb_fun
    self.data = data
    if data.reward_type ~= 0 then
        local big_award_handler = BigAwardEffectHandler.new()
        self.big_award_handler = big_award_handler
        big_award_handler:Play(data.reward_delay_time, data.reward_type, data.total_num, OnPlayBigAwardCallBack, self)
    end
end

--
function M:PlayPlateEff(data, cb_fun)
    self.cb_fun = cb_fun
    self.data = data
    local plate_handler = PlateEffectHandler.new()
    self.plate_handler = plate_handler
    plate_handler:Play(data.plate_delay_time, data.plate_effect_path, data.plate_effect_name, data.seat, data.plate_sprite_bundle, data.plate_sprite_name, data.total_num, data.plate_image_size, data.crit_num, OnPlayPlateCallBack, self)
end


--静态方法
--退出房间时候 统一条用清理
local function Clear()
    TextIncreaseHandler.Clear()
    BigAwardEffectHandler.Clear()
    PlateEffectHandler.Clear()
end
return {new = M.new, Clear = Clear}