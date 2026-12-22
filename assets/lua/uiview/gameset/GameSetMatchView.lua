local UIToggleComp = require "UIView.Common.UIToggleComp"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
    --self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.is_on_show = nil
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.grayMat = uiElemsBinder.grayMat.material
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    local paiShan_Show_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetPaiShanShowType()
    self.paiShan_comp = MultiToggleComp.new(uiElemsBinder.paishan_toggle, paiShan_Show_type, nil, self.OnClickPaiShanComp, self)

    local out_card_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOutCardType()
    self.outcard_comp = MultiToggleComp.new(uiElemsBinder.out_card_toggle, out_card_type, nil, self.OnClickOutCardComp, self)

    local dbclick_pass_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetDoubleClickPassCardType()
    --过牌设置2
    self.dbclick_toggle = UIToggleComp.new(uiElemsBinder.pass_card_toggle[1], dbclick_pass_type == 1, nil, function(is_select,idx)
        self:OnClickDoublePassToggle(is_select,idx)
    end,self)

    local rclick_pass_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetRightClickPassCardType()

    self.rclick_toggle = UIToggleComp.new(uiElemsBinder.pass_card_toggle[2], rclick_pass_type == 1, nil,function(is_select,idx)
        self:OnClickRightPassToggle(is_select,idx)
    end,self)

    local YourTurnVarible = csharp.PlayerPrefs.GetInt(PrefsKey.YOUR_TURN_VARIBLE,0)
    local ChiPengGangVarible = csharp.PlayerPrefs.GetInt(PrefsKey.CHIPENGGANG_VARIBLE,1)

    self.your_varible_toggle = UIToggleComp.new(uiElemsBinder.varible_toggle[1], YourTurnVarible == 1, nil, function(is_select,idx)
        self:OnClickYourTurnToggle(is_select,idx)
    end,self)

    self.chipeng_varible_toggle = UIToggleComp.new(uiElemsBinder.varible_toggle[2], ChiPengGangVarible == 1, nil,function(is_select,idx)
        self:OnClickChiPengToggle(is_select,idx)
    end,self)

    --自动胡牌设置
    local auto_hu_set = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetAutoHuNextGameType()
    local auto_hu_set_parent = auto_hu_set
    if auto_hu_set == EMjAutoHuNextGameType.OpenNextGameExceptOneModel then --这个选中。下面必选中
        auto_hu_set_parent = EMjAutoHuNextGameType.OpenNextGameAll
    end
    
    self.auto_hu_toggle = MultiToggleComp.new(uiElemsBinder.auto_hu_toggle, auto_hu_set_parent, nil, self.OnClickAuotHuSet, self)
    self.except_one_model_toggle = UIToggleComp.new(uiElemsBinder.auto_hu_except[1], auto_hu_set == EMjAutoHuNextGameType.OpenNextGameExceptOneModel, nil,function(is_select,idx)
        self:OnClickAuotHuExcptOneModel(is_select)
    end,self)

    --摸切设置
    self.mo_qie_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.moQieNode)
    local is_moqie_tips = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetMoQieTips()
    local select_mo_qie_idx = 1
    if is_moqie_tips == 1 then
        select_mo_qie_idx = 2
    end
    local select_color_idx = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetSelectMoQieColorIdx()
    self.mo_qie_comp = MultiToggleComp.new(self.mo_qie_binder.toggle_list, select_mo_qie_idx, nil, self.OnSelectMoQie, self)
    self.color_comp = MultiToggleComp.new(self.mo_qie_binder.color_list, select_color_idx, nil, self.OnSelectMoQieColor, self)
    self:RefreshMoQieDisplay(is_moqie_tips == 1)
    self:RefreshSmDisplay(is_moqie_tips == 1)

    --角标设置
    local select_wg_idx = 1
    if LocalizationUtil.GetWGTag() == 1 then
        select_wg_idx = 2
    end
    self.uiElemsBinder.haveFlag:SetActive(select_wg_idx == 2)
    self.uiElemsBinder.notHaveFlag:SetActive(select_wg_idx ~= 2)
    self.wg_comp = MultiToggleComp.new(uiElemsBinder.wg_toggle, select_wg_idx, nil, self.OnSelectWG, self)

    self.change_comp = MultiToggleComp.new(uiElemsBinder.chang_toggle, LocalizationUtil.GetChangTag(), nil, self.OnSelectChange, self)

    self.tipai_audio_comp = MultiToggleComp.new(uiElemsBinder.audio_toggle, GameParam.TiPaiAudioTag, nil, self.OnSelectTiPaiAudioChange, self)
    self.cardSelectBinder = {};
    for i, v in pairs(uiElemsBinder.card_select) do
        local binder = CommonHelper.GetUIElemBinder(v);
        self.cardSelectBinder[i] = binder;
        UITools.AddSelfClickHandle(self, binder.select, self.OnSelectPlayAudioChange,i);
        UITools.AddSelfOnPointerEnterHandle(self, binder.select, self.OnSelectPlayAudioEnter, i);
        UITools.AddSelfOnPointerExitHandle(self, binder.select, self.OnSelectPlayAudioExit,i);
    end
    local shiled_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetShienceType()
    self.shield_comp = MultiToggleComp.new(uiElemsBinder.shield_toggle, shiled_type, nil, self.OnSelectShield, self)


    local bao_set     = self.settingModel:GetBaoPaiSetting()
    local ting_set    = self.settingModel:GetTingPaiSetting()
    local tong_set    = self.settingModel:GetTongPaiSetting()
    local wuyi_set    = self.settingModel:GetWuYiSetting()
    local yizhong_set = self.settingModel:GetTingPaiYiSetting()
    local fan_set     = self.settingModel:GetTingPaiFanSetting()
    local xting_set   = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetXiangTingTipSet()

    self.baopai_comp = MultiToggleComp.new(uiElemsBinder.baopai_toggle, bao_set.type, nil, self.OnSelectBaoPai, self)
    self.ting_pai_comp = MultiToggleComp.new(uiElemsBinder.tingpai_toggle, ting_set.type, nil, self.OnSelectTingPai, self)


    self.tongpai_comp = MultiToggleComp.new(uiElemsBinder.tongpai_toggle, tong_set.type, nil, self.OnSelectTongPai, self)
    self.wuyi_comp = MultiToggleComp.new(uiElemsBinder.wuyi_toggle, wuyi_set.type, nil, self.OnSelectWuYi, self)

    self.fan_comp = MultiToggleComp.new(uiElemsBinder.fan_toggles, fan_set.type, nil, self.OnSelectFanTing, self)
    self.yizhong_comp = MultiToggleComp.new(uiElemsBinder.yizhong_toggles, yizhong_set.type, nil, self.OnSelectYiZhongTing, self)
    self.xiang_ting_comp =  MultiToggleComp.new(uiElemsBinder.xiangting_toggles, xting_set, nil, self.OnSelectXiangTing, self)

    self.uiElemsBinder.soundConent5:SetActive(false)
    self.uiElemsBinder.soundTitle5:SetActive(false)

    self:SetSubTingDisable(ting_set.type == 2)
