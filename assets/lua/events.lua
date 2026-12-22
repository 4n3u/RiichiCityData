--[[
Auth:Chiuan
like Unity Brocast Event System in lua.
]]

local EventLib = require "eventlib"

local Event = {}
local events = {}

function Event.AddListener(event, handler)
	if not event or type(event) ~= "string" then
		error("event parameter in addlistener function has to be string, " .. type(event) .. " not right.")
	end
	if not handler or type(handler) ~= "function" then
		error("handler parameter in addlistener function has to be function, " .. type(handler) .. " not right")
	end
	local handles = events[event]
	if handles == nil then
		handles = {}
		events[event] = handles
	end
	handles[handler] = handler
end

function Event.Brocast(event, ...)
	local handles = events[event]
	if not handles then
		--logWarn("brocast has no event %s", event)
		return
	end

	for _, v in pairs(handles) do
		v(...)
	end
end

function Event.RemoveListener(event, handler)
	if handler == nil then
		logError("RemoveListener handler is nil %s", event)
		return
	end

	local handles = events[event]
	if handles == nil then
		return
	end

	--置nil释放
	handles[handler] = nil
	if next(handles) == nil then
		events[event] = nil
	end
end


--获取带:方法的方法
local function GetSelfFunc(self, func)
    if func ~= nil then
        local ret_fun = function(...)
            func(self, ...)
        end

        return ret_fun
	end
	logError("GetSelfFunc func is nil")
end

function Event.AddSelfListener(self, evt, func)
    if self.event_funcs == nil then
        self.event_funcs = {}
    end

    if self.event_funcs[evt] ~= nil then
        logError("AddSelfListener evt %s already exist", evt)
        return
    end

    local ret_fun = GetSelfFunc(self, func)
    Event.AddListener(evt, ret_fun)
    
    self.event_funcs[evt] = ret_fun
end

function Event.RemoveSelfListener(self)
	if self.event_funcs == nil then
		return
	end

	for evt, func in pairs(self.event_funcs) do
		Event.RemoveListener(evt, func)
	end

	self.event_funcs = nil
end

return Event