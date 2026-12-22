--[[
    检测更新UI
]]
local M = {}
local this = M
local GameObject = UnityEngine.GameObject
local Application = UnityEngine.Application
local NetworkReachability = UnityEngine.NetworkReachability
local Directory = System.IO.Directory
local File = System.IO.File
local Util = csharp.Util
local cjson = require "cjson"
local yimanRes_List = {
    "YiMan_ZiYiSe",
    "YiMan_XiaoSiXi",
    "YiMan_TianHe",
    "YiMan_SiGangZi",
    "YiMan_SiAnKe",
    "YiMan_QingLaoTou",
    "YiMan_LvYiSe",
    "YiMan_GuoShiWuShuang13M",
    "YiMan_DaSiXi",
    "YiMan_DaSanYuan",
    "YiMan_CHZ9LianBaoDeng",
}
local language_prefixs = {
    Japanese = "",
    ChineseTraditional = "_cn",
    ChineseSimplified = "_chs",
    English = "_en",
    Korean = "_ko",
}

local version_lan_config = {
    English = {
        CHECK_UPDATING = "Initializing",
        DOWNLOAD_APK = "Downloading apk",
        APK_INSTALL = "Installing apk",
        DOWNLOAD_RES = "Downloading... ",
        RES_CHECKING = "Checking resource",
        RES_DOWNLOAD_FAILED = "Failed to download resources. Retry now?",
        RES_CHECK_FAILED = "Failed to check resources. Retry now?",
        NEW_VERSION_TIPS ="A new version is available! Please download the latest Riichi City now!",
        NEW_VERSION_STEAM_TIPS ="New version detected. Download from Steam now?",
        NEW_VERSION_STOVE_TIPS ="새로운 버전이 있습니다. Stove에서 최신 버전을 다운로드 바랍니다.",
        NEW_VERSION_EPIC_TIPS ="New version detected. Download from Epic now?",
        NEW_VERSION_OFFICIAL_TIPS ="New version detected. Download from the official website now?",
        LEFT_BTN_NAME = "Cancel",
        MIDDLE_BTN_NAME = "OK",
        RIGHT_BTN_NAME = "Confirm",
        PROMPT_TITLE = [[Tip]],
        LOGIN_CLEAR = "Clear",
        LOGIN_REPAIR = "Repair",
        LOGIN_REPAIR_FULLREPAIR = "Full Repair",
        LOGIN_REPAIR_FULLREPAIR_EXP = "Restore the game to its default settings.",
        LOGIN_REPAIR_CLEARCACHE = "Clear Cache",
        LOGIN_REPAIR_CLEARCACHE_EXP = "Delete cached game resources.",
        LOGIN_REPAIR_POPUP_TITLE = "Repair Resources",
        LOGIN_REPAIR_POPUP_TIPS1 = "Once it's completed, you'll need to restart the game and download the latest update before logging in with your account and password. If you're not experiencing any issues with the game, please tap the Cancel button.",
        LOGIN_REPAIR_POPUP_TIPS2 = "Deleting cached resources will require you to restart the game and download the latest resources when it's completed. Tap the Confirm button to start now?",
        LOGIN_REPAIR_POPUP_TIPS3 = "Completed. Please tap Confirm to restart the game!",
        LOGIN_DOWNLOAD_POPUP_TIPS = "The total update size is\n <color=#FF984D>%s MB</color> \n Using data over a cellular network may incur additional fees. Continue?",
        LOGIN_DOWNLOAD_POPUP_TITLE = "Heads Up",
        Resource_download_ways_1 = "Minimal Install",
        Resource_download_ways_instructions_1 = "Download only the basic game resources.",
        Resource_download_ways_2 = "Full Install",
        Resource_download_ways_instructions_2 = "Download all available game resources.",
        Resource_download_tab_instructions = "Download all Live2D resources for characters and outfits.",
        Resource_download_tab_title = "RESOURCE DOWNLOADS",
        Resource_download_way_tips = "You can download all resources later through Settings > Downloads.",
        LOGIN_UPDATE_FAILURE_1 = "Device ID: ",
        LOGIN_UPDATE_FAILURE_2 = "Copied!",
        LOGIN_UPDATE_FAILURE_3 = "Failed to retrieve version information",
        Resource_download_tab_space = "Insufficient storage space. Please free up some space and try again!",
    },
    Japanese = {
        CHECK_UPDATING = "リソース初期化中",
        DOWNLOAD_APK = "APKファイルダウンロード中",
        APK_INSTALL = "インストール中",
        DOWNLOAD_RES = "リソースダウンロード中",
        RES_CHECKING = "リソースチェック中",
        RES_DOWNLOAD_FAILED = "リソースのダウンロードに失敗しました。\nリトライしますか？",
        RES_CHECK_FAILED = "リソースのチェックに失敗しました。リトライしますか？",
        NEW_VERSION_TIPS ="最新バージョンがアップデート可能です。ダウンロードしますか？",
        NEW_VERSION_STEAM_TIPS ="最新バージョンがアップデート可能です。Steamにてダウンロードしますか？",
        NEW_VERSION_STOVE_TIPS ="새로운 버전이 있습니다. Stove에서 최신 버전을 다운로드 바랍니다.",
        NEW_VERSION_EPIC_TIPS ="最新バージョンがアップデート可能です。Epicにてダウンロードしますか？",
        NEW_VERSION_OFFICIAL_TIPS ="最新バージョンがアップデート可能です。公式サイトにてダウンロードしますか？",
        LEFT_BTN_NAME = "キャンセル",
        MIDDLE_BTN_NAME = "確認",
        RIGHT_BTN_NAME = "確認",
        PROMPT_TITLE = [[メッセージ]],
        LOGIN_CLEAR = "キャッシュ削除",
        LOGIN_REPAIR = "修復",
        LOGIN_REPAIR_FULLREPAIR = "完全修復",
        LOGIN_REPAIR_FULLREPAIR_EXP = "アプリを初期状態に戻します",
        LOGIN_REPAIR_CLEARCACHE = "キャッシュ削除",
        LOGIN_REPAIR_CLEARCACHE_EXP = "アプリのキャッシュデータを削除します",
        LOGIN_REPAIR_POPUP_TITLE = "データ修復",
        LOGIN_REPAIR_POPUP_TIPS1 = "完全修復後、更新を再度ダウンロードし、ゲームを再起動する必要があります。次回ログイン時にはアカウントへの再ログインが必要です。ゲームに異常がない場合、キャンセルボタンをクリックしてください。",
        LOGIN_REPAIR_POPUP_TIPS2 = "ゲームのキャッシュリソースを削除し、削除が完了したらゲームを再起動し、最新のリソースを更新します。削除を開始するには確定ボタンをクリックしてください。",
        LOGIN_REPAIR_POPUP_TIPS3 = "処理が完了しました。ゲームを再起動するために確定ボタンをクリックしてください。",
        LOGIN_DOWNLOAD_POPUP_TIPS = "ダウンロードを開始しますか？\n<color=#FF984D>（サイズ%sMB）</color>\n※Wi-Fiでのダウンロードをお勧めします。",
        LOGIN_DOWNLOAD_POPUP_TITLE = "ダウンロード確認",
        Resource_download_ways_1 = "簡易版ダウンロード",
        Resource_download_ways_instructions_1 = "必要最低限のゲームリソースのみダウンロード",
        Resource_download_ways_2 = "完全版ダウンロード",
        Resource_download_ways_instructions_2 = "すべてのゲームリソースを完全にダウンロード",
        Resource_download_tab_instructions = "キャラや着せ替えのLive2Dリソースをすべてダウンロード",
        Resource_download_tab_title = "リソースダウンロード",
        Resource_download_way_tips = "後で「設定」から「ダウンロード管理」にて、すべてのリソースをダウンロードできます。",
        LOGIN_UPDATE_FAILURE_1 ="端末ID：",
        LOGIN_UPDATE_FAILURE_2 = "コピー済!",
        LOGIN_UPDATE_FAILURE_3 = "最新バージョン情報の取得に失敗しました。",
        Resource_download_tab_space = "空き容量が不足しています。不要なデータを削除して再度お試しください。",
    },
    ChineseTraditional = {
        CHECK_UPDATING = "資源初始化中",
        DOWNLOAD_APK = "APK包下載中",
        APK_INSTALL = "正在安裝中",
        DOWNLOAD_RES = "資源下載中",
        RES_CHECKING = "資源校驗中",
        RES_DOWNLOAD_FAILED = "資源檢測更新失敗，是否重試？",
        RES_CHECK_FAILED = "資源校驗失敗，是否重試？",
        NEW_VERSION_TIPS ="檢測到有新版本，是否前往商店下載？",
        NEW_VERSION_STEAM_TIPS ="檢測到有新版本，是否前往Steam下載？",
        NEW_VERSION_STOVE_TIPS ="새로운 버전이 있습니다. Stove에서 최신 버전을 다운로드 바랍니다.",
        NEW_VERSION_EPIC_TIPS = "檢測到有新版本，是否前往Epic下載？",
        NEW_VERSION_OFFICIAL_TIPS ="檢測到有新版本，是否前往官網下載？",
        LEFT_BTN_NAME = "取消",
        MIDDLE_BTN_NAME = "確認",
        RIGHT_BTN_NAME = "確認",
        PROMPT_TITLE = [[提示]],
        LOGIN_CLEAR = "清理",
        LOGIN_REPAIR = "修復",
        LOGIN_REPAIR_FULLREPAIR = "深入修復",
        LOGIN_REPAIR_FULLREPAIR_EXP = "將遊戲恢復到初安裝時的狀態",
        LOGIN_REPAIR_CLEARCACHE = "清理暫存",
        LOGIN_REPAIR_CLEARCACHE_EXP = "清理遊戲暫存資源",
        LOGIN_REPAIR_POPUP_TITLE = "遊戲檔案修復",
        LOGIN_REPAIR_POPUP_TIPS1 = "深入修復後，需要重新下載更新、並重啟遊戲，下次登入需重新登入帳號。如果遊戲存在異常，請點擊取消按鈕",
        LOGIN_REPAIR_POPUP_TIPS2 = "刪除遊戲暫存資源，完成後將重啟遊戲、並更新最新的檔案。點擊確定開始刪除",
        LOGIN_REPAIR_POPUP_TIPS3 = "處理完成，請點擊確定重啟遊戲",
        LOGIN_DOWNLOAD_POPUP_TIPS = "當前正在使用行動網路，繼續下載將消耗流量\n<color=#FF984D>（%sMB）</color>\n是否繼續下載?",
        LOGIN_DOWNLOAD_POPUP_TITLE = "更新提示",
        Resource_download_ways_1 = "極簡暢遊",
        Resource_download_ways_instructions_1 = "僅下載必要遊戲資源",
        Resource_download_ways_2 = "至臻體驗",
        Resource_download_ways_instructions_2 = "完整下載所有遊戲資源",
        Resource_download_tab_instructions = "將下載全部的雀士/造型的live2D資源",
        Resource_download_tab_title = "資源下載",
        Resource_download_way_tips = "之後也可以在設定-下載管理處進行全部資源下載",
        LOGIN_UPDATE_FAILURE_1 = "設備ID:",
        LOGIN_UPDATE_FAILURE_2 = "複製成功！",
        LOGIN_UPDATE_FAILURE_3 = "版本資訊獲取失敗",
        Resource_download_tab_space = "可用空間不足，請清理後再次嘗試",
    },
    ChineseSimplified = {
        CHECK_UPDATING = "资源初始化中",
        DOWNLOAD_APK = "APK包下载中",
        APK_INSTALL = "正在安装中",
        DOWNLOAD_RES = "资源下载中",
        RES_CHECKING = "资源校验中",
        RES_DOWNLOAD_FAILED = "资源检测更新失败，是否重试？",
        RES_CHECK_FAILED = "资源校验失败，是否重试？",
        NEW_VERSION_TIPS ="检测到有新版本，是否前往商店下载？",
        NEW_VERSION_STEAM_TIPS ="检测到有新版本，是否前往Steam下载？",
        NEW_VERSION_STOVE_TIPS ="새로운 버전이 있습니다. Stove에서 최신 버전을 다운로드 바랍니다.",
        NEW_VERSION_EPIC_TIPS = "检测到有新版本，是否前往Epic下载？",
        NEW_VERSION_OFFICIAL_TIPS ="检测到有新版本，是否前往官网下载？",
        LEFT_BTN_NAME = "取消",
        MIDDLE_BTN_NAME = "确认",
        RIGHT_BTN_NAME = "确认",
        PROMPT_TITLE = [[提示]],
        LOGIN_CLEAR = "清理",
        LOGIN_REPAIR = "修复",
        LOGIN_REPAIR_FULLREPAIR = "重度修复",
        LOGIN_REPAIR_FULLREPAIR_EXP = "将游戏恢复到初始安装包状态",
        LOGIN_REPAIR_CLEARCACHE = "清理缓存",
        LOGIN_REPAIR_CLEARCACHE_EXP = "清理游戏缓存资源",
        LOGIN_REPAIR_POPUP_TITLE = "资源修复",
        LOGIN_REPAIR_POPUP_TIPS1 = "重度修复后需要重新下载更新，并重启游戏，下次登录需重新登录账号。如果游戏不存在异常，请点击取消按钮",
        LOGIN_REPAIR_POPUP_TIPS2 = "删除游戏缓存资源，完成后将重启游戏，更新最新资源。点击确定开始删除",
        LOGIN_REPAIR_POPUP_TIPS3 = "处理完成，请点击确定重启游戏",
        LOGIN_DOWNLOAD_POPUP_TIPS = "当前处于移动网络，继续下载将消耗流量\n<color=#FF984D>（%sMB）</color>\n是否继续下载?",
        LOGIN_DOWNLOAD_POPUP_TITLE = "更新提示",
        Resource_download_ways_1 = "极简畅游",
        Resource_download_ways_instructions_1 = "仅下载必要游戏资源",
        Resource_download_ways_2 = "至臻体验",
        Resource_download_ways_instructions_2 = "完整下载所有游戏资源",
        Resource_download_tab_instructions = "将下载全部的雀士/造型的live2D资源",
        Resource_download_tab_title = "资源下载",
        Resource_download_way_tips = "之后也可以在设置-下载管理处进行全部资源下载",
        LOGIN_UPDATE_FAILURE_1 ="设备ID:",
        LOGIN_UPDATE_FAILURE_2 = "复制成功！",
        LOGIN_UPDATE_FAILURE_3 = "版本信息获取失败",
        Resource_download_tab_space = "可用空间不足，请清理后再次尝试",

    },

    Korean = {
        CHECK_UPDATING = "리소스 초기화 중",
        DOWNLOAD_APK = "APK 파일 다운로드 중",
        APK_INSTALL = "인스톨 중",
        DOWNLOAD_RES = "리소스 다운로드 중",
        RES_CHECKING = "리소스 체크 중",
        RES_DOWNLOAD_FAILED = "리소스 다운로드에 실패하였습니다. 재시도 하시겠습니까?",
        RES_CHECK_FAILED = "리소스 체크에 실패하였습니다. 재시도 하시겠습니까?",
        NEW_VERSION_TIPS ="최신 버전으로 업데이트 할 수 있습니다. 다운로드 하시겠습니까?",
        NEW_VERSION_STEAM_TIPS ="최신 버전으로 업데이트 할 수 있습니다. Steam에서 다운로드 하시겠습니까?",
        NEW_VERSION_STOVE_TIPS ="새로운 버전이 있습니다. Stove에서 최신 버전을 다운로드 바랍니다.",
        NEW_VERSION_EPIC_TIPS = "최신 버전으로 업데이트 할 수 있습니다. Epic에서 다운로드 하시겠습니까?",
        NEW_VERSION_OFFICIAL_TIPS ="최신 버전으로 업데이트 할 수 있습니다. 공식 사이트에서 다운로드 하시겠습니까?",
        LEFT_BTN_NAME = "취소",
        MIDDLE_BTN_NAME = "확인",
        RIGHT_BTN_NAME = "확인",
        PROMPT_TITLE = [[메세지]],
        LOGIN_CLEAR = "캐시 삭제",
        LOGIN_REPAIR = "복구",
        LOGIN_REPAIR_FULLREPAIR = "완전 복구",
        LOGIN_REPAIR_FULLREPAIR_EXP = "앱을 초기 상태로 되돌립니다.",
        LOGIN_REPAIR_CLEARCACHE = "캐시 삭제",
        LOGIN_REPAIR_CLEARCACHE_EXP = "앱의 캐시 데이터를 삭제합니다.",
        LOGIN_REPAIR_POPUP_TITLE = "데이터 복구",
        LOGIN_REPAIR_POPUP_TIPS1 = "완전 복구 후, 업데이트를 다시 다운로드하고 게임을 다시 시작해야 합니다. 다음 로그인 시에는 계정 재로그인이 필요합니다. 게임에 이상이 없는 경우, 취소 버튼을 클릭하십시오.",
        LOGIN_REPAIR_POPUP_TIPS2 = "게임 캐시 리소스를 삭제하고 삭제가 완료되면 게임을 재기동하고 최신 리소스를 업데이트합니다. 삭제를 시작하려면 확정 버튼을 클릭하십시오.",
        LOGIN_REPAIR_POPUP_TIPS3 = "처리 완료되었습니다. 게임을 재부팅하기 위해 확정 버튼을 클릭하십시오.",
        LOGIN_DOWNLOAD_POPUP_TIPS = "다운로드 하시겠습니까?\n<color=#FF984D>(용량 %sMB)</color>\n ※Wi-Fi 환경에서의 다운로드를 권장합니다.",
        LOGIN_DOWNLOAD_POPUP_TITLE = "다운로드 확인",
        Resource_download_ways_1 = "간단 버전",
        Resource_download_ways_instructions_1 = "필요한 리소스만 다운로드합니다",
        Resource_download_ways_2 = "완전 버전",
        Resource_download_ways_instructions_2 = "모든 리소스를 다운로드합니다",
        Resource_download_tab_instructions = "모든 작사/추가의상의 live2D 리소스를 다운로드합니다",
        Resource_download_tab_title = "리소스 다운로드",
        Resource_download_way_tips = "이후 설정 - 리소스 관리에서 모든 리소스를 다운로드할 수 있습니다.",
        LOGIN_UPDATE_FAILURE_1 = "단말 ID: ",
        LOGIN_UPDATE_FAILURE_2 = "카피 완료!",
        LOGIN_UPDATE_FAILURE_3 = "버전 정보 획득 실패",
        Resource_download_tab_space = "저장 공간이 부족하여 캐시 데이터를 삭제하고 다시 시도하시길 바랍니다.",
    }
}
local lan_config
local cur_language = "Japanese"
local function InitLanguage()
    --多语言单独处理
    cur_language = GameFrame.CryptoPrefs.GetString("cur_language_save_key", "")
    if cur_language == "" then
        local sys_language = tostring(Application.systemLanguage)
        cur_language = "English"
        if sys_language == "Japanese" then
            cur_language = "Japanese"
        elseif sys_language == "ChineseTraditional" then
            cur_language = "ChineseTraditional"
        elseif sys_language == "ChineseSimplified" then
            cur_language = "ChineseSimplified"
        elseif sys_language == "Korean" then
            cur_language = "Korean"
        end
    end

    lan_config = version_lan_config[cur_language]
    if lan_config == nil then
        cur_language = "ChineseTraditional";
        lan_config = version_lan_config[cur_language]
    end