end

function M:SetSubTingDisable(flag)
    local uiElemsBinder = self.uiElemsBinder
    self.fan_comp:DisableEditor(flag)
    self.yizhong_comp:DisableEditor(flag)
    self:SetGoGrayDisplay(uiElemsBinder.fan_toggles[1],flag)
    self:SetGoGrayDisplay(uiElemsBinder.fan_toggles[2],flag)
    self:SetGoGrayDisplay(uiElemsBinder.yizhong_toggles[1],flag)
    self:SetGoGrayDisplay(uiElemsBinder.yizhong_toggles[2],flag)
    self:SetGoGrayDisplay(uiElemsBinder.subTingTxt1.gameObject,flag)
    self:SetGoGrayDisplay(uiElemsBinder.subTingTxt2.gameObject,flag)    

    if flag then
        self.yizhong_comp:SetSelect(2)
        self.fan_comp:SetSelect(2)
    else
        local yizhong_set = self.settingModel:GetTingPaiYiSetting()
        local fan_set     = self.settingModel:GetTingPaiFanSetting()
        self.yizhong_comp:SetSelect(yizhong_set.type)
        self.fan_comp:SetSelect(fan_set.type)
    end
end

function M:OnShow()
    self.is_on_show = true
    if self:IsHidePaiShanSetting() then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.paishanTitle:SetActive(false)
        uiElemsBinder.paishanConent1:SetActive(false)
    end
end

