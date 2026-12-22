--[[
    手动作相关
    local outcard_anim_names = {
        "outcard_putdown",
        "outcard_merge",
        "outcard_lizhi",
    }
    hand_peng
    hand_dice
    hand_bobei
    hand_zimo
    hand_push_lizhibang
    hand_pushcard

]]
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local speedChange = 0.75;
local hand_id_to_res = {
    [EnumDefine.HandID.WoMan] = "Hand_WomanNew",--"Hand_Woman",
    [EnumDefine.HandID.Man] = "Hand_ManNew",
    [EnumDefine.HandID.Panda] = "Hand_Panda",
    [EnumDefine.HandID.BlackWoman] = "Hand_WomanBlackNew",
    [EnumDefine.HandID.WoManNew] = "Hand_WomanNew",
    [EnumDefine.HandID.BlackWomanNew] = "Hand_WomanBlackNew",
    [EnumDefine.HandID.ManNew] = "Hand_ManNew",
    [EnumDefine.HandID.WoManNewFinger] = "Hand_WomanNew_Finger",
    [EnumDefine.HandID.WoManNewGlove] = "Hand_WomanNew_Glove",
    [EnumDefine.HandID.WoManNewRing] = "Hand_WomanNew_Ring",
    [EnumDefine.HandID.JiXie] = "Hand_Jixie",
    [EnumDefine.HandID.YuanDaoXue] = "Hand_YuanDaoXue",
    [EnumDefine.HandID.TengYuanPurple] = "Hand_WomanNew_TengYuanPurpleFinger",
    [EnumDefine.HandID.ManBlackGlove] = "Hand_man_glove",
    [EnumDefine.HandID.WhiteCat] = "Hand_WhiteCat",
    [EnumDefine.HandID.StarSkyCat] = "Hand_StarSkyCat",
    [EnumDefine.HandID.OV_YAER] = "Hand_OV_YAER",
    [EnumDefine.HandID.OV_NaBei] = "Hand_OV_NaBei",
    [EnumDefine.HandID.OV_ANZI] = "Hand_OV_ANZI",
    [EnumDefine.HandID.OV_XiaTiYa] = "Hand_OV_Xiatiya",
    [EnumDefine.HandID.UR_XIAOCANGZOU] = "Hand_WomanNew_UR_XIAOCANGZOU",
    [EnumDefine.HandID.UR_XIAHAI] = "Hand_Woman_URxiahai",
    [EnumDefine.HandID.WeiLe] = "Hand_WeiLe",
    [EnumDefine.HandID.DIY_Hand_mgh] = "Hand_WomanNew_mgh",
    [EnumDefine.HandID.DIY_Hand_ptz] = "Hand_WomanNew_ptz",
    [EnumDefine.HandID.DIY_Hand_jbd] = "Hand_WomanNew_jbd",
    [EnumDefine.HandID.DIY_Hand_jbf] = "Hand_WomanNew_jbf",
    [EnumDefine.HandID.DIY_Hand_jbz] = "Hand_WomanNew_jbz",
    [EnumDefine.HandID.DIY_Hand_xbj] = "Hand_WomanNew_xbj",
    [EnumDefine.HandID.DIY_Hand_ygh] = "Hand_WomanNew_ygh",
    [EnumDefine.HandID.DIY_Hand_qll] = "Hand_WomanNew_qll",
    [EnumDefine.HandID.DIY_Hand_ysh] = "Hand_WomanNew_ysh",
    [EnumDefine.HandID.WhiteMilkCat] = "Hand_WhiteMilkCat",
    [EnumDefine.HandID.BuPo_UR] = "Hand_BuPo_UR",
    [EnumDefine.HandID.GH_2NAI] = "Hand_GH_2NAI",
    [EnumDefine.HandID.JiXie_MiXiao] = "Hand_JixieMiXiao",
    [EnumDefine.HandID.UR_AiErXi] = "Hand_Woman_URAierxi",
    [EnumDefine.HandID.LuoQiYa] = "Hand_Woman_luoqiya",
    [EnumDefine.HandID.KDmengzi] = "Hand_Woman_KDmengzi",
    [EnumDefine.HandID.KDyinvLilixiang] = "Hand_Woman_KDyaliandlilixiang",
    [EnumDefine.HandID.KDqiluoli] = "Hand_Woman_KDqiluoli",
    [EnumDefine.HandID.UR_CUIXIAOLIN] = "Hand_WomanNew_UR_CUIXIAOLIN",
    
    [EnumDefine.HandID.KJkaisi] = "Hand_Man_kaisi",
}
local hand_tile_node_scale = 
{
    default_scale = 1.2,
    outcard_scale = 1.25,
    public_scale = 1.25,
    pullnorth_scale = 1.25,
    private_scale = 1.1,
    private_scale_look_player = 1.25,
}

