--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/13 16:46:09
    Comment:
]]
local UIViewBase        = require "Modules/UIView/UIViewBase"
local VamAvatar         = require "UIView/Avatar/VamAvatar"
local AvatarBase        = require "UIView/Avatar/AvatarBase"
local PrefabLoader      = require "Modules/Resource/PrefabLoader"
local StickAction       = require("ProceStates/Game/Stick/StickAction")
local HuEffectAction    = require("ProceStates/Game/HuEffect/HuEffectAction")
local HuEffectScene     = require("ProceStates/Game/HuEffect/HuEffectScene")
local LuaDataBinderComp = csharp.LuaDataBinderComp
local TimerTable        = require "Common/TimerTable"
local cache_vec3        = Vector3.New(0, 0, 0)


local M = class(UIViewBase)
local flag_to_small_tex = GameHelper.GetSamllTexCfg()

local chair_id_to_lizhibang = {
    [1] = {
        lizhibang_pos = Vector3.New(0, 0.024, -0.125), --立直棒的位置
        lizhibang_rot = Vector3.New(0, 90, 0), --立直棒的旋转
    },
    [2] = {
        lizhibang_pos = Vector3.New(0.125, 0.024, 0), --立直棒的位置
        lizhibang_rot = Vector3.New(0, 0, 0), --立直棒的旋转
    },
    [3] = {
        lizhibang_pos = Vector3.New(0, 0.024, 0.125), --立直棒的位置
        lizhibang_rot = Vector3.New(0, -90, 0), --立直棒的旋转
    },
    [4] = {
        lizhibang_pos = Vector3.New(-0.125, 0.024, 0), --立直棒的位置
        lizhibang_rot = Vector3.New(0, 180, 0), --立直棒的旋转
    }
}

local hand_id_to_res = {
    [EnumDefine.HandID.WoMan]          = "Hand_WomanNew",                        --"Hand_Woman",
    [EnumDefine.HandID.Man]            = "Hand_ManNew",
    [EnumDefine.HandID.Panda]          = "Hand_Panda",
    [EnumDefine.HandID.BlackWoman]     = "Hand_WomanBlackNew",
    [EnumDefine.HandID.WoManNewFinger] = "Hand_WomanNew_Finger",
    [EnumDefine.HandID.WoManNewGlove]  = "Hand_WomanNew_Glove",
    [EnumDefine.HandID.WoManNewRing]   = "Hand_WomanNew_Ring",
    [EnumDefine.HandID.JiXie]          = "Hand_Jixie",
    [EnumDefine.HandID.YuanDaoXue]     = "Hand_YuanDaoXue",
    [EnumDefine.HandID.TengYuanPurple] = "Hand_WomanNew_TengYuanPurpleFinger",
    [EnumDefine.HandID.ManBlackGlove]  = "Hand_man_glove",
    [EnumDefine.HandID.WhiteCat]       = "Hand_WhiteCat",
    [EnumDefine.HandID.StarSkyCat]     = "Hand_StarSkyCat",
    [EnumDefine.HandID.OV_YAER]        = "Hand_OV_YAER",
    [EnumDefine.HandID.OV_NaBei]       = "Hand_OV_NaBei",
    [EnumDefine.HandID.OV_ANZI]        = "Hand_OV_ANZI",
    [EnumDefine.HandID.UR_XIAOCANGZOU] = "Hand_WomanNew_UR_XIAOCANGZOU",
    [EnumDefine.HandID.UR_XIAHAI]      = "Hand_Woman_URxiahai",
    [EnumDefine.HandID.OV_XiaTiYa]     = "Hand_OV_Xiatiya",
    [EnumDefine.HandID.WeiLe]          = "Hand_WeiLe",
    [EnumDefine.HandID.DIY_Hand_mgh]   = "Hand_WomanNew_mgh",
    [EnumDefine.HandID.DIY_Hand_ptz]   = "Hand_WomanNew_ptz",
    [EnumDefine.HandID.DIY_Hand_jbd]   = "Hand_WomanNew_jbd",
    [EnumDefine.HandID.DIY_Hand_jbf]   = "Hand_WomanNew_jbf",
    [EnumDefine.HandID.DIY_Hand_jbz]   = "Hand_WomanNew_jbz",
    [EnumDefine.HandID.DIY_Hand_xbj]   = "Hand_WomanNew_xbj",
    [EnumDefine.HandID.DIY_Hand_ygh]   = "Hand_WomanNew_ygh",
    [EnumDefine.HandID.DIY_Hand_qll]   = "Hand_WomanNew_qll",
    [EnumDefine.HandID.DIY_Hand_ysh]   = "Hand_WomanNew_ysh",
    [EnumDefine.HandID.WhiteMilkCat]   = "Hand_WhiteMilkCat",
    [EnumDefine.HandID.BuPo_UR]        = "Hand_BuPo_UR",
    [EnumDefine.HandID.GH_2NAI]        = "Hand_GH_2NAI",
    [EnumDefine.HandID.JiXie_MiXiao]   = "Hand_JixieMiXiao",
    [EnumDefine.HandID.UR_AiErXi]      = "Hand_Woman_URAierxi",
    [EnumDefine.HandID.LuoQiYa]        = "Hand_Woman_luoqiya",
    [EnumDefine.HandID.KDmengzi] = "Hand_Woman_KDmengzi",
    [EnumDefine.HandID.KDyinvLilixiang] = "Hand_Woman_KDyaliandlilixiang",
    [EnumDefine.HandID.KDqiluoli] = "Hand_Woman_KDqiluoli",
    [EnumDefine.HandID.UR_CUIXIAOLIN] = "Hand_WomanNew_UR_CUIXIAOLIN",
    [EnumDefine.HandID.KJkaisi] = "Hand_Man_kaisi",
}

--游戏内手动作加速系数（与 HandInfo 中 speedChange 一致），飞牌立直预览用来同步手动作速度
local speedChange = 0.75

