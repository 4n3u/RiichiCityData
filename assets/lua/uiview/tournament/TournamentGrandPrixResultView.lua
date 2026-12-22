--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/29 16:53:16
    Comment: 大會戰結果界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local DropDownListComp = require "UIView.Common.DropDownListComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local json = require "cjson"

local stageDesc = {"A","B","C","D","E","F","G","H","GRAND_PRIX_MATCHING_SELECT_2"};
local stageList = {
    {"BEST %s","BEST %s","BEST %s","GRAND_PRIX_SCHEDULE_STATE_5"},
    {"BEST %s","GRAND_PRIX_MATCHING_SemiFinals","GRAND_PRIX_MATCHING_Final","GRAND_PRIX_SCHEDULE_STATE_6"}
};
local rewardStage = 3;--奖励轮

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.GroupInfo = {};
    self.SortGroupInfo = {};
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.GroupBinder = {};
    self.stageBinder = {};
    for stage,v in pairs(self.uiElemsBinder.stageList) do
        self.stageBinder[stage] = CommonHelper.GetUIElemBinder(v);
        if self.GroupBinder[stage] == nil then
            self.GroupBinder[stage] = {};
        end
        local teamList = CommonHelper.GetUIElemBinder(v).teamList;
        for group,team in ipairs(teamList) do
            if self.GroupBinder[stage][group] == nil then
                self.GroupBinder[stage][group] = {binder=CommonHelper.GetUIElemBinder(team),itemList={}};
            end
            local groupData = self.GroupBinder[stage][group];
            local groupBinder = groupData.binder;
            for i,item in ipairs(groupBinder.rankList) do
                table.insert(groupData.itemList,CommonHelper.GetUIElemBinder(item));
            end
        end
    end
    local names = {};
    for k,v in pairs(stageDesc) do
        local desc;
        if k == 9 then
            desc = i18NStr.GRAND_PRIX_MATCHING_SELECT_2;
        else
            desc = string.format(i18NStr.GRAND_PRIX_MATCHING_SELECT_1,v);
        end
        names[k] = desc;
    end
    self.nav_dropdown = DropDownListComp.new(self.uiElemsBinder.navItem, 1, names, self.OnNavSelect, self)
    self.navBinder = self.nav_dropdown.elemsBinder
    self.curShowTeamIndex = 1;
    self.selfPlayer = nil;
    self.failPlayTeams = {};
    self.initPlayerSort = {};
end

function M:OnNavSelect(idx, navIdx)
    if self.curShowTeamIndex ~= idx then
        self.curShowTeamIndex = idx;
        self:RefeshRankView();
        self:RefreshSelectState();
    end
end

function M:RefreshSelectState( ... )
    for k,v in pairs(self.navBinder.selfBgList) do
        if k == self.nav_dropdown.select_idx then
            v:SetActive(true);
            self.navBinder.itemNames[k].color = Color.New(1, 1, 1, 1)
        else
            v:SetActive(false);
            self.navBinder.itemNames[k].color =  Color.New(28/255, 69/255, 168/255, 1)
        end
    end
end

