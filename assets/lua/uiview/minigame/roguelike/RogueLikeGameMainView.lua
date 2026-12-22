--[[
    Copyright(c) HappyWoods
    Creator     : tyle.zeng
    Date        : 2024/12/02 17:27:18
    Comment:      小游戏main view
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local Player     = require "UIView/MiniGame/RogueLike/Player"
local GameMap    = require "UIView/MiniGame/RogueLike/GameMap"
local MonsterMgr = require "UIView/MiniGame/RogueLike/MonsterMgr"
local TimeMgr    = require "UIView/MiniGame/RogueLike/TimeMgr"
local StateMgr   = require "UIView/MiniGame/RogueLike/StateMgr"
local GoodsMgr   = require "UIView/MiniGame/RogueLike/GoodsMgr"
local ArmMgr     = require "UIView/MiniGame/RogueLike/ArmMgr"
local HeartMgr   = require "UIView/MiniGame/RogueLike/HeartMgr"
local Ticket     = require "UIView/MiniGame/RogueLike/Ticket"
local TimerTable = require "Common/TimerTable"

local M          = class(UIViewBase)


--掉落
local GoodsType = {
    Exp1     = 1, --经验1
    Exp2     = 2, --经验2
    Exp3     = 3, --经验3
    DaMo     = 4, --达摩
    Sun      = 5, --太阳
    Hp       = 6, --爱心
    LightExp = 7, --发光经验宝石
    Box      = 8, --宝箱
    LingHuo  = 9, --灵火
}


function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.dreamFoxModel        = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    self.rootBinder           = nil
    self.player               = nil
    self.gameMap              = nil
    self.is_init              = false
    self.timerMgr             = nil
    self.monsterMgr           = nil
    self.stateMgr             = nil
    self.heartMgr             = nil
    self.ticket               = nil
    self.map_idx              = 1 --关卡
    self.role_id              = 1
    self.difficulty           = 1
    self.shop_addition_list   = nil
    self.player_level         = 0
    self.level                = 1
    self.is_mobile            = csharp.Application.isMobilePlatform
    self.game_over            = false
    self.is_send              = false
    self.timerTable           = nil
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
end

function M:OnShow(role_id,level,map_idx,difficulty,shop_addition_list,call_back)
    self.timerTable = TimerTable.new()
    self.shop_addition_list = shop_addition_list
    self.role_id = role_id
    self.map_idx = map_idx
    self.level = level
    self.difficulty = difficulty
    self.call_back = call_back
    --請求遊戲數據
    local game_info_data = self.dreamFoxModel:GetGameInfoData()
    if game_info_data == nil then
        self.dreamFoxModel:anniversary3GameInfo()
    end
    CommonHelper.GameFlowLog("activity_3rd_game_map_click",nil,self.level)
    LoadingSceneHelper.LoadScene(SceneType.RogueLikeGame)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickPause)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.roguelike_game_ctrl, self.OnRogueLikeGameCtrl)
    Event.AddSelfListener(self, InternalEvt.roguelike_level_up, self.OnRogueLikeLevelUp)
    Event.AddSelfListener(self, InternalEvt.roguelike_keep_going, self.OnRogueLikeKeepGoing)
    Event.AddSelfListener(self, InternalEvt.roguelike_select_refresh, self.OnRogueLikeSelectRefresh)
    Event.AddSelfListener(self, InternalEvt.roguelike_select_item, self.OnRogueLikeSelectItem)
    Event.AddSelfListener(self, InternalEvt.roguelike_player_die, self.OnRogueLikePlayerDie)
    Event.AddSelfListener(self, InternalEvt.roguelike_game_pass, self.OnRogueLikeGamePass)
    Event.AddSelfListener(self, InternalEvt.roguelike_player_upattr, self.OnRoguelikePlayerUpattr)
    Event.AddSelfListener(self, InternalEvt.roguelike_boss_die, self.OnRogueLikeBossDie)
    Event.AddSelfListener(self, InternalEvt.roguelike_boss_tip, self.OnRogueLikeBossTip)
    Event.AddSelfListener(self, NetEvt.anniversary3GameResult, self.OnAnniversary3GameResult)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:ResetGame()
    self.monsterMgr:Destroy()
    self.gameMap:Destroy()
    self.goodsMgr:Destroy()
    self.stateMgr:Destroy()
    self.armMgr:Destroy()
    self.heartMgr:Destroy()
    self.ticket:Destroy()
    self.player:Destroy()
