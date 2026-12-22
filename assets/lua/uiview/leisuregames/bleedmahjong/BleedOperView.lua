--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/5/29 14:47:37
    Comment     : 流血麻将玩法
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local TimerTable     = require "Common/TimerTable"
local M              = class(UIViewBase)

--换牌方向
local ExchangeDir = {
    ClockWise   = 1, --顺时针
    CounterWise = 2, --逆时针
    Opposite    = 3, --对向
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.recommends = {}
    self.timerTable = nil
    for k, go in pairs(uiElemsBinder.recs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.recommends,ele)
    end
    self.game_start_data   = nil
    self.enter_room_data   = nil
    self.uiCamera          = nil
    self.req_exchange_card = false
    self.my_user_id        = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.recommeds_pos     = {}
    self.countDownTimer    = nil
end

function M:OnShow(enter_room_data)
    local uiElemsBinder  = self.uiElemsBinder
    self.enter_room_data = enter_room_data
    self.timerTable      = TimerTable.new()
    self.uiCamera        = GameModules.UIMgr:GetCamera()
   
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fallDown, self.OnClickFallDown)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calScore, self.OnClickCalScore)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calHu, self.OnClickCalHu)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calZiMo, self.OnClickCalZiMo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calSingle, self.OnClickCalSingle)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calFinal, self.OnClickCalFinal)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fallRec, self.OnClickFallRec)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calLog, self.OnClickCalLog)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calUpdate, self.OnClickCalUpdate)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calDb, self.OnClickCalDb)

    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.OnBleedGameStart)
    Event.AddSelfListener(self, NetEvt.rsp_bleeding_game_swap, self.OnRspBleedingGameSwap)
    Event.AddSelfListener(self, NetEvt.cmd_bleeding_swap_start, self.OnCmdBleedingSwapStart)
    Event.AddSelfListener(self, NetEvt.cmd_game_end, self.OnCMDGameEnd)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnBleedGameStart)
    Event.AddSelfListener(self, InternalEvt.on_bleed_select_exchange_card, self.OnBleedSelectExchangeCard)
    Event.AddSelfListener(self, InternalEvt.on_bleed_exchange_card_uianim, self.OnBleedExchangeCardUiAnim)
    Event.AddSelfListener(self, InternalEvt.on_bleed_exchange_card_animation_done, self.OnBleedExchangeCardAnimationDone)
    Event.AddSelfListener(self, InternalEvt.on_bleed_select_zimo_card, self.OnBleedSelectZimoCard)
    


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
    
end

function M:OnClickOk()
    --换牌开始
    local lookPlayer = self:GetLookPlayer()
    if lookPlayer == nil then
        return
    end
    local selectCards = lookPlayer:GetBleedReadyExChangeCards()
    ---请求换牌
    local args = {}
    for k, card in pairs(selectCards or {}) do
        table.insert(args,card:GetFlag())
    end
    self.normalGameModel:ReqBleedingGameSwap(args)
    self.req_exchange_card = true
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okBtn:SetActive(false)
end

function M:StopCountDownTimer()
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

function M:OnClickCancel()

end

function M:OnClickFallDown()
    --放下手牌
    local lookPlayer = self:GetLookPlayer()
    lookPlayer:PutDownHandCards()
end

function M:OnClickCalScore()
    --执行单局结算流程
    --构造一组数据
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local enter_room_data = game:GetEnterRoomData()    
    local user_profits = {}
    for k,player in pairs(enter_room_data.players) do
        local score = 0
        if k == 1 then
            score = 8000
        end

        if k == 3 then
            score = -8000
        end
        local item = {  
            li_zhi_profit = 0,
            user_id = player.user.user_id,
            is_bao_pai = false,
            point_profit = score
        }
        table.insert(user_profits,item)
    end
    
    local game_end_data = {
        user_profit  = user_profits,
        look_chair_id = self:GetLookChairId()
    }
    UIHelper.ShowView(UIViewDef.BleedResultScore,game_end_data,enter_room_data)