end
InitLanguage()

function M.GetLanConfig()
    return lan_config
end

function M.Show()
    if this.ViewGo == nil then
        this.Load()
    end
    this.uiElemsBinder.versionTxt.text = AppInfo.GetFullVersion()
    this.uiElemsBinder.stateLable.text = ""
    this.updateBinder.downloadSize.text = ""
    AppInfo.triggerUpdater = true;
end

--下载version.txt中
function M.ShowDownVersion()
    this.uiElemsBinder.stateLable.text = lan_config.CHECK_UPDATING
    this.updateBinder.downloadSize.text = ""
end

--下载apk中
function M.ShowDownApk(totalSize, get_progress_fun)
    local uiElemsBinder = this.uiElemsBinder
    uiElemsBinder.updatePanel:SetActive(true)
    uiElemsBinder.stateLable.text = ""
    this.totalSize = totalSize
    this.get_progress_fun = get_progress_fun
    local updateBinder = this.updateBinder
    updateBinder.loadingSlider.value = 0
    updateBinder.downloadSize.text = lan_config.DOWNLOAD_APK.."0%".. string.format("%sM/%sM", 0, this.totalSize)

    this.StopTimer()
    this.progress_timer = Timer.New(M.UpdateProgressTimer, 0.1, -1, false,lan_config.DOWNLOAD_APK)
    this.progress_timer:Start()
