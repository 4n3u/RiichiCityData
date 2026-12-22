--[[
--  File Name: 
--  Description:  处理一些通用跳转或进入房间功能。比如拍脸图跳转/活动跳转/任务跳转/快速进入房间/快速进入小游戏等。
--  Revisions:
--  ---------------------------------------
--    Date      Author    Description
--  ---------------------------------------
--  2020-09-22  lgb    Initial version
--
--
--]]
----------------------------------------------------------------------------------------------------
JumpHelper = {}
local M = JumpHelper

--通用跳转
function M.JumpTo(jumpType, _param)
    logWarn("guidejump::%s", jumpType)
    local EJumpType = EnumDefine.EJumpType
    local UIHelper = UIHelper
    local UIViewDef = UIViewDef
    local const = const
    local CommonHelper = CommonHelper
    local EProceStateType = EProceStateType

    if jumpType == EJumpType.Shop then -- 商城弹窗
        UIHelper.ShowView(UIViewDef.Shop, const.mall_type.gold_mall)

    elseif jumpType == EJumpType.NormalRoomList then -- 倍率房选择界面 (在大厅:请求倍率房选择界面数据并打开， 在捕鱼房间:退出房间再打开选择界面)
        if CommonHelper.IsInGameRoom() then
            GameModules.ModelMgr:GetModel(EModelType.GameRoom):ReqRoomQuit(EnumDefine.EQuitRoomType.NormalRoomList)
        elseif CommonHelper.IsInProce(EProceStateType.Hall) then
            UIHelper.ShowView(UIViewDef.NormalRoomList)
        end

    elseif jumpType == EJumpType.Forge then -- 锻造 (满足条件:打开锻造页面，条件不足:弹出直升礼包)
        if GameModules.ModelMgr:GetModel(EModelType.Turret):IsCanForgeMultiple() then
            UIHelper.ShowView(UIViewDef.TurretMain, EnumDefine.ETurretViewTabType.Forge)
        else
            local tmpLestMultiple2Forge = GameModules.ModelMgr:GetModel(EModelType.Turret):GetLestMultiple2Forge()
            local tmpTips = string.format("<color=#bb5813>%d</color>倍解锁锻造升炮，购买直升礼包直接解锁？", tmpLestMultiple2Forge)
            UIHelper.ShowView(UIViewDef.SweetTips, tmpTips, function()
                -- Event.Brocast(InternalEvt.CMD_OPEN_GIFTCOLLECTION, 4)
            end, "前往获取")
        end

    elseif jumpType == EJumpType.Arena then -- 竞技场（功能还没有，先占坑）
        CommonHelper.ShowMessageBoxBtn1("暂未开放，敬请期待！")

    elseif jumpType == EJumpType.PlayNow then -- 马上玩
        if not CommonHelper.IsInGameRoom() then
            GameModules.ModelMgr:GetModel(EModelType.GameRoom):ReqQuickSignUp()
        end

    elseif jumpType == EJumpType.SoulRoomList then -- 魂石房选择界面
        if CommonHelper.IsInGameRoom() then
            GameModules.ModelMgr:GetModel(EModelType.GameRoom):ReqRoomQuit(EnumDefine.EQuitRoomType.SoulRoomList)
        elseif CommonHelper.IsInProce(EProceStateType.Hall) then
            UIHelper.ShowView(UIViewDef.SoulRoomList)
        end
        
    elseif jumpType == EJumpType.ToRoom_QHW then -- 浅海湾
        M.EnterRoom(1)
    elseif jumpType == EJumpType.ToRoom_QCMJ then -- 七彩秘境
        M.EnterRoom(2)
    elseif jumpType == EJumpType.ToRoom_MHLY then -- 魔幻领域
        M.EnterRoom(3)
    elseif jumpType == EJumpType.ToRoom_JKHG then -- 巨鲲骸骨
        M.EnterRoom(4)
    elseif jumpType == EJumpType.ToRoom_HAZG then -- 黑暗之光
        M.EnterRoom(5)

    elseif jumpType == EJumpType.ActivityRank then -- 活动排行
        UIHelper.ShowView(UIViewDef.ActivityRank)

    elseif jumpType == EJumpType.Activity then -- 活动
        UIHelper.ShowView(UIViewDef.ActivityCenter)
        
    elseif jumpType == EJumpType.ToRoom_ZSZC then -- 诸神战场
        M.EnterRoom(6)
    elseif jumpType == EJumpType.ToRoom_CJHD then -- 初级魂殿
        M.EnterRoom(7)
    elseif jumpType == EJumpType.ToRoom_ZJHD then	-- 中级魂殿
        M.EnterRoom(8)
    elseif jumpType == EJumpType.ToRoom_GJHD  then -- 高级魂殿
        M.EnterRoom(9)

    elseif jumpType == EJumpType.Mall_Gold then -- 金币商城
        UIHelper.ShowView(UIViewDef.Shop, const.mall_type.gold_mall)

    elseif jumpType == EJumpType.Mall_Diamond then -- 钻石商城
        UIHelper.ShowView(UIViewDef.Shop, const.mall_type.diamond_mall)

    elseif jumpType == EJumpType.Mall_Prop then	-- 道具商城
        UIHelper.ShowView(UIViewDef.Shop, const.mall_type.prop_mall)

    elseif jumpType == EJumpType.ExchangeShop then -- 兑换商城
        UIHelper.ShowView(UIViewDef.ExchangeShop)

    elseif jumpType == EJumpType.Mall_Battery then -- 炮台商城
        UIHelper.ShowView(UIViewDef.Shop, const.mall_type.battery_mall)

    elseif jumpType == EJumpType.Mall_Vip then -- 贵族限定
        UIHelper.ShowView(UIViewDef.Shop, const.mall_type.vip_mall)

    elseif jumpType == EJumpType.PersonalInfo then -- 个人信息
        UIHelper.ShowView(UIViewDef.PersonalInfo)

    elseif jumpType == EJumpType.Mission then -- 任务
        UIHelper.ShowView(UIViewDef.Mission)
        
    elseif jumpType == EJumpType.MatchCenter then -- 比赛中心
        CommonHelper.ShowTips("前往比赛中心~todo")

    elseif jumpType == EJumpType.GiftShop then -- 礼包商城
        UIHelper.ShowView(UIViewDef.GiftShop)

    elseif jumpType == EJumpType.ToRoom_HighestMutil_By_Self then --跳转到当前能进的最高倍率房
        
    elseif jumpType == EJumpType.Mail then --跳转到邮件界面
        UIHelper.ShowView(UIViewDef.MailList)

    elseif jumpType == EJumpType.ToRoom_SoulExpe then -- 魂石体验房
        M.EnterRoom(18)

    elseif jumpType == EJumpType.TurretMain then -- 炮台养成界面
        if not CommonHelper.IsInGameRoom() then
            UIHelper.ShowView(UIViewDef.TurretMain, EnumDefine.ETurretViewTabType.List)
        end
    end
end

-- 请求进入房间
function M.EnterRoom(jumpType)
    --判断进入房间的条件
    local bSuccess = CommonHelper.CheckEnterRoomCondition(jumpType)

    if not bSuccess then
        return
    end

    GameModules.ModelMgr:GetModel(EModelType.GameRoom):ReqRoomSignUp(jumpType)
end

return JumpHelper