end

function M:OnClickCalHu()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local enter_room_data = game:GetEnterRoomData()    

    local hu_user_id = {}
    local user_profits = {}
    local chong_user_id = 0
    local set_hu = false

   for k,player in pairs(enter_room_data.players) do
        local score = 0
        if self.my_user_id == player.user.user_id then
            table.insert(hu_user_id,player.user.user_id)
            score = 8000
        end

        if self.my_user_id ~= player.user.user_id and set_hu == false then
            chong_user_id = player.user.user_id
            score = -8000
            set_hu = true
        end
        local item = {  
            li_zhi_profit = 0,
            user_id = player.user.user_id,
            is_bao_pai = false,
            point_profit = score
        }
        table.insert(user_profits,item)
   end

    local data = {
        hu_type       = 0,
        hu_user_id    = hu_user_id,
        chong_user_id = chong_user_id,
        profit_list   = user_profits,
        out_list      = {},
    }

    Event.Brocast(InternalEvt.on_bleed_hu_display,data)
end


function M:OnClickCalDb()

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local enter_room_data = game:GetEnterRoomData()    

    local hu_user_id = {}
    local user_profits = {}
    local chong_user_id = 0
    local set_hu = false
    local other = false

   for k,player in pairs(enter_room_data.players) do
        local score = 0
        if self.my_user_id == player.user.user_id then
            table.insert(hu_user_id,player.user.user_id)
            score = 8000
        end

        if self.my_user_id ~= player.user.user_id and set_hu == false then
            chong_user_id = player.user.user_id
            score = -8000
            set_hu = true
        end

        if other == false and player.user.user_id ~= chong_user_id and player.user.user_id ~= self.my_user_id then
            table.insert(hu_user_id,player.user.user_id)
            other = true
        end

        local item = {  
            li_zhi_profit = 0,
            user_id = player.user.user_id,
            is_bao_pai = false,
            point_profit = score
        }
        table.insert(user_profits,item)
    end

    local data = {
        hu_type       = 0,
        hu_user_id    = hu_user_id,
        chong_user_id = chong_user_id,
        profit_list   = user_profits,
        out_list      = {},
    }
    Event.Brocast(InternalEvt.on_bleed_hu_display,data)
end

function M:OnClickCalZiMo()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local enter_room_data = game:GetEnterRoomData()    

    local hu_user_id = {}
    local user_profits = {}
    local chong_user_id = 0
    local set_hu = false
   for k,player in pairs(enter_room_data.players) do
        local score = 0
        if  self.my_user_id == player.user.user_id then
            table.insert(hu_user_id,player.user.user_id)
            score = 8000
        end

        if  self.my_user_id ~= player.user.user_id and set_hu == false then
            chong_user_id = player.user.user_id
            score = -8000
            set_hu = true
        end
        local item = {  
            li_zhi_profit = 0,
            user_id = player.user.user_id,
            is_bao_pai = false,
            point_profit = score
        }
        table.insert(user_profits,item)
   end

    local data = {
        hu_type       = 1,
        hu_user_id    = hu_user_id,
        chong_user_id = chong_user_id,
        profit_list   = user_profits,
        out_list      = {},
    }

    Event.Brocast(InternalEvt.on_bleed_hu_display,data)
end

function M:OnClickCalSingle()
    
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local enter_room_data = game:GetEnterRoomData()   
    local game_start_data = self.normalGameModel:GetGameStartData() 

    local temp =  {
        hu_type_list = {0,1},
        hu_card_map  = {1,2,3},
        user_cards   = {1,2,3,4,5,6,7,8,9},
        -- fu_lou_list  = {1,2,3},
        max_hu_info  = {   

            fang_info = {[1] = {fang_type = 1,fang_num = 1},[2] = {fang_type = 2,fang_num = 2},[3] = {fang_type = 3,fang_num = 2}},
            all_fang_num = 10,
            all_fu = 10,
            all_point = 18000,
        },
        user_id =  self.my_user_id,
 
    }

    local bleeding_win_info_list = {
        temp,
        temp,
    }
    local game_end_data = {

        bleeding_win_info_list = bleeding_win_info_list,
        li_zhi_num = 0,
    }
    UIHelper.ShowView(UIViewDef.BleedResultSingle,game_end_data,enter_room_data,game_start_data)
