--通讯录
local PageBase   = require "UIView/KindFungus/PageBase"
local UIListView = require "UIView/Common/UIListView"
local M          = class(PageBase)

function M:Init()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.toTopBtn,self.OnClickToTop) 
    self.list_view = UIListView.new(elemsBinder.adListView, self.OnInitAdItem,self.OnUpdateAdItem, self)
    self.data = nil
    self.ad_cfgs = nil
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetAdCfg(cfg)
    self.ad_cfgs = TableUtil.CloneTable(cfg)
end

function M:GetAdCfg(id)
    return self.ad_cfgs[id]
end

function M:OnClickToTop()
    self.list_view:ScrollTo(1)
end

function M:SetData()
    local list = {}
    for k,v in pairs(self.ad_cfgs or {}) do
        local item = {accountID = k,name = v.name,head = v.head,redPoint = false,history = v.history or {},bg = v.bg,sign = v.sign}
        table.insert(list,item)
    end
    self.list_view:UpdateListData(list)
end

function M:OnInitAdItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickAdItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickAdHead, item_info)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateAdItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder 
    local ad_cfg = data
    if ad_cfg then
        ele.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
        ele.name.text = i18NStr[ad_cfg.name]
    end
    ele.recentMsg.text = self:GetRecentMsg(data)
    ele.redPoint:SetActive(data.redPoint)
end

function M:GetRecentMsg(data)

    local block = nil
    local last_link = data.history[1]
    if last_link then
        block = self:LoadLastBlock(last_link,"Start",false)
    end

    if block then 
        return block.say
    end
    return "" 
end

function M:LoadLinkCfg(link_name,block_name)
    local cfg = Configuration.GetLinkConfig(link_name)
    if block_name == nil then
        return cfg
    end
    local cut_cfg = cfg[block_name]
    return cut_cfg
end

function M:LoadLastBlock(link_name,_block_name,is_jump)
    local last_block = nil
    local story_cfg = self:LoadLinkCfg(link_name,_block_name)
    for k,v in ipairs(story_cfg or {}) do
        if v.jump then
            last_block = self:LoadLastBlock(link_name,v.jump,true)
        elseif v.img then
            last_block = {wait_replay = false,say = i18NStr.starLink_text_info_img }
        else
            last_block = {wait_replay = false,say = i18NStr[v.say] }
        end
    end
    return last_block
end

function M:PushAdCfg(accountID,link)
    for k,v in pairs(self.ad_cfgs or {}) do
        if k == accountID then
            if v.history == nil then
                v.history = {}
            end
            table.insert(v.history,link)
            break
        end
    end
end


function M:OnClickAdItem(go,item_info)
    local data = item_info.data
    Event.Brocast(InternalEvt.on_phone_jump_page,5,data)
end

function M:OnClickAdHead(go,item_info)
    local data = item_info.data
    log("the data is %s",TableUtil.ToString(data))
    Event.Brocast(InternalEvt.on_phone_jump_page,9,data)
end

function M:UpdateLanguage()

end

function M:Destroy()
    self:OnUnInitEvent()

end


return M