local EHandLayer = 
{
    HandCamera = LayerMask.NameToLayer("MjHand"), --默认用HandCamera显示
    MainCamera = LayerMask.NameToLayer("MjHandMan"), --用主相机显示(推牌的动作需要跟牌再同一个相机空间)
}

local chair_id_to_lizhibang = {
    [1] = {
        lizhibang_pos = Vector3.New(0, 0.024, -0.125), --立直棒的位置
        lizhibang_rot = Vector3.New(0, 90, 0), --立直棒的旋转
    },
    [2] = {
        lizhibang_pos = Vector3.New(0.125, 0.024, 0), --立直棒的位置
        lizhibang_rot = Vector3.New(0, 0, 0), --立直棒的旋转
    },
    [3] = {
        lizhibang_pos = Vector3.New(0, 0.024, 0.125), --立直棒的位置
        lizhibang_rot = Vector3.New(0, -90, 0), --立直棒的旋转
    },
    [4] = {
        lizhibang_pos = Vector3.New(-0.125, 0.024, 0), --立直棒的位置
        lizhibang_rot = Vector3.New(0, 180, 0), --立直棒的旋转
    }
}

--[[
    一些手动作的特殊选择处理
]]
-- local hand_id_to_info = {
--     [EnumDefine.HandID.WoMan] = 
--     {
--         node_rot = Vector3.New(0, 90, 0),
--         mj_rot = Vector3.New(0, 0, -90),
--         lizhi_outcard_rot = Vector3.New(0, 90, 0),--立直出牌
--         lizhi_hand_rot = Vector3.New(0, 180, 180), --立直棒
--         pushcard_left = Vector3.New(-180, 90, -180), --
--         pullnorth_rot = Vector3.New(0, 90, 0), --拔北
--     },
--     [EnumDefine.HandID.Man] = 
--     {
--         node_rot = Vector3.New(-180, -90, 0),
--         mj_rot = Vector3.New(0, 0, 0),
--         lizhi_outcard_rot = Vector3.New(-180, -180, 0),--立直出牌
--         lizhi_hand_rot = Vector3.New(0, 0, 0), --立直棒
--         pushcard_left = Vector3.New(180, 90, 0), --
--         pullnorth_rot = Vector3.New(180, -90, 0), --拔北
--     },
--     [EnumDefine.HandID.Panda] = 
--     {
--         node_rot = Vector3.New(0, -90, 0),
--         mj_rot = Vector3.New(0, 0, 180),
--         lizhi_outcard_rot = Vector3.New(0, 0, 0),--立直出牌
--         lizhi_hand_rot = Vector3.New(0, 0, -180), --立直棒
--         pushcard_left = Vector3.New(-180, -90, -180), --
--         pullnorth_rot = Vector3.New(0, -90, 0), --拔北
--     },
-- }