function M:IsHidePaiShanSetting()
    return GameHelper.IsInTaiWanGameTable() or GameHelper.IsInAK2PGameTable() or GameHelper.IsInSeventeenGameTable() or  GameHelper.CheckInGameTable(EnumDefine.GamePlayType.YouYou) 
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.baoTipBtn, self.OnClickTip,1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tingTipBtn, self.OnClickTip,2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tongTipBtn, self.OnClickTip,3)
    UITools.AddSelfClickHandle(self, uiElemsBinder.wuYiTipBtn, self.OnClickTip,4)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tiPaiTipBtn, self.OnClickTip,5)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fanTingTipBtn, self.OnClickTip,6)
    UITools.AddSelfClickHandle(self, uiElemsBinder.yiZhongTingTipBtn, self.OnClickTip,7)
    UITools.AddSelfClickHandle(self, uiElemsBinder.xiangTingTipBtn, self.OnClickTip,8)
    
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_on_show = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickDoublePassToggle(is_select,idx)
    local set_type = is_select and 1 or 0
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateDoubleClickPassCardType(set_type)
    if is_select then
        local eventStr = UIHelper.CreateEventKey("double_draw_discard");
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:OnClickRightPassToggle(is_select,idx)
    local set_type = is_select and 1 or 0
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateRightClickPassCardType(set_type)
    if is_select then
        local eventStr = UIHelper.CreateEventKey("right_draw_discard");
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:OnClickYourTurnToggle(is_select,idx)
    local set_type = is_select and 1 or 0
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateYourTurnVarible(set_type)
end

function M:OnClickChiPengToggle(is_select,idx)
    local set_type = is_select and 1 or 0
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateChiPengGangVarible(set_type)
end

function M:OnClickPaiShanComp(idx)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdatePaiShanShowType(idx)
    CommonHelper.GameFlowLog("common_setting_wall_click",idx)
end

function M:OnClickOutCardComp(idx, pre_select_idx)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateOutCardType(idx)
    if idx == 1 then
        local eventStr = UIHelper.CreateEventKey("double_tap_click");
        CommonHelper.GameFlowLog(eventStr);
    else
        local eventStr = UIHelper.CreateEventKey("single_tap_click");
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:OnSelectMoQie(idx, pre_select_idx)
    local is_moqie_tips = 0
    if idx == 2 then
        is_moqie_tips = 1
    end
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateMoQieTips(is_moqie_tips)
    self:RefreshMoQieDisplay(is_moqie_tips == 1)
    self:RefreshSmDisplay(is_moqie_tips == 1)
end

function M:RefreshMoQieDisplay(flag)
    self.mo_qie_binder.colorTabs:SetActive(flag)
end

function M:RefreshSmDisplay(flag)
    local color_args = {
        [EMjColorType.Gray] = "set_hand_pic_1",
        [EMjColorType.Azure] = "set_hand_pic_2",
        [EMjColorType.Purple] = "set_hand_pic_3",
    }
    local spr_name = "set_hand_pic_0"
    if flag then
        spr_name = color_args[GameParam.MoQieColorType]
    end
    self.uiElemsBinder.paijuImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SetAndHelp",spr_name)
end

function M:OnSelectMoQieColor(idx,pre_idx)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateMoQieColorIdx(idx)
    self:RefreshSmDisplay(true)
end

function M:OnSelectChange(idx)
    LocalizationUtil.SetChangType(idx)
end

function M:OnSelectTiPaiAudioChange(idx)
    LocalizationUtil.SetTiPaiTag(idx);
    CommonHelper.PlayTiPaiAudio();
end

function M:GetOperOutCardType()
    if not csharp.Application.isMobilePlatform then
        return csharp.PlayerPrefs.GetInt(PrefsKey.OPER_OUT_CARD_TYPE, EMjOperOutCardType.SingleClick)
    else
        return csharp.PlayerPrefs.GetInt(PrefsKey.OPER_OUT_CARD_TYPE, EMjOperOutCardType.DoubleClick)
    end
end

function M:OnSelectPlayAudioEnter(go,idx)
    if self:GetOperOutCardType() == EMjOperOutCardType.SingleClick then
        local binder = self.cardSelectBinder[idx]
        local pos = binder.cardBg.transform.localPosition;
        binder.cardBg.transform.localPosition = Vector3(pos.x,117,pos.z);
        local rect = binder.select:GetComponent("RectTransform");
        rect.sizeDelta = Vector3(100, 250, 0)
        CommonHelper.PlayTiPaiAudio();
    end