end



function M:OnClickCalFinal()

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local enter_room_data = game:GetEnterRoomData()   
    local game_start_data = self.normalGameModel:GetGameStartData() 
    enter_room_data.options.game_play = EnumDefine.GamePlayType.BleedMahjong

    local user_data = {}
    local user_hu_details = {}
    local user_chong_details = {}
    local tmp = {
        last_next_pt = 0,
        shao_ji_score = 0,
        luck_score = 0,
        score = 474,
        user_id = 114408529,
        pt_value = 0,
        point_num = 27400,
        last_user_pt = 0,
        rate_value = 0,
        is_shao_ji = false,
        coin = 19*200,
        next_pt_value = 0,
        user_pt_value = 0
    }

    local tmp_hu_info_list =  {
        hu_type_list = {0,1},
        hu_card_map  = {1,2,3},
        user_cards   = {1,2,3,4,5,6,7,8,9},
        -- fu_lou_list  = {1,2,3},
        max_hu_info  = {   

            fang_info = {[1] = {fang_type = 1,fang_num = 1},[2] = {fang_type = 2,fang_num = 2},[3] = {fang_type = 3,fang_num = 2}},
            all_fang_num = 10,
            all_fu = 10,
            all_point = 18000,
        },
        user_id =  self.my_user_id,
 
    }
    local tmp_hu_info = {

        user_cards  = {1,2,3,4,5,6,7,8,9},
        fu_lou_list = {},
        hu_info_list = {
            {
                fang_info = { {fang_type = 1,fang_num = 1},[2] = {fang_type = 2,fang_num = 2},[3] = {fang_type = 3,fang_num = 2}},
                all_fang_num = 10,
                all_fu = 10,
                all_point = 18000,
                is_yi_man_fang = false,
                round = 1,
                hu_card = 1,
            },
            {
                fang_info = { {fang_type = 1,fang_num = 1},[2] = {fang_type = 2,fang_num = 2},[3] = {fang_type = 3,fang_num = 2}},
                all_fang_num = 10,
                all_fu = 10,
                all_point = 18000,
                is_yi_man_fang = false,
                round = 2,
                hu_card = 1,
            },
            {
                fang_info = { {fang_type = 1,fang_num = 1},[2] = {fang_type = 2,fang_num = 2},[3] = {fang_type = 3,fang_num = 2}},
                all_fang_num = 10,
                all_fu = 10,
                all_point = 18000,
                is_yi_man_fang = true,
                round = 3,
                hu_card = 2,
            },
            {
                fang_info = { {fang_type = 1,fang_num = 1},[2] = {fang_type = 2,fang_num = 2},[3] = {fang_type = 3,fang_num = 2}},
                all_fang_num = 10,
                all_fu = 10,
                all_point = 18000,
                is_yi_man_fang = false,
                round = 4,
                hu_card = 3,
            },
        }
    }

    local tmp_chong_info = {
        chong_info_list = {
            {
                hu_users = {
                    {
                        hu_user_id = 0,
                        hu_point = 18000,
                    },
                    {
                        hu_user_id = 0,
                        hu_point = 18000,
                    },
                },
                round = 1,
                chong_user_id = 0,
                chong_point = 1800,
                all_fang_num = 10,
                hu_type = 0,
            },
            {
                hu_users = {
                    {
                        hu_user_id = 0,
                        hu_point = 0,
                    },
                    {
                        hu_user_id = 0,
                        hu_point = 0,
                    }
                   
                },
                round = 2,
                chong_user_id = 0,
                chong_point = 1800,
                all_fang_num = 10,
                hu_type = 1,
            },
            {
                hu_users = {
                  {
                    hu_user_id = 0,
                    hu_point = 0,
                  },
                  {
                    hu_user_id = 0,
                    hu_point = 0,
                  }
                },
                round = 3,
                chong_user_id = 0,
                chong_point = 1800,
                all_fang_num = 10,
                hu_type = 0,
            }

        }
    }

    for k,player in pairs(enter_room_data.players or {}) do
        local item = TableUtil.CloneTable(tmp)
        item.user_id = player.user.user_id
        table.insert(user_data,item)
        for k,v in pairs(tmp_chong_info.chong_info_list or {}) do
            for k,user in pairs(v.hu_users or {}) do
                user.hu_user_id = player.user.user_id
            end
            v.chong_user_id = player.user.user_id
        end
        user_hu_details[player.user.user_id] = tmp_hu_info
        user_chong_details[player.user.user_id] = tmp_chong_info
    end
    local room_end_data = {
        user_data = user_data,
        user_hu_details = user_hu_details,
        user_chong_details = user_chong_details
    }
    UIHelper.ShowView(UIViewDef.GameResultFinal, room_end_data, enter_room_data,game_start_data)