local chair_id_to_hand_anim_info =
{
    [1] = 
    {
        rot = Vector3.New(0, 180, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(1.4901161193848e-008, 0.0, 0.0039999932050705),
            [2] = Vector3.New(1.4901161193848e-008, 0.0, 0.0039999932050705),
            [3] = Vector3.New(4.4703483581543e-008, 0.0, 0.0040000528097153),
            [4] = Vector3.New(1.4901161193848e-008, 0.0, 0.0039999932050705),
        },

        pushcard_pos = Vector3.New(-0.17334315180779, 0.001, -0.021099984645844), --推牌
        pushcard_right_pos = Vector3.New(-0.55065673589706, 0.001, -0.021099984645844), --推牌右手
        peng_pos = Vector3.New(0.10715055465698, 0.0017000008374453, 0.024641633033752), -- 
        zimo_pos = Vector3.New(-0.52799993753433, 0.0013800002634525, -0.071400038897991), -- 
        push_lizhibang_pos = Vector3.New(0.0021000108681619, 0.006699999794364, 0.0014999955892563), -- 
        dice_pos = Vector3.New(-8.4284693002701e-008, 0.0, -9.685754776001e-008), -- 
        pullnorth_pos = Vector3.New(0.017000019550323, 0.0045999996364117, 0.0028000175952911), -- 
    },
    [2] = 
    {
        rot = Vector3.New(0, 90, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(-0.0039999783039093, 0.0, 5.9604644775391e-008),
            [2] = Vector3.New(-0.0039999783039093, 0.0, 5.9604644775391e-008),
            [3] = Vector3.New(-0.0040000379085541, 0.0, 8.9406967163086e-008),
            [4] = Vector3.New(-0.0039999783039093, 0.0, 5.9604644775391e-008),
        },

        pushcard_pos = Vector3.New(0.021100044250488, 0.001, -0.17334306240082), --推牌
        pushcard_right_pos = Vector3.New(0.021100044250488, 0.001, -0.55065667629242), --推牌右手
        peng_pos = Vector3.New(-0.024641692638397, 0.0017000008374453, 0.10715067386627), -- 
        zimo_pos = Vector3.New(0.071400053799152, 0.0013800002634525, -0.52799993753433), -- 
        push_lizhibang_pos = Vector3.New(-0.0015000104904175, 0.006699999794364, 0.0021000131964684), -- 
        dice_pos = Vector3.New(8.9406967163086e-008, 0.0, -5.9604644775391e-008), -- 
        pullnorth_pos = Vector3.New(-0.0028000771999359, 0.0045999996364117, 0.017000138759613), -- 
    },
    [3] = 
    {
        rot = Vector3.New(0, 0, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(0.0, 0.0, -0.0040000081062317),
            [2] = Vector3.New(0.0, 0.0, -0.0040000081062317),
            [3] = Vector3.New(-2.9802322387695e-008, 0.0, -0.0040000677108765),
            [4] = Vector3.New(0.0, 0.0, -0.0040000081062317),
        },

        pushcard_pos = Vector3.New(0.17334319651127, 0.001, 0.021099984645844), --推牌
        pushcard_right_pos = Vector3.New(0.55065679550171, 0.001, 0.021099984645844), --推牌右手
        peng_pos = Vector3.New(-0.10715049505234, 0.0017000008374453, -0.024641573429108), -- 
        zimo_pos = Vector3.New(0.52799999713898, 0.0013800002634525, 0.071400046348572), -- 
        push_lizhibang_pos = Vector3.New(-0.0020999999251217, 0.006699999794364, -0.0014999955892563), -- 
        dice_pos = Vector3.New(8.7777152657509e-008, 0.0, 8.9406967163086e-008), -- 
        pullnorth_pos = Vector3.New(-0.016999989748001, 0.0045999996364117, -0.0027999877929688), -- 
    },
    [4] = 
    {
        rot = Vector3.New(0, -90, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(0.0040000379085541, 0.0, 5.9604644775391e-008),
            [2] = Vector3.New(0.0040000379085541, 0.0, 5.9604644775391e-008),
            [3] = Vector3.New(0.0040000975131989, 0.0, 2.9802322387695e-008),
            [4] = Vector3.New(0.0040000379085541, 0.0, 5.9604644775391e-008),
        },

        pushcard_pos = Vector3.New(-0.021099925041199, 0.001, 0.17334333062172), --推牌
        pushcard_right_pos = Vector3.New(-0.021099925041199, 0.001, 0.550656914711), --推牌右手
        peng_pos = Vector3.New(0.024641454219818, 0.0017000008374453, -0.10715043544769), --  
        zimo_pos = Vector3.New(-0.071400016546249, 0.0013800002634525, 0.52800011634827), -- 
        push_lizhibang_pos = Vector3.New(0.0015000104904175, 0.006699999794364, -0.0020999908447266), -- 
        dice_pos = Vector3.New(-6.7055225372314e-008, 0.0, -0.0025999173521996), -- 
        pullnorth_pos = Vector3.New(0.0027998983860016, 0.0045999996364117, -0.016999900341034), -- 
    }
}

