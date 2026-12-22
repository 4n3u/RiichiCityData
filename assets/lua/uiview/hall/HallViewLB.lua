local UIViewBase = require "Modules/UIView/UIViewBase"
local HallViewLB = class(UIViewBase)


function HallViewLB:OnInit(go)
    local tmpUIElemsBinder = self.uiElemsBinder

    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.missionGo, self.OnClickMissionBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.bagGo, self.OnClickBagBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.vipGo, self.OnClickVipBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.moreGo, self.OnClickMoreBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.turretGo, self.OnClickTurretBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.exchangeGo, self.OnClickExchangeBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.shopBtnGo, self.OnClickShopBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.rankBtnGo, self.OnClickRankBtn)

    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.signinGo, self.OnClickSignInBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.cdKeyGo, self.OnClickCDKey)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.noticeGo, self.OnClickNotice)
end

function HallViewLB:OnInitChildView()
end

function HallViewLB:OnInitEvent()
end

function HallViewLB:OnShow()
    --GameModules.ModelMgr:GetModel(EModelType.ShowReward):SetDefaultToPos(self.uiElemsBinder.bagGo.transform.position)
    self.uiElemsBinder.morePanelGo:SetActive(false)
end

function HallViewLB:OnClose()
end

function HallViewLB:OnUnInitEvent()
end

function HallViewLB:OnDestroy()
end



-- 任务
function HallViewLB:OnClickMissionBtn()
    UIHelper.ShowView(UIViewDef.Mission)
end

-- 背包
function HallViewLB:OnClickBagBtn()
    UIHelper.ShowView(UIViewDef.Bag)
end

-- VIP
function HallViewLB:OnClickVipBtn()
    UIHelper.ShowView(UIViewDef.Vip)
end

-- 锻造
function HallViewLB:OnClickTurretBtn()
    UIHelper.ShowView(UIViewDef.TurretMain)
end

-- 兑换
function HallViewLB:OnClickExchangeBtn()
    UIHelper.ShowView(UIViewDef.ExchangeShop)
end

-- 商城
function HallViewLB:OnClickShopBtn()
    GameModules.ModelMgr:GetModel(EModelType.Shop):OpenShop(const.mall_type.gold_mall)
end

-- 排行榜
function HallViewLB:OnClickRankBtn()
    UIHelper.ShowView(UIViewDef.Ranking)
end

-- 更多
function HallViewLB:OnClickMoreBtn()
    self.uiElemsBinder.morePanelGo:SetActive(not self.uiElemsBinder.morePanelGo.activeSelf)
end

-- 签到
function HallViewLB:OnClickSignInBtn()
    UIHelper.ShowView(UIViewDef.SignIn)
end

function HallViewLB:OnClickCDKey()
    UIHelper.ShowView(UIViewDef.CdKey)
end

function HallViewLB:OnClickNotice()
    UIHelper.ShowView(UIViewDef.NoticeMain)
    GameModules.ModelMgr:GetModel(EModelType.Notice):ReqOrTriggerNotice(EnumDefine.ENoticeType.LOGIN)
end

return HallViewLB