end

function M:OnSelectPlayAudioExit(go,idx)
    if self:GetOperOutCardType() == EMjOperOutCardType.SingleClick then
        local binder = self.cardSelectBinder[idx]
        local pos = binder.cardBg.transform.localPosition;
        binder.cardBg.transform.localPosition = Vector3(pos.x,75,pos.z);
        local rect = binder.select:GetComponent("RectTransform");
        rect.sizeDelta = Vector3(100, 150, 0)
    end
end

function M:OnSelectPlayAudioChange(go,idx)
    if self:GetOperOutCardType() ~= EMjOperOutCardType.DoubleClick then
        return;
    end
    for i, v in pairs(self.cardSelectBinder) do
        local pos = v.cardBg.transform.localPosition;
        if i == idx then
            if pos.y == 117 then
                v.cardBg.transform.localPosition = Vector3(pos.x,75,pos.z);
            else
                v.cardBg.transform.localPosition = Vector3(pos.x,117,pos.z);
            end
        else
            v.cardBg.transform.localPosition = Vector3(pos.x,75,pos.z);
        end
    end
    CommonHelper.PlayTiPaiAudio();
end

function M:OnSelectShield(idx)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):SetShienceType(idx)
end

function M:OnSelectWG(idx, pre_select_idx)
    if idx == 2 then
        LocalizationUtil.SetWGTag(1)
        local eventStr = UIHelper.CreateEventKey("tiles_general");
        CommonHelper.GameFlowLog(eventStr);
    else
        LocalizationUtil.SetWGTag(0)
        local eventStr = UIHelper.CreateEventKey("tiles_marks");
        CommonHelper.GameFlowLog(eventStr);
    end
    self.uiElemsBinder.haveFlag:SetActive(idx == 2)
    self.uiElemsBinder.notHaveFlag:SetActive(idx ~= 2)
end

function M:OnClickAuotHuSet(idx)
    if idx == EMjAutoHuNextGameType.DefaultClose then
        self.except_one_model_toggle:SetSelect(false)
    end
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    normalGameModel:UpdateAutoHuNextGameSet(idx)
    if not CommonHelper.IsInGameScene() then
        --这里有个优先问题，采用牌桌设置还是设置里的设置，如果在局外，新开一场，牌桌内设置为空，理应采用设置里的设置
        local set_config = normalGameModel:GetTableCatchHuSet()
        if set_config.id == nil then
            --设置一个默认值
            normalGameModel:SetTableCatchHuSet(1,1,1,1,false)
        end
    end
end

function M:OnClickAuotHuExcptOneModel(is_select)
    if is_select then
        self.auto_hu_toggle:SetSelect(EMjAutoHuNextGameType.OpenNextGameAll)
        self:OnClickAuotHuSet(EMjAutoHuNextGameType.OpenNextGameExceptOneModel)
    else
        self:OnClickAuotHuSet(EMjAutoHuNextGameType.OpenNextGameAll)
    end
end

function M:OnSelectBaoPai(idx)
    self.settingModel:SetBaoPaiSetting(idx)
    local log2key = {
        [1] = "setting_game_doratips_moving",
        [2] = "setting_game_doratips_still",
        [3] = "setting_game_doratips_off"
    }
    CommonHelper.GameFlowLog(log2key[idx])
end

function M:OnSelectTingPai(idx)
    self.settingModel:SetTingPaiSetting(idx)
    local log2key = {
        [1] = "setting_game_readytips_on",
        [2] = "setting_game_readytips_off",
    }
    CommonHelper.GameFlowLog(log2key[idx])
    self:SetSubTingDisable(idx == 2)
end

function M:OnSelectTongPai(idx)
    self.settingModel:SetTongPaiSetting(idx)
    local log2key = {
        [1] = "setting_game_sametips_on",
        [2] = "setting_game_sametips_off",
    }
    CommonHelper.GameFlowLog(log2key[idx])
end

function M:OnSelectWuYi(idx)
    self.settingModel:SetWuYiSetting(idx)
    local log2key = {
        [1] = "setting_noyaku_on",
        [2] = "setting_noyaku_off",
    }
    CommonHelper.GameFlowLog(log2key[idx])