function M:SortGroup( ... )
    local userList = self.office_room_over.allTimingUser;
    local userTable = {};
    table.sort( userList, function (usr1,usr2)
        if usr1.serial < usr2.serial then
            return true;
        end
        return false;
    end)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    local perTeamPlayers = EnumDefine.GrandPrix.PlayerCountPerTeam;
    local totalPlayers = #userList;
    local groupData = {};
    local groupFirstData = {};
    for k,v in pairs(userList) do
        userTable[tostring(v.userID)] = v;
        if userID == v.userID then
            self.selfPlayer = v;
        end
        if v.stage == self.office_room_over.stageNum and v.status == EnumDefine.OfficialSign.Eliminated and v.rank == 1 then
            v.status = EnumDefine.OfficialSign.Win;--最后一轮决赛 冠军特殊处理
        end
        v.stages = {};
        local teamId;
        for startStage=1,5 do--8组的处理
            if startStage == 1 then
                perTeamPlayers = self.office_room_over.matchJoinNum/EnumDefine.GrandPrix.GroupCount[startStage];
                teamId = math.ceil(v.serial/perTeamPlayers);
                if groupFirstData[teamId] == nil then
                    groupFirstData[teamId] = {};
                end
                v.teamId = teamId;
                local innelIndex = v.serial%perTeamPlayers;
                if innelIndex == 0 then
                    innelIndex = perTeamPlayers;
                end
                v.innelIndex = innelIndex;
                if groupFirstData[teamId][startStage] == nil then
                    groupFirstData[teamId][startStage] = {};
                end
                local subGroup = math.ceil(innelIndex/(self.office_room_over.playerCount*math.pow(self.office_room_over.qualifyNum,startStage-1)));
                if groupFirstData[teamId][startStage][subGroup] == nil then
                    groupFirstData[teamId][startStage][subGroup] = {};
                end
                v.stages[startStage-1] = subGroup;
                table.insert(groupFirstData[teamId][startStage][subGroup],v);
            else
                perTeamPlayers = self.office_room_over.matchJoinNum/EnumDefine.GrandPrix.GroupCount[startStage-1];
                teamId = math.ceil(v.serial/perTeamPlayers);
                if groupData[teamId] == nil then
                    groupData[teamId] = {};
                end
                v.teamId = teamId;
                local innelIndex = v.serial%perTeamPlayers;
                if innelIndex == 0 then
                    innelIndex = perTeamPlayers;
                end
                v.innelIndex = innelIndex;
                if groupData[teamId][startStage-1] == nil then
                    groupData[teamId][startStage-1] = {};
                end
                local subGroup = math.ceil(innelIndex/(self.office_room_over.playerCount*math.pow(self.office_room_over.qualifyNum,startStage-1)));
                if groupData[teamId][startStage-1][subGroup] == nil then
                    groupData[teamId][startStage-1][subGroup] = {};
                end
                v.stages[startStage-1] = subGroup;
                table.insert(groupData[teamId][startStage-1][subGroup],v);
            end
        end
    
        for startStage=5,7 do--半决赛，决赛
            teamId = EnumDefine.GrandPrix.GroupCount[1]+1;
            if v.stage > 4 then
                v.teamId = teamId;
            end
            perTeamPlayers = self.office_room_over.matchJoinNum/EnumDefine.GrandPrix.GroupCount[startStage];
            if groupData[teamId] == nil then
                groupData[teamId] = {};
            end
            if groupData[teamId][startStage-4] == nil then
                groupData[teamId][startStage-4] = {};
            end
            local subGroup = math.ceil(v.serial/perTeamPlayers);
            if groupData[teamId][startStage-4][subGroup] == nil then
                groupData[teamId][startStage-4][subGroup] = {};
            end
            v.stages[startStage] = subGroup;
            table.insert(groupData[teamId][startStage-4][subGroup],v);
            if startStage == 7 then--冠军
                v.stages[startStage+1] = subGroup;
                if groupData[teamId][startStage-3] == nil then
                    groupData[teamId][startStage-3] = groupData[teamId][startStage-4];
                end
            end
        end
        
    end
    self.office_room_over.allUserTable = userTable;
    self.GroupInfo = groupData;
    self.initPlayerSort = groupFirstData;
    if self.selfPlayer ~= nil and self.selfPlayer.teamId ~= nil then
        self.curShowTeamIndex = self.selfPlayer.teamId;
        if self.selfPlayer.stages[self.selfPlayer.stage-1] ~= nil then
            local subGroup = self.selfPlayer.stages[self.selfPlayer.stage-1];
            if subGroup >= 2 and subGroup <= 3 then
                self.uiElemsBinder.rankInfoRect.verticalNormalizedPosition = 0.8;
            elseif subGroup >=4 then
                self.uiElemsBinder.rankInfoRect.verticalNormalizedPosition = 0;
            else
                self.uiElemsBinder.rankInfoRect.verticalNormalizedPosition = 1;
            end
        end
    else
        self.curShowTeamIndex = 1;
    end
    self.nav_dropdown:SetSelect(self.curShowTeamIndex);
    self:RefreshSelectState();

end

