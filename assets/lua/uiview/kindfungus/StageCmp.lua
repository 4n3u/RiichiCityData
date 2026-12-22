local M = class()
local DOTween = csharp.DOTween
--instane:舞台
local color_black_alpha = Color.New(0,0,0,0)
local color_white_alpha = Color.New(1,1,1,0)

function M:ctor(root,parent)
    self.root = root
    self.parent = parent
    self.pos_list = {} --位置集合
    --创建舞台
    self.cur_stage_name = "DefaultStage"
    self.bg_img = nil
    self.bg_eff = nil
    self.cur_bg_spr = nil
    self:CreateStage()
end

--设置舞台
function M:SetStage(stage_name)
    if self.cur_stage_name == stage_name then
        return 
    end
    self.cur_stage_name = stage_name
    self:CreateStage()
end

function M:CreateStage()
    if self.go then
        csharp.GameObject.Destroy(self.go)
    end
    local stage_name = self.cur_stage_name
    local stage_prefab = GameModules.ResMgr:LoadPrefab(EResType.UI,stage_name) 
    if stage_prefab == nil then
       return 
    end
    self.pos_list = {}
    self.go = FunctionUtil.newObject(stage_prefab,self.root.transform)
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.bg_img = self.elemsBinder.bg
    self.bg_eff = self.elemsBinder.bgEffect
    self.cur_bg_spr = self.bg_img.sprite
end

--设置幕布(带转场)
function M:SetStageBG(bg_spr,time,transition)
    local transition = transition or "normal"
    if transition == "black" then
        self.bg_eff.color = color_black_alpha
        self.bg_eff.sprite = nil
        local act1 = csharp.Util.DOTweenFloatTo(function(x)
            local color = Color.New(0,0,0,x)
            self.bg_eff.color = color
        end,0,1,time / 2):OnComplete(function ()
            self.bg_img.sprite = bg_spr
        end)
        local act2 = csharp.Util.DOTweenFloatTo(function(x)
            local color = Color.New(0,0,0,1 -x)
            self.bg_eff.color = color
        end,0,1,time / 2)
        local seq = DOTween.Sequence()
        seq:SetAutoKill(true)
        seq:Append(act1)
        seq:Append(act2)

    elseif transition == "white" then
        self.bg_eff.color = color_white_alpha
        self.bg_eff.sprite = nil
        local act1 = csharp.Util.DOTweenFloatTo(function(x)
            local color = Color.New(1,1,1,x)
            self.bg_eff.color = color
        end,0,1,time / 2):OnComplete(function ()
            self.bg_img.sprite = bg_spr
        end)
        local act2 = csharp.Util.DOTweenFloatTo(function(x)
            local color = Color.New(1,1,1,1 -x)
            self.bg_eff.color = color
        end,0,1,time / 2)
        local seq = DOTween.Sequence()
        seq:SetAutoKill(true)
        seq:Append(act1)
        seq:Append(act2)
    elseif transition == "blur" then
        local target_color = self.bg_img.color
        self.bg_eff.color = target_color
        self.bg_eff.sprite = self.cur_bg_spr
        self.bg_img.color = color_white_alpha
        self.bg_img.sprite = bg_spr

        csharp.Util.DOTweenFloatTo(function(x)
            local color = Color.New(1,1,1,1 - x)
            self.bg_eff.color = color
        end,0,1,time / 2):OnComplete(function ()
            self.bg_eff.sprite = nil
        end)

        csharp.Util.DOTweenFloatTo(function(x)
            local color = Color.New(1,1,1,x)
            self.bg_img.color = color
        end,0,1,time / 2)
    else
        self.bg_img.sprite = bg_spr
    end
    self.cur_bg_spr = bg_spr
end

--获取坐标
function M:GetPos(pos_name)
    local cache_pos = self.pos_list[pos_name]
    if cache_pos then
        return cache_pos
    end
    local elemsBinder = self.elemsBinder
    local node = elemsBinder[pos_name]
    if node then
        local pos = node.transform.position
        self.pos_list[pos_name] = pos
        return pos
    end
end

--设置幕布颜色
function M:SetStageColor(color)
    self.bg_img.color = color
end


return M