end

--初始化游戏各种元素
function M:OnInnerEvtLevelLoaded(sceneName)

    if sceneName ~= "RogueLikeGame" then
        return
    end 
    GameModules.UIMgr:CloseAllBut(UIViewDef.RogueLikeGameMain.viewName)
    SoundManager.PlayBgMusic("bgm_lizhi_3anniv")
    
    local uiElemsBinder = self.uiElemsBinder
    local rootBinderGo = csharp.GameObject.Find("RootBinder")
    if rootBinderGo == nil then
        return
    end
    local rootBinder = CommonHelper.GetUIElemBinder(rootBinderGo)
    self.rootBinder = rootBinder

    if self.is_mobile then
        rootBinder.camera.orthographicSize = 3
    end


    --地图
    self.gameMap = GameMap.new(rootBinder.mapContainer,self.uiResLoaderCmptCache,self)

    --傷害表現
    self.heartMgr = HeartMgr.new(rootBinder.heartNode,self)
    self.heartMgr:SetGameCamera(rootBinder.camera)

    --创建实例
    --玩家
    self.player = Player.new(rootBinder.player,self.role_id,self.uiResLoaderCmptCache,self)
    self.player:SetHeartMgr(self.heartMgr)
    self.player:SetGameMap(self.gameMap)
    self.player:SetDifficulty(self.difficulty)
    --初始化角色數值
    self.player:InitAttr(self.shop_addition_list)
    
    --怪物mgr
    self.monsterMgr = MonsterMgr.new(rootBinder.monsterNode,self.uiResLoaderCmptCache,self)
    self.monsterMgr:SetPlayer(self.player)
    self.monsterMgr:SetGameMap(self.gameMap)
    self.monsterMgr:SetGameCamera(rootBinder.camera)

    --掉落mgr
    self.goodsMgr = GoodsMgr.new(rootBinder.goodsNode,self.uiResLoaderCmptCache,self)
    self.goodsMgr:SetPlayer(self.player)
    self.goodsMgr:SetMonsterMgr(self.monsterMgr)
    self.goodsMgr:SetFall(self.level,self.difficulty)
    self.goodsMgr:SetGameMap(self.gameMap)

    self.monsterMgr:SetGoodsMgr(self.goodsMgr)
    self.monsterMgr:SetHeartMgr(self.heartMgr)
  

    --武器
    self.armMgr = ArmMgr.new(rootBinder.armNode,self.uiResLoaderCmptCache,self)
    self.armMgr:SetPlayer(self.player)
    self.armMgr:SetGameMap(self.gameMap)
    self.armMgr:SetMonsterMgr(self.monsterMgr)
    self.player:SetArmMgr(self.armMgr)


    self.monsterMgr:SetArmMgr(self.armMgr)
    self.monsterMgr:InitGame(self.level,self.difficulty)

    --創建默認武器
    local role_cfg = RogueLikeHelper.GetRoleCfg(self.role_id)
    if role_cfg then
        local init_level = 1
        local level_cfg = RogueLikeHelper.GetLevelCfg(self.level,self.difficulty)
        if level_cfg and level_cfg[1] then
            init_level = level_cfg[1].default_arm_level
            self.gameMap:SetMap(level_cfg[1].map)
        end
        local arm = self.armMgr:CreateArm(role_cfg.default_arm,init_level)
    end

    --狀態
    self.stateMgr = StateMgr.new(uiElemsBinder.gameState,self.uiResLoaderCmptCache,self)
    self.stateMgr:SetPlayer(self.player)
    self.stateMgr:Init()
    self.stateMgr:SetArmMgr(self.armMgr)
    self.stateMgr:SetGoodsMgr(self.goodsMgr)
    self.gameMap:BindPlayer(self.player)


    --启动游戏
    self.gameMap:StartGame()
    self.player:StartGame()
    self.stateMgr:StartGame()
    self.goodsMgr:StartGame()

    --遥感
    self.ticket = Ticket.new(uiElemsBinder.ticket,self)


    if self.is_mobile then
        self.ticket:Init()
        self.ticket:SetActive(true)
        self.ticket:SetPlayer(self.player)
        self.ticket:Active()
    else
        self.ticket:SetActive(false)
    end

    --是否初始化成功
    self.is_init = true
    
    local first_enter = self.dreamFoxModel:GetIsFirstEnter()
    if first_enter then
        self.dreamFoxModel:DoneFirstEnter()
        self:OnClickPause()
        UIHelper.ShowView(UIViewDef.RogueLikeGameGuide,function()
            self:OnClickKeepGoing()
        end)
    end

