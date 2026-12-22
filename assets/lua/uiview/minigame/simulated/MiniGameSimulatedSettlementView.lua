--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local AttrStatusToolbar = require "UIView/MiniGame/Simulated/AttrStatusToolbar"
local M = class(UIViewBase)


local Lv2Spr = {
    [0] = "dengji5",
    [10111] = "dengji5",
    [10112] = "dengji4",
    [10113] = "dengji3",
    [10114] = "dengji2",
    [10115] = "dengji1",
}

local TravelCfg = {
    [0] = {
        name = "act_xmas2023_game_travel_btn_80006"
    },
    [80001] = {
        name = "act_xmas2023_game_travel_btn_80001",

    },
    [80002] = {
        name = "act_xmas2023_game_travel_btn_80002",
    },
    [80003] = {
        name = "act_xmas2023_game_travel_btn_80003",
    },
    [80004] = {
        name = "act_xmas2023_game_travel_btn_80004",
    },
    [80005] = {
        name = "act_xmas2023_game_travel_btn_80005",
    },
}

local RealEstateCfg = {
    [0] = {
        name = "act_xmas2023_game_house_btn_70006"
    },
    [70001] = {
        name = "act_xmas2023_game_house_btn_70001",
    },
    [70002] = {
        name = "act_xmas2023_game_house_btn_70002",
    },
    [70003] = {
        name = "act_xmas2023_game_house_btn_70003",
    },
    [70004] = {
        name = "act_xmas2023_game_house_btn_70004",
    },
    [70005] = {
        name = "act_xmas2023_game_house_btn_70005",
    },
}

local JobCfg = {
    [0] = {
        name = "act_xmas2023_game_work_btn_20006"
    },
    [20001] = {
        name = "act_xmas2023_game_work_btn_20001",
    },
    [20002] = {
        name = "act_xmas2023_game_work_btn_20002",
    },
    [20003] = {
        name = "act_xmas2023_game_work_btn_20003",
    },
    [20004] = {
        name = "act_xmas2023_game_work_btn_20004",
    },
    [20005] = {
        name = "act_xmas2023_game_work_btn_20005",
    }
}

local LvCfg = {
    [0] = {
        name = "COMMON_NAME_WU",
    },
    [10111] = {
        name = "act_xmas2023_game_judge_10111"
    },
    [10112] = {
        name = "act_xmas2023_game_judge_10112"
    },
    [10113] = {
        name = "act_xmas2023_game_judge_10113"
    },
    [10114] = {
        name = "act_xmas2023_game_judge_10114"
    },
    [10115] = {
        name = "act_xmas2023_game_judge_10115"
    }
}