end

--安装apk中
function M.ShowInstallApk(totalSize)
    this.totalSize = totalSize
    this.StopTimer()
    local uiElemsBinder = this.uiElemsBinder
    uiElemsBinder.updatePanel:SetActive(false)
    uiElemsBinder.stateLable.text = lan_config.APK_INSTALL
    this.updateBinder.downloadSize.text = ""
end

--下载热更资源中
function M.ShowDownHotres(totalSize, get_progress_fun)
    local uiElemsBinder = this.uiElemsBinder
    uiElemsBinder.updatePanel:SetActive(true)
    uiElemsBinder.stateLable.text = ""
    this.totalSize = totalSize
    this.get_progress_fun = get_progress_fun

    local updateBinder = this.updateBinder
    updateBinder.loadingSlider.value = 0
    updateBinder.downloadSize.text = lan_config.DOWNLOAD_RES.."0%".. string.format("%sM/%sM", 0, this.totalSize)

    this.StopTimer()
    this.progress_timer = Timer.New(M.UpdateProgressTimer, 0.1, -1, false,lan_config.DOWNLOAD_RES)
    this.progress_timer:Start()
end

--验证下载资源中
function M.ShowVerifyHotres()
    this.StopTimer()
    local uiElemsBinder = this.uiElemsBinder
    uiElemsBinder.updatePanel:SetActive(false)
    uiElemsBinder.stateLable.text = lan_config.RES_CHECKING
    this.updateBinder.downloadSize.text = ""