function M:RefeshRankView()
    local softFun = function ( usr1,usr2 )
        -- if usr1.status ~= usr2.status then
        --     return usr1.status < usr2.status;
        -- end
        return usr1.serial < usr2.serial;
    end
    local isFinal = false;
    local curStage = 2;
    local status = EnumDefine.OfficialSign.Eliminated;
    local rank = 1;
    if self.selfPlayer ~= nil then
        curStage = self.selfPlayer.stage;
        status = self.selfPlayer.status;
        rank = self.selfPlayer.rank;
    end
    if self.curShowTeamIndex == #stageDesc then--决赛
        for k,v in pairs(stageList[2]) do
            local bestNumber = math.ceil(self.office_room_over.matchJoinNum/math.pow(2,(3+k)));
            if i18NStr[v] ~= nil then
                if curStage == k + 4 then
                    self.stageBinder[k].title.text = "<size=44><color=#ffffff>"..i18NStr[v].."</color></size>";
                else
                    self.stageBinder[k].title.text = "<size=32><color=#797799>"..i18NStr[v].."</color></size>";
                end
            else
                if curStage == k + 4 or (curStage == self.office_room_over.stageNum and status == EnumDefine.OfficialSign.Win) then
                    self.stageBinder[k].title.text = "<size=44><color=#ffffff>"..string.format(v,bestNumber).."</color></size>";
                else
                    self.stageBinder[k].title.text = "<size=32><color=#797799>"..string.format(v,bestNumber).."</color></size>";
                end
            end
        end
        self.uiElemsBinder.winner:SetActive(true);
        self.uiElemsBinder.leftGroup:SetActive(true);
        isFinal = true;
    else
        for k,v in pairs(stageList[1]) do
            local bestNumber = math.ceil(self.office_room_over.matchJoinNum/math.pow(2,k));
            if i18NStr[v] ~= nil then
                if curStage == k+1 then
                    self.stageBinder[k].title.text = "<size=44><color=#ffffff>"..i18NStr[v].."</color></size>";
                else
                    self.stageBinder[k].title.text = "<size=32><color=#797799>"..i18NStr[v].."</color></size>";
                end
            else
                if curStage == k+1 then
                    self.stageBinder[k].title.text = "<size=44><color=#ffffff>"..string.format(v,bestNumber).."</color></size>";
                else
                    self.stageBinder[k].title.text = "<size=32><color=#797799>"..string.format(v,bestNumber).."</color></size>";
                end
            end
        end
        self.uiElemsBinder.leftGroup:SetActive(false);
        self.uiElemsBinder.winner:SetActive(false);
    end 
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    local rankData = self.GroupInfo[self.curShowTeamIndex];
    for stage,stageData in pairs(rankData) do
        local realStage = stage + 1;
        if self.curShowTeamIndex == #stageDesc then
            realStage = stage + 4;
        end
        local groupState = {};
        for subGroup,players in pairs(stageData) do
            if groupState[subGroup] == nil then
                groupState[subGroup] = {};
            end
            for k,player in pairs(players) do
                if realStage <= self.office_room_over.stageNum then
                    if player.stage >= realStage then--晋级当前阶段
                        table.insert(groupState[subGroup],player);
                    end
                else
                    if player.status == EnumDefine.OfficialSign.Win then--晋级冠军
                        table.insert(groupState[subGroup],player);
                    end
                end
            end
            table.sort(groupState[subGroup],softFun);
        end

        if self.SortGroupInfo[self.curShowTeamIndex] == nil then
            self.SortGroupInfo[self.curShowTeamIndex] = {};
        end
        self.SortGroupInfo[self.curShowTeamIndex][stage] = groupState;
        
        local teamBinder = self.GroupBinder[stage];
        local isFind = false;
        for group,_binder in pairs(teamBinder) do
            if _binder.binder.line ~= nil then
                _binder.binder.line:SetActive(false);
            end
            for k,rankBinder in pairs(_binder.itemList) do
                if rankBinder.item ~= nil then
                    if isFinal == true and stage == #rankData and k == #_binder.itemList then--决赛冠军
                        rankBinder.item:SetActive(false);
                    else
                        rankBinder.item:SetActive(true);
                    end
                end
                rankBinder.other:SetActive(false);
                rankBinder.self:SetActive(false);
                rankBinder.avator:SetActive(false);
                rankBinder.grayMask:SetActive(false);
                rankBinder.normalGrayMask:SetActive(false);
                rankBinder.waiting:SetActive(false);
                local player = groupState[group][k];
                local isWaiting = false;
                if self.curShowTeamIndex ~= #stageDesc then--半决赛前
                    if player ~= nil and player.stages[stage-1] ~= nil then
                        local preGroup = player.stages[stage-1];
                        if k <= 2 then
                            if preGroup%2 == 0 then
                                isWaiting = true;
                                table.insert(groupState[group],k,nil);
                            end
                        end
                    end
                else--半决赛后
                    if player ~= nil and realStage > 5 then
                        local preGroup = player.stages[realStage-1];
                        if k <= 2 then
                            if preGroup%2 == 0 then
                                isWaiting = true;
                                table.insert(groupState[group],k,nil);
                            end
                        end
                    end
                end
                if player == nil or isWaiting == true then--等待决出
                    rankBinder.waiting:SetActive(true);
                    rankBinder.waitingEffect:SetActive(true);
                    rankBinder.waitingDesc.text = i18NStr.GRAND_PRIX_MATCHING_STATE_2;
                    if stage > 1 then
                        local preGroupList = self.SortGroupInfo[self.curShowTeamIndex][stage-1];
                        if preGroupList ~= nil then
                            local preGroupIndex = group*2-1;
                            if k > 2 then
                                preGroupIndex = group*2;
                            end
                           
                            local curPlayerList = preGroupList[preGroupIndex];
                            local realPlayer = 0;
                            if curPlayerList ~= nil then
                                for k,v in pairs(curPlayerList) do
                                    if v ~= nil then
                                        realPlayer = realPlayer + 1;
                                    end
                                end
                            end
                            if curPlayerList == nil or realPlayer == 0 or (realPlayer > 0 and realPlayer < self.office_room_over.playerCount) then--当前玩家数量
                                rankBinder.waitingEffect:SetActive(false);
                                rankBinder.waitingDesc.text = "-";
                            end
                        end
                    end
                else
                    rankBinder.avator:SetActive(true);
                    rankBinder.avatorImg.sprite = UIHelper.LoadHeadSimple(player.roleID, player.skinID,0, self.uiResLoaderCmptCache);
                    if userID == player.userID then
                        rankBinder.self:SetActive(true);
                        rankBinder.selfNickName.text = player.nickname;--.."  "..player.status.." "..player.stage.." "..player.serial
                    else
                        rankBinder.other:SetActive(true);
                        rankBinder.otherNickName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player);--.." "..player.status.." "..player.stage.." "..player.serial
                    end

                    --被淘汰
                    if (player.stage < realStage and player.status ~= EnumDefine.OfficialSign.Win)
                    or (player.stage == realStage and player.status == EnumDefine.OfficialSign.Eliminated)
                      then
                        if (realStage == 5 and self.curShowTeamIndex ~= #stageDesc) then--如果不是半决赛 且是16强

                        else
                            if player.playEffect == true then
                                rankBinder.grayMask:SetActive(true);
                                player.playEffect = false;
                            else
                                rankBinder.normalGrayMask:SetActive(true);
                            end
                        end
                    else
                        if (player.stage == realStage or player.status == EnumDefine.OfficialSign.Win) and player.isNew == true then
                            rankBinder.waiting:SetActive(true);
                            rankBinder.waitingEffect:SetActive(true);
                            rankBinder.tournamentAnimator:Play("TR_into_common_delay",0,0);
                            self.timerTable:Append(function()
                                rankBinder.waiting:SetActive(false);
                                rankBinder.waitingEffect:SetActive(false);
                            end, 1, 1)
                            player.isNew = false;
                        else
                            rankBinder.tournamentAnimator:Play("TR_default",0,0);
                        end
                        if _binder.binder.line ~= nil then
                            if userID == player.userID and player.stages[realStage-1] == group and (player.stage > realStage or (player.stage == self.office_room_over.stageNum and player.status == EnumDefine.OfficialSign.Win))  then
                                isFind = true;
                                _binder.binder.line:SetActive(true);
                            end
                        end
                    end
                end
                
            end
        end
    end
end

--检测角色当前所在组的比赛状态
function M:CheckGroupGameState( ... )
    self.uiElemsBinder.waitingState:SetActive(false);
    self.uiElemsBinder.stageState.gameObject:SetActive(false);
    if self.office_room_over.isGameOver == false then
        local is_win = self.office_room_over.rank <= self.office_room_over.qualifyNum
        if is_win then
            self.uiElemsBinder.stageState.gameObject:SetActive(true);
            self.uiElemsBinder.stageState.text = i18NStr.GRAND_PRIX_MATCHING_STATE_1;
        else
            self.uiElemsBinder.waitingState:SetActive(true);
            self.uiElemsBinder.desc.text = i18NStr.ACCOUNT_DELETE_NEXT_STEP;
        end
    else
        self.uiElemsBinder.waitingState:SetActive(true);
        self.uiElemsBinder.desc.text = i18NStr.ACCOUNT_DELETE_NEXT_STEP;
    end
    if self.selfPlayer ~= nil then
        local softFun = function ( usr1,usr2 )
            return usr1.serial < usr2.serial;
        end
        local rankData = self.GroupInfo[self.selfPlayer.teamId];
        for stage,stageData in pairs(rankData) do
            local realStage = stage + 1;
            if self.selfPlayer.teamId == #stageDesc then
                realStage = stage + 4;
            end
            local groupState = {};
            for subGroup,players in pairs(stageData) do
                if groupState[subGroup] == nil then
                    groupState[subGroup] = {};
                end
                for k,player in pairs(players) do
                    if realStage <= self.office_room_over.stageNum then
                        if player.stage >= realStage then--晋级当前阶段
                            table.insert(groupState[subGroup],player);
                            if player.stage == realStage then
                                player.curGroup = subGroup;
                            end
                        end
                    else
                        if player.stage >= self.office_room_over.stageNum and player.status == EnumDefine.OfficialSign.Win then--晋级冠军
                            table.insert(groupState[subGroup],player);
                            if player.stage == self.office_room_over.stageNum then
                                player.curGroup = subGroup;
                            end
                        end
                    end
                end
                table.sort(groupState[subGroup],softFun);
            end

            if self.SortGroupInfo[self.selfPlayer.teamId] == nil then
                self.SortGroupInfo[self.selfPlayer.teamId] = {};
            end
            self.SortGroupInfo[self.selfPlayer.teamId][stage] = groupState;
        end
        if self.office_room_over.isGameOver == false then
            local curStage = self.selfPlayer.stage-1;
            if self.selfPlayer.teamId == #stageDesc then
                curStage = self.selfPlayer.stage-4;
            end
            if curStage > 0 then
                local curGroup = self.selfPlayer.curGroup;
                if curGroup ~= nil and self.SortGroupInfo[self.selfPlayer.teamId][curStage] ~= nil then
                    local groupList = self.SortGroupInfo[self.selfPlayer.teamId][curStage][curGroup];
                    if groupList ~= nil then
                        if #groupList >= self.office_room_over.playerCount then--准备比赛
                            self.uiElemsBinder.stageState.gameObject:SetActive(true);
                            self.uiElemsBinder.stageState.text = i18NStr.GRAND_PRIX_MATCHING_STATE_3;
                        else--等待其他玩家
                            self.uiElemsBinder.stageState.gameObject:SetActive(true);
                            self.uiElemsBinder.stageState.text = i18NStr.GRAND_PRIX_MATCHING_STATE_1;
                        end
                    end
                end
            end
        end
    end
end

function M:GetReamainTableCount( checkStage )
    local maxTeamId = EnumDefine.GrandPrix.GroupCount[1]+1;
    local remainTableCount = 0;
     local softFun = function ( usr1,usr2 )
        return usr1.serial < usr2.serial;
    end
    if checkStage >= 5 then
        local teamId = maxTeamId;
        local rankData = self.GroupInfo[teamId];
        for stage,stageData in pairs(rankData) do
            local realStage = stage + 1;
            if teamId == #stageDesc then
                realStage = stage + 4;
            end
            if checkStage == realStage then
                local groupState = {};
                for subGroup,players in pairs(stageData) do
                    if groupState[subGroup] == nil then
                        groupState[subGroup] = {};
                    end
                    for k,player in pairs(players) do
                        if realStage <= self.office_room_over.stageNum then
                            if player.stage >= realStage then--晋级当前阶段
                                table.insert(groupState[subGroup],player);
                            end
                        else
                            if player.status == EnumDefine.OfficialSign.Win then--晋级冠军
                                table.insert(groupState[subGroup],player);
                            end
                        end
                    end
                    table.sort(groupState[subGroup],softFun);
                end
                for k,playerList in pairs(groupState) do
                    local hasFinish = false;
                    for _k,player in pairs(playerList) do
                        if player.stage > self.selfPlayer.stage then
                            hasFinish = true;
                            break;
                        end
                    end
                    if hasFinish == false then
                        remainTableCount = remainTableCount + 1;
                    end
                end
                
            end
        end
    else
        for teamId,rankData in pairs(self.GroupInfo) do
            if teamId ~= maxTeamId then
                local rankData = self.GroupInfo[teamId];
                if checkStage == 1 then
                    rankData = self.initPlayerSort[teamId];
                end
                for stage,stageData in pairs(rankData) do
                    local realStage = stage + 1;
                    if checkStage == 1 then
                        realStage = stage;
                    end
                    if checkStage == realStage then
                        local groupState = {};
                        for subGroup,players in pairs(stageData) do
                            if groupState[subGroup] == nil then
                                groupState[subGroup] = {};
                            end
                            for k,player in pairs(players) do
                                if realStage <= self.office_room_over.stageNum then
                                    if player.stage >= realStage then--晋级当前阶段
                                        table.insert(groupState[subGroup],player);
                                    end
                                else
                                    if player.status == EnumDefine.OfficialSign.Win then--晋级冠军
                                        table.insert(groupState[subGroup],player);
                                    end
                                end
                            end
                            table.sort(groupState[subGroup],softFun);
                        end
                        for k,playerList in pairs(groupState) do
                            local hasFinish = false;
                            for _k,player in pairs(playerList) do
                                if player.stage > self.selfPlayer.stage then
                                    hasFinish = true;
                                    break;
                                end
                            end
                            if hasFinish == false then
                                remainTableCount = remainTableCount + 1;
                            end
                        end
                        
                    end
                end
            end
        end
    end
    return remainTableCount;
end

--检测玩家当前组所属阶段是否已经完成
function M:CheckCurStageGameComplete( ... )
    if self.selfPlayer ~= nil then
        if self.SortGroupInfo[self.selfPlayer.teamId] ~= nil then
            if self.selfPlayer.stage > 1 then
                local groupList = self.SortGroupInfo[self.selfPlayer.teamId][self.selfPlayer.stage-1];
                if groupList ~= nil then
                    local hasWait = false;
                    for k,playerList in pairs(groupList) do
                        local hasFinish = false;
                        for _k,player in pairs(playerList) do
                            if player.stage > self.selfPlayer.stage then
                                hasFinish = true;
                                break;
                            end
                        end
                        if hasFinish == false then
                            hasWait = true;
                        end
                        if hasWait == true then
                            break;
                        end
                    end
                    if hasWait == false then
                        return true;
                    end
                end
            else
                local groupList = self.SortGroupInfo[self.selfPlayer.teamId][self.selfPlayer.stage];
                if groupList ~= nil then
                    for k,playerList in pairs(groupList) do
                        if #playerList < self.office_room_over.playerCount then
                            return false;
                        end
                    end
                    return true;
                end
            end
        end
    end
    return false;
end

function M:OnShow(office_room_over)
    SoundManager.PauseAudioByType(SoundType.back,true)
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    if office_room_over == nil then
        office_room_over = GameModules.ModelMgr:GetModel(EModelType.Broadcast):GetGrandPrixRroomOverData();
    end
    self.userReward = nil;
    self.failPlayTeams = {};
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    self.office_room_over = office_room_over
    self.uiElemsBinder.nextTurnPt.text = self.office_room_over.points;
    self.uiElemsBinder.curTurnPt.text = self.office_room_over.lastPoints;
    self:SortGroup();
    self:RefeshRankView();
    
    self:CheckGroupGameState();

    local is_game_over = office_room_over.isGameOver --cur_stage == office_room_over.stageNum
    local is_win = office_room_over.rank <= office_room_over.qualifyNum

    if is_win and is_game_over and office_room_over.rank ~= 1 then
        is_win = false
    end
    if is_game_over then
        self.uiElemsBinder.ptInfo:SetActive(false);
        --冠军显示冠军界面
        if office_room_over.matchStage == office_room_over.stageNum then--最后一轮
            if office_room_over.rank == 1 then--冠军
                self.uiElemsBinder.title_success:SetActive(true);
                self.uiElemsBinder.resultState:SetActive(false);
                self.uiElemsBinder.title_success_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_title3", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
                self.uiElemsBinder.title_success_img:SetNativeSize();
                SoundManager.Play(EnumDefine.SoundName.MatchPromotion, SoundType.UIBg)
            else--
                self.uiElemsBinder.title_success:SetActive(false);
                self.uiElemsBinder.resultState:SetActive(true);
                local cur_lan = LocalizationUtil.GetLanguage()
                if cur_lan == LanguageType.Korean or cur_lan == LanguageType.Japanese then
                    self.uiElemsBinder.resultState_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_tiitle4", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
                else
                    self.uiElemsBinder.resultState_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_title2", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
                end
                self.uiElemsBinder.resultState_img:SetNativeSize();
            end
            self.uiElemsBinder.waitingState:SetActive(false);
            self.timerTable:Append(function()
                UIHelper.ShowView(UIViewDef.TournamentGrandPrixChampion, office_room_over)
                self:Close()
            end, 3, 1)
        else
            self.uiElemsBinder.title_success:SetActive(false);
            self.uiElemsBinder.resultState:SetActive(true);
            self.uiElemsBinder.resultState_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_title2", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
            self.uiElemsBinder.resultState_img:SetNativeSize();
        end
    else
        self.uiElemsBinder.ptInfo:SetActive(true);
        self.uiElemsBinder.title_success:SetActive(true);
        self.uiElemsBinder.resultState:SetActive(false);
        if office_room_over.matchStage >= rewardStage then--进入奖励轮
            self.uiElemsBinder.title_success_img.sprite = LocalizationUtil.GetLanSprite("grand_text_next", "TournamentGrandPrix", self.uiResLoaderCmptCache)
        else--晋级下一轮
            self.uiElemsBinder.title_success_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_title1", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
        end
        SoundManager.Play(EnumDefine.SoundName.MatchPromotion, SoundType.UIBg)
        self.uiElemsBinder.title_success_img:SetNativeSize();
        self.timerTable:Append(function()
             --发送准备好了消息
            GameModules.ModelMgr:GetModel(EModelType.Match):readyTimingNext(office_room_over.timingID, office_room_over.matchID)
        end, 5, 1)
    end
end

function M:OnRankingBtn( ... )
    UIHelper.ShowView(UIViewDef.TournamentGrandPrixTeamRank,1,self.office_room_over);
end

function M:OnPaiPuBtn( ... )
   UIHelper.ShowView(UIViewDef.TournamentGrandPrixTeamRank,2,self.office_room_over);
end

--[[
     0 require long userID;
        1 require int roleID;
        2 require int skinID;
        3 require int status;    // 玩家报名状态参考common的OfficialSign
        4 require int serial;    // 序号
        5 require int stage;     // 在哪个阶段
]]
function M:OnUserOver(resdata)
    -- for k,v in pairs(resdata.variationUser) do
    --     local user = self.office_room_over.allUserTable[tostring(v.userID)];
    --     if user ~= nil then
    --         user.status = v.status;
    --         user.stage = v.stage;
    --         user.rank = v.rank;
    --     end
    -- end
    self:RefeshRankView();
    self:CheckGroupGameState();
end

function M:OnUserAward( data )
    self.userReward = data;
    if self.office_room_over.matchStage == self.office_room_over.stageNum then
        UIHelper.ShowView(UIViewDef.TournamentGrandPrixChampion, self.office_room_over)
        self:Close()
    else
        self.uiElemsBinder.waitingState:SetActive(true);
    end
end

-- local dataIndex = 1;
-- local jsons = {
--     '{"cmd":"cmd_timing_user_over","data":{"timingID":"635ba77e8d9a705521d92bd2","variationUser":[{"userID":111045758,"roleID":10009,"skinID":1000903,"status":1,"serial":256,"stage":3,"roomID":"cg4qql4npf1u5gemla0g","nickname":"日麻天才","profileFrameId":30000,"roleModule":0},{"userID":111799334,"roleID":10001,"skinID":0,"status":1,"serial":249,"stage":3,"roomID":"cg4qql4npf1u5gemla0g","nickname":"HM111799334","profileFrameId":30000,"roleModule":0},{"userID":111799405,"roleID":10001,"skinID":0,"status":5,"serial":253,"stage":2,"roomID":"cg4qql4npf1u5gemla0g","nickname":"HM111799405","profileFrameId":30000,"roleModule":0},{"userID":119282872,"roleID":10001,"skinID":0,"status":5,"serial":252,"stage":2,"roomID":"cg4qql4npf1u5gemla0g","nickname":"HM119282872","profileFrameId":30000,"roleModule":0}]}}',
--     '{"cmd":"cmd_timing_user_over","data":{"timingID":"635ba77e8d9a705521d92bd2","variationUser":[{"userID":115328700,"roleID":10007,"skinID":0,"status":1,"serial":5,"stage":3,"roomID":"cg4qpvsnpf1u5geml9q0","nickname":"vip3","profileFrameId":0,"roleModule":0},{"userID":118173286,"roleID":10001,"skinID":0,"status":5,"serial":4,"stage":2,"roomID":"cg4qpvsnpf1u5geml9q0","nickname":"HM118173286","profileFrameId":30000,"roleModule":0},{"userID":115098046,"roleID":10001,"skinID":0,"status":1,"serial":3,"stage":3,"roomID":"cg4qpvsnpf1u5geml9q0","nickname":"HM115098046","profileFrameId":30000,"roleModule":0},{"userID":118173363,"roleID":10001,"skinID":0,"status":5,"serial":8,"stage":2,"roomID":"cg4qpvsnpf1u5geml9q0","nickname":"HM118173363","profileFrameId":30000,"roleModule":0}]}}',
--     '{"cmd":"cmd_timing_user_over","data":{"timingID":"635ba77e8d9a705521d92bd2","variationUser":[{"userID":111045758,"roleID":10009,"skinID":1000903,"status":5,"serial":256,"stage":3,"roomID":"cg4qrp4npf1u5gemla50","nickname":"日麻天才","profileFrameId":30000,"roleModule":0},{"userID":111799334,"roleID":10001,"skinID":0,"status":1,"serial":249,"stage":4,"roomID":"cg4qrp4npf1u5gemla50","nickname":"HM111799334","profileFrameId":30000,"roleModule":0},{"userID":111799293,"roleID":10001,"skinID":0,"status":5,"serial":245,"stage":3,"roomID":"cg4qrp4npf1u5gemla50","nickname":"HM111799293","profileFrameId":30000,"roleModule":0},{"userID":118173223,"roleID":10001,"skinID":0,"status":1,"serial":243,"stage":4,"roomID":"cg4qrp4npf1u5gemla50","nickname":"HM118173223","profileFrameId":30000,"roleModule":0}]}}',
--     '{"cmd":"cmd_timing_user_over","data":{"timingID":"635ba77e8d9a705521d92bd2","variationUser":[{"userID":111799334,"roleID":10001,"skinID":0,"status":5,"serial":249,"stage":4,"roomID":"cg4qsq4npf1u5gemlac0","nickname":"HM111799334","profileFrameId":30000,"roleModule":0},{"userID":118173187,"roleID":10001,"skinID":0,"status":5,"serial":235,"stage":4,"roomID":"cg4qsq4npf1u5gemlac0","nickname":"HM118173187","profileFrameId":30000,"roleModule":0},{"userID":118173223,"roleID":10001,"skinID":0,"status":1,"serial":243,"stage":5,"roomID":"cg4qsq4npf1u5gemlac0","nickname":"HM118173223","profileFrameId":30000,"roleModule":0},{"userID":118173141,"roleID":10001,"skinID":0,"status":1,"serial":227,"stage":5,"roomID":"cg4qsq4npf1u5gemlac0","nickname":"HM118173141","profileFrameId":30000,"roleModule":0}]}}'
-- }
-- function M:SendMessage( ... )
--     self.timerTable:Append(function()
--         local data = json.decode(jsons[dataIndex]);
--         print("data ",data.cmd);
--         dataIndex = dataIndex + 1;
--         self:OnUserOver(data.data);
--     end, 4, 4)
-- end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    -- UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rankingBtn, self.OnRankingBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.paiPuBtn, self.OnPaiPuBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.waitingState, self.OnClickMoreTime)
    --Event.AddSelfListener(self, NetEvt.readOfficialMatch, self.OnReadOfficialMatch)
    Event.AddSelfListener(self , NetEvt.cmd_timing_user_over, self.OnUserOver)
    Event.AddSelfListener(self , NetEvt.cmd_timing_award, self.OnUserAward)
    --Event.AddSelfListener(self, NetEvt.readyOfficialNext, self.OnReadyOfficialNext)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