local DesCfg = {
    [10010] = {
        format = "act_xmas2023_game_summarize_10010",
        money = true
    },
    [10011] = {
        name = "act_xmas2023_game_summarize_10011"
    },
    [10012] = {
        name = "act_xmas2023_game_summarize_10012"
    },
    [10013] = {
        name = "act_xmas2023_game_summarize_10013"
    },

    [10020] = {
        format = "act_xmas2023_game_summarize_10020",
        job = true,
    },
    [10021] = {
        name = "act_xmas2023_game_summarize_10021"
    },
    [10022] = {
        name = "act_xmas2023_game_summarize_10022"
    },
    [10023] = {
        name = "act_xmas2023_game_summarize_10023"
    },

    [10030] = {
        format = "act_xmas2023_game_summarize_10030",
        travel = true,
    },
    [10031] = {
        name = "act_xmas2023_game_summarize_10031"
    },
    [10032] = {
        name = "act_xmas2023_game_summarize_10032"
    },
    [10033] = {
        name = "act_xmas2023_game_summarize_10033"
    },

    [10040] = {
        format = "act_xmas2023_game_summarize_10040",
        house = true,
    },
    [10041] = {
        name = "act_xmas2023_game_summarize_10041"
    },
    [10042] = {
        name = "act_xmas2023_game_summarize_10042"
    },
    [10043] = {
        name = "act_xmas2023_game_summarize_10043"
    },

    [10050] = {
        format = "act_xmas2023_game_summarize_10050"
    },
    [10051] = {
        name = "act_xmas2023_game_summarize_10051"
    },
    [10052] = {
        name = "act_xmas2023_game_summarize_10052"
    },
    [10053] = {
        name = "act_xmas2023_game_summarize_10053"
    },

    [10060] = {
        format = "act_xmas2023_game_summarize_10060"
    },
    [10061] = {
        name = "act_xmas2023_game_summarize_10061"
    },
    [10062] = {
        name = "act_xmas2023_game_summarize_10062"
    },
    [10063] = {
        name = "act_xmas2023_game_summarize_10063"
    },

    [10070] = {
        format = "act_xmas2023_game_summarize_10070"
    },
    [10071] = {
        name = "act_xmas2023_game_summarize_10071"
    },
    [10072] = {
        name = "act_xmas2023_game_summarize_10072"
    },
    [10073] = {
        name = "act_xmas2023_game_summarize_10073"
    },

    [10080] = {
        format = "act_xmas2023_game_summarize_10080"
    },
    [10081] = {
        name = "act_xmas2023_game_summarize_10081"
    },
    [10082] = {
        name = "act_xmas2023_game_summarize_10082"
    },
    [10083] = {
        name = "act_xmas2023_game_summarize_10083"
    },

    [10090] = {
        format = "act_xmas2023_game_summarize_10090",
        friend = true,
    },
    [10091] = {
        name = "act_xmas2023_game_summarize_10091",

    },
    [10092] = {
        name = "act_xmas2023_game_summarize_10092"
    },
    [10093] = {
        name = "act_xmas2023_game_summarize_10093",
    },

    [10100] = {
        format = "act_xmas2023_game_summarize_10100",
        score = true,
    },
    [10110] = {
        format = "act_xmas2023_game_summarize_10110",
        lv = true
    },
}
local act_bgm_music = "mini_game_main"
local act_bgm_music2 = "magic_realm_bgm"

local name_gold_fm = "<color=#EE8F9E>%s</color>"
local AttrType = {}
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.attrStatusToolbar = AttrStatusToolbar.new(uiElemsBinder.attributes,self)
end

function M:OnShow()
    AttrType = self.simulatedModel:GetAttrType()
    self.attrStatusToolbar:Reset()
    self.simulatedModel:gameSimsLifeInfo()
    self:RefreshBaseInfo()
    self:PlayActBGM()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.gameSimsLifeInfo, self.OnGameSimsLifeInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    --通知服务器清理数据
    self.simulatedModel:gameSimsStartCareer(0)
    Event.Brocast(InternalEvt.simulated_settlement_close)
    self:PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
 
end

function M:PlayDefaultBGM()
    --播放活动bgm
    local bg_name = act_bgm_music2
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end        
end

function M:PlayActBGM()
    local bg_name = act_bgm_music
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end     
end

function M:GetAttrTypeConfig()
    local cfg = self.simulatedModel:GetAttrTypeConfig()
    return cfg
end

function M:GetAttrType()
    local types = self.simulatedModel:GetAttrType()
    return types
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local skin_id = self.playerModel:GetUseSkinID()
    local role_id = self.playerModel:GetCurRoleID()
    local model = self.playerModel:GetUseModel()
    local nick_name = self.playerModel:GetNickName()
    uiElemsBinder.head.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
    uiElemsBinder.myId.text = nick_name or ""
end

