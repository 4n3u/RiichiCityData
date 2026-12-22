local M = class()

--instane:陈设师（场景布置，烟火特效爆炸） 

function M:ctor(after_go,bef_go,parent)
    self.after_go = after_go
    self.bef_go = bef_go
    self.parent = parent
    self.bef_effect_go = nil
    self.af_effect_go  = nil
    self.bef_alpha_set = {}
    self:Init()
end

function M:Init()
    self.afterBinder = CommonHelper.GetUIElemBinder(self.after_go)
    self.beforeBinder = CommonHelper.GetUIElemBinder(self.bef_go)
end

function M:Filter(layer,sprite,time,color,res_name,set_color)

    local orign_color = color
    local to_set_color = nil
    if set_color then
        to_set_color = Color.New(set_color[1],set_color[2],set_color[3],set_color[4])
    end
    local aim_bg = self.beforeBinder.bg
    if layer == "forward" then
        aim_bg = self.beforeBinder.bg
    elseif layer == "back" then
        aim_bg = self.afterBinder.bg
    end
    if to_set_color then
        orign_color = aim_bg.color
    end
    
    if sprite then
        aim_bg.sprite = sprite
        if time > 0 then
            local alpha = self.bef_alpha_set[res_name] or 0
            if to_set_color then
                alpha = to_set_color.a
            end

            aim_bg.color = Color.New(orign_color.r,orign_color.g,orign_color.b,alpha)
        else
            aim_bg.color = orign_color
        end
        aim_bg.gameObject:SetActive(true)
        
        if orign_color.a >= 1 then
            self.bef_alpha_set[res_name] = 0
        else
            self.bef_alpha_set[res_name] = orign_color.a
        end

        if aim_bg then
            if time > 0 then
                csharp.Util.DOTweenFloatTo(function(x)
                    local to_alpha = orign_color.a * x
                    if to_set_color then
                        to_alpha = orign_color.a + (to_set_color.a - orign_color.a) * x
                    end
                    local next_color = Color.New(orign_color.r,orign_color.g,orign_color.b,to_alpha)
                    aim_bg.color = next_color
                end,0,1,time)
            end
        end
    else
        --关闭滤镜
        if time > 0 then
            local now_color = aim_bg.color
            csharp.Util.DOTweenFloatTo(function(x)
                local next_color = Color.New(now_color.r,now_color.g,now_color.b,now_color.a * (1 - x))
                aim_bg.color = next_color
            end,0,1,time):OnComplete(function ()
                aim_bg.gameObject:SetActive(false)
            end)
        else
            aim_bg.gameObject:SetActive(false)
        end
    end
end

function M:Particle(layer,pf_go,pos)

    if layer == "forward" then
        if self.bef_effect_go then
            csharp.GameObject.DestroyImmediate(self.bef_effect_go)
            self.bef_effect_go = nil
        end
        local effect_go = FunctionUtil.newObject(pf_go,self.beforeBinder.go.transform)
        if pos then
            effect_go.transform.position = pos
        end
        effect_go:SetActive(false)
        effect_go:SetActive(true)
        self.bef_effect_go = effect_go
    elseif layer == "back" then
        if self.af_effect_go then
            csharp.GameObject.DestroyImmediate(self.af_effect_go)
            self.af_effect_go = nil
        end
        local effect_go = FunctionUtil.newObject(pf_go,self.beforeBinder.go.transform)
        if pos then
            effect_go.transform.position = pos
        end
        effect_go:SetActive(false)
        effect_go:SetActive(true)
        self.af_effect_go = effect_go
    else
        if self.bef_effect_go then
            csharp.GameObject.DestroyImmediate(self.bef_effect_go)
            self.bef_effect_go = nil
        end
        if self.af_effect_go then
            csharp.GameObject.DestroyImmediate(self.af_effect_go)
            self.af_effect_go = nil
        end
    end
end

function M:ReSet()

end

function M:Destroy()

end

return M