local hand_id_to_trans = {
    [EnumDefine.HandID.WoMan] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.Man] = {
        rotate = {x = 0 ,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.07,y = 0.016,z = -0.008}
    },
    [EnumDefine.HandID.ManBlackGlove] = {
        rotate = {x = 0 ,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.07,y = 0.016,z = -0.008}
    },
    [EnumDefine.HandID.WhiteCat] = {
        rotate = {x = 0,y = 90,z = 0},
        pos = {x = -0.12,y = 0,z = 0.32}
    },
    [EnumDefine.HandID.StarSkyCat] = {
        rotate = {x = 0,y = 90,z = 0},
        pos = {x = -0.12,y = 0,z = 0.32}
    },
    [EnumDefine.HandID.WhiteMilkCat] = {
        rotate = {x = 0,y = 90,z = 0},
        pos = {x = -0.12,y = 0,z = 0.32}
    },
    [EnumDefine.HandID.Panda] = {
        rotate = {x = 0,y = 90,z = 0},
        pos = {x = -0.12,y = 0,z = 0.32}
    },
    [EnumDefine.HandID.BlackWoman] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.WoManNewFinger] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.WoManNewGlove] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.WoManNewRing] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.JiXie] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.JiXie_MiXiao] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.YuanDaoXue] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.TengYuanPurple] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.OV_YAER] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.OV_NaBei] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.OV_ANZI] = {
        rotate = {x = 0 ,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.07,y = 0.016,z = -0.008}
    },
    [EnumDefine.HandID.UR_XIAOCANGZOU]={
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.UR_XIAHAI] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.OV_XiaTiYa] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.WeiLe] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_ysh] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_ygh] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_xbj] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_jbz] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_ptz] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_mgh] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_jbd] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_jbf] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.DIY_Hand_qll] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.BuPo_UR] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.GH_2NAI] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.UR_AiErXi] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.LuoQiYa] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.KDmengzi] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.KDqiluoli] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.KDyinvLilixiang] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.06,y = 0.0107,z = 0.006}
    },
    [EnumDefine.HandID.UR_CUIXIAOLIN] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.1071,y = -0.013,z = 0.0011}
    },
    [EnumDefine.HandID.KJkaisi] = {
        rotate = {x = 0,y = 180,z = 0},
        pos = {x = -0.033,y = 0.002,z = 0.062},
        pos2 = {x = 0.068,y = 0.014,z = -0.006}
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.playBtn:SetActive(true)
    uiElemsBinder.stopBtn:SetActive(false)
    self.is_playing        = false
    self.prefabLoader      = PrefabLoader.new()
    self.bagpackModel      = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.playerModel       = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.effect_go         = nil
    self.lizhi_eff_go      = nil
    self.effect_name       = nil
    self.lizhi_effect_name = nil
    self.item_type         = nil
    self.effect_id         = nil
    self.lizhi_effect_id   = nil
    self.avatar_frame_id   = nil
    self.desk_mat_config   = nil
    self.rt_table          = nil
    self.rt_hand           = nil
    self.is_replay         = nil
    self.effect_add_go     = nil
    self.effect_add_name   = nil
    self.hu_effect_aim_go  = nil
    self.hu_effect_cor     = nil
    self.lizhi_effect_cor  = nil
    self.lizhi_temp_pos    = nil
    self.lizhi_temp_go     = nil
    self.hand_go           = nil
    self.cur_role_id       = nil
    self.hand_ele          = nil
    self.hand_id           = nil
    self.temp_card_go      = nil
    self.avatar_ins        = {}
    self.cameraAnimator    = nil
    self.sceneEleBinder    = nil
    self.timerTable        = nil
end

function M:OnShow(allData,is_replay)
    self.data = allData or {}
    --self.lizhi_effect_id = self.data.lizhiEffId
    self.avatar_frame_id = self.data.avatarFrameId
    --self.effect_id = self.data.specialEffectId
    self.timerTable = TimerTable.new()
    self.is_replay = is_replay
    self.showTitleID = self.data.titleId
    self.uiElemsBinder.inputRawImgHandCard.gameObject:SetActive(false)
    self.uiElemsBinder.inputRawImgTable.gameObject:SetActive(false)
    self.uiElemsBinder.inputRawImgEffect.gameObject:SetActive(false)
    self.uiElemsBinder.playBtn:SetActive(false)
    self.uiElemsBinder.stopBtn:SetActive(false)
    self.cur_role_id = self.data.roleId or self.playerModel:GetCurRoleID()
    --加载场景
    local LoadSceneMode = typeof("UnityEngine.SceneManagement.LoadSceneMode")
    local Additive = System.Enum.ToObject(LoadSceneMode, 1)
    LoadingSceneHelper.LoadPreview(SceneType.TablePreview,Additive)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playBtn,self.OnClickPlay)
    UITools.AddSelfClickHandle(self,uiElemsBinder.stopBtn,self.OnClickStop)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.set,self.OnClickSet)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    --Scene Load Event
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnInnerEvtLevelLoaded(sceneName)

    if sceneName ~= "TablePreview" then
        return
    end

    local sceneRoot = csharp.GameObject.Find("MjSceneRoot")
    self.sceneEleBinder =  CommonHelper.GetUIElemBinder(sceneRoot.gameObject)
    self.cameraAnimator = self.sceneEleBinder.animator

    local wear_card_face_id = self.data.cardFaceId or self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    local wear_table_id = self.data.tableId or self.bagpackModel:GetEquipID(EnumDefine.ItemType.Tablecloth)
    local wear_card_id = self.data.cardId or self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    local wear_lizhi_id = self.data.lizhiId or self.bagpackModel:GetEquipID(EnumDefine.ItemType.RiichiStick)
    local wear_table_edge = self.data.tableEdgeId or self.bagpackModel:GetEquipID(EnumDefine.ItemType.TableEdge)
    local ming_effect_id = self.data.mingpaiEffId or self.bagpackModel:GetEquipID(EnumDefine.ItemType.MingpaiEff)
    self:InitRT()

    if self.data.lizhiEffId == nil then
        local lizhi_temp_go = csharp.GameObject.Find("Mj_Table/owner/discardNode/MjTileLiZhi")
        lizhi_temp_go:SetActive(true)
    end

    if self.data.preShowType then
        if self.data.preShowType > 0 then
            local itemType = self.data.preShowType
            if itemType == EnumDefine.ItemType.CardBack then
                self:UpdateHandCard(wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            elseif itemType == EnumDefine.ItemType.MingpaiEff then
                self:UpdateHandCardMingPai(wear_card_face_id,ming_effect_id)--需要做一个有副录的牌
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                --self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            elseif itemType == EnumDefine.ItemType.Tablecloth then
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            elseif itemType == EnumDefine.ItemType.TableEdge then
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            elseif itemType == EnumDefine.ItemType.SpecialEffect then
                self.effect_id = self.data.specialEffectId
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
                GameHelper.PauseHallBGM()
                self.is_pause_bgm = true
            elseif itemType == EnumDefine.ItemType.AvatarFrame then
                self.avatar_frame_id = self.data.avatarFrameId
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            elseif itemType == EnumDefine.ItemType.RiichiStick then
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            elseif itemType == EnumDefine.ItemType.CardFace then
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            elseif itemType == EnumDefine.ItemType.LiZhiEffect then
                self.hand_id = self.data.handId
                self.lizhi_effect_id = self.data.lizhiEffId
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
                GameHelper.PauseHallBGM()
                self.is_pause_bgm = true
            elseif itemType == EnumDefine.ItemType.TableHand then
                self.lizhi_effect_id = self.data.lizhiEffId
                self.hand_id = self.data.handId
                self:UpdateHandCard(wear_card_face_id)
                self:RefreshBaoCard(wear_card_id,wear_card_face_id)
                self:UpateCardCloth(wear_card_id)
                self:UpdateTableCloth(wear_table_id)
                self:UpdateLiZhi(wear_lizhi_id)
                self:UpdateTableEdge(wear_table_edge)
            end
        else
            self:UpdateHandCard(wear_card_face_id)
            self:RefreshBaoCard(wear_card_id,wear_card_face_id)
            self:UpateCardCloth(wear_card_id)
            self:UpdateTableCloth(wear_table_id)
            self:UpdateLiZhi(wear_lizhi_id)
            self:UpdateTableEdge(wear_table_edge)
        end
    else
        self:UpdateHandCard(wear_card_face_id)
        self:RefreshBaoCard(wear_card_id,wear_card_face_id)
        self:UpateCardCloth(wear_card_id)
        self:UpdateTableCloth(wear_table_id)
        self:UpdateLiZhi(wear_lizhi_id)
        self:UpdateTableEdge(wear_table_edge)
    end

    local is_android = csharp.Application.platform == csharp.RuntimePlatform.Android
    if is_android then
        self:InitRT()
    end

    self.hu_effect_cor = coroutine.start(self.PlayEffectCor, self)
    self.lizhi_effect_cor = coroutine.start(self.PlayLizhiEffectCor, self)
    self:RefreshPlayer()
end

function M:OnClose()
    if self.stickAction then
        self.stickAction:Release()
    end
    for k,v in pairs(self.avatar_ins or {}) do
        v:Destroy()
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickSet()

end

function M:InitRT()

    local LockCameraGo = csharp.GameObject.Find("LockCamera")
    local EffectCameraGo = csharp.GameObject.Find("EffectCamera")
    local lockCamera = LockCameraGo:GetComponent(typeof(csharp.Camera))
    local effectCamera = EffectCameraGo:GetComponent(typeof(csharp.Camera))

    local screenRatio = DeviceManager.GetScreenRatio()
    if screenRatio.x <= screenRatio.y then
        --ipad等以宽度适配手机
        lockCamera.orthographicSize = math.min(0.27, 0.24 * screenRatio.y)
    end
    local mainCameraGo = csharp.GameObject.Find("MainCamera")
    local mainCamera = mainCameraGo:GetComponent(typeof(csharp.Camera))
    local uiElemsBinder = self.uiElemsBinder
    if self.rt_table then
        mainCamera.targetTexture = nil
        csharp.GameObject.DestroyImmediate(self.rt_table)
        self.rt_table = nil
    end
    if self.rt_hand then
        lockCamera.targetTexture = nil
        csharp.GameObject.DestroyImmediate(self.rt_hand)
        self.rt_hand = nil
    end

    if self.rt_effect then
        effectCamera.targetTexture = nil
        csharp.GameObject.DestroyImmediate(self.rt_effect)
        self.rt_effect = nil
    end

    local width = DeviceManager.GetScreenWidth()
    local height = DeviceManager.GetScreenHeight()

    self.rt_table = UnityEngine.RenderTexture.New(width, height, 24)
    self.rt_hand = UnityEngine.RenderTexture.New(width, height, 24)
    self.rt_effect = UnityEngine.RenderTexture.New(width, height, 24)

    if Channel.current.ostype == const.os_type.win or Channel.current.ostype == const.os_type.mac or Channel.current.ostype == const.os_type.linux then
        self.rt_table.antiAliasing = 4
    else
        self.rt_table.antiAliasing = 2
    end
    uiElemsBinder.tableRtf.sizeDelta = Vector2.New(width,height)
    uiElemsBinder.handRtf.sizeDelta = Vector2(width, height)
    uiElemsBinder.effRtf.sizeDelta = Vector2(width, height)


    --适配到相框内 1444 x 816
    local frame_width = uiElemsBinder.maskSize.transform.rect.width --1452
    local frame_height = uiElemsBinder.maskSize.transform.rect.height --816
    local radio = 1
    if screenRatio.x <= screenRatio.y then
        radio = frame_width / width
    else
        radio = frame_height / height
    end
    uiElemsBinder.tableRtf.localScale = Vector3(radio, radio, 1)
    uiElemsBinder.handRtf.localScale =  Vector3(radio, radio, 1)
    uiElemsBinder.effRtf.localScale =  Vector3(radio, radio, 1)
    uiElemsBinder.uiNode.sizeDelta = Vector2.New(width*radio,height*radio)

    lockCamera.targetTexture = self.rt_hand
    mainCamera.targetTexture = self.rt_table
    effectCamera.targetTexture = self.rt_effect

    uiElemsBinder.inputRawImgHandCard.gameObject:SetActive(true)
    uiElemsBinder.inputRawImgTable.gameObject:SetActive(true)
    uiElemsBinder.inputRawImgEffect.gameObject:SetActive(true)

    uiElemsBinder.inputRawImgHandCard.texture = self.rt_hand
    uiElemsBinder.inputRawImgTable.texture = self.rt_table
    uiElemsBinder.inputRawImgEffect.texture = self.rt_effect


    local mainTable = csharp.GameObject.Find("Mj_Table")
    if mainTable then
        local paiShan_Show_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetPaiShanShowType()
        local tableBinder = CommonHelper.GetUIElemBinder(mainTable)
        for i, v in pairs(tableBinder.playerNodes) do
            local binder = CommonHelper.GetUIElemBinder(v)
            if paiShan_Show_type == EMjPaiShanType.Show then
                tableBinder.zhuomianA:SetActive(true)
                tableBinder.zhuomianB:SetActive(true)
                tableBinder.noPaiShan:SetActive(false)
                binder.heapNode.gameObject:SetActive(true)
                binder.heapNode3.gameObject:SetActive(true)
            else
                tableBinder.zhuomianA:SetActive(false)
                tableBinder.zhuomianB:SetActive(false)
                tableBinder.noPaiShan:SetActive(true)
                binder.heapNode.gameObject:SetActive(false)
                binder.heapNode3.gameObject:SetActive(false)
            end
        end
    end
end

--界面销毁
function M:OnDestroy()


    self:RemoveHuEffectCor()
    self:RemoveLizhiEffectCor()
    SoundManager.StopAudioByType(SoundType.GameAct)
    --这里的判断
    local has_scene = false
    local LockCameraGo = csharp.GameObject.Find("LockCamera")
    if LockCameraGo then
        local lockCamera = LockCameraGo:GetComponent(typeof(csharp.Camera))
        lockCamera.targetTexture = nil
        has_scene = true
    end

    local mainCameraGo = csharp.GameObject.Find("MainCamera")
    if mainCameraGo then
        local mainCamera = mainCameraGo:GetComponent(typeof(csharp.Camera))
        mainCamera.targetTexture = nil

    end

    if self.rt_table then
        csharp.GameObject.DestroyImmediate(self.rt_table)
        self.rt_table = nil
    end

    if self.rt_hand then
        csharp.GameObject.DestroyImmediate(self.rt_hand)
        self.rt_hand = nil
    end

    if self.desk_mat_config then
        csharp.GameObject.DestroyImmediate(self.desk_mat_config)
        self.desk_mat_config = nil
    end

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end

    if self.effect_go then
        csharp.GameObject.DestroyImmediate(self.effect_go)
        self.effect_go = nil
        self.effect_name = nil
    end

    if self.effect_add_go then
        csharp.GameObject.DestroyImmediate(self.effect_add_go)
        self.effect_add_go = nil
        self.effect_add_name = nil
    end

    if self.lizhi_effect_go then
        csharp.GameObject.DestroyImmediate(self.lizhi_effect_go)
        self.lizhi_effect_go = nil
        self.lizhi_effect_name = nil
    end

    if self.temp_card_go then
        csharp.GameObject.DestroyImmediate(self.temp_card_go)
        self.temp_card_go = nil
    end

    if has_scene then
        local scene = csharp.SceneManager.GetSceneByName("TablePreview")
        if not FunctionUtil.IsNil(scene) then
            csharp.SceneManager.UnloadSceneAsync(scene)
        else
            -- logError("scene not found")
        end
    end

end

function M:RemoveHuEffectCor()
    if self.hu_effect_cor then
        coroutine.stop(self.hu_effect_cor)
        self.hu_effect_cor = nil
    end
    self:RemoveHuEffectAction()
end

function M:RemoveHuEffectAction()
    if self.hu_effect_action then
        self.hu_effect_action:Release()
        self.hu_effect_action = nil
    end
end

--飞牌立直预览：手动作速度与游戏内一致（游戏内手动画会加速），结束或中断时还原
function M:ApplyFeipaiHandAnimSpeed()
    local speed = 1 / speedChange
    local animator = self.hand_ele.animator
    local second_animator = self.hand_ele.second_animator
    if self.feipai_origin_anim_speed == nil then
        self.feipai_origin_anim_speed = animator.speed
        self.feipai_origin_second_anim_speed = second_animator and second_animator.speed
    end
    animator.speed = speed
    if second_animator then
        second_animator.speed = speed
    end
end

function M:RestoreFeipaiHandAnimSpeed()
    if self.feipai_origin_anim_speed == nil then
        return
    end
    local hand_ele = self.hand_ele
    if hand_ele and not FunctionUtil.IsNil(hand_ele.animator) then
        hand_ele.animator.speed = self.feipai_origin_anim_speed
        if self.feipai_origin_second_anim_speed and not FunctionUtil.IsNil(hand_ele.second_animator) then
            hand_ele.second_animator.speed = self.feipai_origin_second_anim_speed
        end
    end
    self.feipai_origin_anim_speed = nil
    self.feipai_origin_second_anim_speed = nil
end

function M:RemoveLizhiEffectCor()

    if self.lizhi_effect_cor then
        coroutine.stop(self.lizhi_effect_cor)
        self.lizhi_effect_cor = nil
    end
    --飞牌立直的牌可能还在tween中
    if self.lizhi_temp_go then
        self.lizhi_temp_go.transform:DOKill()
    end
    --飞牌立直被中断时还原手动作速度（未修改过速度时不处理）
    self:RestoreFeipaiHandAnimSpeed()
    --协程被中断时立直特效可能还没销毁（飞牌立直会挂在场景立直牌下），这里一并清掉
    if self.lizhi_effect_go then
        csharp.GameObject.DestroyImmediate(self.lizhi_effect_go)
        self.lizhi_effect_go = nil
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickPlay()

    if self.effect_id then
        self:RemoveHuEffectCor()
        self.hu_effect_cor = coroutine.start(self.PlayEffectCor, self)
    elseif self.lizhi_effect_id then
        self:RemoveLizhiEffectCor()
        self.lizhi_effect_cor = coroutine.start(self.PlayLizhiEffectCor, self)
    end
end

function M:OnClickStop()

end
function M:UpdateTableEdge( id )
    if self.desk_mat_config == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "DeskMatConfig")
        self.desk_mat_config = FunctionUtil.newObject(prefab)
    end
    local change_tex_comp = self.desk_mat_config:GetComponent("MatChangeTexComp")
    local tableedge_id = id or 36001
    local tableedge_item_cfg = Configuration.item_config[tableedge_id]
    local tableedge_res_name = "36001"
    local tableedge_pf = nil
    if tableedge_item_cfg ~= nil then
        if tableedge_item_cfg.res_type == 0 then
            tableedge_res_name = tableedge_item_cfg.res_name
        else
            tableedge_pf = self.prefabLoader:Load(EResType.Room, tableedge_item_cfg.res_name)
        end
    else
        logError("tableedge_item_cfg is nil %s", tableedge_id)
    end

    if tableedge_pf then
        local MjSceneRoot = csharp.GameObject.Find("MjSceneRoot")
        if MjSceneRoot then
            local elemsBinder = CommonHelper.GetUIElemBinder(MjSceneRoot.gameObject)
            local find_go = elemsBinder.mjTable
            if find_go then
                local obj = FunctionUtil.newObject(tableedge_pf,find_go.transform)
                local other_tans = find_go.transform:Find("zhuozi2")
                if other_tans then
                    other_tans.gameObject:SetActive(false)
                end
            end
        end
    else
        local desk_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, tableedge_res_name)
        if desk_texture then
            change_tex_comp:ChangeTex(10, desk_texture)
        end
    end