--function M:OnClickClose()
--    self:Close()
--    --打开官方赛界面
--    UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.GrandPrix)
--end

function M:OnClickMoreTime()
    local close  =false ;
    if self.office_room_over.isGameOver ==false then
        local is_win = self.office_room_over.rank <= self.office_room_over.qualifyNum
        if is_win then
            return;
        else
            close = true;
        end
    else
        close = true;
    end
    if close then
        local remainTableCount = 0;
        if self.selfPlayer ~= nil then
            remainTableCount = self:GetReamainTableCount(self.selfPlayer.stage);
        end
        print("remainTableCount ",self.selfPlayer.stage,remainTableCount);
        if remainTableCount > 0 then
            local content = string.format(i18NStr.GRAND_PRIX_RESULT_TIPS_1,remainTableCount);
            CommonHelper.ShowConfirm(content,function ( ... )
               self:Close()
                --打开官方赛界面
                UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.GrandPrix)
            end);
        else
            -- if self.office_room_over.userAward ~= nil and #self.office_room_over.userAward > 0 then
            --     self:Close()
            --     UIHelper.ShowView(UIViewDef.TournamentGrandPrixChampion, self.office_room_over)
            -- else
            --     self:Close()
            --     --打开官方赛界面
            --     UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.GrandPrix)
            -- end
            UIHelper.ShowView(UIViewDef.TournamentGrandPrixChampion, self.office_room_over)
            self:Close()
        end
    end
    -- Event.Brocast(InternalEvt.auto_sign_office_match, self.office_room_over.officialID)
    -- CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.AgainOffice, self.office_room_over.officialID)
