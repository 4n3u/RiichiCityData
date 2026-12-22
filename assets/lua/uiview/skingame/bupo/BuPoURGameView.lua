--[[
    Copyright(c) HappyWoods
    Creator     : dylan
    Date        : 2024/11/13 14:47:37
    Comment     : 不破UR皮肤游戏
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


local GameCfg = {
    [1] = {
        [1] = {
            maxLength = 4,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 1, y = 4},
                    point2 = {x = 4, y = 4},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 1, y = 3},
                    point2 = {x = 4, y = 3},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 1, y = 2},
                    point2 = {x = 4, y = 1},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 1, y = 1},
                    point2 = {x = 3, y = 1},
                },
            }
        }
    },
    [2] = {
        [1] = {
            maxLength = 5,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 1, y = 4},
                    point2 = {x = 5, y = 5},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 2, y = 4},
                    point2 = {x = 5, y = 3},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 1, y = 3},
                    point2 = {x = 4, y = 1},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 2, y = 2},
                    point2 = {x = 5, y = 1},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 2, y = 3},
                    point2 = {x = 4, y = 3},
                }
            }
        },
        [2] = {
            maxLength = 5,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 4, y = 5},
                    point2 = {x = 5, y = 1},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 2, y = 1},
                    point2 = {x = 4, y = 4},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 1, y = 3},
                    point2 = {x = 3, y = 5},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 1, y = 1},
                    point2 = {x = 2, y = 4},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 3, y = 2},
                    point2 = {x = 3, y = 4},
                }
            }
        },
        [3] = {
            maxLength = 5,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 1, y = 1},
                    point2 = {x = 5, y = 2},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 1, y = 2},
                    point2 = {x = 3, y = 3},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 3, y = 5},
                    point2 = {x = 5, y = 3},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 1, y = 5},
                    point2 = {x = 4, y = 2},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 1, y = 4},
                    point2 = {x = 2, y = 3},
                }
            }
        }
    },
    [3] = {
        [1] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 2, y = 2},
                    point2 = {x = 5, y = 5},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 5, y = 1},
                    point2 = {x = 6, y = 5},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 2, y = 3},
                    point2 = {x = 4, y = 4},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 3, y = 6},
                    point2 = {x = 5, y = 2},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 2, y = 5},
                    point2 = {x = 6, y = 6},
                }
            }
        },
        [2] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 1, y = 5},
                    point2 = {x = 6, y = 1},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 2, y = 3},
                    point2 = {x = 1, y = 4},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 1, y = 1},
                    point2 = {x = 2, y = 4},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 2, y = 1},
                    point2 = {x = 4, y = 4},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 6, y = 2},
                    point2 = {x = 1, y = 6},
                }
            }
        },
        [3] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 2, y = 2},
                    point2 = {x = 6, y = 3},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 6, y = 1},
                    point2 = {x = 1, y = 2},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 2, y = 4},
                    point2 = {x = 6, y = 4},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 2, y = 5},
                    point2 = {x = 5, y = 5},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 5, y = 3},
                    point2 = {x = 6, y = 5},
                }
            }
        }
    },
    [4] = {
        [1] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 1, y = 6},
                    point2 = {x = 5, y = 4},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 3, y = 6},
                    point2 = {x = 6, y = 4},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 2, y = 2},
                    point2 = {x = 6, y = 3},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 1, y = 1},
                    point2 = {x = 5, y = 3},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 4, y = 3},
                    point2 = {x = 1, y = 5},
                }
            }
        },
        [2] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 5, y = 2},
                    point2 = {x = 6, y = 5},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 2, y = 2},
                    point2 = {x = 4, y = 4},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 3, y = 2},
                    point2 = {x = 4, y = 5},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 3, y = 3},
                    point2 = {x = 6, y = 4},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 1, y = 6},
                    point2 = {x = 6, y = 6},
                }
            }
        },
        [3] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 3, y = 5},
                    point2 = {x = 5, y = 2},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 6, y = 1},
                    point2 = {x = 1, y = 2},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 3, y = 6},
                    point2 = {x = 6, y = 2},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 3, y = 3},
                    point2 = {x = 2, y = 6},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 2, y = 2},
                    point2 = {x = 2, y = 5},
                }
            }
        },
        [4] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 3, y = 2},
                    point2 = {x = 6, y = 5},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 1, y = 1},
                    point2 = {x = 4, y = 6},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 3, y = 1},
                    point2 = {x = 5, y = 4},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 3, y = 3},
                    point2 = {x = 5, y = 2},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 2, y = 5},
                    point2 = {x = 6, y = 6},
                }
            }
        },
        [5] = {
            maxLength = 6,
            points = {
                [1] = {
                    pointType = 1,
                    point1 = {x = 2, y = 2},
                    point2 = {x = 6, y = 2},
                },
                [2] = {
                    pointType = 2,
                    point1 = {x = 2, y = 4},
                    point2 = {x = 5, y = 4},
                },
                [3] = {
                    pointType = 3,
                    point1 = {x = 3, y = 3},
                    point2 = {x = 6, y = 1},
                },
                [4] = {
                    pointType = 4,
                    point1 = {x = 4, y = 3},
                    point2 = {x = 1, y = 6},
                },
                [5] = {
                    pointType = 5,
                    point1 = {x = 1, y = 4},
                    point2 = {x = 5, y = 5},
                }
            }
        },
    },
}