end

--预览桌布
function M:UpdateTableCloth(id)

    if self.desk_mat_config == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "DeskMatConfig")
        self.desk_mat_config = FunctionUtil.newObject(prefab)
    end

    local change_tex_comp = self.desk_mat_config:GetComponent("MatChangeTexComp")

    local tablecloth_id = id or 15001
    local tablecloth_item_cfg = Configuration.item_config[tablecloth_id]
    local tablecloth_res_name = "15001"

    local desk_texture = nil
    local desk_spine_prefab = nil

    if tablecloth_item_cfg ~= nil then
        tablecloth_res_name = tablecloth_item_cfg.res_name
    end

    if tablecloth_item_cfg.res_type == 1 then
        desk_spine_prefab = self.prefabLoader:Load(EResType.NormalSpine, tablecloth_res_name)
    else
        desk_texture = GameModules.ResMgr:LoadTexture(EResType.DeskTexture, tablecloth_res_name)
    end

    if desk_texture then
        change_tex_comp:ChangeTex(0, desk_texture)
        if self.desk_spine then
            csharp.GameObject.DestroyImmediate(self.desk_spine)
            self.desk_spine = nil
        end
        local DeskSpineRoot = csharp.GameObject.Find("DeskSpineRoot")
        local deskBinder = CommonHelper.GetUIElemBinder(DeskSpineRoot)
        for _, render in ipairs(deskBinder.desk_renders) do
            render.sharedMaterial = change_tex_comp.mats[0]
        end
    end

    if desk_spine_prefab then
        local DeskSpineRoot = csharp.GameObject.Find("DeskSpineRoot")
        local deskBinder = CommonHelper.GetUIElemBinder(DeskSpineRoot)
        self.desk_spine = FunctionUtil.newObject(desk_spine_prefab, DeskSpineRoot.transform)
        for _, render in ipairs(deskBinder.desk_renders) do
            if tablecloth_item_cfg and tablecloth_item_cfg.res_type == 1 then
                render.sharedMaterial = change_tex_comp.mats[9]
            else
                render.sharedMaterial = change_tex_comp.mats[8]
            end
        end
    end
