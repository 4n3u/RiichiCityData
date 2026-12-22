--ins PkInfoCmp
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.score_list           = {
        [1] = 0,
        [2] = 0
    }
    self.left_draw_list       = {
        [1] = 0,
        [2] = 0,
    }
    self.limit_score  = nil
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:UpdateScoreByUserId(user_id,score,play_anim,time)
    local elemsBinder = self.elemsBinder 
    local idx = 2
    if self.my_user_id == user_id then
        idx = 1
    end
    self.score_list[idx] = score
    local scoreCmp = elemsBinder.myScore
    if idx == 2 then
        scoreCmp = elemsBinder.otherScore
    end
    scoreCmp.text = score
    self:UpdateProcess(play_anim,time)
end

function M:InitLeftDrawNumByUserId(user_id,left_num)
    local elemsBinder = self.elemsBinder 
    local idx = 2
    if self.my_user_id == user_id then
        idx = 1
    end
    self.left_draw_list[idx] = left_num
    local textCmp = elemsBinder.myLeftNum
    if idx == 2 then
        textCmp = elemsBinder.otherLeftNum
    end
    textCmp.text = left_num
end

function M:PlayerDrawCard(user_id)
    local elemsBinder = self.elemsBinder
    local idx = 2
    if self.my_user_id == user_id then
        idx = 1
    end
    self.left_draw_list[idx] = self.left_draw_list[idx] - 1
    local textCmp = elemsBinder.myLeftNum
    if idx == 2 then
        textCmp = elemsBinder.otherLeftNum
    end
    textCmp.text = self.left_draw_list[idx]
    return self.left_draw_list[idx]
end

function M:SetTopLimit(limit_score)
    local elemsBinder = self.elemsBinder  
    local str = limit_score
    if str == "" then
        str = "∞"
        --无限制
        elemsBinder.limitScore.transform.parent.gameObject:SetActive(false)
        return
    end
    elemsBinder.limitScore.transform.parent.gameObject:SetActive(true)
    self.limit_score = limit_score
    elemsBinder.limitScore.text = string.format(i18NStr.act_4anniv_game_title_014,str)
end

function M:UpdateProcess(play_anim,time)
    local elemsBinder = self.elemsBinder     
    local totoal = self.score_list[1] + self.score_list[2]
    if totoal == 0 then
        elemsBinder.progressTag.anchoredPosition = Vector2.New(elemsBinder.fill.sizeDelta.x / 2,0)
        elemsBinder.fillImg.fillAmount = 0.5
    else

        local prcent = self.score_list[1] / totoal
        local width = elemsBinder.fill.sizeDelta.x
        local offset_x = width * prcent
        local origin_x = elemsBinder.progressTag.anchoredPosition.x
        local orgin_fill = elemsBinder.fillImg.fillAmount
        if play_anim then
            csharp.Util.DOTweenFloatTo(function(x)
                elemsBinder.progressTag.anchoredPosition = Vector2.New(x,0)
            end,origin_x,offset_x,time)

            csharp.Util.DOTweenFloatTo(function(x)
                elemsBinder.fillImg.fillAmount = x
            end,orgin_fill,prcent,time)
        else
            elemsBinder.progressTag.anchoredPosition = Vector2.New(offset_x,0)
            elemsBinder.fillImg.fillAmount = prcent
        end
    end    
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder  
    if self.limit_score then
        elemsBinder.limitScore.text = string.format(i18NStr.act_4anniv_game_title_014,self.limit_score)
    end
end

function M:UpdateMyDrawNum(num)
    local elemsBinder = self.elemsBinder
    local textCmp = elemsBinder.myLeftNum
    textCmp.text = num
end

function M:Destroy()    

end

return M
