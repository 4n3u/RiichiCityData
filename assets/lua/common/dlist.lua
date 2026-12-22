local m = {}

local get_mt = function()
	local mt = {}

	mt.list = {}
	mt.startIdx = 0
	mt.endIdx = 0

	function mt.__index(t, key)
		return mt[key] or mt.list[mt.startIdx + key]
	end

	function mt.__newindex(t, key, value)
		key = key + mt.startIdx
		if mt.list[key] then
			mt.list[key] = value
		end
	end

	-------------- lua 5.2之后才支持 ----------------
	function mt.__pairs(t)
		return mt.pairs_func, t, nil
	end

	function mt.pairs_func(t, key)
		return next(mt.list, key)
	end

	function mt.__len(t)
		return mt.len()
	end
	------------------------------------------------

	function mt.len()
		return mt.endIdx - mt.startIdx
	end

	function mt.pushFront(value)
		mt.list[mt.startIdx] = value
		mt.startIdx = mt.startIdx - 1
	end

	function mt.pushBack(value)
		mt.endIdx = mt.endIdx + 1
		mt.list[mt.endIdx] = value
	end

	function mt.popFront()
		if mt.endIdx <= mt.startIdx then
			return nil
		end

		mt.startIdx = mt.startIdx + 1
		local value = mt.list[mt.startIdx]
		mt.list[mt.startIdx] = nil
		return value
	end

	function mt.popBack()
		if mt.endIdx <= mt.startIdx then
			return nil
		end

		local value = mt.list[mt.endIdx]
		mt.list[mt.endIdx] = nil
		mt.endIdx = mt.endIdx - 1
		return value
	end

	function mt.peekFront()
		return mt.list[mt.startIdx + 1]
	end

	function mt.peekBack()
		return mt.list[mt.endIdx]
	end

	function mt.isEmpty()
		return mt.len() <= 0
	end

	function mt.clear()
		mt.list = {}
		mt.startIdx = 0
		mt.endIdx = 0
	end

	mt.__mode = "kv"

	return mt
end

function m.new()
	local dl = {}
	setmetatable(dl, get_mt())
	return dl
end

m.New = m.new

return m