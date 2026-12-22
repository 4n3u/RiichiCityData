--ins：state mgr
local M              = class()
local cache_vec3     = Vector3.New(0, 0, 0)

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.parent                = parent
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.is_pause              = false
    self.player                = nil
    self.game_time             = 0
    self.cur_time              = 0
    self.gameTimeTxt           = nil
    self.monsterNumTxt         = nil
    self.currencyNumTxt        = nil
    self.levelTxt              = nil
    self.expSlider             = nil
    self.goodsMgr              = nil
    self.armMgr                = nil
    self.armEles               = {}
    self.proEles               = {}
    self.level_time            = -1 --關卡時間，-1表示無限制
    self.time_end              = false
    self.is_active             = false
    self.hpspr                 = nil
    self.old_level             = nil
    self.max_exp_list          = {}
end

function M:SetPlayer(player)
    self.player = player
    self.hpspr = player:GetHpSpr()
end

function M:SetArmMgr(armmgr)
    self.armMgr = armmgr
end

function M:SetGoodsMgr(mrg)
    self.goodsMgr = mrg
end

function M:Init()
    local elemsBinder   = self.elemsBinder
    self.gameTimeTxt    = elemsBinder.gameTime
    self.currencyNumTxt = elemsBinder.currencyNum
    self.monsterNumTxt  = elemsBinder.monsterNum
    self.expSlider      = elemsBinder.expSlider
    self.hpSlider       = elemsBinder.hpSlider
    self.levelTxt       = elemsBinder.levelName
    --武器
    for idx,go in pairs(elemsBinder.arms or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.go:SetActive(false)
        table.insert(self.armEles,ele)
        UITools.AddSelfPointHandle(self, go, self.OnClickArmInfo,idx)
    end
    --屬性
    for idx,go in pairs(elemsBinder.pros or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.go:SetActive(false)
        table.insert(self.proEles,ele)
        UITools.AddSelfPointHandle(self, go, self.OnClickProsInfo,idx)
    end
    UpdateBeat:Add(self.OnUpdate, self)
    Event.AddSelfListener(self, InternalEvt.roguelike_arm_update, self.OnRogueLikeArmUpdate)
    Event.AddSelfListener(self, InternalEvt.roguelike_attr_update, self.OnRogueLikeAttrUpdate)
end

function M:OnClickArmInfo(is_down,go,idx)

    if is_down then
        log("the idx is %s",idx)
        local arm_list = self.armMgr:GetArmList()
        local arm = arm_list[idx]
        local data = {
            type = 1,
            id = arm:GetArmType()
        }
        UIHelper.ShowView(UIViewDef.RogueLikeGameTip,go.transform.position,data)
    end
end

function M:GetTime()
    return self.game_time
end

function M:OnClickProsInfo(is_down,go,idx)
    if is_down then
        local game_attrs = self.player:GetGameAddList()
        local i = 0
        for k,v in pairs(game_attrs or {}) do
            i = i + 1
            if i == idx then
                local data = {
                    type = 2,
                    id = v.id
                }
                UIHelper.ShowView(UIViewDef.RogueLikeGameTip,go.transform.position,data)
                break 
            end
        end
    end
end

function M:OnUpdate()

    if self.is_pause then
        return
    end

    if not self.is_active then
        return
    end
 
    if self.time_end then
        return
    end
                                                                 
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= 1 then
        self.cur_time = 0
        self.game_time = self.game_time + 1
        self.gameTimeTxt.text = DateUtil.FormatServerTime5RL(self.game_time) 
    end    

    if self.level_time > 0 then
        if self.game_time >= self.level_time then
            self.time_end = true
            return
        end
    end

    --殺敵數
    local kill_monster_count = self.player:GetKillMonsterCount()
    self.monsterNumTxt.text = kill_monster_count
    --道具獲取數量
    local get_goods_count = self.player:GetGoldCount()
    self.currencyNumTxt.text = get_goods_count
    --exp
    local level  = self.player:GetLevel()
    if self.old_level == nil then
        self.old_level = level
    end
    local cur_exp = self.player:GetExp()
    local bef_exp = self:GetMaxExp(level)
    local max_exp = self:GetMaxExp(level + 1)
    self.expSlider.fillAmount = (cur_exp - bef_exp) / (max_exp - bef_exp)
    --hp
    local cur_hp = self.player:GetHp()
    local max_hp = self.player:GetMaxHp()

    --玩家死亡
    if cur_hp <= 0 then
        self.is_active = false
        --遊戲結束
    end
    self.hpspr.size = Vector2.New(cur_hp / max_hp,0.12)
    if self.old_level ~= level then        
        self.old_level = level
        self.levelTxt.text = level
        Event.Brocast(InternalEvt.roguelike_level_up,level)
    end
    --遊戲結算
end

function M:GetMaxExp(level)
    local maxp_exp = self.max_exp_list[level]
    if maxp_exp == nil then
        local cfg = RogueLikeHelper.GetExpCfg(level)
        if cfg then
            maxp_exp = cfg.total_exp
            self.max_exp_list[level] = maxp_exp
        else
            maxp_exp = 0
            self.max_exp_list[level] = maxp_exp
        end
    end
    return maxp_exp
end


function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end

function M:StartGame()
    self:OnRogueLikeArmUpdate()
    self.is_active = true 
end

function M:Restart()
    self.is_pause = false
    self.is_active = true
    self.game_time = 0
    self.cur_time = 0
    self.time_end = false
    self.old_level = nil
    self.monsterNumTxt.text = 0
    self.currencyNumTxt.text = 0
    self.levelTxt.text = 0
    self.gameTimeTxt.text = DateUtil.FormatServerTime5RL(self.game_time) 
    self:OnRogueLikeArmUpdate()
    self:OnRogueLikeAttrUpdate()
end


function M:SetGameTime(time)
    self.game_time = time
end

function M:OnRefreshArm()
    local arms = self.armMgr:GetArmList()
end

function M:OnRefreshPro()

end

function M:OnRogueLikeArmUpdate()
    local arm_list = self.armMgr:GetArmList()
    for idx,ele in pairs(self.armEles or {}) do
        local arm = arm_list[idx]
        if arm then
            local level = arm:GetLevel()
            local arm_type = arm:GetArmType()
            local icon = self.uiResLoaderCmptCache:LoadRogueLikeArmIcon(arm_type)
            ele.go:SetActive(true)
            ele.icon.sprite = icon
            ele.level.text = level
        else
            if ele then
                ele.go:SetActive(false)
            end
        end
    end
end

function M:OnRogueLikeAttrUpdate()
    local game_attrs = self.player:GetGameAddList()
    if #game_attrs == 0 then
        for k,ele in pairs(self.proEles or {}) do
            ele.go:SetActive(false)
        end
    end

    local idx = 0
    for k,v in pairs(game_attrs or {}) do
        idx = idx + 1
        local ele = self.proEles[idx]
        if ele then
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(v.id)
            ele.level.text = v.level
            ele.go:SetActive(true)
        end
    end
    
end

function M:Destroy()
    Event.RemoveSelfListener(self)
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M