end

function M:OnSelectFanTing(idx)
    local log2key = {
        [1] = "setting_game_readytips_han_on",
        [2] = "setting_game_readytips_han_off",
    }
    CommonHelper.GameFlowLog(log2key[idx])
    self.settingModel:SetTingPaiFanSetting(idx)
end

function M:OnSelectYiZhongTing(idx)
    local log2key = {
        [1] = "setting_game_readytips_yaku_on",
        [2] = "setting_game_readytips_yaku_off",
    }
    CommonHelper.GameFlowLog(log2key[idx])
    self.settingModel:SetTingPaiYiSetting(idx)
end

function M:OnSelectXiangTing(idx)

    if idx == 1 then
        CommonHelper.GameFlowLog("setting_game_shanten_on")
    else
        CommonHelper.GameFlowLog("setting_game_shanten_off")
    end
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):SetXiangTingTip(idx)
end

function M:OnClickTip(go,idx)
    local idx2msg = {
        [1] = i18NStr.SETTINGS_MATCH_DORA_DESCRIPTION,
        [2] = i18NStr.SETTINGS_MATCH_READYHEAD_DESCRIPTION,
        [3] = i18NStr.SETTINGS_MATCH_SAME_DESCRIPTION,
        [4] = i18NStr.retention_switch_settings_hint,
        [5] = i18NStr.SETTINGS_MATCH_TIPAI_TIPS,
        [6] = i18NStr.SETTINGS_MATCH_READYHEAD_FAN_DESCRIPTION,
        [7] = i18NStr.SETTINGS_MATCH_READYHEAD_YAKU_DESCRIPTION,
        [8] = i18NStr.SETTINGS_MATCH_SHANTEN_DESCRIPTION
    }
    local msg = idx2msg[idx] or ""
    UIHelper.ShowView(UIViewDef.LeftDirectTips, msg, go.transform.position)
end

function M:SetGoGrayDisplay(go,flag)
    --有描边的不要调用
    local set_mat = flag and self.grayMat or nil
    local all_gaphics = go.transform:GetComponentsInChildren(typeof(UnityEngine.UI.Graphic), true)
    for i = 1, all_gaphics.Length do
        local graphic = all_gaphics[i - 1]
        graphic.material = set_mat
    end
end