end

function M:UpateCardCloth(id)

    local card_bg_id = id or 14001
    --麻将子
    local tile_texture_heap = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_heap_" .. card_bg_id)
    local tile_texture_normal = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_normal_" .. card_bg_id)
    local tile_texture_shadow = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_shadow_" .. card_bg_id)


    if self.desk_mat_config == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "DeskMatConfig")
        self.desk_mat_config = FunctionUtil.newObject(prefab)
    end
    local change_tex_comp = self.desk_mat_config:GetComponent("MatChangeTexComp")
    change_tex_comp:ChangeTex(1, tile_texture_heap)
    change_tex_comp:ChangeTex(2, tile_texture_heap)
    change_tex_comp:ChangeTex(3, tile_texture_normal)
    change_tex_comp:ChangeTex(4, tile_texture_normal)
    change_tex_comp:ChangeTex(5, tile_texture_shadow)
    change_tex_comp:ChangeTex(6, tile_texture_shadow)
    change_tex_comp:ChangeTex(7, tile_texture_normal)
end


function M:UpdateLiZhi(id)

    local list = {"Mj_Table/owner/LiZhiBangPos","Mj_Table/later/LiZhiBangPos","Mj_Table/opposet/LiZhiBangPos","Mj_Table/former/LiZhiBangPos"}
    for k,v in pairs(list) do
        local aim = csharp.GameObject.Find(v)
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, id)
        local liZhiGo = FunctionUtil.newObject(prefab,aim.transform)
        local cfg = chair_id_to_lizhibang[k]
        liZhiGo.transform.position = cfg.lizhibang_pos
        liZhiGo.transform.eulerAngles = cfg.lizhibang_rot
        self.stickAction = StickAction.new(id,liZhiGo)
        self.stickAction:PlayLizhiPreShow()
    end
end

