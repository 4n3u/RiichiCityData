--ins：怪物的子彈
local Bullet      = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    local monster = self.parent:GetMonster()
    local level = monster:GetLevel()
    local monster_type = monster:GetType()
    local m_cfg = RogueLikeHelper.GetMonsterCfg(monster_type,level)
    if m_cfg then
        self.speed      = m_cfg.bullet_speed
        self.keep_time  = m_cfg.keep_time
    end
    self.borth_time = 0
    self.player     = nil
    self.heart_val = 0

end

function M:SetShootDir(dir)
    self.move_dir = dir
end

function M:SetPlayer(player)
    self.player = player
end

function M:SetHeartVal(val)

    self.heart_val = val
end

function M:Fly()

    self.borth_time = self.borth_time + Time.deltaTime
    if self.borth_time >= self.keep_time then
        self:Destroy()
        return
    end
    local next_pos = self.move_dir * self.speed * Time.deltaTime
    local new_pos = self.transform.position + next_pos
    self.transform.position = new_pos
    --判断是否命中玩家
    local player_pos = self.player:GetPos()
    local dis = RogueLikeHelper.GetDistance(player_pos,new_pos)
    if dis <= 0.1 then
        --玩家受傷
    
        self.player:Heart(self.heart_val)
        SoundManager.PlayWithPath("roguelike", "player_hit", SoundType.UI, false)
        self:Destroy()
    end
end

return M