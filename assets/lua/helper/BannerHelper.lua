--Banner管理集合
BannerHelper = {}
local M = BannerHelper
local hall_permanent_configs = nil  --大厅常驻banner
local shop_permanent_configs = nil  --商城常驻banner
local ActivityType = EnumDefine.ActivityType

--整合礼包
local ZhengheActivityTypeToSpecialPackMap = {
    [ActivityType.SpecialPackBanner1] = EnumDefine.SpecialPackType.SpeedFastIntegrate,
    [ActivityType.SpecialPackBanner2] = EnumDefine.SpecialPackType.SpeedFastIntegrate,
    [ActivityType.SpecialPackBanner3] = EnumDefine.SpecialPackType.SpeedFastIntegrate,
    [ActivityType.SpecialPackBanner4] = EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate,
    [ActivityType.SpecialPackBanner5] = EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate,
}

--返回大厅展示的Banner
function M.GetHallShowBanner()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_list = activityModel:GetActivityList()
    local the_kv_configs = Configuration.hall_banner_config
    local show_banners = {}
    local has_yueka = false
    local has_push_banner = {}

    --限时banner
    for _, activity_data in ipairs(activity_list) do
        --活动id绑定
        local check_banner_by_id = the_kv_configs[activity_data.activityId]
        local push_data = nil
        if check_banner_by_id  then
            if activityModel:CheckActIsStart(activity_data) then
                push_data = check_banner_by_id
            end
        end
        --活动类型绑定
        if push_data == nil then
            local check_banner_by_type = the_kv_configs[activity_data.activityType]
            if check_banner_by_type then
                if activityModel:CheckActIsStart(activity_data) then
                    push_data = check_banner_by_type
                end
            end
        end

        --加入到banner中
        if push_data then
            push_data.activityType = activity_data.activityType
            table.insert(show_banners,push_data)
            has_push_banner[push_data.id] = true
        end

        if activity_data.activityType == EnumDefine.ActivityType.Vip then
            has_yueka = true
        end
    end

    if not has_yueka then
        local yue_ka_banner = the_kv_configs[15005]
        yue_ka_banner.activityType = EnumDefine.ActivityType.Vip
        table.insert(show_banners, yue_ka_banner)
        has_push_banner[yue_ka_banner.id] = true
    end

    --常驻?
    if hall_permanent_configs == nil then
        local permanents = {}
        for k,cfg in pairs(the_kv_configs or {}) do
            if cfg.permanent == 1 then
                table.insert(permanents,cfg)
            end
        end
        hall_permanent_configs = permanents
    end

    --加入常驻的banner
    for k,v in pairs(hall_permanent_configs or {}) do
        if has_push_banner[v.id] == nil then
            table.insert(show_banners,v)
            has_push_banner[v.id] = true
        end
    end

    --排序
    table.sort(show_banners,function (a,b)
        return a.banner_sort > b.banner_sort
    end)
    return show_banners
end

--返回商城展示的Banner
--is_show_double 是否双倍
--shop_data 商城数据
function M.GetShopShowBanner(is_show_double,shop_data)
     local show_banners = {}
     local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
     local activity_list_data = activityModel:GetActivityList()
     local srvTime = CommonHelper.GetCurrSrvTime()
     local the_kv_configs = Configuration.shop_banner_config
     local has_push_banner = {}

     --限时Banner
     for k,activity_data in pairs(activity_list_data or {}) do
         --活动id绑定
         local check_banner_by_id = the_kv_configs[activity_data.activityId]
         local push_data = nil
         --根据活动id判断
         if check_banner_by_id then
            push_data = check_banner_by_id
         end
         --根据活动type判断
         if push_data == nil then
            local check_banner_by_type = the_kv_configs[activity_data.activityType]
            push_data = check_banner_by_type
         end
         if push_data then
            local banner_push_data = TableUtil.CloneTable(push_data)
            --跳转到礼包的
            if push_data.router_func == "router_aim_specialpack" then
                local pack_type = push_data.params[2]
                local pack_data = activityModel:GetSpecialPackByType(pack_type)
                if pack_data then
                    if pack_data.expiredAt == 0 or srvTime < pack_data.expiredAt then
                        banner_push_data.startTime = activity_data.startTime
                        banner_push_data.endTime = activity_data.endTime
                        banner_push_data.activityId = activity_data.activityId
                        table.insert(show_banners,banner_push_data)
                    end
                end
            else
                --特殊处理
                banner_push_data.startTime = activity_data.startTime
                if activity_data.activityType == EnumDefine.ActivityType.ActAwStamp then
                    banner_push_data.endTime = 1728503999
                else
                    banner_push_data.endTime = activity_data.endTime
                end
                banner_push_data.activityId = activity_data.activityId
                table.insert(show_banners,banner_push_data)
            end
            has_push_banner[push_data.id] = true
         end
     end

     -- 新手礼包1
     local giftDataQM = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewGiftQM)
     local giftDataHN = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewGiftHN)
     if giftDataQM then
         if giftDataQM.expiredAt == 0 or srvTime < giftDataQM.expiredAt then
             table.insert(show_banners, the_kv_configs[90000])
             has_push_banner[90000] = true
         end
     end

    -- 新手礼包2
     if giftDataHN then
         if giftDataHN.expiredAt == 0 or srvTime < giftDataHN.expiredAt then
             table.insert(show_banners, the_kv_configs[90001])
             has_push_banner[90001] = true
         end
     end

     --整合礼包()
    --  for type,specialPackType in pairs(ZhengheActivityTypeToSpecialPackMap) do
    --      local giftData = activityModel:GetSpecialPackByType(specialPackType)
    --      if giftData then
    --          if giftData.expiredAt == 0 or srvTime < giftData.expiredAt then
    --              local target_data = the_kv_configs[type]
    --              local product_info = giftData.nestedGifts[1].discountGiftBagInfo[1]
    --              target_data.startTime = product_info.startTime
    --              target_data.endTime = product_info.endTime
    --              table.insert(show_banners, target_data)
    --              has_push_banner[target_data.id] = true
    --          end
    --      end
    --  end

     --双倍
     if is_show_double then
         table.insert(show_banners, the_kv_configs[100000])
         has_push_banner[100000] = true
     end

     --月卡：固定展示
     table.insert(show_banners,the_kv_configs[200000])
     has_push_banner[200000] = true

     --首充
     if shop_data == nil or shop_data.isFirstBag then
         table.insert(show_banners,the_kv_configs[300000])
         has_push_banner[300000] = true
     end

     -- 福利点数
     if #show_banners < 5 then
         table.insert(show_banners,the_kv_configs[400000])
         has_push_banner[400000] = true
     end
  
     --常驻？
    if shop_permanent_configs == nil then
        local permanents = {}
        for k,cfg in pairs(the_kv_configs or {}) do
            if cfg.permanent == 1 then
                table.insert(permanents,cfg)
            end
        end
        shop_permanent_configs = permanents
    end

    --加入常驻的banner
    for k,v in pairs(shop_permanent_configs or {}) do
        if has_push_banner[v.id] == nil then
            table.insert(show_banners,v)
            has_push_banner[v.id] = true
        end
    end

    --排序
    table.sort(show_banners,function(a,b)
        return a.banner_sort > b.banner_sort
    end)
    return show_banners
end

return BannerHelper