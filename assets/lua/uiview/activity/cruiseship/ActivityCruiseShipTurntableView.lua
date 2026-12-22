--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/26 10:28:32
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cruiseShipModel = GameModules.ModelMgr:GetModel(EModelType.CruiseShipModel)
    self.page_list = {}  --一维
    self.page_grids = {  --二维
        [1] = {},
        [2] = {},
        [3] = {}
    }
    for _,go in pairs(uiElemsBinder.pageItems or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.page_list,ele)
    end
    --初始化二维数组 {data ,ele}
    self:UpdatePageGrids()
    self.round_list = uiElemsBinder.roundItems
    self.roll_trans = uiElemsBinder.inner.transform
    self.eff_line_go = uiElemsBinder.effectLine

    self.angle_speed = 700
    self.is_keep = false
    self.start_roll = false --是否开始滚动
    self.activity_data = nil
    self.activity_id = nil
    self.cur_angle = 0 --当前的旋转的度数
    self.aim_angle = 0 --目标度数
    self.display_cor = nil 
    self.free_line_gos = {}
    self.cur_line_num = 0
end

function M:OnShow(activity_data)

    if activity_data == nil then
        return 
    end
    self.activity_id = activity_data.activityId
    self.activity_data = activity_data
    self.timerTable = TimerTable.new()
    self:OnTurnTableUser()
    self:OnUpdateTurnTable()
    UpdateBeat:Add(self.OnUpdate, self)
end

--更新二维数组
function M:UpdatePageGrids(datas)
    if datas == nil then
        self.page_grids[1][1] = { ele = self.page_list[7]}
        self.page_grids[1][2] = { ele = self.page_list[6]}
        self.page_grids[1][3] = { ele = self.page_list[5]}

        self.page_grids[2][1] = {ele = self.page_list[8]}
        self.page_grids[2][2] = {ele = nil }
        self.page_grids[2][3] = {ele = self.page_list[4] }

        self.page_grids[3][1] = {ele = self.page_list[1]}
        self.page_grids[3][2] = {ele = self.page_list[2]}
        self.page_grids[3][3] = {ele = self.page_list[3]}

    else
        self.page_grids[1][1].data = datas[7]
        self.page_grids[1][2].data = datas[6]
        self.page_grids[1][3].data = datas[5]

        self.page_grids[2][1].data = datas[8]
        self.page_grids[2][2].data = nil
        self.page_grids[2][3].data = datas[4]

        self.page_grids[3][1].data = datas[1]
        self.page_grids[3][2].data = datas[2]
        self.page_grids[3][3].data = datas[3]
    end
end

function M:RefreshRoundInfo()
    for idx,icon in pairs(self.round_list or {}) do
        local item = self.show_goods[idx]
        if item then
            local item_cfg = Configuration.item_config[item.itemId]
            if item_cfg then

                if item.itemId == 10002  then
                    if item.count >= 999 then
                        icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityCruiseShip","item_big_2")
                    elseif item.count >= 666 then
                        icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityCruiseShip","item_big_1")
                    else
                       icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                    end
                else
                    icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end     
            end
        end
    end
end

function M:RefreshPageInfo()
    for idx,ele in pairs(self.page_list or {}) do
        local item = self.show_goods[idx]
        if item then
            local item_cfg = Configuration.item_config[item.itemId]
            if item_cfg then

                if item.itemId == 10002  then
                    if item.count >= 999 then
                        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityCruiseShip","item_big_2")
                    elseif item.count >= 666 then
                        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityCruiseShip","item_big_1")
                    else
                        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                    end
                else
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end       
                ele.get:SetActive(self:GetItemIsGet(idx))
                ele.num.text = "X"..item.count
            end
        end
    end
end

function M:AimLineFun(timeFraction)
  return -2 * timeFraction + 2 + 0.1
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBtn, self.OnClickInfo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.on, self.OnClickOn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.off, self.OnClickOff)
    UITools.AddSelfButtonClick(self, uiElemsBinder.turn, self.OnClickTurn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.turnDone, self.OnClickDone)
    
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBg, self.OnClickCurrency)
    for idx,go in pairs(uiElemsBinder.clickEvs or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,idx)
    end

    for idx,go in pairs(uiElemsBinder.pageItems or {}) do
        UITools.AddSelfClickHandle(self, go.gameObject, self.OnClickGoods,idx)
    end
    Event.AddSelfListener(self, InternalEvt.turnTableUser, self.OnTurnTableUser)
    Event.AddSelfListener(self, InternalEvt.spinTurnTable, self.OnSpinTurnTable)
    Event.AddSelfListener(self, InternalEvt.updateTurnTable, self.OnUpdateTurnTable)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    UpdateBeat:Remove(self.OnUpdate, self)
    self:RemoveDisplayCor()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