function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.lan_Text[1].text = i18NStr.SETTINGS_MATCH_TILES
    uiElemsBinder.lan_Text[2].text = i18NStr.SETTINGS_MATCH_SHORTCUTS
    uiElemsBinder.lan_Text[3].text = i18NStr.SETTINGS_MATCH_DISCARDDISPLAY
    uiElemsBinder.lan_Text[4].text = i18NStr.SETTINGS_MATCH_DONTSHOW_TIPS
    uiElemsBinder.lan_Text[5].text = i18NStr.SETTINGS_MATCH_SHOW_TIPS
    uiElemsBinder.lan_Text[6].text = i18NStr.SETTINGS_MATCH_MARKS
    uiElemsBinder.lan_Text[7].text = i18NStr.SETTINGS_VIRATION
    uiElemsBinder.lan_Text[8].text = i18NStr.chang_feng_tips
    uiElemsBinder.lan_Text[9].text = i18NStr.SETTINGS_MATCH_WALL_TITLE
    uiElemsBinder.lan_Text[10].text = i18NStr.SET_AUTO_WIN_NAME
    uiElemsBinder.lan_Text[11].text = i18NStr.SET_MUTE
    --宝牌设置
    uiElemsBinder.lan_Text[12].text = i18NStr.SETTINGS_MATCH_DORA_TITLE
    uiElemsBinder.lan_Text[13].text = i18NStr.SETTINGS_MATCH_READYHEAD_TITLE
    uiElemsBinder.lan_Text[14].text = i18NStr.SETTINGS_MATCH_SAME_TITLE
    --
    uiElemsBinder.lan_Text[15].text = i18NStr.retention_switch_settings_title
    uiElemsBinder.lan_Text[16].text = i18NStr.SETTINGS_MATCH_TIPAI_TITLE

    uiElemsBinder.lan_Text[17].text = i18NStr.SETTINGS_MATCH_SHANTEN_TITLE


    uiElemsBinder.subTingTxt1.text = i18NStr.SETTINGS_MATCH_READYHEAD_FAN_TITLE
    uiElemsBinder.subTingTxt2.text = i18NStr.SETTINGS_MATCH_READYHEAD_YAKU_TITLE


    local pai_shan_toggle_names = {[1] = i18NStr.SETTINGS_MATCH_WALL_ON, [2] = i18NStr.SETTINGS_MATCH_WALL_OFF}
    self.paiShan_comp:UpdateName(pai_shan_toggle_names)

    local out_card_toggle_names = {[1] = i18NStr.SETTINGS_MATCH_TILES_DOUBLE, [2] = i18NStr.SETTINGS_MATCH_TILES_SINGLE}
    self.outcard_comp:UpdateName(out_card_toggle_names)

    self.wg_comp:UpdateName({[1] = i18NStr.SETTINGS_MATCH_MARKS_NO, [2] = i18NStr.SETTINGS_MATCH_MARKS_YES})

    self.dbclick_toggle:UpdateName({[1]=i18NStr.SETTINGS_MATCH_SHORTCUTS_DOUBLETAP,[2]=i18NStr.SETTINGS_MATCH_SHORTCUTS_DOUBLETAP})

    self.rclick_toggle:UpdateName({[1]=i18NStr.SETTINGS_MATCH_SHORTCUTS_RIGHTCLICK,[2]=i18NStr.SETTINGS_MATCH_SHORTCUTS_RIGHTCLICK})

    self.your_varible_toggle:UpdateName({[1]=i18NStr.SETTINGS_VIRATION_1,[2]=i18NStr.SETTINGS_VIRATION_1})

    self.chipeng_varible_toggle:UpdateName({[1]=i18NStr.SETTINGS_VIRATION_2,[2]=i18NStr.SETTINGS_VIRATION_2})

    self.change_comp:UpdateName({[1]=i18NStr.AVATAR_TAB_30000,[2]="English"})
    self.tipai_audio_comp:UpdateName({[1]=i18NStr.SETTINGS_MATCH_TIPAI_OPTION1,[2]=i18NStr.SETTINGS_MATCH_TIPAI_OPTION2,[3]=i18NStr.SETTINGS_MATCH_TIPAI_OPTION3,[4]=i18NStr.SETTINGS_MATCH_TIPAI_OPTION4})

    self.mo_qie_comp:UpdateName({i18NStr.SETTINGS_MATCH_DONTSHOW, i18NStr.SETTINGS_MATCH_SHOW})

    self.auto_hu_toggle:UpdateName({i18NStr.SET_AUTO_WIN_NAME_1,i18NStr.SET_AUTO_WIN_NAME_2})
    self.except_one_model_toggle:UpdateName({[1] = i18NStr.SET_AUTO_WIN_NAME_3,[2] = i18NStr.SET_AUTO_WIN_NAME_3 })
    self.shield_comp:UpdateName({i18NStr.SET_MUTE_ON,i18NStr.SET_MUTE_OFF})

    --更新多语言
    self.baopai_comp:UpdateName({i18NStr.SETTINGS_MATCH_DORA_ON,i18NStr.SETTINGS_MATCH_DORA_STILL,i18NStr.SETTINGS_MATCH_DORA_OFF})
    self.ting_pai_comp:UpdateName({i18NStr.SETTINGS_MATCH_READYHEAD_ON,i18NStr.SETTINGS_MATCH_READYHEAD_OFF})
    self.tongpai_comp:UpdateName({i18NStr.SETTINGS_MATCH_SAME_ON,i18NStr.SETTINGS_MATCH_SAME_OFF})

    self.wuyi_comp:UpdateName({i18NStr.SETTINGS_MATCH_SAME_ON,i18NStr.SETTINGS_MATCH_SAME_OFF})
    self.xiang_ting_comp:UpdateName({i18NStr.SETTINGS_MATCH_SAME_ON,i18NStr.SETTINGS_MATCH_SAME_OFF})

    self.fan_comp:UpdateName({i18NStr.SETTINGS_MATCH_READYHEAD_FAN_ON,i18NStr.SETTINGS_MATCH_READYHEAD_FAN_OFF})
    self.yizhong_comp:UpdateName({i18NStr.SETTINGS_MATCH_READYHEAD_YAKU_ON,i18NStr.SETTINGS_MATCH_READYHEAD_YAKU_OFF})
    
end

return M
