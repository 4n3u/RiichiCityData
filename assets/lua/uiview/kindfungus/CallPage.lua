--来电信息
local PageBase   = require "UIView/KindFungus/PageBase"
local M          = class(PageBase)


function M:SetCallPhone()
    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = "一色清美"
    
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.recordingBtn, self.OnClickRecording)
    UITools.AddSelfClickHandle(self, elemsBinder.hangUpBtn, self.OnClickHangUp)
    UITools.AddSelfClickHandle(self, elemsBinder.answerBtn, self.OnClickAnser)
    UITools.AddSelfClickHandle(self, elemsBinder.loudBtn, self.OnClickLoud)
    UITools.AddSelfClickHandle(self, elemsBinder.rejectBtn, self.OnClickReject)
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = i18NStr[data.name]
    elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(data.head)
 
end

function M:SetState(idx)
    local elemsBinder = self.elemsBinder
    elemsBinder.state1:SetActive(idx == 1)
    elemsBinder.state2:SetActive(idx == 2)
end

function M:OnClickRecording()
    
end


function M:OnClickHangUp()


end

function M:OnClickAnser()


end

function M:OnClickLoud()
    
end

function M:OnClickReject()

end


return M