end

function M:OnClickFallRec()
    local uiElemsBinder = self.uiElemsBinder
    local recommend_swap_cards = {9,3,8}
    --获取推荐的牌
    local card_pos = {}
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lockCamera = game:GetLockCamera()
    local uiCamera = self.uiCamera
    local lookPlayer = game.gameTable:GetLookPlayer()
    for idx,card_flag in pairs(recommend_swap_cards or {}) do
        local pos,card = lookPlayer:GetRealCardPos(card_flag,1)
        if pos ~= nil then
            local size = lockCamera.rect
            local screenPos = lockCamera:WorldToScreenPoint(pos)
            local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
            local item = {worldPos = worldPos,cardIdx =card:GetIndexOfSet()}
            table.insert(card_pos,item)   
        end
    end
    --设置推荐
    for idx,item in pairs(card_pos or {}) do
        local node = self.recommends[idx]
        node.go.transform.position = item.worldPos
        local anpos = node.rtf.anchoredPosition
        anpos.y = anpos.y + 100
        node.rtf.anchoredPosition = anpos
        node.go:SetActive(true)
        self.recommeds_pos[item.cardIdx] = {pos = anpos,up = false,node = node}
    end

    --打开换牌提示
    uiElemsBinder.selectCardNode:SetActive(true)
    uiElemsBinder.selected.text = string.format(i18NStr.Fury_Waves_Exchange_Tile_Tisp2,3)
end

function M:OnClickCalLog()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game.gameTable
    local room_data = self.enter_room_data
    local game_start_data = self.normalGameModel:GetGameStartData() 

    local hu_list = {
        {
            hu_user_id = self.my_user_id,
            hu_type = 0,
            chong_user_id = self.my_user_id,
            profit_list = {
                {
                    user_id = self.my_user_id,
                    point_profit = 10000
                },
                {
                    user_id = self.my_user_id,
                    point_profit = -10000
                }
            },
            out_list = {self.my_user_id},
            round = 1,
        },
        {
            hu_user_id = self.my_user_id,
            hu_type = 0,
            chong_user_id = self.my_user_id,
            profit_list = {
                {
                    user_id = self.my_user_id,
                    point_profit = 10000
                },
                {
                    user_id = self.my_user_id,
                    point_profit = -10000
                }
            },
            out_list = {self.my_user_id},
            round = 2,
        },
        {
            hu_user_id = self.my_user_id,
            hu_type = 1,
            chong_user_id = self.my_user_id,
            profit_list = {
                {
                    user_id = self.my_user_id,
                    point_profit = 10000
                },
                {
                    user_id = self.my_user_id,
                    point_profit = -10000
                }
            },
            out_list = {self.my_user_id},
            round = 3,
        },
        {
            hu_user_id = self.my_user_id,
            hu_type = 1,
            chong_user_id = self.my_user_id,
            profit_list = {
                {
                    user_id = self.my_user_id,
                    point_profit = 10000
                },
                {
                    user_id = self.my_user_id,
                    point_profit = -10000
                }
            },
            out_list = {self.my_user_id},
            round = 4,
        },
        {
            hu_user_id = self.my_user_id,
            hu_type = 2,
            chong_user_id = self.my_user_id,
            profit_list = {
                {
                    user_id = self.my_user_id,
                    point_profit = 10000
                },
                {
                    user_id = self.my_user_id,
                    point_profit = -10000
                },
                {
                    user_id = self.my_user_id,
                    point_profit = -10000
                },
                {
                    user_id = self.my_user_id,
                    point_profit = -10000
                }
            },
            out_list = {self.my_user_id},
            round = 4,
        },
    
    }

    local lookPlayer = self:GetLookPlayer()
    lookPlayer:SetBleedHuData(hu_list)

    UIHelper.ShowView(UIViewDef.BleedLog,room_data,game_start_data)