local chair_id_to_man_anim_info = 
{
    [1] = 
    {
        rot = Vector3.New(0, 180, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(1.4901161193848e-008, 0.0, 0.0039999932050705),
            [2] = Vector3.New(1.4901161193848e-008, 0.0, 0.0039999932050705),
            [3] = Vector3.New(-0.0918999761343, 0.0, 0.0040000081062317),
            [4] = Vector3.New(1.4901161193848e-008, 0.0, 0.0039999932050705),
        },

        pushcard_pos = Vector3.New(-0.17334315180779, 0.001, -0.021099984645844), --推牌
        pushcard_right_pos = Vector3.New(-0.55065673589706, 0.001, -0.021099984645844), --推牌右手
        peng_pos = Vector3.New(0.10715055465698, 0.0017000008374453, 0.024641640484333), -- 
        zimo_pos = Vector3.New(-0.52799993753433, 0.0013800002634525, -0.071400038897991), -- 
        push_lizhibang_pos = Vector3.New(0.0021000108681619, 0.006699999794364, 0.0014999955892563), -- 
        dice_pos = Vector3.New(-6.7055225372314e-008, 0.0, -0.0025999173521996), -- 
        pullnorth_pos = Vector3.New(0.017000019550323, 0.0, 0.0027999877929688), -- 
    },
    [2] = 
    {
        rot = Vector3.New(0, 90, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(-0.0039999783039093, 0.0, 5.9604644775391e-008),
            [2] = Vector3.New(-0.0039999783039093, 0.0, 5.9604644775391e-008),
            [3] = Vector3.New(-0.0039999932050705, 0.0, -0.091899946331978),
            [4] = Vector3.New(-0.0039999783039093, 0.0, 5.9604644775391e-008),
        },

        pushcard_pos = Vector3.New(0.021100044250488, 0.001, -0.17334306240082), --推牌
        pushcard_right_pos = Vector3.New(0.021100044250488, 0.001, -0.55065667629242), --推牌右手
        peng_pos = Vector3.New(-0.024641692638397, 0.0017000008374453, 0.10715067386627), -- 
        zimo_pos = Vector3.New(0.071400046348572, 0.0013800002634525, -0.52799993753433), -- 
        push_lizhibang_pos = Vector3.New(-0.0015000104904175, 0.006699999794364, 0.0021000131964684), -- 
        dice_pos = Vector3.New(-6.7055225372314e-008, 0.0, -0.0025999173521996), -- 
        pullnorth_pos = Vector3.New(-0.0028000771999359, 0.0, 0.017000138759613), -- 
    },
    [3] = 
    {
        rot = Vector3.New(0, 0, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(0.0, 0.0, -0.0040000081062317),
            [2] = Vector3.New(0.0, 0.0, -0.0040000081062317),
            [3] = Vector3.New(0.091899991035461, 0.0, -0.0040000081062317),
            [4] = Vector3.New(0.0, 0.0, -0.0040000081062317),

        },
        pushcard_pos = Vector3.New(0.17334319651127, 0.001, 0.021099984645844), --推牌
        pushcard_right_pos = Vector3.New(0.55065679550171, 0.001, 0.021099984645844), --推牌右手
        peng_pos = Vector3.New(-0.10715049505234, 0.0017000008374453, -0.024641573429108), -- 
        zimo_pos = Vector3.New(0.52799999713898, 0.0013800002634525, 0.071400046348572), -- 
        push_lizhibang_pos = Vector3.New(-0.0020999999251217, 0.006699999794364, -0.0014999955892563), -- 
        dice_pos = Vector3.New(-6.7055225372314e-008, 0.0, -0.0025999173521996), -- 
        pullnorth_pos = Vector3.New(-0.016999999061227, 0.0, -0.0028000026941299), -- 
    },
    [4] = 
    {
        rot = Vector3.New(0, -90, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(0.0040000379085541, 0.0, 5.9604644775391e-008),
            [2] = Vector3.New(0.0040000379085541, 0.0, 5.9604644775391e-008),
            [3] = Vector3.New(0.0040000230073929, 0.0, 0.091900065541267),
            [4] = Vector3.New(0.0040000379085541, 0.0, 5.9604644775391e-008),

        },

        pushcard_pos = Vector3.New(-0.021099925041199, 0.001, 0.17334333062172), --推牌
        pushcard_right_pos = Vector3.New(-0.021099925041199, 0.001, 0.550656914711), --推牌右手
        peng_pos = Vector3.New(0.024641474708915, 0.0017000008374453, -0.10715043544769), -- 
        zimo_pos = Vector3.New(-0.07140002399683, 0.0013800002634525, 0.52800011634827), -- 
        push_lizhibang_pos = Vector3.New(0.0015000104904175, 0.006699999794364, -0.0020999908447266), -- 
        dice_pos = Vector3.New(-6.7055225372314e-008, 0.0, -0.0025999173521996), -- 
        pullnorth_pos = Vector3.New(0.0027998685836792, 0.0, -0.016999892890453), -- 
    }
}