end

function M:OnClickGift()
    --office_room_over.officialID
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local list_data = matchModel:GetOfficeListData()
    if list_data ~= nil then
        for idx, data in ipairs(list_data) do
            if data.officialID == self.office_room_over.officialID then
                CommonHelper.ShowMessageBoxBtn1(i18NStr["TOURNAMENT_OFFICE_AWARD_" .. idx])
                return
            end
        end
    end
    local lang = LocalizationUtil.GetLanguageCode() 
    matchModel:readOfficialMatch(lang)
end

function M:OnClickAwardGoods(go, item_info)
    UIHelper.ShowView(UIViewDef.ItemTips, item_info.data, go.transform.position)
end

function M:OnInitAwardGoods(item_info)
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickAwardGoods, item_info)
end

function M:OnUpdateAwardGoods(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        local cfg_item = Configuration.item_config[data.itemID]
        if cfg_item == nil then
            logError("cfg_item not exist %s", data.itemID)
            return
        end

        --头像框
        if cfg_item.type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.icon.gameObject:SetActive(false)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(true)
                local frame_id = data.itemID
                CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
            end
        else
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(false)
            end
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        end
      
        elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)
        local item_type = cfg_item.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    elseif category == EnumDefine.Category.Skin then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Skin, data.itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
    elseif category == EnumDefine.Category.Emotion then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, data.itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
    end
    elemsBinder.numTxt.text = data.num
    elemsBinder.icon:SetNativeSize()
