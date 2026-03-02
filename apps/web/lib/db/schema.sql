-- ============================================================
-- AI 汽车谈判助手 — Supabase / PostgreSQL Schema
-- 在 Supabase SQL Editor 中按顺序执行
-- ============================================================

-- 启用必要扩展
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- 支持模糊搜索

-- ============================================================
-- 1. 车型表
-- ============================================================
CREATE TABLE IF NOT EXISTS cars (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  brand         TEXT NOT NULL,          -- 品牌，如「比亚迪」
  model         TEXT NOT NULL,          -- 车型，如「汉」
  year          SMALLINT NOT NULL,      -- 年款
  trim          TEXT,                   -- 配置版本，如「荣耀版 DM-i」
  msrp          INTEGER NOT NULL,       -- 厂商指导价（分，避免浮点）
  body_type     TEXT,                   -- 轿车/SUV/MPV
  fuel_type     TEXT,                   -- 燃油/纯电/插混/增程
  slug          TEXT UNIQUE NOT NULL,   -- URL 友好 ID，如「byd-han-2024」
  is_active     BOOLEAN DEFAULT true,
  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);

-- 车型搜索索引（支持中文模糊匹配）
CREATE INDEX IF NOT EXISTS idx_cars_brand ON cars(brand);
CREATE INDEX IF NOT EXISTS idx_cars_model ON cars(model);
CREATE INDEX IF NOT EXISTS idx_cars_brand_model ON cars USING gin((brand || ' ' || model) gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_cars_slug ON cars(slug);

-- ============================================================
-- 2. 价格情报表（核心）
-- ============================================================
CREATE TABLE IF NOT EXISTS price_records (
  id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  car_id            UUID NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
  region            TEXT NOT NULL DEFAULT '全国',  -- 城市或省份
  transaction_price INTEGER NOT NULL,              -- 实际成交价（分）
  discount_amount   INTEGER GENERATED ALWAYS AS   -- 优惠金额（自动计算）
                    (0) STORED,                   -- Phase 1: 后续改为 msrp - transaction_price
  freebies          TEXT[],                        -- 赠品列表，如 ['贴膜','脚垫','保险']
  source            TEXT NOT NULL DEFAULT 'user', -- user/scraper/manual
  source_url        TEXT,                         -- 来源链接（论坛帖子等）
  verified          BOOLEAN DEFAULT false,
  recorded_at       TIMESTAMPTZ NOT NULL,         -- 成交时间（用户填写）
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_price_records_car_id ON price_records(car_id);
CREATE INDEX IF NOT EXISTS idx_price_records_region ON price_records(region);
CREATE INDEX IF NOT EXISTS idx_price_records_recorded_at ON price_records(recorded_at DESC);

-- ============================================================
-- 3. 用户扩展信息表（Supabase Auth 管理用户，这里存业务数据）
-- ============================================================
CREATE TABLE IF NOT EXISTS user_profiles (
  id              UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  saved_car_ids   UUID[] DEFAULT '{}',    -- 关注的车型
  submitted_count INTEGER DEFAULT 0,      -- 上报成交价次数（积分/解锁用）
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 4. 谈判会话表（Phase 2 使用）
-- ============================================================
CREATE TABLE IF NOT EXISTS negotiation_sessions (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id             UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  car_id              UUID NOT NULL REFERENCES cars(id),
  target_price        INTEGER,          -- 用户设定的目标价（分）
  actual_deal_price   INTEGER,          -- 最终成交价（用户填写，用于效果统计）
  script_snapshot     JSONB,            -- 生成的脚本快照
  outcome             TEXT,             -- success/failed/pending
  created_at          TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_neg_sessions_user_id ON negotiation_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_neg_sessions_car_id ON negotiation_sessions(car_id);

-- ============================================================
-- 5. Row Level Security (RLS) 策略
-- ============================================================

-- cars: 所有人可读，管理员可写
ALTER TABLE cars ENABLE ROW LEVEL SECURITY;
CREATE POLICY "cars_public_read" ON cars FOR SELECT USING (true);

-- price_records: 所有人可读，登录用户可提交
ALTER TABLE price_records ENABLE ROW LEVEL SECURITY;
CREATE POLICY "price_records_public_read" ON price_records FOR SELECT USING (true);
CREATE POLICY "price_records_user_insert" ON price_records FOR INSERT
  WITH CHECK (auth.uid() IS NOT NULL);

-- user_profiles: 用户只能读写自己的数据
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "user_profiles_self_only" ON user_profiles
  USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

-- negotiation_sessions: 用户只能访问自己的会话
ALTER TABLE negotiation_sessions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "neg_sessions_self_only" ON negotiation_sessions
  USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- ============================================================
-- 6. 便捷视图：价格情报汇总
-- ============================================================
CREATE OR REPLACE VIEW car_price_summary AS
SELECT
  c.id          AS car_id,
  c.brand,
  c.model,
  c.year,
  c.trim,
  c.msrp,
  c.slug,
  pr.region,
  COUNT(pr.id)                              AS record_count,
  MIN(pr.transaction_price)                 AS min_price,
  MAX(pr.transaction_price)                 AS max_price,
  ROUND(AVG(pr.transaction_price))::INTEGER AS avg_price,
  ROUND(PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY pr.transaction_price))::INTEGER AS p25_price,
  ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY pr.transaction_price))::INTEGER AS p75_price,
  MAX(pr.recorded_at)                       AS latest_record_at
FROM cars c
LEFT JOIN price_records pr ON pr.car_id = c.id
  AND pr.recorded_at > NOW() - INTERVAL '90 days'  -- 只看近 90 天
GROUP BY c.id, c.brand, c.model, c.year, c.trim, c.msrp, c.slug, pr.region;

-- ============================================================
-- 7. 初始种子数据 — Top 5 热销车（Phase 1 手动补充到 20 款）
-- ============================================================
INSERT INTO cars (brand, model, year, trim, msrp, body_type, fuel_type, slug) VALUES
  ('比亚迪', '汉',       2024, 'DM-i 荣耀版',     14980000, '轿车', '插混', 'byd-han-2024'),
  ('比亚迪', '海豹',     2024, '后驱标准版',        18980000, '轿车', '纯电', 'byd-seagull-2024'),
  ('特斯拉', 'Model 3',  2024, '后轮驱动版',        23590000, '轿车', '纯电', 'tesla-model3-2024'),
  ('特斯拉', 'Model Y',  2024, '后轮驱动版',        26390000, 'SUV',  '纯电', 'tesla-modely-2024'),
  ('丰田',   '凯美瑞',   2024, '2.5 双擎豪华版',   21980000, '轿车', '油电混动', 'toyota-camry-2024')
ON CONFLICT (slug) DO NOTHING;