--[[
    熊猫手rot 旋转了180
    node -90,-90,0
]]
local chair_id_to_panda_anim_info = 
{
    [1] = 
    {
        --rot = Vector3.New(0, -90, 0),
        rot = Vector3.New(0, 90, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(-0.2899999320507, -0.020404873415828, 0.34499883651733),
            [2] = Vector3.New(-0.28999996185303, -0.020404873415828, 0.34499883651733),
            [3] = Vector3.New(-0.28999847173691, -0.020399997010827, 0.34499645233154),
            [4] = Vector3.New(-0.2899999320507, -0.020404873415828, 0.34499883651733),
        },
        pushcard_pos = Vector3.New(-0.20199993252754, -0.02, -0.11017376184464), --推牌
        pushcard_right_pos = Vector3.New(-0.52199995517731, -0.02, -0.1101371049881), --推牌右手
        peng_pos = Vector3.New(0.46000003814697, -0.018699996173382, -0.084999933838844), -- 
        zimo_pos = Vector3.New(-0.52199995517731, -0.019019996747375, -0.079199984669685), -- 
        push_lizhibang_pos = Vector3.New(-0.15999995172024, -0.025999996811152, 0.53500002622604), -- 
        dice_pos = Vector3.New(-0.27300006151199, -0.016600001603365, 0.44099998474121), -- 
        pullnorth_pos = Vector3.New(0.2150000333786, -0.020399997010827, 0.16100010275841), -- 
    },
    [2] = 
    {
        --rot = Vector3.New(0, -180, 0),
        rot = Vector3.New(0, 0, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(-0.34499871730804, -0.020404873415828, -0.28999996185303),
            [2] = Vector3.New(-0.34499871730804, -0.020404873415828, -0.28999996185303),
            [3] = Vector3.New(-0.34499633312225, -0.020399997010827, -0.28999847173691),
            [4] = Vector3.New(-0.34499871730804, -0.020404873415828, -0.28999996185303),

        },
        pushcard_pos = Vector3.New(0.11015141010284, -0.02, -0.20199993252754), --推牌
        pushcard_right_pos = Vector3.New(0.11013901233673, -0.02, -0.52199995517731), --推牌右手
        peng_pos = Vector3.New(0.084999978542328, -0.018699996173382, 0.46000012755394), -- 
        zimo_pos = Vector3.New(0.079200088977814, -0.019019996747375, -0.52199995517731), -- 
        push_lizhibang_pos = Vector3.New(-0.5349999666214, -0.025999996811152, -0.15999999642372), -- 
        dice_pos = Vector3.New(-0.44099992513657, -0.016600001603365, -0.27300006151199), -- 
        pullnorth_pos = Vector3.New(-0.16100004315376, -0.020399997010827, 0.21500012278557), -- 
    },
    [3] = 
    {
        --rot = Vector3.New(0, -270, 0),
        rot = Vector3.New(0, -90, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(0.29000008106232, -0.020404873415828, -0.34499883651733),
            [2] = Vector3.New(0.29000008106232, -0.020404873415828, -0.34499883651733),
            [3] = Vector3.New(0.2899985909462, -0.020399997010827, -0.3449963927269),
            [4] = Vector3.New(0.29000008106232, -0.020404873415828, -0.34499883651733),

        },
        pushcard_pos = Vector3.New(0.20200003683567, -0.02, 0.11036050319672), --推牌
        pushcard_right_pos = Vector3.New(0.5220000743866, -0.02, 0.11013549566269), --推牌右手
        peng_pos = Vector3.New(-0.45999991893768, -0.018699996173382, 0.084999978542328), -- 
        zimo_pos = Vector3.New(0.5220000743866, -0.019019996747375, 0.079200029373169), -- 
        push_lizhibang_pos = Vector3.New(0.16000007092953, -0.025999996811152, -0.53500002622604), -- 
        dice_pos = Vector3.New(0.27300015091896, -0.016600001603365, -0.44099998474121), -- 
        pullnorth_pos = Vector3.New(-0.21499991416931, -0.020399997010827, -0.16100001335144), -- 
    },
    [4] = 
    {
        --rot = Vector3.New(0, 0, 0),
        rot = Vector3.New(0, 180, 0),
        outcard_pos = 
        {
            [1] = Vector3.New(0.34499874711037, -0.020404873415828, 0.29000002145767),
            [2] = Vector3.New(0.34499874711037, -0.020404873415828, 0.28999999165535),
            [3] = Vector3.New(0.34499636292458, -0.020399997010827, 0.28999850153923),
            [4] = Vector3.New(0.34499874711037, -0.020404873415828, 0.29000002145767),

        },
        pushcard_pos = Vector3.New(-0.11019518971443, -0.02, 0.20200005173683), --推牌
        pushcard_right_pos = Vector3.New(-0.11015209555626, -0.02, 0.52200001478195), --推牌右手
        peng_pos = Vector3.New(-0.085000097751617, -0.018699996173382, -0.46000009775162), -- 
        zimo_pos = Vector3.New(-0.079200088977814, -0.019019996747375, 0.5220000743866), -- 
        push_lizhibang_pos = Vector3.New(0.5349999666214, -0.025999996811152, 0.15999993681908), -- 
        dice_pos = Vector3.New(0.44099992513657, -0.016600001603365, 0.2703999876976), -- 
        pullnorth_pos = Vector3.New(0.16099990904331, -0.020399997010827, -0.21500004827976), -- 
    }
}

