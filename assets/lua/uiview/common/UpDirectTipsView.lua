local UIViewBase = require "Modules/UIView/UIViewBase"
---@class UpDirectTipsView
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end


function M:OnShow(title,content, pos , type,task_type)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = title
    uiElemsBinder.contentTxt.text = content
    uiElemsBinder.arrowImg.position = pos
    uiElemsBinder.arrowImg.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x,uiElemsBinder.arrowImg.anchoredPosition.y + 30)
    uiElemsBinder.bgTrans.pivot = Vector2.New(0.5,0)
    uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x,uiElemsBinder.arrowImg.anchoredPosition.y + 21)
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.bgTrans)
    local scaleFactor = math.min(UnityEngine.Screen.width / 1920, UnityEngine.Screen.height / 1080)
    local screenWidth = UnityEngine.Screen.width
    --scaleFactor是屏幕缩放因子，在与UnityEngine.Screen有关计算时需要*因子
    local offsetX = 0
    local bgTransPosX = uiElemsBinder.bgTrans.anchoredPosition.x
    local screenPosX = uiElemsBinder.bgTrans.rect.width/2
    local posX1 = (bgTransPosX + screenPosX) * scaleFactor
    local posX2 = (bgTransPosX - screenPosX) * scaleFactor
    if posX1 > screenWidth /2  then
        --若顶部已经超出屏幕，需要往下移一定高度
        offsetX = -(posX1 - screenWidth /2) / scaleFactor
    elseif posX2 < (-screenWidth /2)  then
        --若底部已经超出屏幕，需要往上移一定高度
        offsetX = -(posX2 + screenWidth /2) / scaleFactor
    end
    uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.bgTrans.anchoredPosition.x + offsetX,uiElemsBinder.bgTrans.anchoredPosition.y)

    uiElemsBinder.contentTxt2.text = i18NStr.task_tips_may_receive
    local imgTable = self:GetItemBgAndNum(type,task_type)
    for i=1,#imgTable do
        local data = imgTable[i]
        local prefab = FunctionUtil.newObject(self.uiElemsBinder.item,self.uiElemsBinder.itemRewardConent)
        prefab:SetActive(true)
        local elemsBinder = CommonHelper.GetUIElemBinder(prefab)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(data.itemBgAtlas, data.itemBgImg)
        if data.itemCfgIconPath then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(data.itemCfgIconPath)
        else
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(data.itemImgAtlas, data.itemImg)
        end
        elemsBinder.icon:SetNativeSize()
        elemsBinder.icon.gameObject.transform.localScale =  Vector3(data.scale, data.scale, 1)
    end
end

function M:GetItemBgAndNum(type,task_type)

    local imgTable

    if task_type == EnumDefine.TaskType.Daily then

        if type == 1 then
            imgTable =
            {
                [1] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_light",
                    scale = 0.6,
                    itemCfgIconPath = "icon_coin"
                }
            }
        elseif type == 2 then
            imgTable =
            {
                [1] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_light",
                    scale = 0.6,
                    itemCfgIconPath = "icon_coin"
                },
                [2] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_green",
                    scale = 0.5,
                    itemCfgIconPath = "common_icon_query"
                },
            }
        elseif type == 3 then
            imgTable =
            {
                [1] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_light",
                    scale = 0.6,
                    itemCfgIconPath = "icon_coin"
                },
                [2] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_green",
                    scale = 0.5,
                    itemCfgIconPath = "common_icon_query"
                },
                [3] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_blue",
                    scale = 0.5,
                    itemCfgIconPath = "common_icon_query"
                }
            }
        elseif type == 4 then
            imgTable =
            {
                [1] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_light",
                    scale = 0.6,
                    itemCfgIconPath = "icon_coin"
                },
                [2] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_blue",
                    scale = 0.5,
                    itemCfgIconPath = "common_icon_query"
                },
                [3] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_purple",
                    scale = 0.5,
                    itemCfgIconPath = "common_icon_query"
                }
            }
        end
    else 

        if type == 1 then
            imgTable =
            {
                [1] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_light",
                    scale = 0.6,
                    itemCfgIconPath = "icon_coin"
                },
                [2] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_green",
                    scale = 0.5,
                    itemCfgIconPath = "common_icon_query"   
                },  
            }
        elseif type == 2 then
            imgTable =
            {
                [1] = {itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                       itemBgImg = "common_frame_light",
                       scale = 0.6,
                       itemCfgIconPath = "icon_coin"
                },
                [2] = {itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                       itemBgImg = "common_frame_blue",
                       scale = 0.5,
                       itemCfgIconPath = "common_icon_query"
                },
            }
        elseif type == 3 then
            imgTable =
            {
                [1] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_light",
                    scale = 0.6,
                    itemCfgIconPath = "icon_coin"
                },
                [2] = {itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                       itemBgImg = "common_frame_purple",
                       scale = 0.5,
                       itemCfgIconPath = "common_icon_query"
                },
                [3] = {itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_yellow",
                    scale = 0.5,
                    itemCfgIconPath = "common_icon_query"
                },
            }
        elseif type == 4 then
            imgTable =
            {
                [1] = {
                    itemBgAtlas = EnumDefine.AtlasName.CommonWidget,
                    itemBgImg = "common_frame_light",
                    scale = 0.6,
                    itemCfgIconPath = "icon_10007"
                },
            }
        end
    
    end

    
    return imgTable
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.eventReaycastFilter.onPointEvent = function()
        self:Close()
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)

    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(NetEvt.onTipsClose)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

return M