end

function M:OnClickCalUpdate()

    local temp = {
        hu_user_id = self.my_user_id,
        hu_type = 0,
        chong_user_id = self.my_user_id,
        profit_list = {
            {
                user_id = self.my_user_id,
                point_profit = 10000
            },
            {
                user_id = self.my_user_id,
                point_profit = -10000
            }
        },
        out_list = {self.my_user_id},
        round = 1,
    }
    local lookPlayer = self:GetLookPlayer()
    lookPlayer:PushBleedHuData(temp)
end


--获取player
function M:GetPlayer(user_id)
    if self.enter_room_data == nil then
        return
    end

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game.gameTable
    local room_data = self.enter_room_data
    local pos_at = 1
    for k,v in pairs(room_data.players) do
        if v.user.user_id == user_id then
            pos_at = v.position_at
            break
        end
    end
    local player = gameTable:GetPlayer(pos_at + 1)
    return player
end


function M:GetLookChairId()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game.gameTable
    local chair_id = gameTable:GetLookChairID()
    return chair_id
end

--换牌开始
function M:OnCmdBleedingSwapStart(bleed_data,recommend_swap_cards,hide_cd)
    
    local data = self.normalGameModel:GetGameStartData() 
    local uiElemsBinder = self.uiElemsBinder
    local recommend_swap_cards = data.recommend_swap_cards or recommend_swap_cards
    --获取推荐的牌
    local card_pos = { }
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lockCamera = game:GetLockCamera()
    local uiCamera = self.uiCamera
    local lookPlayer = game.gameTable:GetLookPlayer()
    local card_idxs = {}
    for idx,card_flag in pairs(recommend_swap_cards or {}) do
        if card_idxs[card_flag] == nil then
            card_idxs[card_flag] = 0
        end
        card_idxs[card_flag] = card_idxs[card_flag] + 1
        local pos,card = lookPlayer:GetHandCardPos(card_flag,card_idxs[card_flag])
        if pos ~= nil then
            local size = lockCamera.rect
            local screenPos = lockCamera:WorldToScreenPoint(pos)
            local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
            local item = {worldPos = worldPos,cardIdx =card:GetIndexOfSet()}
            table.insert(card_pos,item)   
        end
    end
    --设置推荐
    for idx,item in pairs(card_pos or {}) do
        local node = self.recommends[idx]
        node.go.transform.position = item.worldPos
        local anpos = node.rtf.anchoredPosition
        anpos.y = anpos.y + 100
        node.rtf.anchoredPosition = anpos
        node.go:SetActive(true)
        self.recommeds_pos[item.cardIdx] = {pos = anpos,up = false,node = node}
    end

    uiElemsBinder.okBtn:SetActive(false)

    if hide_cd then
        return
    end

    --打开换牌提示
    uiElemsBinder.selectCardNode:SetActive(true)
    uiElemsBinder.selected.text = string.format(i18NStr.Fury_Waves_Exchange_Tile_Tisp2,0)

    --打开倒计时
    local swap_fixed_time = bleed_data.swap_fixed_time
    local swap_var_time = bleed_data.swap_var_time
    if swap_fixed_time > 0 or swap_var_time > 0 then
        uiElemsBinder.addCDNode:SetActive(true)
        self:UpdateAddCDTime(swap_fixed_time, swap_var_time)
        self:StopCountDownTimer()
    else
        uiElemsBinder.addCDNode:SetActive(false)
    end

    self.countDownTimer = self.timerTable:Append(function()
        if swap_fixed_time > 0 then
            swap_fixed_time = swap_fixed_time - 1
        else
            swap_var_time = swap_var_time - 1
        end
        self:UpdateAddCDTime(swap_fixed_time, swap_var_time)
    end, 1, swap_fixed_time + swap_var_time)