end

function M.UpdateProgressTimer(lanStr)
    if this.get_progress_fun == nil then
        return
    end
    local cur_progress = this.get_progress_fun()
    local preValue = math.ceil(100 * (this.totalSize * cur_progress) / this.totalSize)
    this.updateBinder.loadingSlider.value = cur_progress
    this.updateBinder.downloadSize.text = lanStr..preValue.."%  "..string.format("(%.2fM/%sM)", this.totalSize * cur_progress, this.totalSize)
end

function M.StopTimer()
    if this.progress_timer ~= nil then
        this.progress_timer:Stop()
        this.progress_timer = nil
    end
end

--显示提示消息
function M.ShowTips(tipstr, on_leftclick, on_middleclick, on_rightclick,tiltle)
    this.Show()
    local promptBinder = this.promptBinder
    local uiElemsBinder = this.uiElemsBinder
    uiElemsBinder.promptPanel:SetActive(true)
    promptBinder.contentText.text = tipstr
    if tiltle then
        promptBinder.title.text = tiltle
    end
    this.on_leftclick = on_leftclick
    this.on_middleclick = on_middleclick
    this.on_rightclick = on_rightclick
    if on_leftclick ~= nil then
        promptBinder.lBtnGo:SetActive(true)
    else
        promptBinder.lBtnGo:SetActive(false)
    end
    if on_middleclick ~= nil then
        promptBinder.mBtnGo:SetActive(true)
    else
        promptBinder.mBtnGo:SetActive(false)
    end
    if on_rightclick ~= nil then
        promptBinder.rBtnGo:SetActive(true)
    else
        promptBinder.rBtnGo:SetActive(false)
    end
    local txt = string.sub(UnityEngine.SystemInfo.deviceUniqueIdentifier,1,20);
    txt = txt.."*******";
    promptBinder.deviceId.text = "<color=#f56d96>"..lan_config.LOGIN_UPDATE_FAILURE_1..txt.."</color>";