--这个后面会处理掉！！
function M:PlayEffectCor()

    if self.effect_id == nil then
        return
    end
    local effect_id = self.effect_id or 16001
    local effect_cfg_item = Configuration.item_config[effect_id]
    local hu_effect_name = "e3d_mjtile_gun_hard"

    if effect_cfg_item ~= nil then
        hu_effect_name = CommonHelper.GetResNameByItemConfig(effect_cfg_item)
    end

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.playBtn:SetActive(false)
    uiElemsBinder.stopBtn:SetActive(false)

    if self.hu_effect_aim_go == nil then
        self.hu_effect_aim_go = csharp.GameObject.Find("Mj_Table/later/discardNode/Effect_Aim_Go")
    end
    self:RemoveHuEffectAction()
    if self.effect_go then
        csharp.GameObject.DestroyImmediate(self.effect_go)
    end
    local aim = self.hu_effect_aim_go
    local hu_effect_prefabs = GameModules.ResMgr:LoadPrefab(EResType.Effect, hu_effect_name)
    self.effect_name = hu_effect_name
    self.effect_go = FunctionUtil.newObject(hu_effect_prefabs)
    local hu_world_pos = aim.transform.position
    local hu_parent = aim.transform.parent
    self.effect_go.transform.position = hu_world_pos

    self.hu_effect_action = HuEffectAction.new(effect_id, {
        scene          = HuEffectScene.Preview,
        view           = self,
        effect_go      = self.effect_go,
        aim_go         = aim,
        world_pos      = hu_world_pos,
        uiElemsBinder  = uiElemsBinder,
        sceneEleBinder = self.sceneEleBinder,
        cameraAnimator = self.cameraAnimator,
        timerTable     = self.timerTable,
    })
    self.hu_effect_action:OnCreated()

    if effect_id == 16026 then
        local hu_effect_camera = GameModules.ResMgr:LoadPrefab(EResType.Effect, "HuEffectCamera")
        self.effect_go_camera = FunctionUtil.newObject(hu_effect_camera)
        local ele = CommonHelper.GetUIElemBinder(self.effect_go_camera)
        ele.camera.enabled = false
        self.cameraAnimator:Play("")
        self.cameraAnimator:Play("Camera_Hu_GHlinkage_FX")
        ele.aniamtor:Play("Camera_Hu_GHlinkage_FX")
        ele.processLayer.enabled = false
        self.timerTable:Append(function ()
            self.cameraAnimator:Play("CameraStatic")
        end,6,1)
    elseif effect_id == 16030 then
        self.effect_go.gameObject:SetActive(false)
        self.timerTable:Append(function ()
            self.effect_go.gameObject:SetActive(true)
            if self.sceneEleBinder.textAnimator1 and self.sceneEleBinder.textAnimator2 then
                self.sceneEleBinder.textAnimator1:Play("")
                self.sceneEleBinder.textAnimator2:Play("")
                self.sceneEleBinder.textAnimator1:Play("MjSceneRoot")
                self.sceneEleBinder.textAnimator2:Play("table_middle")
            end
            local effectGoBinder = CommonHelper.GetUIElemBinder(self.effect_go)
            local ele = CommonHelper.GetUIElemBinder(effectGoBinder.huEffectCamera)
            ele.aniamtor:Play("anim_ltt_hp_Fengmingjiutian_FH_HB_00",0,0)
            ele.camera.enabled = false
            self.cameraAnimator:Play("")
            self.cameraAnimator:Play("anim_ltt_hp_Fengmingjiutian_FH_HB_MinCame",0,0)
        end,0.75,1)
        --ele.aniamtor:Play("anim_ltt_hp_Fengmingjiutian_FH_HB_00")
        --ele.processLayer.enabled = false
        self.timerTable:Append(function ()
            self.cameraAnimator:Play("CameraStatic")
        end,6,1)
    else
        uiElemsBinder.inputRawImgEffect.material = nil
    end

    local is_trans = false
    local shadow  = nil
    local eff_audio_name = GameModules.EffectMgr:GetEffectAudioById(effect_id)
    if effect_id == 16010 then
        is_trans = true
        local dataBinder = LuaDataBinderComp.GetOrAdd(aim)
        shadow = dataBinder.shadows[1]
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        aim.transform.parent = ele.majiangzi
        aim.transform.localPosition = cache_vec3:Set(0,0,0)
        shadow.gameObject:SetActive(false)
        ele.boom.transform.position = cache_vec3:Set(0,-0.2029999,4.106481e-05)
    end

    if effect_id == 16017 then
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        if ele then
            ele.boom.transform.position = cache_vec3:Set(0,0.06,-0.3)
        end
    end

    if effect_id == 16013 then
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        if ele then
            ele.anim.transform.position = cache_vec3:Set(0,0.0106,-0.345)
        end
    end

    if effect_id == 16018 then
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        if ele then
            ele.go.transform.position = cache_vec3:Set(0,0,0)
            ele.rainbow.transform.position = aim.transform.position
        end
    end

    if effect_id == 16019 then
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        if ele then
            ele.part1.transform.position = cache_vec3:Set(0,0,0)
        end
    end

    if effect_id == 16026 then
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        if ele then
            ele.hu_GHlinkage_FX.transform.position = cache_vec3:Set(0,0,0)
            ele.majChngFX.transform.position = hu_world_pos
        end
    end

    if effect_id == 16030 then
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        if ele then
            ele.hu_RechargeTop_FX.transform.position = cache_vec3:Set(0,0,0)
            ele.majChngFX.transform.position = hu_world_pos
        end
    end
    
    if effect_id == 16028 then
        local ele = CommonHelper.GetUIElemBinder(self.effect_go)
        if ele then
            ele.part1.transform.position = cache_vec3:Set(0,0,0)
        end
    end

    local dec_time = 0
    if effect_id == 16015 then
        local mainCameraGo =  csharp.GameObject.Find("MainCamera")
        local cameraBinder = CommonHelper.GetUIElemBinder(mainCameraGo)
        if cameraBinder then
            if cameraBinder.cameraAnim then
                cameraBinder.cameraAnim:Update(0)
                cameraBinder.cameraAnim:Play("CameraShake")
            end

            if self.effect_add_go then
                csharp.GameObject.DestroyImmediate(self.effect_add_go)
            end

            self.effect_add_name = "e3d_camera_full"
            local hu_effect_prefabs = GameModules.ResMgr:LoadPrefab(EResType.Effect, self.effect_add_name)
            self.effect_add_go = FunctionUtil.newObject(hu_effect_prefabs)

            self.effect_add_go.transform.parent = cameraBinder.root.transform
            self.effect_add_go.transform.localPosition = cache_vec3:Set(0,0,0)
            self.effect_add_go.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)

            SoundManager.Play(eff_audio_name, SoundType.GameAct)
            dec_time = 5
            coroutine.wait(3.5)

            if cameraBinder.cameraAnim then
                cameraBinder.cameraAnim:Play("CameraStatic")
            end
            if self.effect_add_go then
                csharp.GameObject.DestroyImmediate(self.effect_add_go)
            end

            self.effect_add_go = nil
        end
    elseif effect_id == 16030 then
        self.timerTable:Append(function ()
            SoundManager.Play(eff_audio_name, SoundType.GameAct)
        end,0.75,1)
    elseif not self.hu_effect_action:OnPlayAudio() then
        SoundManager.Play(eff_audio_name, SoundType.GameAct)
    end
    local hu_eff_t = GameModules.EffectMgr:GetEffectTimeById(effect_id)
    coroutine.wait(hu_eff_t + 0.5 - dec_time + self.hu_effect_action:GetWaitOffset())
    self.hu_effect_action:OnFinish()
    if is_trans then
        aim.transform.position = hu_world_pos
        aim.transform.parent = hu_parent
        shadow.gameObject:SetActive(true)
    end

    self:RemoveHuEffectAction()
    csharp.GameObject.DestroyImmediate(self.effect_go)
    uiElemsBinder.playBtn:SetActive(true and (not self.is_replay))
    uiElemsBinder.stopBtn:SetActive(false)
    SoundManager.StopAudioByType(SoundType.GameAct)
    self.effect_go = nil
    if self.is_replay then
        coroutine.wait(1)
        self:RemoveHuEffectCor()
        self.hu_effect_cor = coroutine.start(self.PlayEffectCor, self)
    end
end