local function Init()
    local hand_config = Configuration.hand_config;
    for _, info in ipairs(chair_id_to_lizhibang) do
        for i, v in pairs(hand_config) do
            v[_].lizhibang_pos = info.lizhibang_pos
            v[_].lizhibang_rot = info.lizhibang_rot
        end
    end
    --for _, info in ipairs(chair_id_to_lizhibang) do
    --    chair_id_to_hand_anim_info[_].lizhibang_pos = info.lizhibang_pos
    --    chair_id_to_hand_anim_info[_].lizhibang_rot = info.lizhibang_rot
    --
    --    chair_id_to_man_anim_info[_].lizhibang_pos = info.lizhibang_pos
    --    chair_id_to_man_anim_info[_].lizhibang_rot = info.lizhibang_rot
    --
    --    chair_id_to_panda_anim_info[_].lizhibang_pos = info.lizhibang_pos
    --    chair_id_to_panda_anim_info[_].lizhibang_rot = info.lizhibang_rot
    --end
end
Init()

function M:GetHandConfig(hand_id)
    return Configuration.hand_config[hand_id]
end

function M:Load(hand_id, player_count)
    if hand_id ~= EnumDefine.HandID.Panda then--测试代码 测试女手cmd_ai_paipu_analysis_result
        --hand_id = EnumDefine.HandID.ManNew;
    end
    --TODO  测试新手
    --hand_id = EnumDefine.HandID.WoManNew;
    --只有资源不同，其他都一致
    local res_name = hand_id_to_res[hand_id]
    if hand_id == EnumDefine.HandID.BlackWoman then
        self.hand_id = EnumDefine.HandID.WoManNew
    else
        self.hand_id = hand_id
    end
    self.player_count = player_count

    --每个手的坐标配置都不同...
    --local anim_pos_info = Configuration.hand_config[hand_id];-- chair_id_to_hand_anim_info
    if self:IsPandaHand() then
        self.src_node_rot = Vector3.New(-90, -90,0)
    end
    self.anim_pos_info = self:GetHandConfig(self.hand_id);
    
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, res_name)
    --local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "Hand_Man")
    self.hand_obj = FunctionUtil.newObject(prefab)
    self.hand_obj:SetActive(true)
    self.hand_trans = self.hand_obj.transform
    self.handElemsBinder = CommonHelper.GetUIElemBinder(self.hand_obj)
    if self:IsPandaHand() then
        self.hand_trans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    else
        self.hand_trans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    end
    
    self.hand_trans.localPosition = cache_vec3:Set(0, 0, 0)
    self.handElemsBinder.hand:SetActive(false)
    local hand_instance = FunctionUtil.newObject(self.handElemsBinder.hand, self.hand_trans)
    hand_instance:SetActive(false);
    local elemsBinder = CommonHelper.GetUIElemBinder(hand_instance)
    if elemsBinder.animator then
        elemsBinder.animator.speed = 1/speedChange;
    end
    if elemsBinder.second_animator then
        elemsBinder.second_animator.speed = 1/speedChange;
    end
    self.hand_cache = Queue.new()
    self.hand_left_cache = Queue.new()
    self.hand_cache:EnQueue(
        {
            hand_obj = hand_instance,
            elemsBinder = elemsBinder,
            node = elemsBinder.node,
            animator = elemsBinder.animator,
            second_animator = elemsBinder.second_animator,
            lizhiNode = elemsBinder.lizhiNode,
            root = elemsBinder.root
        }
    )
    if self:hasLeftHand() then
        hand_instance = FunctionUtil.newObject(self.handElemsBinder.leftHand, self.hand_trans)
        hand_instance:SetActive(false);
        elemsBinder = CommonHelper.GetUIElemBinder(hand_instance)
        if elemsBinder.animator then
            elemsBinder.animator.speed = 1/speedChange;
        end
        if elemsBinder.second_animator then
            elemsBinder.second_animator.speed = 1/speedChange;
        end
        self.hand_left_cache:EnQueue(
                {
                    hand_obj = hand_instance,
                    elemsBinder = elemsBinder,
                    node = elemsBinder.node,
                    animator = elemsBinder.animator,
                    second_animator = elemsBinder.second_animator,
                    lizhiNode = elemsBinder.lizhiNode,
                    root = elemsBinder.root,
                    use_left = true,
                }
        )
    end

    self.origin_scale = elemsBinder.node.localScale

    self.hand_using_tab = {}