-- 颜色类型枚举
local ColorType = {
    RED = 1,
    YELLOW = 2,
    BLUE = 3,
    GREEN = 4,
    PURPLE = 5
}

-- 方向枚举
local Direction = {
    NONE = 0,
    UP = 1,
    DOWN = 2,
    LEFT = 3,
    RIGHT = 4
}

-- 方向名称映射
local DirectionNames = {
    [Direction.UP] = "lineUp",
    [Direction.DOWN] = "lineDown",
    [Direction.LEFT] = "lineLeft",
    [Direction.RIGHT] = "lineRight"
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    -- 游戏状态
    self.isInDrag = false
    self.curDragPos = nil
    self.curMapMaxLength = 4
    self.curMapPassLine = 0
    self.curMapPassLineMax = 4
    self.curDifficulty = 1 --游戏难度
    self.maxDifficulty = 4 --最大游戏难度
    self.curDifficultyMaxLineNum = 1 --当前游戏难度最大连线数
    self.isLock = false --是否锁定 不允许操作

    -- 游戏数据
    self.gridSize = 4
    self.cellSize = nil
    self.linesMap = {}
    self.nodes = {}
    self.lines = {}
    self.activeLine = nil
    self.backupState = nil
    self.startNode = nil
    self.currentPath = {}

    self.curCheckerBoardDatas = {}  --棋盘数据

    self.passLevelMap = {}  --通关记录

    self.checkerBoardList4 = SimpleListView.new(uiElemsBinder.checkerBoard4, uiElemsBinder.item1, self.OnInitItem, self.OnUpdateItem, self)
    self.checkerBoardList5 = SimpleListView.new(uiElemsBinder.checkerBoard5, uiElemsBinder.item2, self.OnInitItem, self.OnUpdateItem, self)
    self.checkerBoardList6 = SimpleListView.new(uiElemsBinder.checkerBoard6, uiElemsBinder.item3, self.OnInitItem, self.OnUpdateItem, self)

    UpdateBeat:Add(self.OnUpdate, self)

    -- 初始化游戏
    self:InitializeGame()
end

function M:InitializeGame()
    -- 初始化棋盘，创建节点（根据配置）
    self:InitializeBoard()
end

function M:OnShow()
    --self.uiElemsBinder.animRoot:SetActive(true)
    --self.uiElemsBinder.panelRoot:Play("")
    self.uiElemsBinder.panelRoot:Play("BuPoURGame_Into",0,0)
    Event.Brocast(InternalEvt.bupoUrGameEnter)
    Event.Brocast(InternalEvt.hide_hall_vice_role,true)
    self:PlayActBGM()
end

function M:PlayActBGM()
    local bg_name = "bgm_skin_1002206"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("clothdraw", bg_name, SoundType.back, true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.resetBtn, self.OnClickResetBtn)
    UITools.AddSelfPointerDown(self, uiElemsBinder.clickLayout.gameObject, self.OnPointEventBtnDown)
    UITools.AddSelfPointerUp(self, uiElemsBinder.clickLayout.gameObject, self.OnPointEventBtnUp)

    Event.AddSelfListener(self, InternalEvt.bupoUrNextLevel, self.OnBuPoUrNextLevel)
    Event.AddSelfListener(self, InternalEvt.bupoUrGameHide, self.OnBuPoUrGameHide)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnBuPoUrNextLevel()
    self.curDifficulty = self.curDifficulty + 1
    if self.curDifficulty >= 5 then
        return
    end
    self.uiElemsBinder.panelRoot:Play("BuPoURGame_Switch",0,0)
    self.isLock = false
    self:InitializeBoard()
end

function M:OnBuPoUrGameHide()
    --self.uiElemsBinder.animRoot:SetActive(false)
    self.uiElemsBinder.panelRoot:Play("BuPoURGame_Close",0,0)
end

---@class CheckerBoardData
---@field x number
---@field y number
---@field nodeColorType number 有值代表是起始结点
---@field lineColorType number 有值代表是有颜色的变色结点
---@field lastDirection number
---@field nextDirection number
---@field isConnected boolean 是否已经被链接（起始结点用）

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder

end

---@param data CheckerBoardData
function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.nodeColorType then
        --起始结点处理
        elemsBinder.nodeGo:SetActive(true)
        elemsBinder.lineGo:SetActive(false)
        if data.isConnected then
            elemsBinder.lightBg.gameObject:SetActive(true)
            elemsBinder.lightBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoURGame", "gezi_"..data.nodeColorType)
            elemsBinder.nodeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoURGame", "fuwen_jihuo_"..data.nodeColorType)
        else
            elemsBinder.lightBg.gameObject:SetActive(false)
            elemsBinder.nodeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoURGame", "fuwen_weijihuo_"..data.nodeColorType)
        end
        elemsBinder.nodeImg:SetNativeSize()
    elseif data.lineColorType then
        elemsBinder.nodeGo:SetActive(false)
        elemsBinder.lineGo:SetActive(true)
        elemsBinder.lightBg.gameObject:SetActive(true)
        elemsBinder.activeBg.gameObject:SetActive(true)
        elemsBinder.lightBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoURGame", "gezi_"..data.lineColorType)
        elemsBinder.activeBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoURGame", "diwen_"..data.lineColorType)
        for i,lineImg in pairs(elemsBinder.directionImgList) do
            if data.lastDirection == i or data.nextDirection == i then
                lineImg.gameObject:SetActive(true)
                lineImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoURGame", "xian_"..data.lineColorType)
            else
                lineImg.gameObject:SetActive(false)
            end
        end
    else
        elemsBinder.lightBg.gameObject:SetActive(false)
        elemsBinder.nodeGo:SetActive(false)
        elemsBinder.activeBg.gameObject:SetActive(false)
        elemsBinder.lineGo:SetActive(true)
        for i,lineImg in pairs(elemsBinder.directionImgList) do
            lineImg.gameObject:SetActive(false)
        end
    end
end

function M:InitializeBoard()
    local curCfg
    for difficulty,cfgs in pairs(GameCfg) do
        if self.curDifficulty == difficulty then
            local index = math.random(1, #cfgs)
            curCfg = cfgs[index]
            break
        end
    end
    if curCfg == nil then
        logError("cfg not find!")
        return
    end
    self.curCfg = curCfg
    self.gridSize = curCfg.maxLength
    self.cellSize = (646 - (self.gridSize - 1) * 2) / self.gridSize
    self.curMapPassLineMax = #curCfg.points
    self.activeLine = nil
    self.nodes = {}
    self.curCheckerBoardDatas = {}
    self.linesMap = {}
    self.curDifficultyMaxLineNum = 1

    -- 激活4x4棋盘
    for i = 4, 6 do
        local board = self.uiElemsBinder["layout" .. i]
        if board then
            board.gameObject:SetActive(i == self.gridSize)
        end
    end

    for i, config in ipairs(curCfg.points) do
        self:CreateNode(config.point1.x, config.point1.y, config.pointType)
        self:CreateNode(config.point2.x, config.point2.y, config.pointType)
    end

    local nodeMap = {}
    for _, node in ipairs(self.nodes) do
        nodeMap[node.x .. "," .. node.y] = node
    end
    --创建格子数据

    for i=1,self.gridSize*self.gridSize do
        local checkerBoardData = {}
        local x,y = self:GetNodePos(i)
        checkerBoardData.y = y
        checkerBoardData.x = x
        local key = checkerBoardData.x .. "," .. checkerBoardData.y
        local node = nodeMap[key]
        if node then
            checkerBoardData.nodeColorType = nodeMap[key].colorType
            checkerBoardData.nodeLinked = false
        end
        checkerBoardData.lineDirection = Direction.NONE
        table.insert(self.curCheckerBoardDatas,checkerBoardData)
    end
    local boardList = self["checkerBoardList" .. self.gridSize]
    boardList:UpdateListData(self.curCheckerBoardDatas)
end

function M:GetNodePos(i)
    local x = ((i - 1) % self.gridSize) + 1
    local y = math.floor((i - 1) / self.gridSize) + 1
    return x,y
end

function M:CreateNode(x, y, colorType)
    self.nodes = self.nodes or {}
    local node = {
        x = x,
        y = y,
        colorType = colorType,
        isConnected = false,
        connectedLine = nil
    }
    table.insert(self.nodes,node)
    return node
end

-- 事件处理函数
function M:OnPointEventBtnDown(go,_,eventData)
    if self.isInDrag or self.isLock then return end

    local worldPos = eventData.position
    local gridPos = self:ScreenToGrid(worldPos)

    if gridPos then
        local node = self:GetNodeAt(gridPos.x, gridPos.y)
        if node then
            self:StartDrawing(node, worldPos)
            Event.Brocast(InternalEvt.bupoUrChanDou)
        else
            local clickLineColorType,clickLineIndex = self:GetActiveLine(gridPos.x, gridPos.y)
            if clickLineColorType and clickLineIndex then
                local line = self.linesMap[clickLineColorType]
                local startPos = line[1]
                local startNode = self:GetNodeAt(startPos.x, startPos.y)
                self:StartDrawing(startNode, worldPos,clickLineIndex)
            end
        end
    end
end

function M:OnPointEventBtnUp(go,_,eventData)
    if not self.isInDrag or self.isLock then return end
    if self.activeLine then
        if #self.activeLine.path == 1 then
            self.linesMap[self.activeLine.colorType] = nil
        else
            self.linesMap[self.activeLine.colorType] = self.activeLine.path
        end
    end
    self.activeLine = nil
    self.isInDrag = false
    self.curDragPos = nil
    self.startNode = nil
    self:UpdateLineDisplay()
end

function M:OnUpdate()
    if self.isInDrag and self.curDragPos then
        local mousePosition = csharp.Input.mousePosition
        --local b,curDragPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.clickLayout, mousePosition)
        self.curDragPos = mousePosition
        self:UpdateDrawing(self.curDragPos)
    end
end

function M:StartDrawing(node,curDragPos, clickLineIndex)
    if node == nil then
        logError("startNdoe is nil")
        return
    end
    SoundManager.Play(PrefsKey.bupour_game_click, SoundType.Voice)
    self.isInDrag = true
    self.startNode = node
    self.curDragPos = curDragPos

    local newPath
    if clickLineIndex then
        local path = self.linesMap[node.colorType] or {}
        for i=#path,clickLineIndex + 1 ,-1 do
            table.remove(path, i)
        end
        newPath = self.linesMap[node.colorType]

    else
        newPath = {{x = node.x, y = node.y}}
    end
    --清空这个点所连接的线
    self.linesMap[node.colorType] = nil

    -- 创建当前新连线
    self.activeLine = {
        startNode = node,
        path = newPath,
        colorType = node.colorType,
        isConnected = false
    }
    self:UpdateLineDisplay()
end

function M:UpdateDrawing(currentPos)
    if not self.isInDrag or not self.activeLine or self.isLock then return end

    self.curDragPos = currentPos
    local gridPos = self:ScreenToGrid(currentPos)
    if gridPos then
        if self.lastPos and self.lastPos.x == gridPos.x and self.lastPos.y == gridPos.y then
            return
        end
        local lastPos = self.activeLine.path[#self.activeLine.path]
        if lastPos.x ~= gridPos.x or lastPos.y ~= gridPos.y then
            -- 检查是否在已走过的路径上
            local existingIndex = self:GetPositionIndexInPath(gridPos, self.activeLine.path)
            if existingIndex > 0 then
                self:BacktrackToPosition(existingIndex)
            else
                -- 检查移动是否有效
                if self:IsValidMove(lastPos, gridPos) then
                    -- 检查是否与其他连线交叉,若有交叉那么打断这根连线
                    self:CheckLineCrossing(gridPos)

                    table.insert(self.activeLine.path, {x = gridPos.x, y = gridPos.y})
                    self:UpdateLineDisplay()

                    -- 检查是否到达同色节点
                    local node = self:GetNodeAt(gridPos.x, gridPos.y)
                    if node and node.colorType == self.startNode.colorType and node ~= self.startNode then
                        self:CompleteLine(node)
                    else
                        SoundManager.Play(PrefsKey.bupour_game_drag, SoundType.UI)
                    end
                end
            end
        end
        self.lastPos = gridPos
    end
end

function M:BacktrackToPosition(index)
    for i = #self.activeLine.path, index + 1, -1 do
        table.remove(self.activeLine.path, i)
    end
    self:UpdateLineDisplay()
end

function M:GetPositionIndexInPath(pos, path)
    for i, pathPos in ipairs(path) do
        if pathPos.x == pos.x and pathPos.y == pos.y then
            return i
        end
    end
    return 0
end

function M:IsValidMove(fromPos, toPos)
    --挪动到其他结点上面是无效的
    local node = self:GetNodeAt(toPos.x, toPos.y)
    if node and node.colorType ~= self.startNode.colorType then
        return false
    end
    --挪动超过一个单位无效
    local dx = math.abs(toPos.x - fromPos.x)
    local dy = math.abs(toPos.y - fromPos.y)
    return (dx == 1 and dy == 0) or (dx == 0 and dy == 1)
end

function M:CheckLineCrossing(toPos)
    for colorType, line in pairs(self.linesMap) do
        if colorType ~= self.activeLine.colorType then
            for i = 1, #line do
                local lineData = line[i]
                if lineData.x == toPos.x and lineData.y == toPos.y then
                    for i = #line, i, -1 do
                        table.remove(line, i)
                    end
                    --若是直接删得只剩一个起点了，那么彻底删掉吧
                    if #line == 1 then
                        self.linesMap[colorType] = nil
                    end
                    return
                end
            end
        end
    end
    return
end

function M:CompleteLine(endNode)
    self.linesMap[self.activeLine.colorType] = self.activeLine.path
    self.activeLine = nil
    self.isInDrag = false

    local curLine = self:GetCurLineNum()
    if curLine > self.curDifficultyMaxLineNum then
        self.curDifficultyMaxLineNum = curLine
    end
    --SoundManager.StopAudioByType(SoundType.UI)
    SoundManager.Play(PrefsKey.bupour_game_lined, SoundType.GameAct)
    if curLine >= self.curMapPassLineMax then
        --本难度通关
        self:OnLevelComplete()
    else
        local isPass = self:IsPassLevel(self.curDifficulty,self.curDifficultyMaxLineNum)
        if not isPass then
            self:SetPassLevel(self.curDifficulty,self.curDifficultyMaxLineNum)
        end
    end
end

function M:CreatLineData(linePath,i,pos,colorType)
    local lastDirection = Direction.NONE
    local nextDirection = Direction.NONE
    if linePath[i - 1] then
        lastDirection,nextDirection = self:GetLineDirections(linePath[i - 1], pos,linePath[i + 1])
    end
    local lineData = {}
    lineData.colorType = colorType
    lineData.lastDirection = lastDirection
    lineData.nextDirection = nextDirection
    return lineData
end

function M:UpdateLineDisplay()
    --创建格子数据
    local nodeMap = {}
    local nodeLinkMap = {}
    for _, node in ipairs(self.nodes) do
        nodeMap[node.x .. "," .. node.y] = node
    end
    local linePathMap = {}
    for colorType,line in pairs(self.linesMap) do
        for i,pos in pairs(line) do
            local key = pos.x .. "," .. pos.y
            linePathMap[key] = self:CreatLineData(line,i,pos,colorType)
        end
    end
    if self.activeLine and self.linesMap[self.activeLine.colorType] == nil then
        for i,pos in pairs(self.activeLine.path) do
            linePathMap[pos.x .. "," .. pos.y] = self:CreatLineData(self.activeLine.path,i,pos,self.activeLine.colorType)
        end
    end
    self.curCheckerBoardDatas = {}
    for i=1,self.gridSize*self.gridSize do
        ---@type CheckerBoardData
        local checkerBoardData = {}
        local x,y = self:GetNodePos(i)
        checkerBoardData.y = y
        checkerBoardData.x = x
        local key = checkerBoardData.x .. "," .. checkerBoardData.y
        local node = nodeMap[key]
        if node then
            checkerBoardData.nodeColorType = node.colorType
            checkerBoardData.isConnected = false
            local line = self.linesMap[node.colorType]
            if line == nil and self.activeLine and node.colorType == self.activeLine.colorType then
                line = self.activeLine.path
            end
            if line and #line > 0 then
                if (line[1].x == node.x and line[1].y == node.y) or (line[#line].x == node.x and line[#line].y == node.y) then
                    checkerBoardData.isConnected = true
                end
            end
        else
            local pathNodeData = linePathMap[key]
            if pathNodeData then
                checkerBoardData.lastDirection = pathNodeData.lastDirection
                checkerBoardData.nextDirection = pathNodeData.nextDirection
                checkerBoardData.lineColorType = pathNodeData.colorType
            end
        end
        table.insert(self.curCheckerBoardDatas,checkerBoardData)
    end
    local boardList = self["checkerBoardList" .. self.gridSize]
    boardList:UpdateListData(self.curCheckerBoardDatas)
end

function M:GetLineDirections(fromPos, curPos, nextPos)
    local lastDirection = self:GetDirection(curPos, fromPos)
    local nextDirection = self:GetDirection(curPos, nextPos)
    return lastDirection,nextDirection
end

function M:GetDirection(fromPos, toPos)
    if fromPos == nil or toPos == nil then
        return Direction.NONE
    end
    local dx = toPos.x - fromPos.x
    local dy = toPos.y - fromPos.y

    if dx == 1 and dy == 0 then return Direction.RIGHT
    elseif dx == -1 and dy == 0 then return Direction.LEFT
    elseif dx == 0 and dy == 1 then return Direction.UP
    elseif dx == 0 and dy == -1 then return Direction.DOWN
    else return Direction.NONE end
end

function M:ScreenToGrid(position)
    local rect = self.uiElemsBinder.clickLayout.rect
    local b,curDragPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.clickLayout, position)
    local localX = curDragPos.x
    local localY = curDragPos.y
    if localX >= 0 and localX <= rect.width and localY >= 0 and localY <= rect.height then
        local gridX = math.floor(localX / self.cellSize) + 1
        local gridY = math.floor(localY / self.cellSize) + 1
        if gridX >= 1 and gridX <= self.gridSize and gridY >= 1 and gridY <= self.gridSize then
            return {x = gridX, y = gridY}
        end
    end
    return nil
end

function M:GetCellIndex(x, y)
    return (self.gridSize - y) * self.gridSize + x
end

function M:GetNodeAt(x, y)
    for _, node in pairs(self.nodes) do
        if node.x == x and node.y == y then
            return node
        end
    end
    return nil
end

function M:GetActiveLine(x, y)
    for colorType, linePath in pairs(self.linesMap) do
        for i,pos in pairs(linePath) do
            if pos.x == x and pos.y == y then
                return colorType,i
            end
        end
    end
    return nil
end

function M:CheckWinCondition()
    local completeLineNum = 0
    for i,paths in pairs(self.linesMap) do
        local lastLineData = paths[#paths]
        local firstLineData = paths[1]
        if lastLineData and firstLineData then
            local firstNode = self:GetNodeAt(firstLineData.x,firstLineData.y)
            local lastNode = self:GetNodeAt(lastLineData.x,lastLineData.y)
            if firstNode and lastNode then
                completeLineNum = completeLineNum + 1
            end
        end
    end
    return completeLineNum >= self.curMapPassLineMax
end

function M:GetCurLineNum()
    local completeLineNum = 0
    for i,paths in pairs(self.linesMap) do
        local lastLineData = paths[#paths]
        local firstLineData = paths[1]
        if lastLineData and firstLineData then
            local firstNode = self:GetNodeAt(firstLineData.x,firstLineData.y)
            local lastNode = self:GetNodeAt(lastLineData.x,lastLineData.y)
            if firstNode and lastNode then
                completeLineNum = completeLineNum + 1
            end
        end
    end
    return completeLineNum
end

function M:CountCompletedLines()
    local count = 0
    for _, line in pairs(self.linesMap) do
        if line.isCompleted then
            count = count + 1
        end
    end
    return count
end

function M:OnLevelComplete()
    local audioStr
    local isPass = self:IsPassLevel(self.curDifficulty,self.curDifficultyMaxLineNum)
    if not isPass then
        audioStr = PrefsKey.bupour_game_pass_little
        self:SetPassLevel(self.curDifficulty,self.curDifficultyMaxLineNum,true)
    end
    self.isLock = true
    if self.curDifficulty == self.maxDifficulty then
        audioStr = PrefsKey.bupour_game_pass_all
        self:ShowVictory()
    end
    if audioStr then
        SoundManager.Play(audioStr, SoundType.FanType)
    end
end

function M:ShowVictory()
    -- 显示胜利界面
end

function M:IsPassLevel(difficulty,level)
    if self.passLevelMap[difficulty] == nil then
        self.passLevelMap[difficulty] = {}
    end
    return self.passLevelMap[difficulty][level]
end

function M:SetPassLevel(difficulty,level,isPass)
    if self.passLevelMap[difficulty] == nil then
        self.passLevelMap[difficulty] = {}
    end
    self.passLevelMap[difficulty][level] = true
    Event.Brocast(InternalEvt.bupoUrSkinChange,difficulty,level,isPass)
end

function M:OnClose()
    self.isClose = false
    GameHelper.PlayDefaultBGM()
    Event.Brocast(InternalEvt.skin_game_trigger)
    Event.Brocast(InternalEvt.hide_hall_vice_role)
    UpdateBeat:Remove(self.OnUpdate, self)
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickResetBtn()
    if self.isLock then
        return
    end
    self.linesMap = {}
    self.activeLine = nil
    self:UpdateLineDisplay()
end


function M:OnClickClose()
    if self.isClose then
        return
    end
    self.isClose = true
    Event.Brocast(InternalEvt.bupoUrGameExit)
    self.uiElemsBinder.panelRoot:Play("BuPoURGame_Close",0,0)
   --[[ self.uiElemsBinder.panelRoot:Play("BuPoURGame_Close",0,0)
    self:DelayClose(GameParam.NormalPopDelayTime)]]
    --self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
