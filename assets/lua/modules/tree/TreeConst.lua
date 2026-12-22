TreeConst = {}

TreeConst.TreeStatus = {
	None =  1,
	Pause = 2,
	Disabled = 3,
	Active = 4,
}

TreeConst.TaskStatus = {
	Inactive = 1,
	Failure = 2,
	Success = 3,
	Running = 4,
}

TreeConst.AbortType = {
	None = 0,
	Self = 1,
	LowerPriority = 2,
	Both = 3,
}

TreeConst.Empty = "None"

TreeConst.CompareType = {
	EQU = 1, -- 等于
	NEQ = 2, -- 不等于
	LSS = 3, -- 小于
	LEQ = 4, -- 小于等于
	GTR = 5, -- 大于
	GEQ = 6, -- 大于等于
}