end

function M:AddArm(armid)

    local arm = self.armMgr:GetArmByType(armid)
    if arm then
        arm:LevelUp()
    else
        self.armMgr:CreateArm(armid)
    end
    Event.Brocast(InternalEvt.roguelike_arm_update)
end

function M:OnRogueLikeGameCtrl(ctrl_type)

    --退出
    if ctrl_type == 1 then
        self:OnClickClose(1)
        UIHelper.HideView(UIViewDef.RogueLikeGamePause)
    end

    --重新开始
    if ctrl_type == 2 then
        UIHelper.HideView(UIViewDef.RogueLikeGamePause)
        self.game_over = false
        self.is_send = false
        self.player:Restart()
        self.goodsMgr:Restart()
        self.armMgr:Restart()
        self.monsterMgr:Restart()
        self.stateMgr:Restart()
    
    end

    --继续
    if ctrl_type == 3 then
        self:OnClickKeepGoing()
    end
    if ctrl_type == 4 then
        UIHelper.ShowView(UIViewDef.RogueLikeGameGuide)
    end
end

function M:OnRogueLikeLevelUp(level,open_box)
    if self.game_over then--行动后移除特效
        return
    end
    SoundManager.PlayWithPath("roguelike", "level_up", SoundType.UI, false)
    self:OnRogueLikeSelectRefresh(open_box)
    self.stateMgr:Pause()
    self.armMgr:Pause()
    self.player:Pause()
    self.monsterMgr:Pause()
    self.goodsMgr:Pause()
    if self.is_mobile then
        self.ticket:Pause()
    end
 
end

function M:OnRogueLikeKeepGoing()
    self:OnClickKeepGoing()
end

--刷新
function M:OnRogueLikeSelectRefresh(open_box)
    local refresh_count = self.player:GetRefreshTimes()
    local total_arms = self.armMgr:GetTotalArm()
    local total_attrs = self.player:GetTotalAttrs()
    if open_box then
        --是否有超進化的武器
        local arms = self.armMgr:GetLevelArms(5)
        local show_list = {}
        for k,v in pairs(arms or {}) do
            for k,attr in pairs(total_attrs or {}) do
                if v:GetEvolution() == attr.id then
                    local item = {
                        type = 1,
                        val = v:GetArmType(),
                        is_new = false,
                        level = v:GetLevel(),
                        evo = v:GetEvolution(),
                        evoup = true,
                    }
                    if #show_list < 3 then
                        table.insert(show_list,item)
                    end
                end
            end
        end

        if #show_list > 0 then
            UIHelper.ShowView(UIViewDef.RogueLikeGameGoodsSelect,self.player_level,show_list,refresh_count,total_arms,total_attrs)
            return
        end
    end

    local random_arms = self.armMgr:GetRandomArm()
 
  
    local random_attrs,evo_item = self.player:GetRandomAttrs()

    for k,v in pairs(random_attrs or {}) do
        table.insert(random_arms,v)
    end
    if #random_arms < 3 then
        local less = 3 - #random_arms
        if less == 1 then
            --金币
            table.insert(random_arms,{type = 3,count = 20,val = 4})
        end
        if less == 2 or less == 3 then
            --hp --金币
            table.insert(random_arms,{type = 3,count = 50,val = 6})
            table.insert(random_arms,{type = 3,count = 20,val = 4})
        end
    end
    local back_list = RogueLikeHelper.GetRandomUnFallBack(random_arms,3)

    if evo_item then
        local has = false
        for k,v in pairs(back_list or {}) do
            if v.val == evo_item.val then
                has = true
                break
            end
        end
        if not has then
            table.remove(back_list,3)
            table.insert(back_list,evo_item)
        end    
    end
    UIHelper.ShowView(UIViewDef.RogueLikeGameGoodsSelect,self.player_level,back_list,refresh_count,total_arms,total_attrs)
