UIScroll = {
    _content = nil,
    _contentrt = nil,
    _viewHeight = 0,
    _viewWidth = 0,
    _viewNum = 0,
    _spacing = 0,
    _ceilHeight = 0,
    _ceilWidth = 0,
    _joinType = nil,
    _scrollType = nil,
    _index = -1,
    _script
}

ScrollJoinType = {
    NONE = 0,
    JOIN_FORM_LEFT = 1,
    JOIN_FORM_RIGHT = 2,
    JOIN_FORM_STAGGER = 3
}

ScrollType = {
    VERTICAL = 1,
    HORIZONTAL = 2
}

--这句是重定义元表的索引，就是说有了这句，这个才是一个类。
UIScroll.__index = UIScroll

--构造体，构造体的名字是随便起的，习惯性改为New()
function UIScroll:New(go, scrpit, spacing, num, Viewport, scrolltype)
    -- warn("UIScroll:New")
    local self = {} --初始化self，如果没有这句，那么类所建立的对象改变，其他对象都会改变
    setmetatable(self, UIScroll) --将self的元表设定为Class
    self._obj = go
    if Viewport then
        self._content = go.transform:Find("Viewport/Grid")
        self._contentrt = go.transform:Find("Viewport/Grid").gameObject:GetComponent("RectTransform")
    else
        self._content = go.transform:Find("Grid")
        self._contentrt = go.transform:Find("Grid").gameObject:GetComponent("RectTransform")
    end

    self._sr = go:GetComponent("ScrollRect")
    local rt = go:GetComponent("RectTransform")
    local rc = rt.rect
    self._viewHeight = rc.height
    self._viewWidth = rc.width
    self._viewNum = num
    self._spacing = spacing
    self._showlist = {}
    self._list = {}
    --self._joinType = jointype or ScrollJoinType.NONE
    self._scrollType = scrolltype or ScrollType.VERTICAL
    self._script = scrpit
    self._index = -1
    self._prefab = nil --这个列表的元素只能由这个预置来创建，也就是列表元素只能单一样式
    self._extindex = -1
    self._refreshItemFunc = nil
    self._reglists = nil
    self._bottom = nil
    self._clickFunc = nil
    self._draglist = nil
    self.tweens = {}
    -- self._script:AddValueChange(self._obj, function ()
    -- 	self:SortScroll()
    -- end)

    UITools.AddScrollValueChange(
        self._obj,
        function()
            self:SortScroll()
        end
    )
    return self --返回自身
end

function UIScroll:refreshShowitem()
    for k, v in pairs(self._showlist) do
        local rt = v:GetComponent("RectTransform")
        local offsety = self:GetOffsetY(k)
        if self._scrollType == ScrollType.VERTICAL then
            rt.anchoredPosition = Vector2.New(0, -offsety)
        else
            rt.anchoredPosition = Vector2.New(offsety, 0)
        end

        if not self._refreshItemFunc then
            return warn("refresh item functions is nil")
        end
        self._refreshItemFunc(v, self._list[k], k == self._extindex)
    end
end

function UIScroll:adjustsize()
    local num = #self._list
    if self._scrollType == ScrollType.VERTICAL then
        local height = num * self._ceilHeight + (num + 1) * self._spacing + self._extheight
        self._contentrt.sizeDelta = Vector2.New(self._viewWidth, height)
        if self._bottom then
            if height > self._viewHeight then
                local pos = self._contentrt.localPosition
                pos.y = height - self._viewHeight
                self._contentrt.localPosition = pos
            end
        end
    else
        local height = num * self._ceilWidth + (num + 1) * self._spacing + self._extheight
        self._contentrt.sizeDelta = Vector2.New(height, self._viewHeight)
        if self._bottom then
            if height > self._viewHeight then
                local pos = self._contentrt.localPosition
                pos.x = height - self._viewWidth
                self._contentrt.localPosition = pos
            end
        end
    end

    -- self:refreshShowitem()
end

function UIScroll:FindChild(go, name)
    local btn = go.transform
    if name ~= "" then
        for part in string.gmatch(name, "([^%/]+)%.?") do
            btn = btn:Find(part)
        end
    end

    return btn.gameObject
end

function UIScroll:BindScrollItem(prefab, refreshfunc, reglist, clickFunc, draglist)
    if not prefab then
    --warn("BindScrollItem fail!! prefab is nil")
    end
    self._prefab = prefab
    local rt = prefab:GetComponent("RectTransform")
    local size = rt.sizeDelta
    self._ceilHeight = size.y
    self._ceilWidth = size.x
    self._refreshItemFunc = refreshfunc
    self._reglists = reglist
    self._clickFunc = clickFunc
    self._draglist = draglist
