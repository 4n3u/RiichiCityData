local setmetatable = setmetatable
local UpdateBeat = UpdateBeat
local CoUpdateBeat = CoUpdateBeat
local Time = Time

TimerEx = {}

local TimerEx = TimerEx
local mt = {__index = TimerEx}

--scale false 采用deltaTime计时，true 采用 unscaledDeltaTime计时
function TimerEx.New(obj, func, duration, loop, scale)
	scale = scale or false and true	
	loop = loop or 1
	return setmetatable({obj = obj, func = func, duration = duration, time = duration, loop = loop, scale = scale, running = false}, mt)	
end

function TimerEx:Start()
	self.running = true

	if not self.handle then
		self.handle = UpdateBeat:CreateListener(self.Update, self)
	end

	UpdateBeat:AddListener(self.handle)	
end

function TimerEx:Reset(obj, func, duration, loop, scale)
	self.duration 	= duration
	self.loop		= loop or 1
    self.scale		= scale
    self.obj        = obj
	self.func		= func
	self.time		= duration		
end

function TimerEx:Stop()
	self.running = false

	if self.handle then
		UpdateBeat:RemoveListener(self.handle)	
	end
end

function TimerEx:Update()
	if not self.running then
		return
	end

	local delta = self.scale and Time.deltaTime or Time.unscaledDeltaTime	
	self.time = self.time - delta
	
	if self.time <= 0 then
		self.func(self.obj)
		
		if self.loop > 0 then
			self.loop = self.loop - 1
			self.time = self.time + self.duration
		end
		
		if self.loop == 0 then
			self:Stop()
		elseif self.loop < 0 then
			self.time = self.time + self.duration
		end
	end
end