----------------------------------------------------------------
function M:OnUpdate()
    if self.start_roll then
        local deltaTime = Time.deltaTime 
        local cur_angle = self.roll_trans.localEulerAngles
        local precent = self.cur_angle / self.aim_angle
        local progress = self:AimLineFun(precent) 
        local run_ang = self.angle_speed * progress * deltaTime
        self.roll_trans.localEulerAngles = cur_angle + cache_vec3:Set(0,0,-run_ang)
        self.cur_angle = self.cur_angle + run_ang
        if self.cur_angle >= self.aim_angle then
            self.start_roll = false
            self:PopTurnResult()
        end       
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.ActivityCruiseShipTip,self.activity_data)
end

function M:OnClickInfo()

    local round_data = self.cruiseShipModel:GetRoundData()
    if round_data == nil then
        return
    end
    local show_rewards = round_data.bingoAwards or {}
    UIHelper.ShowView(UIViewDef.ActivityCruiseShipInfo,show_rewards)
end

function M:OnClickOn()
    self.is_keep = false
    self:RefreshTurnShow()
end

function M:OnClickOff()
    self.is_keep = true
    self:RefreshTurnShow()
   
end

function M:OnClickTurn()

    if self.is_keep then
        CommonHelper.GameFlowLog("activity_goldship_wheel_roll_many_click")
    else
        CommonHelper.GameFlowLog("activity_goldship_wheel_roll_once_click")
    end
    
    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    --货币不足
    if main_page_data.coinNum < 40 then
        CommonHelper.ShowTips(i18NStr.act_goldship_tips_nochips)
        return 
    end

    local round_data = self.cruiseShipModel:GetRoundData()
    if round_data == nil then
        return
    end

    local less_count = 2500 - (round_data.cycleTurntableCount or 0)
    --次数不足
    if less_count <= 0 and round_data.cardNum >= 5  then
        CommonHelper.ShowTips(i18NStr.act_goldship_tips_nospins)
        return 
    end
    self.cruiseShipModel:spinTurnTable(self.activity_id,self.is_keep)
end


function M:OnClickDone()

    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    --货币不足
    if main_page_data.coinNum < 40 then
        CommonHelper.ShowTips(i18NStr.act_goldship_tips_nochips)
        return 
    end

    local round_data = self.cruiseShipModel:GetRoundData()
    if round_data == nil then
        return
    end

    local less_count = 2500 - (round_data.cycleTurntableCount or 0)
    --次数不足
    if less_count <= 0 and round_data.cardNum >= 5  then
        CommonHelper.ShowTips(i18NStr.act_goldship_tips_nospins)
        return 
    end
end

function M:OnClickCurrency(go)
    local id = 10036
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnClickGoods(go,idx)
    local data = self.show_goods[idx]
    if data == nil then
        return
    end
    local id = data.itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:GetCurAngle()
    return self.roll_trans.eulerAngles.z
end

--根据物品id返回对应的角度数据
function M:GetAimAngleByIdx(cur_angle,aim_idx)
    if aim_idx == nil then
        return
    end
    local round = math.random(2,4)
    local offset = 360 * round + (9 - aim_idx) * 45 + cur_angle    
    return offset
end

function M:ActiveIgnoreMask(flag)
    self.uiElemsBinder.igoreMask:SetActive(flag)
end