end

function UIScroll:CreateItem(i)
    if not self._prefab then
        return warn("create item failure")
    end
    local go = newObject(self._prefab)
    if go then
        go.name = tostring(i)
        go.transform:SetParent(self._content.transform)
        go.transform.localScale = Vector3.one
        go.transform.localPosition = Vector3.zero
        go.gameObject:SetActive(true)

        local offsety = self:GetOffsetY(i)
        local rt = go:GetComponent("RectTransform")
        if self._scrollType == ScrollType.VERTICAL then
            rt.anchoredPosition = Vector2.New(0, -offsety)
        else
            rt.anchoredPosition = Vector2.New(offsety, 0)
        end

        if self._reglists then
            for k, v in pairs(self._reglists) do
                local obj = self:FindChild(go, k)
                UITools.AddClick(obj, v)
            end
        end
        if self._clickFunc then
            UITools.AddClick(go, self._clickFunc)
        end
        if self._draglist then
            for k, v in pairs(self._draglist) do
                local obj = self:FindChild(go, k)
                UITools.AddBeginDrags(obj, v.beginDrag, true, v.root)
                UITools.AddDrags(obj, v.drag, v.teamName)
                UITools.AddEndDrag(obj, v.endDrag)
                --self._script:AddClick(obj, v)
            end
        end
    end
    return go
end

function UIScroll:AddItem(list)
    -- warn("UIScroll:AddItem")
    -- table.insert(self._list, iteminfo)
    self._list = {}
    self._list = list
end

function UIScroll:DelItem(i)
    table.remove(self._list, i)
end

function UIScroll:SetBottom(bottom)
    self._bottom = bottom
end

function UIScroll:ItemExtend(idx, height)
    self._extindex = self._extindex == idx and -1 or idx
    logError("UIScroll:ItemExtend" .. self._extindex)
    self._extheight = height and (height - self._ceilHeight) or 0
    self:adjustsize()
end

function UIScroll:GetPosIndex()
    local y = 0
    local index = 0
    if self._scrollType == ScrollType.VERTICAL then
        y = self._contentrt.anchoredPosition.y
        index =
            math.floor(
            (self._contentrt.anchoredPosition.y - (self._extheight or 0)) / (self._ceilHeight + self._spacing)
        ) + 1
        --log("index:"..index);
        return math.max(1, index)
    else
        y = self._contentrt.anchoredPosition.x
        index =
            math.floor(
            (self._contentrt.anchoredPosition.x - (self._extheight or 0)) / (self._ceilWidth + self._spacing)
        ) + 1
        return math.max(1, math.abs(index))
    end

    --print("anchoredPosition.y:"..self._contentrt.anchoredPosition.y.."  index:"..index);
end

function UIScroll:GetOffsetY(idx)
    local extent = (idx > self._extindex and self._extindex ~= -1) and self._extheight or 0
    local offset
    if self._scrollType == ScrollType.VERTICAL then
        offset = idx * self._spacing + (idx - 1) * self._ceilHeight + extent
    else
        offset = idx * self._spacing + (idx - 1) * self._ceilWidth + extent
    end

    return offset
end