end

function M.Hide()
    if this.ViewGo ~= nil then
        GameObject.Destroy(this.ViewGo)
        this.ViewGo = nil
        if this.YimanAnim ~= nil then
            this.YimanAnim.OnClose()
            this.YimanAnim = nil;
        end
    end
    M.StopTimer()
end

function M.ShowResLoadWay(loadWayCallback,data)
    if this.uiElemsBinder.selectResourceLoadWayPanel ~= nil then
        this.uiElemsBinder.selectResourceLoadWayPanel:SetActive(true)
        this.loadWayCallback = loadWayCallback;
        this.OnClickLoadWay(nil,1);
        this.baseDownloadSize = data[GameFrame.ResDownloadType.Base].size;
        this.totalDownloadSize = data[GameFrame.ResDownloadType.Base].size+data[GameFrame.ResDownloadType.Spine].size;
        this.selectResourceLoadWayBinder.downloadSize1.text = Util.ToByteUnitFormat(data[GameFrame.ResDownloadType.Base].size).."M";
        this.selectResourceLoadWayBinder.downloadSize2.text = Util.ToByteUnitFormat(data[GameFrame.ResDownloadType.Base].size+data[GameFrame.ResDownloadType.Spine].size).."M";

    end
end

function M.CloseResLoadWay()
    if this.uiElemsBinder.selectResourceLoadWayPanel ~= nil then
        this.uiElemsBinder.selectResourceLoadWayPanel:SetActive(false)
    end
end

