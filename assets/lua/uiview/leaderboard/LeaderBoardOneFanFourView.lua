local LeaderBoardOneFanView = require "UIView/LeaderBoard/LeaderBoardOneFanView";
local M = class(LeaderBoardOneFanView)
function M:OnInit(viewGo)
   self.super.OnInit(self,viewGo);
   self.LEADERBOARD_TYPE = EnumDefine.LeaderBoardServerType.OneFan_Four;
end

function M:ChangeLeaderBoardType( ... )
	
end

function M:OnClickItemInfo(go,item_info)
	local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
	if item_info.data.userID == userID then
		--return;
	end
	UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4,nil,self.leaderBoardModel:GetNormalRankDataUserIds(EnumDefine.LeaderBoardMainType.OneFan,EnumDefine.LeaderBoardSubType.RankType1));
end

return M;