function UIScroll:SortScroll()
    local index = self:GetPosIndex()
    if self._index ~= index and index >= 1 then
        local downward = self._index < index and true or false
        self._index = index
        local destroylist = self._freelist
        if not destroylist then
            destroylist = {}
            self._freelist = destroylist
        end
        local maxnum = #self._list
        for k, v in pairs(self._showlist) do
            if
                not (k >= index and k <= index + self._viewNum) and self._showlist[k] and
                    ((maxnum - index) >= self._viewNum)
             then
                self._showlist[k] = nil
                v:SetActive(false)
                table.insert(destroylist, {idx = k, obj = v})
            end
        end
        for i = index, index + self._viewNum do
            if i > 0 and i <= #self._list then
                local info = self._list[i]
                local go = self._showlist[i]
                if not go then
                    local tab = table.remove(destroylist, #destroylist)
                    if tab then
                        go = tab.obj
                        go.name = tostring(i)
                        go:SetActive(true)

                        local offsety = self:GetOffsetY(i)
                        -- log("index:"..index.." i:"..i.."  offset:"..offsety)
                        local rt = go:GetComponent("RectTransform")
                        if self._scrollType == ScrollType.VERTICAL then
                            rt.anchoredPosition = Vector2.New(0, -offsety)
                        else
                            rt.anchoredPosition = Vector2.New(offsety, 0)
                        end
                    end
                end
                if not go then
                    go = self:CreateItem(i).transform
                end
                go = go.gameObject
                if not self._refreshItemFunc then
                    logWarn("self._refreshItemFunc is nil")
                    break
                end
                self._refreshItemFunc(go, info, i == self._extindex)
                self._showlist[i] = go
            end
        end
    end
end

function UIScroll:ClearScroll()
    for k, v in pairs(self._showlist) do
        destroy(v)
    end
    if self._script ~= nil then
        self._script:ClearClick()
    end
    self._freelist = {}
    self._showlist = {}
    for i = 1, #self._showlist do
        table.insert(self._freelist, table.remove(self._showlist))
    end
    self._list = {}
    self._index = -1
    self._extindex = -1
    self._extheight = 0
end

function UIScroll:RequestScroll()
    -- warn("UIScroll:RequestScroll")
    self._index = -1
    self._extindex = -1
    self._extheight = 0
    self:adjustsize()
    self:SortScroll()
    -- self:refreshShowitem()
end

-- function UIScroll:JoinType()
-- 	if self._joinType == ScrollJoinType.NONE then
-- 		return
-- 	end
-- 	for k,v in pairs(self.tweens) do
-- 		if v then
-- 			DoTweenHelper.Kill(v)
-- 		end
-- 	end
-- 	local startx = 0
-- 	if self._joinType == ScrollJoinType.JOIN_FORM_LEFT then
-- 		startx = -720
-- 	elseif self._joinType == ScrollJoinType.JOIN_FORM_RIGHT then
-- 		startx = 720
-- 	end
-- 	if self._joinType == ScrollJoinType.JOIN_FORM_STAGGER then
-- 		local num = 1
-- 		for k, v in pairs(self._showlist) do
-- 			local pos = v.transform.localPosition
-- 			local x = (num % 2) == 0 and 720 or -720
-- 			table.insert(self.tweens,DoTweenHelper.Move(v, Vector3.New(x, pos.y, pos.z), EaseType.Linear, 0, function () end, false))
-- 			num = num + 1
-- 		end
-- 	else
-- 		for k, v in pairs(self._showlist) do
-- 			local pos = v.transform.localPosition
-- 			table.insert(self.tweens,DoTweenHelper.Move(v, Vector3.New(startx, pos.y, pos.z), EaseType.Linear, 0, function () end, false))
-- 		end
-- 	end

-- 	local idx = 0
-- 	-- loghjx("UIScroll:JoinType idx:%s",idx)
-- 	for k, v in pairs(self._showlist) do
-- 		local pos = v.transform.localPosition
-- 		idx = idx + 1
-- 		local time = (idx - 1) * 0.1
-- 		-- loghjx("idx:%s %s",idx,time)
-- 		table.insert(self.tweens,DoTweenHelper.Empty(0,time , function ()
-- 			-- logError(string.format("idx222:%s %s",idx,ServerTime.now()))
-- 			if v.gameObject then
-- 				table.insert(self.tweens,DoTweenHelper.Move(v, Vector3.New(0, pos.y, pos.z), EaseType.OutBack, 0.3, function () end, false))
-- 			end
-- 		end))
-- 	end
-- end
-- function UIScroll:ScrollAnim(tweens)
-- 	for i,go in ipairs(self._showlist) do
-- 		if go then
-- 			local reTime = (i - 1) * 0.15
-- 			local endPos = go.transform.localPosition
-- 			--go.gameObject:SetActive(false)
-- 			go.gameObject:GetComponent("CanvasGroup").alpha = 0
-- 			if self._scrollType == ScrollType.HORIZONTAL then
-- 				 go.transform.localPosition = Vector2.New(endPos.x + 80,endPos.y)
-- 			else
-- 				 go.transform.localPosition = Vector2.New(endPos.x,endPos.y - 80)
-- 			end
-- 		    table.insert(tweens, DoTweenHelper.Empty(0, reTime, function()
-- 		    	table.insert(tweens, DoTweenHelper.Number(0, 1, 0.15, function(x)
-- 		            go.gameObject:GetComponent("CanvasGroup").alpha = x
-- 		        end))
-- 			    table.insert(tweens, DoTweenHelper.Move( go.transform.gameObject, endPos, EaseType.Linear, 0.15, function()
-- 			    end ,false))
-- 		    end))
-- 		end
-- 	end
-- end