end

function M:Reset()
    for _, anim_info in pairs(self.hand_using_tab) do
        self:CacheHandAnimInfo(anim_info)
    end
end

function M:CacheHandAnimInfo(anim_info)
    self.hand_using_tab[anim_info] = nil
    if anim_info.use_left then
        self.hand_left_cache:EnQueue(anim_info)
    else
        self.hand_cache:EnQueue(anim_info)
    end
end

function M:hasLeftHand()
    return self:IsLeftHandId(self.hand_id) and self.handElemsBinder.leftHand;
end

function M:IsLeftHandId()
    if self.hand_id == EnumDefine.HandID.OV_ANZI or
            self.hand_id == EnumDefine.HandID.JiXie or
            self.hand_id == EnumDefine.HandID.YuanDaoXue or
            self.hand_id == EnumDefine.HandID.ManBlackGlove or
            self.hand_id == EnumDefine.HandID.KJkaisi or
            self.hand_id == EnumDefine.HandID.KDmengzi then
        return true
    end
    return false
end

function M:IsPandaHand()
    return self.hand_id == EnumDefine.HandID.Panda or self.hand_id == EnumDefine.HandID.WhiteCat or self.hand_id == EnumDefine.HandID.StarSkyCat or self.hand_id == EnumDefine.HandID.WhiteMilkCat;
end

function M:GetHandAnimInfo(isleft)
    local use_left = isleft and self:hasLeftHand();
    local anim_info;
    if use_left then
        anim_info = self.hand_left_cache:DeQueue()
    else
        anim_info = self.hand_cache:DeQueue()
    end

    
    if anim_info == nil then
        anim_info = {}
        local go;
        if use_left then
            go = FunctionUtil.newObject(self.handElemsBinder.leftHand, self.hand_trans)
        else
            go = FunctionUtil.newObject(self.handElemsBinder.hand, self.hand_trans)
        end

        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        anim_info.hand_obj = go
        anim_info.elemsBinder = elemsBinder
        anim_info.node = elemsBinder.node
        anim_info.lizhiNode = elemsBinder.lizhiNode
        anim_info.animator = elemsBinder.animator
        anim_info.second_animator = elemsBinder.second_animator
        anim_info.root = elemsBinder.root
        anim_info.use_left = use_left
        if elemsBinder.animator then
            elemsBinder.animator.speed = 1/speedChange;
        end
        if elemsBinder.second_animator then
            elemsBinder.second_animator.speed = 1/speedChange;
        end
        for i = 1, anim_info.node.childCount do
            FunctionUtil.destroy(anim_info.node:GetChild(i - 1).gameObject)
        end
    end



    self:ResetAnimInfo(anim_info)
    self.hand_using_tab[anim_info] = anim_info
    return anim_info
