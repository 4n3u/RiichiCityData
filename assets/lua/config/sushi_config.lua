return  {

    --订单随机性

    -- 品类等级为初始时
    OrderConfig_0 = {
        Salmon     = 0.3,  --三文鱼
        Tuna       = 0.3,  --金枪鱼
        Salmon_Tea = 0.15, --三文鱼+茶
        Tuna_Tea   = 0.15, --金枪鱼+茶
        Tea        = 0.1,  --茶
    },

    --品类等级为1星时
    OrderConfig_1 = {
        Salmon = 0.05, --三文鱼
        Tuna   = 0.05, --金枪鱼
        Wagyu  = 0.1,  --和牛

        Salmon_Tea = 0.1,  --三文鱼+茶
        Tuna_Tea   = 0.15, --金枪鱼+茶
        Wagyu_Tea  = 0.1,  --和牛+茶
       
        Salmon_Soda = 0.05, --三文鱼+汽水
        Tuna_Soda   = 0.1,  --金枪鱼+汽水
        Wagyu_Soda  = 0.15, --和牛+汽水
       
        Tea  = 0.05, --茶
        Soda = 0.1,  --汽水
    },

   --品类等级为2星时
   OrderConfig_2 = {
        Salmon = 0.04, --三文鱼
        Tuna   = 0.04, --金枪鱼
        Wagyu  = 0.05, --和牛
        Shrimp = 0.05, --甜虾
        
        Salmon_Tea = 0.03, --三文鱼+茶
        Tuna_Tea   = 0.03, --金枪鱼+茶
        Wagyu_Tea  = 0.03, --和牛+茶
        Shrimp_Tea = 0.1,  --甜虾+茶

        Salmon_Soda = 0.03, --三文鱼+汽水
        Tuna_Soda   = 0.05, --金枪鱼+汽水
        Wagyu_Soda  = 0.1,  --和牛+汽水
        Shrimp_Soda = 0.5,  --甜虾+汽水

        Salmon_Juice = 0.05, --三文鱼+果汁
        Tuna_Juice   = 0.05, --金枪鱼+果汁
        Wagyu_Juice  = 0.05, --和牛+果汁
        Shrimp_Juice = 0.15, --甜虾+果汁

        Tea   = 0.04, --茶
        Soda  = 0.03, --汽水
        Juice = 0.03, --果汁
    },

    --初始价格
    PriceConfig_0 = {

        Salmon = 5, --三文鱼
        Tuna   = 6, --金枪鱼
        Wagyu  = 7, --和牛
        Shrimp = 8, --甜虾
        Tea    = 5, --茶
        Soda   = 6, --汽水
        Juice  = 7, --果汁
    },

    --1星价格
    PriceConfig_1 = {

        Salmon = 6, --三文鱼
        Tuna   = 7, --金枪鱼
        Wagyu  = 8, --和牛
        Shrimp = 9, --甜虾
        Tea    = 6, --茶
        Soda   = 7, --汽水
        Juice  = 8, --果汁
    },

    --2星价格
    PriceConfig_2 = {

        Salmon = 7, --三文鱼
        Tuna   = 8, --金枪鱼
        Wagyu  = 9, --和牛
        Shrimp = 10, --甜虾
        Tea    = 7, --茶
        Soda   = 8, --汽水
        Juice  = 9, --果汁
    },


    


    --Const 常量
    Const = {
        ComboAccommodateTime = 2,

    }
}