end

function M:OnReadOfficialMatch()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local list_data = matchModel:GetOfficeListData()
    if list_data ~= nil then
        for idx, data in ipairs(list_data) do
            if data.officialID == self.office_room_over.officialID then
                CommonHelper.ShowMessageBoxBtn1(i18NStr["TOURNAMENT_OFFICE_AWARD_" .. idx])
                return
            end
        end
    end
end

function M:OnCMDOfficialStageLeft(data)
    if data ~= nil and data.left ~= nil then
        self.uiElemsBinder.round_progress.text = data.left
    end
end

function M:OnReadyOfficialNext(data)
    --打开匹配界面
    --UIHelper.ShowView(UIViewDef.OfficeMatching, {rule = {playerCount = 3}})
    if self.office_room_over.playerCount == 3 then
        UIHelper.ShowView(UIViewDef.OfficeMatching3P, {rule = {playerCount = self.office_room_over.playerCount}})
    else
        UIHelper.ShowView(UIViewDef.OfficeMatching, {rule = {playerCount = self.office_room_over.playerCount}})
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    -- uiElemsBinder.more_time_txt.text = i18NStr.TOURNAMENT_RESULT_ONE_MORE_TIME
    -- uiElemsBinder.round_progress_name.text = i18NStr.TOURNAMENT_RESULT_WAIT_NAME
    -- uiElemsBinder.zhuo_name.text = i18NStr.TOURNAMENT_RESULT_ZHUO_NAME
    -- uiElemsBinder.fail_txt.text = i18NStr.TOURNAMENT_RESULT_TITLE_FAIL

    -- local failFinalBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.final_node)
    -- LocalizationUtil.UpdateUILanguage(failFinalBinder)
end

return M