end

--選中物品
function M:OnRogueLikeSelectItem(data)
    if data == nil then
        return
    end
    if data.type == 2 then
        --屬性加成
        local attr_id = data.val
        self.player:PushGameAddition(attr_id)
        --刷新所有武器的屬性
        self.armMgr:RefreshAllArmPro()
        --判断属性加成是否能让武器超进化
        CommonHelper.GameFlowLog("activity_3rd_game_attribute_click",attr_id)
    elseif data.type == 1 then
        --武器   
        local arm_type = data.val
        local arm = self.armMgr:GetArmByType(arm_type)
        if arm then
            arm:LevelUp()
        else
            self.armMgr:CreateArm(arm_type)
        end
        
        CommonHelper.GameFlowLog("activity_3rd_game_weapon_click",arm_type)
        

    else
        --其他
        local item_type = data.val
        if item_type == 4 then
            -- 金币
            self.player:AddGold(data.count)
        end
        if item_type == 6 then
            --hp
            self.player:AddHp(data.count)
        end
    end
end

--通关
function M:OnRogueLikeGamePass()
    if self.game_over then
        return
    end
    self.game_over = true 

    self.player:Pause()
    self.monsterMgr:Pause()
    self.goodsMgr:Pause()
    self.stateMgr:Pause()
    self.armMgr:Pause()
    if self.is_mobile then
        self.ticket:Pause()
    end
 

    local level_config = RogueLikeHelper.GetLevelCfg(self.level,self.difficulty)
    if level_config and level_config[1] then
        if level_config[1].story_level == 1 then
           --剧情关卡没有结算
           self:DoGameEnd(true,true)
        else
            self:DoGameEnd(false,true)
        end
    end
end

function M:OnRoguelikePlayerUpattr()
    self.armMgr:RefreshAllArmPro()
end

function M:OnRogueLikeBossDie()
    if self.game_over then
        return
    end
    self.game_over = true  

    self.player:Pause()
    self.monsterMgr:Pause()
    self.goodsMgr:Pause()
    self.stateMgr:Pause()
    self.armMgr:Pause()
    if self.is_mobile then
        self.ticket:Pause()
    end
 
    --通关
    local dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    dreamFoxModel:OnPassGame(self.level)
    
    self.timerTable:Append(function ()

        local level_config = RogueLikeHelper.GetLevelCfg(self.level,self.difficulty)
        if level_config and level_config[1] then
            if level_config[1].story_level == 1 then
               --剧情关卡没有结算
               self:DoGameEnd(true,true)
            else
                self:DoGameEnd(false,true)
            end
        end
    end,0.2,1)
end

function M:OnRogueLikeBossTip(is_show)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.bossTip:SetActive(is_show)
end

function M:PlayerDie()
    self.player.hp = -10
end

function M:NextTime(next_time)
    self.monsterMgr:SetTotalTime(next_time)
    self.goodsMgr:SetGameTime(next_time)
    self.stateMgr:SetGameTime(next_time)
end

function M:AddAttr(attr_id)
    local game_attr_ids = self.player:GetGameAddList() or {}
    local attr_item = game_attr_ids[attr_id]
    if attr_item then
        local max_lv = RogueLikeHelper.GetAttrMaxLevelInGame(attr_id)
        if attr_item.level >= max_lv then
            CommonHelper.ShowTips("最大等級")
        else
            self.player:PushGameAddition(attr_id)
        end
    else
        self.player:PushGameAddition(attr_id)
    end
    self.armMgr:RefreshAllArmPro()
end