function M:PlayLizhiEffectCor()

    if self.lizhi_effect_id == nil then
        return
    end
    -- 获取手
    if self.hand_go == nil then
        local role_cfg_item = Configuration.role_config[self.cur_role_id]
        local hand_id = EnumDefine.HandID.WoMan
        if role_cfg_item ~= nil then
            hand_id = role_cfg_item.hand_id
        end
        if self.data.handId then
            local handItemCfg = Configuration.item_config[self.data.handId]
            if handItemCfg then
                self.hand_id = handItemCfg.hand_id
            else
                self.hand_id = hand_id
            end
            hand_id = self.hand_id
        else
            self.hand_id = hand_id
        end
        local parent_fo =  csharp.GameObject.Find("HandParent")
        local res_name = hand_id_to_res[hand_id]
        local hand_pf = GameModules.ResMgr:LoadPrefab(EResType.Room, res_name)
        self.hand_go = FunctionUtil.newObject(hand_pf,parent_fo.transform)
        if self.hand_go == nil then
            return
        end
        self.hand_go.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
        local binder = CommonHelper.GetUIElemBinder(self.hand_go)
        binder.hand:SetActive(true)
        self.hand_ele = CommonHelper.GetUIElemBinder(binder.hand)
    end

    if self.lizhi_temp_go == nil then
        self.lizhi_temp_go = csharp.GameObject.Find("Mj_Table/owner/discardNode/MjTileLiZhi")
        self.lizhi_temp_pos = self.lizhi_temp_go.transform.position
        self.lizhi_temp_rot = self.lizhi_temp_go.transform.rotation
        self.lizhi_temp_scale = self.lizhi_temp_go.transform.lossyScale
        --设置很远的位置上
        self.lizhi_temp_go.transform.position = cache_vec3:Set(100,100,100)
    end

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.playBtn:SetActive(false)
    uiElemsBinder.stopBtn:SetActive(false)
    local anim_root = self.hand_ele.animator.transform
    local rotate = hand_id_to_trans[self.hand_id].rotate
    local pos = hand_id_to_trans[self.hand_id].pos
    local effect_id = self.lizhi_effect_id
    local aim_type = GameModules.EffectMgr:GetLiZhiEffectHandAimTypeById(effect_id)
    if aim_type == 2 and hand_id_to_trans[self.hand_id].pos2 then
        pos = hand_id_to_trans[self.hand_id].pos2
    end
    if  self.hand_id == EnumDefine.HandID.Panda or self.hand_id == EnumDefine.HandID.WhiteCat or self.hand_id == EnumDefine.HandID.StarSkyCat or self.hand_id == EnumDefine.HandID.WhiteMilkCat then
        anim_root.localPosition = cache_vec3:Set(pos.x,pos.y,pos.z)
        anim_root.localEulerAngles = cache_vec3:Set(rotate.x,rotate.y,rotate.z)
    else
        self.hand_go.transform.localPosition = cache_vec3:Set(pos.x,pos.y,pos.z)
        self.hand_go.transform.localEulerAngles = cache_vec3:Set(rotate.x,rotate.y,rotate.z)
    end

    local effect_cfg_item = Configuration.item_config[effect_id]
    local res_name = nil
    if effect_cfg_item then
        res_name = CommonHelper.GetResNameByItemConfig(effect_cfg_item)
    end

    local feipai_cfg = GameModules.EffectMgr.FeipaiLizhi
    local is_feipai = aim_type == feipai_cfg.aim_type and res_name and res_name ~= ""
    local aim_name
    if aim_type == feipai_cfg.aim_type then
        aim_name = feipai_cfg.anim_name
    else
        aim_name = aim_type == 1 and "outcard_lizhi" or "outcard_lizhi2"
    end
    --飞牌立直：播放手动画前先加载并实例化特效（先隐藏），避免首次播放时同步加载卡顿，导致手动画和牌飞行跳帧不同步
    if is_feipai then
        self:ApplyFeipaiHandAnimSpeed()
        local lizhi_effect_prefabs = GameModules.ResMgr:LoadPrefab(EResType.Effect, res_name)
        self.lizhi_effect_name = res_name
        self.lizhi_effect_go = FunctionUtil.newObject(lizhi_effect_prefabs)
        self.lizhi_effect_go:SetActive(false)
        CommonHelper.SetEffectQuality(self.lizhi_effect_go)
    end
    self.hand_ele.animator:Play(aim_name,0,0)
    if self.hand_ele.second_animator then
        self.hand_ele.second_animator:Play(aim_name,0,0)
    end
    if is_feipai then
        self.hand_ele.animator:Update(0)
        if self.hand_ele.second_animator then
            self.hand_ele.second_animator:Update(0)
        end
    end
    self.lizhi_temp_go:SetActive(true)
    FunctionUtil.setParent(self.lizhi_temp_go.transform,self.hand_ele.node)
    self.lizhi_temp_go.transform.localPosition = cache_vec3:Set(0,0,0)

    if is_feipai then
        --飞牌立直：delay 秒激活麻将子（不动）；delay+effect_delay 秒激活特效（挂在麻将子下）并开始从手node位置沿桌面弧线飞到立直牌位置，播完立即删除
        self.lizhi_temp_go:SetActive(false)
        local sound_wait_t = 0.4
        local on_card_show = function()
            local temp_trans = self.lizhi_temp_go.transform
            local fly_start_pos = self.hand_ele.node.position
            temp_trans.parent = nil
            temp_trans.rotation = self.lizhi_temp_rot
            temp_trans.localScale = self.lizhi_temp_scale
            self.lizhi_temp_go:SetActive(true)
            GameModules.EffectMgr:PlayFeipaiCardFly(temp_trans, fly_start_pos, self.lizhi_temp_pos)
        end
        local on_effect_show = function()
            SoundManager.Play(GameModules.EffectMgr:GetEffectAudioById(effect_id), SoundType.GameAct)
            GameModules.EffectMgr:AttachFeipaiLizhiEffect(self.lizhi_effect_go, self.lizhi_temp_go.transform)
            self.lizhi_effect_go:SetActive(true)
        end
        local effect_t = GameModules.EffectMgr:RunFeipaiLizhiTimeline(sound_wait_t, on_card_show, on_effect_show)
        SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)

        local played_t = sound_wait_t - effect_t
        local lizhi_eff_t = GameModules.EffectMgr:GetEffectTimeById(effect_id)
        local eff_play_t = math.min(feipai_cfg.len, lizhi_eff_t)
        coroutine.wait(eff_play_t - played_t)
        csharp.GameObject.DestroyImmediate(self.lizhi_effect_go)
        self.lizhi_effect_go = nil
        coroutine.wait(lizhi_eff_t - math.max(eff_play_t, played_t))
        self:RestoreFeipaiHandAnimSpeed()
    else
        coroutine.wait(0.4)
        SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)
        if res_name and res_name ~= "" then
            local lizhi_effect_prefabs = GameModules.ResMgr:LoadPrefab(EResType.Effect, res_name)
            local eff_audio_name = GameModules.EffectMgr:GetEffectAudioById(effect_id)
            SoundManager.Play(eff_audio_name, SoundType.GameAct)
            self.lizhi_effect_name = res_name
            self.lizhi_effect_go = FunctionUtil.newObject(lizhi_effect_prefabs)
            self.lizhi_effect_go.transform.position = self.lizhi_temp_pos
            local hu_eff_t = GameModules.EffectMgr:GetEffectTimeById(effect_id) or 1


             --这个立直特效有两种表现形式，随机
             if effect_id == 17018 then
                local ele = CommonHelper.GetUIElemBinder(self.lizhi_effect_go)
                if ele then
                    local val = math.random()
                    if val <= 0.5 then
                        ele.liZhi_POP_FX:SetActive(true)
                        ele.liZhi_PIPI_FX:SetActive(false)
                    else
                        ele.liZhi_POP_FX:SetActive(false)
                        ele.liZhi_PIPI_FX:SetActive(true)
                    end
                end
            end
        
            coroutine.wait(hu_eff_t)
            csharp.GameObject.DestroyImmediate(self.lizhi_effect_go)
        else
            coroutine.wait(1)
        end
    end

    uiElemsBinder.playBtn:SetActive(true and (not self.is_replay))
    uiElemsBinder.stopBtn:SetActive(false)
    SoundManager.StopAudioByType(SoundType.GameAct)
    self.lizhi_effect_go = nil
    if self.is_replay then
        self:RemoveLizhiEffectCor()
        self.lizhi_effect_cor = coroutine.start(self.PlayLizhiEffectCor, self)
    end