end

--换牌结束
function M:OnBleedExchangeCardUiAnim(swap_type)

    self:StopCountDownTimer()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.exchangeNode:SetActive(true)
    uiElemsBinder.selectCardNode:SetActive(false)
    uiElemsBinder.addCDNode:SetActive(false)
    uiElemsBinder.bigCDTxt.gameObject:SetActive(false)
    uiElemsBinder.okBtn:SetActive(false)

    for k,go in pairs(uiElemsBinder.recs or {}) do
        go:SetActive(false)
    end
    --换牌动画
    local show_str = ""
    if swap_type == ExchangeDir.CounterWise then
        --逆时针
        show_str = i18NStr.Fury_Waves_Exchange_Anticlockwise
        uiElemsBinder.dir1:SetActive(true)
        uiElemsBinder.dir2:SetActive(false)
        uiElemsBinder.dir3:SetActive(false)
    end
    
    if swap_type == ExchangeDir.ClockWise then
        --顺时针
        show_str = i18NStr.Fury_Waves_Exchange_Clockwise
        uiElemsBinder.dir1:SetActive(false)
        uiElemsBinder.dir2:SetActive(true)
        uiElemsBinder.dir3:SetActive(false)
    end

    if swap_type == ExchangeDir.Opposite then
        --对向
        show_str = i18NStr.Fury_Waves_Exchange_Opposite
        uiElemsBinder.dir1:SetActive(false)
        uiElemsBinder.dir2:SetActive(false)
        uiElemsBinder.dir3:SetActive(true)
    end
    uiElemsBinder.changeDesc.text = show_str
end

function M:OnCMDGameEnd()
    local uiElemsBinder = self.uiElemsBinder   
    uiElemsBinder.exchangeNode:SetActive(false)
    uiElemsBinder.selectCardNode:SetActive(false)
    for k,go in pairs(uiElemsBinder.recs or {}) do
        go:SetActive(false)
    end
    uiElemsBinder.okBtn:SetActive(false)
    uiElemsBinder.cancelBtn:SetActive(false)
end

function M:OnBleedExchangeCardAnimationDone()
    local uiElemsBinder = self.uiElemsBinder   
    uiElemsBinder.exchangeNode:SetActive(false)
    uiElemsBinder.selectCardNode:SetActive(false)
    for k, ele in pairs(self.recommends or {}) do
        ele.go:SetActive(false)    
    end
end


function M:OnBleedSelectZimoCard(flag)
    local uiElemsBinder = self.uiElemsBinder 
    uiElemsBinder.selectZiMoNode:SetActive(flag)
end