function M:RefreshTurnShow()
    local uiElemsBinder = self.uiElemsBinder
    local is_on = self.is_keep
    uiElemsBinder.on:SetActive(is_on)
    uiElemsBinder.off:SetActive(not is_on)
    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local round_data = self.cruiseShipModel:GetRoundData()
    if round_data == nil then
        return
    end
    local currency = main_page_data.coinNum
    local finish_card = round_data.cardNum >= round_data.maxCardNum
    if finish_card then
        if self.is_keep then
            local less_count = 2500 - (round_data.cycleTurntableCount or 0)
            local can_turn_num = math.floor(currency / 40)
            if less_count >= 10 and can_turn_num >= 10 then
                uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,10,10 * 40)
            elseif less_count > 0 and can_turn_num > 0 then
                local min_num = math.min(less_count,can_turn_num)
                uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,min_num,min_num * 40)
            else
                uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,10,10 * 40)
            end
        else
            uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,1,1 * 40)
        end
    else
        if self.is_keep then
            local can_turn_num = math.floor(currency / 40)
            if can_turn_num >= 10 then
                uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,10,10 * 40)
            elseif can_turn_num > 0 and can_turn_num < 10 then
                uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,can_turn_num,can_turn_num * 40)
            else
                uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,10,10 * 40)
            end
        else
            uiElemsBinder.turnTxt.text = string.format(i18NStr.act_goldship_tips_cost,1,1 * 40)
        end
    end
end

function M:RefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = ""
end

function M:OnTurnTableUser()
    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local round_data = self.cruiseShipModel:GetRoundData()
    if round_data == nil then
        return
    end
    local less_count = 2500 - (round_data.cycleTurntableCount or 0)
    uiElemsBinder.currencyNum.text = main_page_data.coinNum
    if main_page_data.coinNum < 40 or less_count <= 0 then
        uiElemsBinder.turn:SetState(EnumDefine.ButtonState.Gray)
        uiElemsBinder.fX:SetActive(false)
    else
        uiElemsBinder.turn:SetState(EnumDefine.ButtonState.Normal)
        uiElemsBinder.fX:SetActive(true)
    end
    self:RefreshTurnShow()
end

