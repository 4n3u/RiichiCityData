local UIListView = require "UIView.Common.UIListView"

local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(handler,memupGo, select_idx, names, on_select_cb, params)
    local elemsBinder = CommonHelper.GetUIElemBinder(memupGo)
    self.uiElemsBinder = elemsBinder
    self.handler = handler
    self.is_selecting = false
    self.hourListView = UIListView.new(self.uiElemsBinder.hourListView, self.OnInitListViewItem, self.OnUpdateListViewItem, self)
    self.minListView = UIListView.new(self.uiElemsBinder.minListView, self.OnInitListViewItem, self.OnUpdateListViewItem, self)
    self.hourListView:SetOnScrolling(self.OnScrollingHour)
    self.minListView:SetOnScrolling(self.OnScrollingMin)

    self.uiElemsBinder.dropDownList:SetActive(false)

    UITools.AddSelfClickHandle(self, memupGo, self.OnClickMemuGo)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.eventMask, self.OnClickEventMask)
end

function M:SetData(backHandler,curHour,curMin,hourDatas,minDatas)
    self.backHandler = backHandler
    self.curHour = curHour or 0
    self.curMin = curMin or 0
    self.hourDatas = hourDatas
    if hourDatas == nil then
        self.hourDatas = {}
        for i=0,23 do
            table.insert(self.hourDatas,i)
        end
    end
    self.minDatas = minDatas
    if minDatas == nil then
        self.minDatas = {}
        for i=0,59 do
            table.insert(self.minDatas,i)
        end
    end
    self.hourListView:UpdateListData(self.hourDatas)
    self.minListView:UpdateListData(self.minDatas)
    self:RefreshUI()
end

function M:OnClickMemuGo()
    self.is_selecting = true
    self:RefreshUI()

end

function M:OnClickEventMask()
    self.is_selecting = false
    self:RefreshUI()
    if self.backHandler then
        self.backHandler(self.uiElemsBinder.resultText.text,self.curHour,self.curMin)
    end
end

function M:RefreshUI()
    self.uiElemsBinder.dropDownList:SetActive(self.is_selecting)
    self:SetResultText()
end

function M:SetResultText()
    local hourText = tostring(self.curHour)
    if self.curHour and self.curHour < 10 then
        hourText = "0"..hourText
    end
    local minText = tostring(self.curMin)
    if self.curMin and self.curMin < 10 then
        minText = "0"..minText
    end
    self.uiElemsBinder.resultText.text = hourText..":"..minText
end

function M:OnScrollingHour()
    self:OnScrolling(true)
end

function M:OnScrollingMin()
    self:OnScrolling()
end


function M:OnScrolling(isHour)
    local listView = isHour and self.hourListView or self.minListView
    if listView ~= nil and listView.item_go_2_data ~= nil then
        local maxDis = 140
        local total = 0
        local objList = {}
        local maxAlpha = 0
        local maxDataIndex = 0
        for obj,data in pairs(listView.item_go_2_data) do
            if obj ~= nil then
                total = total + 1
                local rect = obj.transform
                local _dis = math.abs(rect.localPosition.y)
                local alpha = Mathf.Lerp(1, 0, _dis/maxDis)
                local color = data.elemsBinder.text.color
                color.a = alpha
                data.elemsBinder.text.color = color
                local numText = tonumber(data.elemsBinder.text.text)
                --splitStr = splitStr:match("^[0]*(.-)[%s]*$")
                table.insert(objList,{obj=rect,alpha = alpha,elemsBinder=data.elemsBinder,dataIndex = numText})
                if alpha > maxAlpha then
                    maxAlpha = alpha
                    maxDataIndex = numText
                end
            end
        end
        for k,data in pairs(objList) do
            local color = data.elemsBinder.text.color
            if maxDataIndex == data.dataIndex then
                data.elemsBinder.text.color = Color.New(1, 1, 1, color.a)
                if isHour then
                    self.curHour = data.dataIndex
                else
                    self.curMin = data.dataIndex
                end
            else
                data.elemsBinder.text.color = Color.New(118 / 255, 143 / 255, 164 / 255, color.a)
            end
        end
    end
end


function M:OnInitListViewItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    --UITools.AddSelfClickHandleSafe(self, elemsBinder.receivedBtn.gameObject, self.OnClickReceivedBtn, item_info)
    return item_info
end

function M:OnUpdateListViewItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    local data = itemData
    local textName = tostring(data)
    if data and data < 10 then
        textName = "0"..textName
    end
    elemsBinder.text.text = textName
end

function M:GetCurData()
    return self.curHour,self.curMin
end

return M