end


function M:GetAnimPosInfo(chair_id, look_chair_id)
    --local anim_idx = GameHelper.ChairIDToPlayerType(look_chair_id, chair_id)
    local anim_idx = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.player_count)
    return self.anim_pos_info[anim_idx]
end

function M:GetTiteNodeScale()
    return hand_tile_node_scale;
end

function M:PlayDiceAnim(chair_id, look_chair_id)
    --local anim_idx = GameHelper.ChairIDToPlayerType(look_chair_id, chair_id)
    local anim_idx = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.player_count)
    local pos_info = self.anim_pos_info[anim_idx]
    local hand_anim_info = self:GetHandAnimInfo()
    hand_anim_info.hand_obj:SetActive(true)
    
    local diceAnimator = hand_anim_info.animator
    hand_anim_info.hand_obj.transform.localPosition = pos_info.dice_pos
    hand_anim_info.hand_obj.transform.localEulerAngles = pos_info.rot
    hand_anim_info.hand_obj.gameObject:SetActive(true)
    diceAnimator:Play("hand_dice")
    diceAnimator:Update(0)
    local diceSecondAnimator = hand_anim_info.second_animator
    if diceSecondAnimator ~= nil then
        diceSecondAnimator:Play("hand_dice")
        diceSecondAnimator:Update(0)
    end
    return hand_anim_info
end

function M:HideDiceAnim(anim_info)
    self:CacheHandAnimInfo(anim_info)
    anim_info.hand_obj:SetActive(false)
end

function M:SetPushCardLeftHand(anim_info)
    local hand_trans = anim_info.hand_obj.transform
    local hand_scale = hand_trans.localScale
    local node_scale = anim_info.node.localScale
    if self:IsPandaHand() then
        hand_scale.z = -math.abs(hand_scale.z)
        node_scale.x = -math.abs(node_scale.x)
    else
        hand_scale.x = -math.abs(hand_scale.x)
        node_scale.x = -math.abs(node_scale.x)
    end
    
    hand_trans.localScale = hand_scale
    anim_info.node.localScale = node_scale
end

--[[
    立直需要手动旋转一下节点
]]
function M:SetLizhiOutCard(anim_info)
    --anim_info.node.localEulerAngles = hand_id_to_info[self.hand_id].lizhi_outcard_rot
end

function M:SetLiZhiHand(anim_info)
    if self:IsPandaHand() then
        anim_info.node.localEulerAngles = cache_vec3:Set(0, -90, 0)
    end
    --anim_info.node.localEulerAngles = hand_id_to_info[self.hand_id].lizhi_hand_rot
end

function M:SetPullNorthHand(anim_info)
    --anim_info.node.localEulerAngles = hand_id_to_info[self.hand_id].pullnorth_rot
    self:SetToMainCamera(anim_info)
end

function M:ResetAnimInfo(anim_info)
    local hand_trans = anim_info.hand_obj.transform
    local hand_scale = hand_trans.localScale
    local node_scale = anim_info.node.localScale

    if self:IsPandaHand() then
        hand_scale.z = math.abs(hand_scale.z)
        node_scale.x = math.abs(node_scale.x)
        --熊猫的摆放立值棒动作需要旋转
        anim_info.node.localEulerAngles = cache_vec3:Set(0, 0, 180)
    else
        hand_scale.x = math.abs(hand_scale.x)
        node_scale.x = math.abs(node_scale.x)
    end
    --anim_info.hand_obj:SetActive(true)
    hand_trans.localScale = hand_scale
    anim_info.node.localScale = node_scale
    anim_info.root.transform.localScale = Vector3.New(1,1,1)
    anim_info.node.transform.localScale = self.origin_scale
    -- anim_info.node.localEulerAngles = hand_id_to_info[self.hand_id].node_rot
   
    --outcard动画 没有控制MJ_2节点，但是pushcard动画有控制，需要还原
    --anim_info.elemsBinder.mJ_2.localEulerAngles = hand_id_to_info[self.hand_id].mj_rot
    csharp.Util.SetLayer(anim_info.hand_obj, EHandLayer.HandCamera)
end

function M:SetToMainCamera(anim_info)
    csharp.Util.SetLayer(anim_info.hand_obj, EHandLayer.MainCamera)
end

function M:SetGamePlay(game_play)
    self.game_play = game_play
end


return M