function M.Load()
    if this.ViewGo ~= nil then
        logError("this.loading_ui_go exist loading again?")
        return
    end
    local prefab = csharp.ResourceMgr:LoadPrefab("UI", "CheckUpdatePanel")
    local ui_canvas = GameObject.Find("AppMain/UIRoot/Canvas/FX_NOTICE")
    local ViewGo = GameObject.Instantiate(prefab, ui_canvas.transform)
    ViewGo.transform.position = Vector3.zero
    ViewGo.transform.localEulerAngles = Vector3.zero
    ViewGo.transform.localScale = Vector3.one
    this.baseDownloadSize = 0
    this.ViewGo = ViewGo
    local variablebinder_type = typeof(Variables.VariableBinder)
    local get_component_func = UnityEngine.GameObject.GetComponent
    local tmpVarBinderCmpt = get_component_func(ViewGo, variablebinder_type)

    if tmpVarBinderCmpt ~= nil then
        this.uiElemsBinder = tmpVarBinderCmpt:GetLuaTable()
    end
    local uiElemsBinder = this.uiElemsBinder
    local updateBinder = get_component_func(uiElemsBinder.updatePanel, variablebinder_type):GetLuaTable()
    updateBinder.progressRect.sizeDelta = Vector2(updateBinder.loadingSlider.transform.rect.width,updateBinder.progressRect.sizeDelta.y)
    this.updateBinder = updateBinder
    local promptBinder = get_component_func(uiElemsBinder.promptPanel, variablebinder_type):GetLuaTable()
    this.promptBinder = promptBinder
    uiElemsBinder.repairBtn:SetActive(true)
    csharp.UIUtility.AddClickEvent(uiElemsBinder.repairBtn, this.OnClickRepairBtn, nil)
    if this.uiElemsBinder.checkRepairResourcePanel ~= nil then
        this.uiElemsBinder.checkRepairResourcePanel:SetActive(false)
        local tmpVarBinderCmpt = get_component_func(this.uiElemsBinder.checkRepairResourcePanel, variablebinder_type)
        if tmpVarBinderCmpt ~= nil then
            this.checkRepairResourceBinder = tmpVarBinderCmpt:GetLuaTable()
            this.checkRepairResourceBinder.title.text = lan_config.LOGIN_REPAIR_POPUP_TITLE
            this.checkRepairResourceBinder.titleType1.text = lan_config.LOGIN_REPAIR_FULLREPAIR
            this.checkRepairResourceBinder.descType1.text = lan_config.LOGIN_REPAIR_FULLREPAIR_EXP
            this.checkRepairResourceBinder.confirm_txt1.text = lan_config.LOGIN_REPAIR
            this.checkRepairResourceBinder.titleType2.text = lan_config.LOGIN_REPAIR_CLEARCACHE
            this.checkRepairResourceBinder.descType2.text = lan_config.LOGIN_REPAIR_CLEARCACHE_EXP
            this.checkRepairResourceBinder.cancle_txt2.text = lan_config.LOGIN_CLEAR
            csharp.UIUtility.AddClickEvent(this.checkRepairResourceBinder.confirmBtn1, this.OnClickFullRepair, nil)
            csharp.UIUtility.AddClickEvent(this.checkRepairResourceBinder.confirmBtn2, this.OnClickClearCache, nil)
            csharp.UIUtility.AddClickEvent(this.checkRepairResourceBinder.closeBtn, this.OnCloseRepairClear, nil)

            local sprite_path = "Atlas/Login";
            local spriteName = "login_Repair";
            if language_prefixs[cur_language] ~= nil then
                spriteName = spriteName..language_prefixs[cur_language];
            end
            this.uiElemsBinder.repair.sprite = csharp.ResourceMgr:LoadSprite(sprite_path, spriteName, false)
        end
    end

    csharp.UIUtility.AddClickEvent(promptBinder.lBtnGo, this.OnClickLeftBtn, nil)
    csharp.UIUtility.AddClickEvent(promptBinder.mBtnGo, this.OnClicMidBtn, nil)
    csharp.UIUtility.AddClickEvent(promptBinder.rBtnGo, this.OnClickRightBtn, nil)
    csharp.UIUtility.AddClickEvent(promptBinder.copy, this.OnClickCopy, nil)
    promptBinder.lBtnText.text = lan_config.LEFT_BTN_NAME
    promptBinder.rBtnText.text = lan_config.RIGHT_BTN_NAME
    promptBinder.mBtnText.text = lan_config.MIDDLE_BTN_NAME
    promptBinder.title.text = lan_config.PROMPT_TITLE



    if this.uiElemsBinder.txtTipsPanel ~= nil then
        local tmpVarBinderCmpt = get_component_func(this.uiElemsBinder.txtTipsPanel, variablebinder_type)
        this.txtTipsPanelBinder = tmpVarBinderCmpt:GetLuaTable()
    end

    ---资源加载方式选择
    if uiElemsBinder.selectResourceLoadWayPanel then
        local selectResourceLoadWayBinder = get_component_func(uiElemsBinder.selectResourceLoadWayPanel, variablebinder_type):GetLuaTable()
        this.selectResourceLoadWayBinder = selectResourceLoadWayBinder
        csharp.UIUtility.AddClickEvent(selectResourceLoadWayBinder.loadItem_1, this.OnClickLoadWay, 1)
        csharp.UIUtility.AddClickEvent(selectResourceLoadWayBinder.loadItem_2, this.OnClickLoadWay, 2)
        csharp.UIUtility.AddClickEvent(selectResourceLoadWayBinder.confirmBtn1, this.OnClickConfirmLoad,nil)

        this.selectResourceLoadWayBinder.title.text = lan_config.Resource_download_tab_title;
        this.selectResourceLoadWayBinder.titleType1.text = lan_config.Resource_download_ways_1;
        this.selectResourceLoadWayBinder.descType1.text = lan_config.Resource_download_ways_instructions_1;
        this.selectResourceLoadWayBinder.confirm_txt1.text = lan_config.MIDDLE_BTN_NAME;
        this.selectResourceLoadWayBinder.titleType2.text = lan_config.Resource_download_ways_2;
        this.selectResourceLoadWayBinder.descType2.text = lan_config.Resource_download_ways_instructions_2;
        this.selectResourceLoadWayBinder.tips.text = lan_config.Resource_download_way_tips;

    end


    -------
    local defaultGalleryBgId = 38001
    local gallerys = csharp.PlayerPrefs.GetString("gallery_selects_bg")
    local galleryBgId = csharp.PlayerPrefs.GetInt("GALLERY_BG_ITEM_ID", defaultGalleryBgId)
    local force_gallery_id = csharp.PlayerPrefs.GetInt("gallery_force_show_bg",0);
    local isForce = false;
    if force_gallery_id ~= 0 then--判断是否有强制显示的画廊
        local forceState = csharp.PlayerPrefs.GetInt("gallery_force_isshow"..force_gallery_id,0);--标记此画廊已经强制显示过
        if forceState == 0 then
            isForce = true;
        end
    end
    if isForce == false and gallerys and gallerys ~= "" then
        local galleryBgIds = cjson.decode(gallerys);
        if #galleryBgIds > 0 then
            local index = math.random(1,#galleryBgIds);
            galleryBgId = galleryBgIds[index]
        end
    end
    if isForce then
        galleryBgId = force_gallery_id;
    end
    --加载bg2
    local bg_trans = csharp.GameObject.Find("LoginSceneCanvas/Bg")
    if bg_trans ~= nil then
    local raw = bg_trans:GetComponent("RawImage")
    if raw then
    raw.texture = csharp.ResourceMgr:LoadTexture("StartUpBg", string.format("gallery_bg_%s", galleryBgId))
    if raw.texture == nil then
    raw.texture = csharp.ResourceMgr:LoadTexture("StartUpBg", string.format("gallery_bg_%s", defaultGalleryBgId))
    end
    if uiElemsBinder.bg ~= nil then
    uiElemsBinder.bg.texture = raw.texture;
    local _rtf = uiElemsBinder.bg.gameObject:GetComponent("RectTransform")
    if _rtf then
    _rtf.sizeDelta = Vector3.New(3256, 1440, 0)
    _rtf.anchoredPosition = Vector3.New(0, 0, 0)
    end
    end
    end

    local rtf = bg_trans:GetComponent("RectTransform")
    if rtf then
    rtf.sizeDelta = Vector3.New(3256, 1440, 0)
    rtf.anchoredPosition = Vector3.New(0, 0, 0)
    end
    end

end

function M.ShowYiManAnimation()
    ---@役满动画
    if this.uiElemsBinder.yiManPanel and this.CanPlayYiManAni() then
        local variablebinder_type = typeof(Variables.VariableBinder)
        local get_component_func = UnityEngine.GameObject.GetComponent
        local yiManPanelBinder = get_component_func(this.uiElemsBinder.yiManPanel, variablebinder_type):GetLuaTable()
        local sprite_path = "Atlas/Login";
        local spriteName = "login_anim_on";
        if language_prefixs[cur_language] ~= nil then
            spriteName = spriteName..language_prefixs[cur_language];
        end
        local checkRes = csharp.ResourceMgr:LoadSprite(sprite_path, spriteName, false);
        yiManPanelBinder.openAnimationImg.sprite = checkRes;
        spriteName = "login_anim_off";
        if language_prefixs[cur_language] ~= nil then
            spriteName = spriteName..language_prefixs[cur_language];
        end
        yiManPanelBinder.closeAnimationImg.sprite = csharp.ResourceMgr:LoadSprite(sprite_path, spriteName, false)
        spriteName = "login_bgm_on";
        if language_prefixs[cur_language] ~= nil then
            spriteName = spriteName..language_prefixs[cur_language];
        end
        yiManPanelBinder.openAudioImg.sprite = csharp.ResourceMgr:LoadSprite(sprite_path, spriteName, false)
        spriteName = "login_bgm_off";
        if language_prefixs[cur_language] ~= nil then
            spriteName = spriteName..language_prefixs[cur_language];
        end
        yiManPanelBinder.closeAudioImg.sprite = csharp.ResourceMgr:LoadSprite(sprite_path, spriteName, false)
        this.YimanAnim = require "Version/YiManAnim"
        this.YimanAnim.Show(this.uiElemsBinder.yiManPanel,yiManPanelBinder,checkRes~=nil);

    end
    ----
end

function M.CanPlayYiManAni()
    if csharp.Application.isMobilePlatform then
        local is_android = csharp.Application.platform == csharp.RuntimePlatform.Android
        local is_ios = csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer
        if is_android then
            if UnityEngine.SystemInfo.systemMemorySize >= 4096 and UnityEngine.SystemInfo.processorFrequency >= 2.5 then
                return true;
            end
        end
        if is_ios then
            if UnityEngine.SystemInfo.systemMemorySize >= 3686 then
                return true;
            end
        end
        return false;
    end
    return true;
end

function M.ShowAlertTips(desc)
    if this.uiElemsBinder.txtTipsPanel ~= nil then
        this.uiElemsBinder.txtTipsPanel:SetActive(true)
        this.txtTipsPanelBinder.animator:Play("TxtTipsPanel_into",0,0);
        this.txtTipsPanelBinder.contentTxt.text = desc;
    end
end

function M.OnClickLoadWay(go,type)
    type = tonumber(type);
    for i = 1, 2 do
        print("OnClickLoadWay ", i==type);
        if i == type then
            this.selectResourceLoadWayBinder["select"..i]:SetActive(true)
            this.selectResourceLoadWayBinder["unSelect"..i]:SetActive(false)
        else
            this.selectResourceLoadWayBinder["select"..i]:SetActive(false)
            this.selectResourceLoadWayBinder["unSelect"..i]:SetActive(true)
        end
    end
    csharp.PlayerPrefs.SetInt("select_load_hotres_ways", type)
end

function M.OnClickConfirmLoad()
    local way = csharp.PlayerPrefs.GetInt("select_load_hotres_ways", 1)
    local curSize = 0;
    if way == 1 then
        curSize = this.baseDownloadSize;
    else
        curSize = this.totalDownloadSize;
    end

    if Application.internetReachability == NetworkReachability.ReachableViaLocalAreaNetwork or curSize <= 200*1024*1024 then
        --WIFI
        if this.loadWayCallback ~= nil then
            this.loadWayCallback(way)
            this.loadWayCallback = nil
        end
        this.CloseResLoadWay();
    else
        local descSize = Util.ToByteUnitFormat(curSize);
        --ReachableViaCarrierDataNetwork,移动流量
        this.ShowTips(string.format(lan_config.LOGIN_DOWNLOAD_POPUP_TIPS,descSize),function()  end, nil,function()
            if this.loadWayCallback ~= nil then
                this.loadWayCallback(way)
                this.loadWayCallback = nil
            end
            this.CloseResLoadWay();
        end,lan_config.LOGIN_DOWNLOAD_POPUP_TITLE)
    end
end

function M.OnClickFullRepair()
    if this.uiElemsBinder.checkRepairResourcePanel ~= nil then
        this.ShowTips(lan_config.LOGIN_REPAIR_POPUP_TIPS1, function()  end, nil, function()
            local DataPath = Util.DataPath
            if  Directory.Exists(DataPath) then
                Directory.Delete(DataPath, true)
            end
            local DataZipPath = Util.DataZipPath
            if  Directory.Exists(DataZipPath) then
                Directory.Delete(DataZipPath, true)
            end
            csharp.CryptoPrefs.DeleteAll();
            this.ShowTips(lan_config.LOGIN_REPAIR_POPUP_TIPS3,nil, function()
                csharp.Application.Quit();
            end,nil)
        end)
    end
end

function M.OnCloseRepairClear()
    if this.uiElemsBinder.checkRepairResourcePanel ~= nil then
        this.uiElemsBinder.checkRepairResourcePanel:SetActive(false)
    end
end

function M.OnClickClearCache()
    if this.uiElemsBinder.checkRepairResourcePanel ~= nil then
        this.ShowTips(lan_config.LOGIN_REPAIR_POPUP_TIPS2, function()  end, nil, function()
            local DataPath = Util.DataPath
            if  Directory.Exists(DataPath) then
                Directory.Delete(DataPath, true)
            end
            local DataZipPath = Util.DataZipPath
            if  Directory.Exists(DataZipPath) then
                Directory.Delete(DataZipPath, true)
            end
            this.ShowTips(lan_config.LOGIN_REPAIR_POPUP_TIPS3,nil, function()
                csharp.Application.Quit();
            end,nil)
        end)
    end
end

function M.OnClickRepairBtn()
    if this.uiElemsBinder.checkRepairResourcePanel ~= nil then
        this.uiElemsBinder.checkRepairResourcePanel:SetActive(true)
    end
end

function M.OnClickLeftBtn()
    --this.promptBinder.animator:Play("close_common")
    this.uiElemsBinder.promptPanel:SetActive(false)
    if this.on_leftclick ~= nil then
        this.on_leftclick()
    end
end

function M.OnClicMidBtn()
    --this.promptBinder.animator:Play("close_common")
    this.uiElemsBinder.promptPanel:SetActive(false)
    if this.on_middleclick ~= nil then
        this.on_middleclick()
    end
end

function M.OnClickCopy()
    csharp.NativeBridge.CopyTextToClipboard(UnityEngine.SystemInfo.deviceUniqueIdentifier)
    this.ShowAlertTips(lan_config.LOGIN_UPDATE_FAILURE_2);
end

function M.OnClickRightBtn()
    --this.promptBinder.animator:Play("close_common")
    this.uiElemsBinder.promptPanel:SetActive(false)
    if this.on_rightclick ~= nil then
        this.on_rightclick()
    end
end

return M