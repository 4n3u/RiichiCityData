--[[
    Copyright(c) HappyWoods
    Creator     : chase
    Date        : 2022/9/16 12:46:28
    Comment: 
]]
local M = class()
local Json = require "cjson"
--网络消息
local RSP = {}
NetEvt.respGetNewerTask = "respGetNewerTask";
NetEvt.respCollectNewerTasks = "respCollectNewerTasks";
NetEvt.respCollectNewerStep = "respCollectNewerStep";
NewerTask_State = {
	TaskLock = 0,--锁定
	TaskDoing = 1,--正在进行
	TaskFinish = 2,--已完成
	TaskCollected = 3,--已领取
}

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
    self.taskData = nil;
    self.specialToolId = 10023;--创造之灵物品ID
    Event.AddSelfListener(self, NetEvt.cmd_newer_task_finish, self.OnUpdateNewerTask)
end

--清理
function M:Release()
    _instance = nil
end

--[[
	任务更新
	{
	    "cmd": "cmd_newer_task_finish",
	    "data": {
	    	"taskIDs": ["xxx", "xxx"],
	    	"stepTasks": []
	  	}
	}
]]
function M:OnUpdateNewerTask( data )
	print("OnUpdateNewerTask ",Json.encode(data));
	if self.taskData == nil then
		self:getNewerTask();
	else
		if data.taskIDs ~= nil and data.taskIDs ~= Json.null then
			for taskIndex,id in ipairs(data.taskIDs) do
				for i,v in ipairs(self.taskData.days) do
					for index,task in ipairs(v.tasks) do
						if task.id == id then
							task.status = NewerTask_State.TaskFinish;
						end
					end
				end
			end
		end
	end
end

--公用方法
--%@modle_public_fun

--region-----------------------------------------REQ----------------------------
--[[
	{
    "code": 0,
    "data": {
        "activityID": 19001,
        "dayIndex": 0,
        "days": [
            {
                "endAt": 1663617600,
                "startAt": 1663531200,
                "tasks": [
                    {
                        "action": 3000,
                        "awards": [
                            {
                                "category": 0,
                                "count": 300,
                                "itemId": 10002
                            },
                            {
                                "category": 0,
                                "count": 1,
                                "itemId": 10007
                            }
                        ],
                        "count": 0,
                        "id": "114375927/0/3000",
                        "status": 1,
                        "targetCount": 1
                    },
                  ...
                ]
            },
            {
                "endAt": 1663704000,
                "startAt": 1663617600,
                "tasks": [
                    {
                        "action": 3000,
                        "awards": [
                            {
                                "category": 0,
                                "count": 300,
                                "itemId": 10002
                            },
                            {
                                "category": 0,
                                "count": 1,
                                "itemId": 10007
                            }
                        ],
                        "count": 0,
                        "id": "114375927/1/3000",
                        "status": 0,
                        "targetCount": 1
                    },
                    ...
                ]
            }
        ],
        "newerPoint": 0,
        "steps": [
            {
                "awards": [
                    {
                        "category": 0,
                        "count": 3,
                        "itemId": 11008
                    }
                ],
                "newerPoint": 20,
                "startDayIndex": 1,
                "status": 0
            },
            ...
        ]
    },
    "message": "ok"
}
]]
function M:getNewerTask()
    local data = {}
    HttpUtil.MjGamePost("activity/getNewerTask", data, RSP.respGetNewerTask, data);
end

function M:sortTask(tasks)
	table.sort( tasks, function (task1,task2)
		if task1.status == NewerTask_State.TaskFinish and task2.status ~= NewerTask_State.TaskFinish then
			return true;
		end
		if task1.status ~= NewerTask_State.TaskFinish and task2.status == NewerTask_State.TaskFinish then
			return false;
		end
		if task1.status ~= NewerTask_State.TaskFinish and task2.status ~= NewerTask_State.TaskFinish then
			if task1.status == NewerTask_State.TaskCollected and task2.status ~= NewerTask_State.TaskCollected then
				return false;
			end
			if task1.status ~= NewerTask_State.TaskCollected and task2.status == NewerTask_State.TaskCollected then
				return true;
			end

			if task1.status == NewerTask_State.TaskDoing and task2.status ~= NewerTask_State.TaskDoing then
				return true;
			end
			if task1.status ~= NewerTask_State.TaskDoing and task2.status == NewerTask_State.TaskDoing then
				return false;
			end
			
		end
		if task1.targetCount > task2.targetCount then
			return true;
		end
		return false;
	end);