end

--更新手牌信息
function M:UpdateHandCard(card_face_id)

    local MjTileResName = "MjTile"
    if card_face_id == nil or card_face_id == 0 then
        card_face_id = card_face_id
    end
    local item_cfg = Configuration.item_config[card_face_id]
    if item_cfg then
        MjTileResName = item_cfg.res_name
    end

    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, MjTileResName)
    local cardGo = FunctionUtil.newObject(prefab)
    cardGo:SetActive(false)
    self.temp_card_go = cardGo
    local dataBinderTemp = LuaDataBinderComp.GetOrAdd(cardGo)
    local smallMeshRendererTemp = dataBinderTemp.smallTextureCmp.gameObject:GetComponent("MeshRenderer")

    local my_list_tran = csharp.GameObject.Find("LockCamera/lookPrivateNode")
    local my_card_list = {33,41,1,9,17,25,49,65,81,97,113,129,145}
    --我的手牌
    if my_list_tran then
        local childCount = my_list_tran.transform.childCount
        for i = 0, childCount - 1 do
            local child = my_list_tran.transform:GetChild(i)
            local dataBinder = LuaDataBinderComp.GetOrAdd(child.gameObject)
            local flag = my_card_list[i + 1]
            dataBinder.texMeshRender.sharedMaterial = dataBinderTemp.texMeshRender.sharedMaterial
            dataBinder.textureCmp.texInfoName = dataBinderTemp.textureCmp.texInfoName
            dataBinder.smallTextureCmp.gameObject:SetActive(false)
            if flag == 0 or flag == GameHelper.GetBaiFlag() then
                --白板不需要贴图
                dataBinder.textureCmp.gameObject:SetActive(false)
            else
                dataBinder.textureCmp.gameObject:SetActive(true)
                dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
            end
        end
    end
    --我出的牌
    local owner_list_tran = csharp.GameObject.Find("Mj_Table/owner/discardNode")
    local my_out_list = {261,3,4,2}
    self:CreateOtherOutCard(owner_list_tran,my_out_list,dataBinderTemp,smallMeshRendererTemp)

    --我的副录
    local owner_fulu_list_tran = csharp.GameObject.Find("Mj_Table/owner/publicNode")
    owner_fulu_list_tran.gameObject:SetActive(false)

    --我右边出的牌
    local later_list_tran = csharp.GameObject.Find("Mj_Table/later/discardNode")
    local later_out_list =  {277,65,37,17}
    self:CreateOtherOutCard(later_list_tran,later_out_list,dataBinderTemp,smallMeshRendererTemp)

    --我左边出的牌
    local former_list_tran = csharp.GameObject.Find("Mj_Table/former/discardNode")
    local former_out_list =  {293,9,3,23}
    self:CreateOtherOutCard(former_list_tran,former_out_list,dataBinderTemp,smallMeshRendererTemp)

    --我对面出的牌
    local opposet_list_tran = csharp.GameObject.Find("Mj_Table/opposet/discardNode")
    local opposet_out_list = {21,7,23,37}
    self:CreateOtherOutCard(opposet_list_tran,opposet_out_list,dataBinderTemp,smallMeshRendererTemp)

    --宝牌
    local baocard_tran = csharp.GameObject.Find("Mj_Table/opposet/heapNode/BaoCard_Go")
    local bao_flag = 1
    if baocard_tran then
        local dataBinder = LuaDataBinderComp.GetOrAdd(baocard_tran.gameObject)
        if flag_to_small_tex[self.flag] then
            if bao_flag == 0 or bao_flag == GameHelper.GetBaiFlag() then
                --白板不需要贴图
                dataBinder.smallTextureCmp.gameObject:SetActive(false)
            else
                local smallMeshRenderer = dataBinder.smallTextureCmp.gameObject:GetComponent("MeshRenderer")
                smallMeshRenderer.sharedMaterial = smallMeshRendererTemp.sharedMaterial
                dataBinder.smallTextureCmp.texInfoName = dataBinderTemp.smallTextureCmp.texInfoName
                dataBinder.smallTextureCmp.gameObject:SetActive(true)
                dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(bao_flag))
            end
        else
            dataBinder.texMeshRender.sharedMaterial = dataBinderTemp.texMeshRender.sharedMaterial
            dataBinder.textureCmp.texInfoName = dataBinderTemp.textureCmp.texInfoName
            dataBinder.textureCmp.gameObject:SetActive(true)
            dataBinder.smallTextureCmp.gameObject:SetActive(false)
            dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(bao_flag))
        end
    end
end