function M:OnBleedSelectExchangeCard(select_num,cards)

    if self.req_exchange_card then
        return
    end

    local lookPlayer = self:GetLookPlayer()
    local uiElemsBinder = self.uiElemsBinder 
    if select_num >= 3 then
        uiElemsBinder.okBtn:SetActive(true)
        lookPlayer:DisableBleedCards()
    else
        uiElemsBinder.okBtn:SetActive(false)
        lookPlayer:ReadyAllBleedCards()
    end

    local select_recommends_idxs = {}
    --若牌被抬起，推荐tag也要提高
    for k,card in pairs(cards or {}) do
        local cardIdx = card:GetIndexOfSet()
        local recinfo = self.recommeds_pos[cardIdx]
        if recinfo  then 
            if recinfo.up == false then
                local anpos = recinfo.node.rtf.anchoredPosition
                anpos.y = anpos.y + 70
                recinfo.node.rtf.anchoredPosition = anpos
                recinfo.up = true
            end
            select_recommends_idxs[cardIdx] = true
        end
    end

    --未被选择的推荐要放下
    for cardIdx,v in pairs(self.recommeds_pos or {}) do
        if not select_recommends_idxs[cardIdx] then
            v.node.rtf.anchoredPosition = v.pos
            v.up = false
        end
    end
    uiElemsBinder.selected.text = string.format(i18NStr.Fury_Waves_Exchange_Tile_Tisp2,#cards)
end

function M:OnBleedGameStart(data,disable_anim)
    --游戏开始
    local uiElemsBinder = self.uiElemsBinder
    self.game_start_data = data
    self.req_exchange_card = false
    self:StopCountDownTimer()
    uiElemsBinder.selectCardNode:SetActive(false)
    uiElemsBinder.exchangeNode:SetActive(false)
    uiElemsBinder.addCDNode:SetActive(false)
end

function M:UpdateAddCDTime(fixed_time, var_time)

    local uiElemsBinder = self.uiElemsBinder
    if fixed_time > 0 and var_time > 0 then
        uiElemsBinder.addCDNode:SetActive(true)
        uiElemsBinder.cDTxt.text = fixed_time
        uiElemsBinder.addCDTxt.text = var_time
        if fixed_time + var_time == 3 then
            SoundManager.Play(EnumDefine.SoundName.GameOperCountDown, SoundType.GameAct)
        end
    else
        local bigCDTxt = uiElemsBinder.bigCDTxt
        uiElemsBinder.addCDNode:SetActive(false)
        bigCDTxt.gameObject:SetActive(true)
        local cur_time = 0
        if var_time > 0 then
            cur_time = var_time
        else
            cur_time = fixed_time
        end
        bigCDTxt.text = cur_time
        if cur_time <= 3 then
            if cur_time == 3 then
                SoundManager.Play(EnumDefine.SoundName.GameOperCountDown, SoundType.GameAct)
            end
        end
        if cur_time <= 0 then
            self:StopCountDownTimer()
        end
    end
end

--开始换牌
function M:OnRspBleedingGameSwap()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.exchangeNode:SetActive(false)
    uiElemsBinder.selectCardNode:SetActive(true)
    uiElemsBinder.selected.text = i18NStr.Fury_Waves_Exchange_Tile_Tisp3
    uiElemsBinder.addCDNode:SetActive(false)
    uiElemsBinder.bigCDTxt.gameObject:SetActive(false)
    uiElemsBinder.okBtn:SetActive(false)

    local lookPlayer = self:GetLookPlayer()
    lookPlayer:ReadyAllBleedCards()
    self:StopCountDownTimer()
end

function M:GetLookPlayer()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lockCamera = game:GetLockCamera()
    local uiCamera = self.uiCamera
    local lookPlayer = game.gameTable:GetLookPlayer()
    return lookPlayer
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.selectTxt.text = i18NStr.Fury_Waves_Exchange_Tile_Tisp1
    uiElemsBinder.changeCard.text = i18NStr.Fury_Waves_Exchange_In
    for k,ele in pairs(self.recommends or {}) do
        ele.name.text = i18NStr.Fury_Waves_Exchange_Recommend
    end
    uiElemsBinder.selected.text = string.format(i18NStr.Fury_Waves_Exchange_Tile_Tisp2,0)
    uiElemsBinder.selectZiMoTxt.text = i18NStr.Fury_Waves_tsumo_tips
    UIHelper.LoadTableBtnsIcon(uiElemsBinder.okBtnImg,"Inning_btn_operate_ok",self.uiResLoaderCmptCache,true)
end 

return M