function M:OnSpinTurnTable(data,req_data)
    local result_data = self.cruiseShipModel:GetLastRoundResult()
    if result_data == nil then
        return 
    end
    SoundManager.PlayWithPath(EResType.Audios_cruiseship, "effect_wheel", SoundType.UI, false)
    local roll_aim_idx = nil
    if req_data.keep then
        --连转
        roll_aim_idx = result_data.turnTableNum[#result_data.turnTableNum]
    else
        roll_aim_idx = result_data.turnTableNum[1]
    end

    if self.start_roll == false then
        local cur = self:GetCurAngle()
        local aim_idx = roll_aim_idx
        self.aim_angle = self:GetAimAngleByIdx(cur,aim_idx)
        self.cur_angle = 0
        self.start_roll = true
        self:ActiveIgnoreMask(true)
    end
end

function M:PopTurnResult()
    local result_data = self.cruiseShipModel:GetLastRoundResult()
    if result_data == nil then
        return 
    end
    local round_data = self.cruiseShipModel:GetRoundData()
    if round_data == nil then
        return
    end
    local result_nums = result_data.turnTableNum
    local rewards = {}
    local has_new_get = false
    for k,num_idx in pairs(result_nums or {}) do
        local item = self.show_goods[num_idx]
        if has_new_get == false then
            has_new_get = self:GetItemIsNewGet(num_idx)
        end
        if item then
            local show_data = {itemID = item.itemId, num = item.count,category = item.categor }
            table.insert(rewards,show_data)
        end
    end
    local cardNum = round_data.cardNum
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.fX1.transform.parent = uiElemsBinder.freeNode.transform
    uiElemsBinder.fX1Rtf.anchoredPosition = Vector3.New(2.2,252.15,0)
    uiElemsBinder.fX1Rtf.localEulerAngles = Vector3.New(0,0,0)
    uiElemsBinder.fX1.transform.parent = uiElemsBinder.effectNode.transform
    uiElemsBinder.fX1:SetActive(false)
    uiElemsBinder.fX1:SetActive(true)

    if #rewards > 0 then
        self.timerTable:Append(function()
            CommonHelper.ShowReward(rewards,function()
                if has_new_get and cardNum < 5 then
                    self:RemoveDisplayCor()
                    local change_new_card = #result_data.newTurnTableAwards > 0
                    self.display_cor = coroutine.start(self.PlayDisplayCor,self,result_nums,cardNum,change_new_card)
                else
                    self:OnUpdateTurnTable()
                    self:ActiveIgnoreMask(false)
                end
            end)
        end,1,1)
    end
end

function M:OnUpdateTurnTable()
    local round_data = self.cruiseShipModel:GetRoundData()
    if round_data == nil then
        return
    end
    local grid_get_data = self.cruiseShipModel:GetGridGetData()
    -- 刷新
    self.show_goods = round_data.turnTableAwards
    self:RefreshRoundInfo()
    self:RefreshPageInfo()
    self:UpdatePageGrids(grid_get_data)
    --蓋章的數據
    self.cur_line_num = self:GetLineCount()
    local finish_card = round_data.cardNum >= round_data.maxCardNum
    local on_turn_num = 2500 - (round_data.cycleTurntableCount or 0)
    self.uiElemsBinder.done:SetActive(finish_card)
    self.uiElemsBinder.turnDone:SetActive(finish_card and on_turn_num <= 0)
    self.uiElemsBinder.turn.gameObject:SetActive( not (finish_card and on_turn_num <= 0))
    if finish_card then
        local num_text = string.format("<color=#ffe86b> %s </color>",math.min(round_data.cycleTurntableCount + 1,2500))
        self.uiElemsBinder.turnInfo.text = string.format(i18NStr.act_goldship_title_roll,num_text)
    else
        local num_text = string.format("<color=#ffe86b> %s </color>",math.min(round_data.cardNum + 1,round_data.maxCardNum))
        self.uiElemsBinder.turnInfo.text = string.format(i18NStr.act_goldship_title_cards,num_text)
    end
end

function M:GetItemIsGet(idx)
    local grid_get_data = self.cruiseShipModel:GetGridGetData()
    if grid_get_data then
        return grid_get_data[idx].get
    end
    return false
end

function M:GetItemIsNewGet(idx)
    local grid_get_data = self.cruiseShipModel:GetGridGetData()
    if grid_get_data then
        return grid_get_data[idx].new_get
    end
end

function M:PlayDisplayCor(result_nums,cardNum,change_new_card)

    coroutine.wait(0.5)     
    --盖章
    for k,idx in pairs(result_nums or {} ) do
        local ele = self.page_list[idx]
        if ele and ele.get.activeSelf == false then
            ele.get:SetActive(true)
            ele.getAnim:Play("Get_Anim")
            ele.getAnim:Update(0)
            local random_idx = math.random(1,3)
            SoundManager.PlayWithPath(EResType.Audios_cruiseship, "effect_stamp_"..random_idx, SoundType.UI, false)
            coroutine.wait(0.5)     
        end
    end
    local cols,rows,diagonals = self:GetCanLineCord()
    local go_list = {}
    --生成线段特效
    if #cols > 0 then
        for k,col in pairs(cols) do
            local col_go = self:GetFreeLineGo()
            local one = col[1]
            local posx = self.page_grids[one.x][one.y].ele.go.transform.localPosition.x
            local pos = col_go.transform.localPosition
            pos.y = 21
            pos.x = posx
            col_go.transform.localPosition = pos
            col_go.transform.localEulerAngles = Vector3.New(0,0,-90)
            col_go:SetActive(true)
            table.insert(go_list,col_go)
        end
    end

    if #rows > 0 then
        for k,row in pairs(rows or {}) do
            local row_go = self:GetFreeLineGo()
            local one = row[1]
            local posy = self.page_grids[one.x][one.y].ele.go.transform.localPosition.y
            local pos = row_go.transform.localPosition
            pos.y = posy
            pos.x = 0
            row_go.transform.localPosition = pos
            row_go.transform.localEulerAngles = Vector3.New(0,0,0)
            row_go:SetActive(true)
            table.insert(go_list,row_go)
        end
    end
    
    if #diagonals > 0 then
        for k,diagonal in pairs(diagonals or {}) do
            local one = diagonal[1]
            if one.x == 1 and one.y == 1 then
                local diag_go = self.uiElemsBinder.effectLineL
                diag_go:SetActive(true)
            else
                local diag_go = self.uiElemsBinder.effectLineR
                diag_go:SetActive(true)
            end
        end
    end
   
    if  #cols > 0 or  #rows > 0 or  #diagonals > 0 then
        SoundManager.PlayWithPath(EResType.Audios_cruiseship, "effect_bingo", SoundType.UI, false)
        coroutine.wait(0.5) 
    end

    for k,go in pairs(go_list or {}) do
        go:SetActive(false)
        table.insert(self.free_line_gos,go)
    end

    self.uiElemsBinder.effectLineL:SetActive(false)
    self.uiElemsBinder.effectLineR:SetActive(false)

    self.cruiseShipModel:ReSetAllNewGet()
    --展示线奖励
    local new_line_num = self:GetLineCount()
    self:ShowLineReward(self.cur_line_num,new_line_num,cardNum)
    self.cur_line_num = new_line_num
    if change_new_card then
        --换卡
        self.cruiseShipModel:ChangePage()
        self:OnUpdateTurnTable()
    end
    self:ActiveIgnoreMask(false)
end

function M:GetLineCount()
    local col_list,row_list,diagonal_list = self:GetCanLineCord(true)
    local line_count = #col_list + #row_list + #diagonal_list
    return line_count
end

function M:ShowLineReward(line_start,line_end,cardNum)
    if line_start >= line_end then
        return 
    end
    local shows = {}
    local idxs = {}
    local round_data = self.cruiseShipModel:GetRoundData()
    local show_rewards = round_data.bingoAwards or {}
    for i = line_start + 8 * cardNum + 1,line_end + 8 * cardNum do
        local item = show_rewards[i]
        table.insert(idxs,i)
        if item.award then
            local show_data = {itemID = item.award.itemId, num = item.award.count,category = item.award.categor }
            table.insert(shows,show_data)
        end
    end
    CommonHelper.ShowReward(shows)
    self.cruiseShipModel:SetLineReward(idxs)
end

function M:GetFreeLineGo()
    if self.free_line_gos[1] then
        local go = self.free_line_gos[1]
        table.remove(self.free_line_gos,1)
        return go
    else
        local diag_go = FunctionUtil.newObject(self.eff_line_go,self.uiElemsBinder.itemsRtf)
        return diag_go
    end
end

function M:GetCanLineCord(all_check)

    local col = {}
    for x = 1,3 do
        local can_eliminate = {}
        local has_new_get = false
        for y = 1,3 do
           local grid = self.page_grids[x][y]
           if has_new_get == false then
                if grid.data then
                    has_new_get = grid.data.new_get
                end
           end
           if grid and ( grid.data == nil or grid.data.get) then
            local item = {x = x ,y = y}
            table.insert(can_eliminate,item)
           end
        end
        if #can_eliminate >= 3 and (has_new_get or all_check) then
            --这列可以消
            table.insert(col,can_eliminate)
        end
    end

    --竖
    local row = {}
    for y = 1,3 do
        local can_eliminate = {}
        local has_new_get = false
        for x = 1,3 do
           local grid = self.page_grids[x][y]
           if has_new_get == false then
              if grid.data then
                 has_new_get = grid.data.new_get
              end
           end
           if grid and (grid.data == nil or grid.data.get) then
            local item = {x = x ,y = y}
            table.insert(can_eliminate,item)
           end
        end

        if #can_eliminate >= 3 and (has_new_get or all_check) then
            --这列可以消
            table.insert(row,can_eliminate)
        end
    end

    --对角diagonal
    local diagonal = {}
    local check_cord = { { {x = 1,y = 1},{x = 2,y = 2},{x = 3,y = 3}},{{x = 3,y = 1},{x = 2,y = 2},{x = 1,y = 3}}}
    for k,cord in pairs(check_cord or {}) do
        local can_eliminate = {}
        local has_new_get = false
        for k,v in pairs(cord or {}) do
            local check_item = self.page_grids[v.x][v.y]
            if has_new_get == false then
                if check_item.data then
                    has_new_get = check_item.data.new_get
                end
             end
            if check_item and (check_item.data == nil or check_item.data.get) then
                table.insert(can_eliminate,v)
            end
        end
        if #can_eliminate >= 3 and (has_new_get or all_check) then
            table.insert(diagonal,can_eliminate)
        end
    end
    return col,row,diagonal
end

function M:RemoveDisplayCor()
    if self.display_cor then
        coroutine.stop(self.display_cor)
        self.display_cor = nil
    end
end

function M:DealEmptyStr(content)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        return content
    end
    content = string.gsub(content, " ", " ")
    return content
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.roundTxt.text =  self:DealEmptyStr(i18NStr.act_goldship_tips_auto)
    uiElemsBinder.keep.text = i18NStr.act_goldship_btn_auto
    uiElemsBinder.collectionTxt.text = i18NStr.act_goldship_btn_rewards
    uiElemsBinder.collectTxt.text= i18NStr.act_goldship_title_progress
    uiElemsBinder.doneTxt.text = i18NStr.act_goldship_tips_card_completed
    uiElemsBinder.turnDoneTxt.text = i18NStr.act_goldship_tips_completed
end

return M
