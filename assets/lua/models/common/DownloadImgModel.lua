local Util = csharp.Util
local IsNil = FunctionUtil.IsNil
local coroutine = coroutine
local TableUtil = TableUtil
local DownloadImgModel = class()

function DownloadImgModel:Init()
    self.url2SprDict = {}
    self.url2CoDict = {}
    self.url2UIWidgetsDcit = {}
end

function DownloadImgModel:Release()
    for k, v in pairs(self.url2CoDict) do
        coroutine.stop(v)
    end

    self.url2SprDict = nil
    self.url2UIWidgetsDcit = nil
end

local function SetSprite(uiWidgetList, spr)
    if not uiWidgetList or not spr then
        return
    end

    for _, v in ipairs(uiWidgetList) do
        if v ~= nil and not IsNil(v[1]) then
            v[1].sprite = spr
            if v[2] ~= nil then
                v[1]:SetNativeSize()
            end
        end
    end
end

function DownloadImgModel:SetSpriteByUrl(uiWidget, url, isSetNativeSize)
    if url then
        local tmpUrlSpr = self.url2SprDict[url]

        if tmpUrlSpr then
            uiWidget.sprite = tmpUrlSpr
            if isSetNativeSize then
                uiWidget:SetNativeSize()
            end
            return
        end
    end

    for k, v in pairs(self.url2UIWidgetsDcit) do
        TableUtil.removeValue(v, uiWidget)
    end

    if not url then
        return
    end
    
    local tmpUIWidgetList = self.url2UIWidgetsDcit[url]

    if not tmpUIWidgetList then
        tmpUIWidgetList = {}
        self.url2UIWidgetsDcit[url] = tmpUIWidgetList
    end

    table.insert(tmpUIWidgetList, {uiWidget, isSetNativeSize})
    self:DownloadImage(url)
end

function DownloadImgModel:DownloadImage(url)
    if not url or self.url2SprDict[url] or self.url2CoDict[url] then
        return
    end

    local tmpCo = HttpUtil.DownloadImage(url, self, self.OnDownloadFinish, url)
    self.url2CoDict[url] = tmpCo
end

function DownloadImgModel:OnDownloadFinish(www, url)
    --local tmpURL = www.url
    local tmpURL = url
    self.url2CoDict[tmpURL] = nil

    if www.error == nil and www.texture then
        local tmpTex = Util.GeTexByData(www.bytes)
        local tmpSpr = Util.Texture2Sprite(tmpTex)
        self.url2SprDict[tmpURL] = tmpSpr

        SetSprite(self.url2UIWidgetsDcit[tmpURL], tmpSpr)
        self.url2UIWidgetsDcit[tmpURL] = {}
    else
        logError("下载图片失败 url -> %s", tmpURL)
    end
end



return DownloadImgModel