--更新手牌信息 鸣牌时用
function M:UpdateHandCardMingPai(card_face_id,ming_effect_id)

    local MjTileResName = "MjTile"
    if card_face_id == nil or card_face_id == 0 then
        card_face_id = card_face_id
    end
    local item_cfg = Configuration.item_config[card_face_id]
    if item_cfg then
        MjTileResName = item_cfg.res_name
    end

    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, MjTileResName)
    local cardGo = FunctionUtil.newObject(prefab)
    cardGo:SetActive(false)
    self.temp_card_go = cardGo
    local dataBinderTemp = LuaDataBinderComp.GetOrAdd(cardGo)
    local smallMeshRendererTemp = dataBinderTemp.smallTextureCmp.gameObject:GetComponent("MeshRenderer")

    local my_list_tran = csharp.GameObject.Find("LockCamera/lookPrivateNode")
    local my_card_list = {33,41,1,9,17,25,49,65,81,97,113,129,145}
    --我的手牌
    if my_list_tran then
        local childCount = my_list_tran.transform.childCount
        for i = 0, childCount - 1 do
            local child = my_list_tran.transform:GetChild(i)
            if i >= childCount - 2 then
                child.gameObject:SetActive(false)
            else
                local dataBinder = LuaDataBinderComp.GetOrAdd(child.gameObject)
                local flag = my_card_list[i + 1]
                dataBinder.texMeshRender.sharedMaterial = dataBinderTemp.texMeshRender.sharedMaterial
                dataBinder.textureCmp.texInfoName = dataBinderTemp.textureCmp.texInfoName
                dataBinder.smallTextureCmp.gameObject:SetActive(false)
                if flag == 0 or flag == GameHelper.GetBaiFlag() then
                    --白板不需要贴图
                    dataBinder.textureCmp.gameObject:SetActive(false)
                else
                    dataBinder.textureCmp.gameObject:SetActive(true)
                    dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
                end
            end
        end
    end
    --我出的牌
    local owner_list_tran = csharp.GameObject.Find("Mj_Table/owner/discardNode")
    local my_out_list = {261,3,4,2}
    self:CreateOtherOutCard(owner_list_tran,my_out_list,dataBinderTemp,smallMeshRendererTemp)

    --我的副录
    local owner_fulu_list_tran = csharp.GameObject.Find("Mj_Table/owner/publicNode")
    owner_fulu_list_tran.gameObject:SetActive(true)
    local my_fulu_out_list = {8,8,8}
    self:CreateOtherOutCard(owner_fulu_list_tran,my_fulu_out_list,dataBinderTemp,smallMeshRendererTemp)

    --副录的鸣牌特效
    local effect_ming_name,effect_pong_name = self.bagpackModel:GetCurMingpaiEffInfo(ming_effect_id)
    if effect_ming_name and effect_ming_name ~= "" then
        local effect_ming_prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, effect_ming_name)
        self.mingpai_eff_go1 = FunctionUtil.newObject(effect_ming_prefab)
        self.mingpai_eff_go1.transform.parent = self.sceneEleBinder.arrowTips
        self.mingpai_eff_go1.transform.localPosition = cache_vec3:Set(0.002,-0.022,0.015)
        self.mingpai_eff_go1.transform.localRotation = Quaternion.Euler(0, 90, 180)
    else
        local curMingEffGo = csharp.GameObject.Find("MjSceneRoot/ArrowTips/curMingEff")
        if curMingEffGo then
            curMingEffGo.gameObject:SetActive(true)
        end
    end

    if effect_pong_name and effect_pong_name ~= "" then
        local effect_pong_prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, effect_pong_name)
        self.mingpai_eff_go2 = FunctionUtil.newObject(effect_pong_prefab)
        self.mingpai_eff_go2.transform.parent = self.sceneEleBinder.mingPaiEffPos
        self.mingpai_eff_go2.transform.localPosition = cache_vec3:Set(-0.044,0,0)
        self.mingpai_eff_go2.transform.localRotation = Quaternion.Euler(0, 0, 0)
        self.timerTable:Append(function ()
            self.mingpai_eff_go2.transform.gameObject:SetActive(false)
            self.mingpai_eff_go2.transform.gameObject:SetActive(true)
        end,2,-1)
    end

    --我右边出的牌
    local later_list_tran = csharp.GameObject.Find("Mj_Table/later/discardNode")
    local later_out_list =  {277,65,37,8}
    self.other_out_cards = self:CreateOtherOutCard(later_list_tran,later_out_list,dataBinderTemp,smallMeshRendererTemp)

    --我左边出的牌
    local former_list_tran = csharp.GameObject.Find("Mj_Table/former/discardNode")
    local former_out_list =  {293,9,3,23}
    self:CreateOtherOutCard(former_list_tran,former_out_list,dataBinderTemp,smallMeshRendererTemp)

    --我对面出的牌
    local opposet_list_tran = csharp.GameObject.Find("Mj_Table/opposet/discardNode")
    local opposet_out_list = {21,7,23,37}
    self:CreateOtherOutCard(opposet_list_tran,opposet_out_list,dataBinderTemp,smallMeshRendererTemp)

    --宝牌
    local baocard_tran = csharp.GameObject.Find("Mj_Table/opposet/heapNode/BaoCard_Go")
    local bao_flag = 1
    if baocard_tran then
        local dataBinder = LuaDataBinderComp.GetOrAdd(baocard_tran.gameObject)
        if flag_to_small_tex[self.flag] then
            if bao_flag == 0 or bao_flag == GameHelper.GetBaiFlag() then
                --白板不需要贴图
                dataBinder.smallTextureCmp.gameObject:SetActive(false)
            else
                local smallMeshRenderer = dataBinder.smallTextureCmp.gameObject:GetComponent("MeshRenderer")
                smallMeshRenderer.sharedMaterial = smallMeshRendererTemp.sharedMaterial
                dataBinder.smallTextureCmp.texInfoName = dataBinderTemp.smallTextureCmp.texInfoName
                dataBinder.smallTextureCmp.gameObject:SetActive(true)
                dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(bao_flag))
            end
        else
            dataBinder.texMeshRender.sharedMaterial = dataBinderTemp.texMeshRender.sharedMaterial
            dataBinder.textureCmp.texInfoName = dataBinderTemp.textureCmp.texInfoName
            dataBinder.textureCmp.gameObject:SetActive(true)
            dataBinder.smallTextureCmp.gameObject:SetActive(false)
            dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(bao_flag))
        end
    end
end

function M:CreateOtherOutCard(tran,card_list,dataBinderTemp,smallMeshRendererTemp)
    if tran and card_list then
        local childCount = tran.transform.childCount
        for i = 0, childCount - 1 do
            local child = tran.transform:GetChild(i)
            local dataBinder = LuaDataBinderComp.GetOrAdd(child.gameObject)
            local flag = card_list[i + 1]
            if flag_to_small_tex[self.flag] then
                dataBinder.textureCmp.gameObject:SetActive(false)
                if flag == 0 or flag == GameHelper.GetBaiFlag() then
                    --白板不需要贴图
                    dataBinder.smallTextureCmp.gameObject:SetActive(false)
                else
                    local smallMeshRenderer = dataBinder.smallTextureCmp.gameObject:GetComponent("MeshRenderer")
                    smallMeshRenderer.sharedMaterial = smallMeshRendererTemp.sharedMaterial
                    dataBinder.smallTextureCmp.texInfoName = dataBinderTemp.smallTextureCmp.texInfoName
                    dataBinder.smallTextureCmp.gameObject:SetActive(true)
                    dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
                end
            else
                dataBinder.texMeshRender.sharedMaterial = dataBinderTemp.texMeshRender.sharedMaterial
                dataBinder.textureCmp.texInfoName = dataBinderTemp.textureCmp.texInfoName
                dataBinder.textureCmp.gameObject:SetActive(true)
                dataBinder.smallTextureCmp.gameObject:SetActive(false)
                dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
            end
        end
    end
end

function M:RefreshPlayer()

    local  frame_id = self.avatar_frame_id or 0
    local uiElemsBinder = self.uiElemsBinder
    for k,v in pairs(uiElemsBinder.roles) do
        local ele = CommonHelper.GetUIElemBinder(v)
        local go = CommonHelper.SetAvatarFrame(frame_id,ele.frame.transform)
        local ins
        if frame_id == 30428 then
            ins = VamAvatar.new(go,frame_id)
        else
            ins = AvatarBase.new(go,frame_id)
        end
        ins:ReSizeGameTable()
        ins:RefreshDisplay(0.5)
        table.insert(self.avatar_ins,ins)
        ele.name.text = i18NStr.REPLAY_VIEW_HIDE_NAME.." "..(k - 1)
        CommonHelper.LoadTitle(ele.titleImg, self.showTitleID or 0, self.uiResLoaderCmptCache)
    end
end

function M:RefreshBaoCard(id,card_face_id)
    local uiElemsBinder = self.uiElemsBinder
    for k,v in pairs(uiElemsBinder.baocards) do
        local ele = CommonHelper.GetUIElemBinder(v)
        if k == 1 then
            ele.cardFlag.sprite = UIHelper.LoadUiCardFlag(card_face_id,1,self.uiResLoaderCmptCache)
            ele.cardBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, "back_white_"..id)
        else
            local card_bg_res = "back_"..id
            ele.cardBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
        end
    end
end

function M:UpdateLanguage()
    local count_name =  i18NStr["MATCHING_VIEW_PLYAER_" .. 4]
    self.uiElemsBinder.gameNameTxt.text = string.format("%s · %s%s", count_name, i18NStr.MATCHING_VIEW_STATE_TYPE_1, i18NStr.MATCHING_VIEW_ROUND_1)
    self.uiElemsBinder.liBtn.text = i18NStr.OPER_SET_1
    self.uiElemsBinder.huBtn.text = i18NStr.OPER_SET_2
    self.uiElemsBinder.mingBtn.text = i18NStr.OPER_SET_3
    self.uiElemsBinder.qieBtn.text = i18NStr.OPER_SET_4
end


return M