end

function M:sortAllTask( ... )
	for i,v in ipairs(self.taskData.days) do
		if self.taskData.dayIndex+1 >= i then
			self:sortTask(v.tasks);
		end
	end
end

function M:updateTaskStatus( id,state )
	local _index = 0;
	for i,v in ipairs(self.taskData.days) do
		for index,task in ipairs(v.tasks) do
			if task.id == id then
				task.status = state;
				_index = i;
				break;
			end
		end
	end
	if self.taskData.days[_index] ~= nil then
		local tasks = self.taskData.days[_index].tasks;
		self:sortTask(tasks);
	end
end


function M:updateTaskData( data )
	for i,v in ipairs(data.taskIDs) do
		self:updateTaskStatus(v,NewerTask_State.TaskCollected);
	end
	self.taskData.newerPoint = data.afterNewerPoint;
	for i,v in ipairs(self.taskData.steps) do
		if v.status == NewerTask_State.TaskDoing and v.newerPoint <= self.taskData.newerPoint then
			v.status = NewerTask_State.TaskFinish;
		end
	end
end

function M:updateStepState( stepIndex )
	self.taskData.steps[stepIndex].status = NewerTask_State.TaskCollected;
end

function M:insertSpecialTool( ... )
	if self.taskData ~= nil then
		for i,v in ipairs(self.taskData.days) do
			for _index,task in ipairs(v.tasks) do
				local special = {itemId=self.specialToolId,category=0,count=task.newerPoint};
				table.insert(task.awards,1,special);
			end
		end
	end
end

function M:checkNewerTaskRedPoint( ... )
	if self.taskData ~= nil then
		for i,v in ipairs(self.taskData.days) do
			for index,task in ipairs(v.tasks) do
				if task.status == NewerTask_State.TaskFinish then
					return true;
				end
			end
		end
		for i,v in ipairs(self.taskData.steps) do
			if v.status == NewerTask_State.TaskFinish then
				return true;
			end
		end
	end
	return false;
end


function M:getDayIndexCanCollect( ... )
	if self.taskData ~= nil then
		for i,v in ipairs(self.taskData.days) do
			for index,task in ipairs(v.tasks) do
				if task.status == NewerTask_State.TaskFinish then
					return i;
				end
			end
		end
	end
	return -1;
end

function M:getDaysRedPointState( ... )
	local daysState = {};
	if self.taskData ~= nil then
		for i,v in ipairs(self.taskData.days) do
			local find = false;
			for index,task in ipairs(v.tasks) do
				if find == false then
					if task.status == NewerTask_State.TaskFinish then
						find = true;
						daysState[i] = true;
					end
				end
			end
		end
	end
	return daysState;
end

--[[
{
    "code": 0,
    "data": [
      {
        "taskIDs": ["xxx"],
        "incNewerPoint": 10,
        "afterNewerPoint": 15
      }
    ],
    "message": "ok"
}
]]
function M:collectNewerTasks(taskIDs)
    local data = {taskIDs=taskIDs}
    HttpUtil.MjGamePost("activity/collectNewerTasks", data, RSP.respCollectNewerTasks, data);
end

--[[
{
    "code": 0,
    "data": true,
    "message": "ok"
}
]]
function M:collectNewerStep(stepIndex)
    local data = {stepIndex=stepIndex}
    HttpUtil.MjGamePost("activity/collectNewerStep", data, RSP.respCollectNewerStep, data);
end
--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.respGetNewerTask(  data, req_data  )
	--print("respGetNewerTask ",Json.encode(data),Json.encode(req_data));
	if _instance ~= nil then
		_instance.taskData = data.data;
		_instance:insertSpecialTool();
		_instance.taskData.startTime = os.time();
		_instance:sortAllTask();
		Event.Brocast(NetEvt.respGetNewerTask, data.data, req_data);
	end
end

function RSP.respCollectNewerTasks(  data, req_data  )
	print("respCollectNewerTasks ",Json.encode(data),Json.encode(req_data));
	Event.Brocast(NetEvt.respCollectNewerTasks, data.data, req_data);
end

function RSP.respCollectNewerStep(  data, req_data  )
	print("respCollectNewerStep ",Json.encode(data),Json.encode(req_data));
	Event.Brocast(NetEvt.respCollectNewerStep, data.data, req_data);
end
--endregion--------------------------------------RSP----------------------------
return M