function M:OnRogueLikePlayerDie()
    --玩家死亡
    if self.game_over then
        return
    end
    self.game_over = true

    self.player:Pause()
    self.monsterMgr:Pause()
    self.goodsMgr:Pause()
    self.stateMgr:Pause()
    self.armMgr:Pause()
    if self.is_mobile then
        self.ticket:Pause()
    end
 

    self.timerTable:Append(function ()


        local level_config = RogueLikeHelper.GetLevelCfg(self.level,self.difficulty)
            if level_config and level_config[1] then
                if level_config[1].story_level == 1 then
                    self:DoGameEnd(true,false)
                else
                    self:DoGameEnd(false,false)
                end
            end

    end,0.2,1)  
end

function M:DoGameEnd(is_story,pass)
    --武器

    if self.is_send then
        return
    end
    self.is_send = true 
    
    local arms = {}
    local player_arms = self.armMgr:GetArmList()
    for k,v in pairs(player_arms or {}) do
        local item = {
            type = 1,
            id = v:GetArmType(),
            level = v:GetLevel()
        }
        table.insert(arms,item)
    end

    --属性
    local attr = {}
    local game_attrs = self.player:GetGameAddList()
    for k,v in pairs(game_attrs or {}) do
        local item = {
            type = 2,
            id = v.id,
            level = v.level
        }
        table.insert(attr,item)
    end

    --加成
    local adds = {}
    for k,v in pairs(player_arms or {}) do
        local item = {
            type     = 1,
            id       = v:GetArmType(),
            level    = v:GetLevel(),
            heart    = v:GetHeart(),
            maxheart = v:GetUpHeart(),
        }
        table.insert(adds,item)
    end

    local score = self.player:GetScore()
    local cost_time = self.stateMgr:GetTime()
    local activity_id = self.dreamFoxModel.dreamFoxActId

    --结算数据
    local game_end_data = {
        arms = arms,
        attr = attr,
        adds = adds,
        score = score
    }

    UIHelper.ShowView(UIViewDef.RogueLikeGameEnd,is_story,game_end_data,pass)

    --数据上报
    if not is_story then
        local get_goods_count = self.player:GetLastGoldCount()
        local ver_str = string.format("%s_%s_%s_%s_%s_%s_%s_%s_%s",self.my_user_id,activity_id,score,cost_time,self.level,self.difficulty,tostring(pass),get_goods_count,"mRUoP2ub8AmzMnvqa15G")
        local ver_md5 = csharp.Util.md5(ver_str)

        self.dreamFoxModel:anniversary3GameResult(score,ver_md5,cost_time,self.level,self.difficulty,pass,get_goods_count)
    end
end


function M:OnClickClose(trigger)

    if trigger == nil then
        self:OnClickPause()
        return
    end

    self:ResetGame()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,nil, nil, nil,function()
        --跳转成功
        if self.call_back then
            self.call_back()
        end
     end)
end

function M:OnClickPause()
    UIHelper.ShowView(UIViewDef.RogueLikeGamePause)
    self.stateMgr:Pause()
    self.armMgr:Pause()
    self.player:Pause()
    self.goodsMgr:Pause()
    self.monsterMgr:Pause()
    if self.is_mobile then
        self.ticket:Pause()
    end
 
end


function M:OnClickKeepGoing()
    UIHelper.HideView(UIViewDef.RogueLikeGamePause)
    self.armMgr:KeepGoing()
    self.stateMgr:KeepGoing()
    self.player:KeepGoing()
    self.monsterMgr:KeepGoing()
    self.goodsMgr:KeepGoing()
end

function M:OnAnniversary3GameResult(ret_data,req_data)
    log("上传成功！！！")

end

function M:OnLoginBack()
    -- local send_net_id = self.dreamFoxModel.send_to_net_plot_id
    -- if send_net_id then
    --    --未上传成功
    --    self.dreamFoxModel:anniversary3DoneLevel(send_net_id)
    -- end
    -- local fires = self.dreamFoxModel.send_to_net_fires
    -- if fires then
    --     self.dreamFoxModel:anniversary3UnlockLevel(fires)
    -- end
end

--界面销毁
function M:OnDestroy()
 
end

return M
