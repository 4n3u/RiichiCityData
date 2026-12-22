---@class EmoticonsPlayCmp
local M = class()

local cache_vec3 = Vector3.New(0,0,0)

function M:ctor(data,parent,uiResLoaderCmptCache,type,pos)
    --self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.actionBackFun = function(trarck)
        self:OnActionBackFun(trarck) end
    self:Init(data,parent,uiResLoaderCmptCache,type,pos)
end

function M:Init(data,parent,uiResLoaderCmptCache,type,pos)
    self.type = type
    self.pos = pos
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.data     = data
    self.parent      = parent
    local emoticonsPrefab = self.uiResLoaderCmptCache:LoadPrefab(EResType.Emoticons, EResType.Emoticons .. "_" .. self.data.atlas_name)
    local emoticonsGo = FunctionUtil.newObject(emoticonsPrefab, self.parent)
    self.go          = emoticonsGo
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton
    self.go.transform.parent = parent
    self.go.transform.localPosition = cache_vec3:Set(0,0,0)
    self:SetEmotionsBgPos()
end

function M:SetEmotionsBgPos()
    if self.type == EnumDefine.EmoticonType.RoleInfo then
        self.elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewInfo", "chess_frame_emoticons_0")
        self.elemsBinder.bg:SetNativeSize()
        self.elemsBinder.emoticonRect.localPosition = cache_vec3:Set(0,0,0)
        self.elemsBinder.emoticonRect.localScale = cache_vec3:Set(1,1,1)
        --self.elemsBinder.bg.transform.localRotation = Quaternion.Euler(0, 0, 0)
    elseif self.type == EnumDefine.EmoticonType.Room then
        self.elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomUI", "Inning_frame_dialog_emoticons")
        self.elemsBinder.emoticonRect.localPosition = cache_vec3:Set(-10,-10,0)
        self.elemsBinder.emoticonRect.localScale = cache_vec3:Set(0.8,0.8,1)
        local rotation
        local pos = self.pos
        if pos == 1 or pos == 4 then
            rotation = Quaternion.Euler(0, 180, 0)
            self.elemsBinder.bg.transform.localPosition = cache_vec3:Set(-15.7,-11.5,0)
        elseif pos == 2 or pos == 3 then
            rotation = Quaternion.Euler(0, 0, 0)
            self.elemsBinder.bg.transform.localPosition = cache_vec3:Set(5.1,-11.5,0)
        end
        self.elemsBinder.bg.transform.localRotation = rotation
        self.elemsBinder.bg:SetNativeSize()
    end
end

function M:Paly(loop)
    if self.data == nil then
        logError("emotions data is nil !")
        return
    end

    if loop == nil then
        loop = false
    end

    local animationName = self.data.name
    --local actionData = self.data.anim_info
    self.skeleton.AnimationState:ClearTracks()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.actionBackFun
    log("the animationName is %s",animationName)
    self.skeleton.AnimationState:SetAnimation(0,animationName,loop)
    self.skeleton.AnimationState:Update(0)
    local time = FunctionUtil.GetSpineAnimationDuration2(self.skeleton.AnimationState,animationName)
    if not loop then
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.actionBackFun
        self.skeleton.AnimationState.Complete = Complete
    end   
    return time
end


function M:SetClubDisplay()
   local elemsBinder = self.elemsBinder
   if elemsBinder.bg then
      elemsBinder.bg.gameObject:SetActive(false)
   end
   local maskImg = self.go.transform:Find("emotionsRect/maskImg")
   if maskImg then
      maskImg.gameObject:SetActive(false)
   end
end


function M:OnActionBackFun()
    self:OnActionEnd()
end

function M:OnActionEnd()
    if self.skeleton then
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete - self.actionBackFun
        self.skeleton.AnimationState.Complete = Complete
    end
    self:Destroy()
end

function M:Set()
    
end

function M:Destroy()
    --Event.RemoveSelfListener(self)
    if self.go then
        FunctionUtil.destroy(self.go)
    end
    self.go                      = nil
    self.parent                  = nil
    self.skeleton                = nil
    self.data                    = nil
    self.elemsBinder             = nil
end
return M