--总结
function M:OnGameSimsLifeInfo(data,req_data)
    local settlement_data = self.simulatedModel:GetSettlementData()
    if settlement_data == nil then
        return 
    end
    log("the settlement_data is %s",TableUtil.ToString(settlement_data))
    local uiElemsBinder = self.uiElemsBinder
    local houseId = settlement_data.houseId
    local travelId = settlement_data.vehicleId
    local jobId = settlement_data.jobId
    local lv = settlement_data.scoreTitle
    local dec = self:GetSettlementDesc(settlement_data.evals,houseId,travelId,jobId,settlement_data.score,lv)
    uiElemsBinder.houseName.text = i18NStr[RealEstateCfg[houseId].name]
    uiElemsBinder.travelName.text = i18NStr[TravelCfg[travelId].name]
    uiElemsBinder.jobName.text = i18NStr[JobCfg[jobId].name]
    uiElemsBinder.score.text = settlement_data.score
    local spr = LocalizationUtil.GetLanSprite(Lv2Spr[lv], "ActivityMagicRealmGame", self.uiResLoaderCmptCache)
    uiElemsBinder.lvName.sprite = spr
    uiElemsBinder.lvName.gameObject:SetActive(true)
    uiElemsBinder.lvName:SetNativeSize()
    self.attrStatusToolbar:Refresh(settlement_data.attrs)
    uiElemsBinder.settlementContent.text = dec
end

function M:GetSettlementDesc(evals,houseId,vehicleId,jobId,score,lv)
    local str = ""
    for k,v in pairs(evals or {}) do
        local cfg = DesCfg[v.evalId]
        local show_str = ""
        if cfg then
          local temp_str = i18NStr[cfg.format]
          local sub_cfg = DesCfg[v.contentEvalId]
            if cfg.job then
                local job_name = i18NStr[JobCfg[jobId].name]
                job_name = string.format(name_gold_fm,job_name)
                local name = i18NStr[sub_cfg.name]
                show_str = string.format(temp_str,job_name,name)
            elseif cfg.travel then
                local travel_name = i18NStr[TravelCfg[vehicleId].name]
                travel_name = string.format(name_gold_fm,travel_name)
                local name = i18NStr[sub_cfg.name]
                show_str = string.format(temp_str,travel_name,name)
            elseif cfg.house then
                local house_name = i18NStr[RealEstateCfg[houseId].name]
                house_name = string.format(name_gold_fm,house_name)
                local name = i18NStr[sub_cfg.name]
                show_str = string.format(temp_str,house_name,name)
            elseif cfg.score then
                show_str = string.format(temp_str,score)
            elseif cfg.lv then
                local lv_name = i18NStr[LvCfg[lv].name]
                lv_name = string.format(name_gold_fm,lv_name)
                show_str = string.format(temp_str,lv_name)
            elseif cfg.money then
                local money = self:GetMoneyNum()
                local name = i18NStr[sub_cfg.name]
                name = string.format(name_gold_fm,name)
                show_str = string.format(temp_str,money,name)
            elseif cfg.friend then
                local name = i18NStr[sub_cfg.name]
                if v.contentEvalId == 10093 then
                    local friend_num = self:GetFriendNum()
                    friend_num = string.format(name_gold_fm,friend_num)
                    name = string.format(name,friend_num)
                end
                show_str = string.format(temp_str,name)
            else
                local name = i18NStr[sub_cfg.name]
                show_str = string.format(temp_str,name)
            end
            str = str..show_str.."\n"
         end
    end

    if lv == 10115 then
        str = str..i18NStr.act_xmas2023_game_summarize_tips12
    end

    return str
end

function M:GetMoneyNum()
    local settlement_data = self.simulatedModel:GetSettlementData()
    if settlement_data == nil then
        return 0
    end
    for _,v in pairs(settlement_data.attrs) do
        if v.attrId == AttrType.Money then
            return v.count
        end
    end
    return 0
end

function M:GetFriendNum()   
    local settlement_data = self.simulatedModel:GetSettlementData()
    if settlement_data == nil then
        return 0
    end 
    return settlement_data.closeFriendsNum
end

----------------------------------------------------------------------

function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_xmas2023_game_summarize_title
    uiElemsBinder.scoreTxt.text = i18NStr.act_xmas2023_game_summarize_mark
end

return M
