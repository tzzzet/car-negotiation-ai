// ============================================================
// 数据库实体类型定义 — 与 schema.sql 保持同步
// ============================================================

export type FuelType = "燃油" | "纯电" | "插混" | "增程" | "油电混动";
export type BodyType = "轿车" | "SUV" | "MPV" | "皮卡";
export type PriceSource = "user" | "scraper" | "manual";
export type NegotiationOutcome = "success" | "failed" | "pending";

// cars 表
export interface Car {
  id: string;
  brand: string;
  model: string;
  year: number;
  trim: string | null;
  msrp: number; // 分
  body_type: BodyType | null;
  fuel_type: FuelType | null;
  slug: string;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

// price_records 表
export interface PriceRecord {
  id: string;
  car_id: string;
  region: string;
  transaction_price: number; // 分
  discount_amount: number;   // 分（自动计算）
  freebies: string[] | null;
  source: PriceSource;
  source_url: string | null;
  verified: boolean;
  recorded_at: string;
  created_at: string;
}

// user_profiles 表
export interface UserProfile {
  id: string;
  saved_car_ids: string[];
  submitted_count: number;
  created_at: string;
  updated_at: string;
}

// negotiation_sessions 表
export interface NegotiationSession {
  id: string;
  user_id: string | null;
  car_id: string;
  target_price: number | null;
  actual_deal_price: number | null;
  script_snapshot: Record<string, unknown> | null;
  outcome: NegotiationOutcome | null;
  created_at: string;
}

// car_price_summary 视图
export interface CarPriceSummary {
  car_id: string;
  brand: string;
  model: string;
  year: number;
  trim: string | null;
  msrp: number;
  slug: string;
  region: string | null;
  record_count: number;
  min_price: number | null;
  max_price: number | null;
  avg_price: number | null;
  p25_price: number | null;
  p75_price: number | null;
  latest_record_at: string | null;
}

// ============================================================
// API 请求 / 响应类型
// ============================================================

export interface CarSearchResult {
  id: string;
  brand: string;
  model: string;
  year: number;
  trim: string | null;
  msrp: number;
  slug: string;
}

export interface PriceIntelResponse {
  car: Car;
  summary: CarPriceSummary | null;
  recentRecords: PriceRecord[];
}

export interface SubmitPriceRecordRequest {
  car_id: string;
  region: string;
  transaction_price: number; // 分
  freebies?: string[];
  recorded_at: string;       // ISO 8601
  source_url?: string;
}

// ============================================================
// 工具函数：分 ↔ 万元转换
// ============================================================

/** 分 → 万元字符串，保留 2 位小数 */
export function fenToWanYuan(fen: number): string {
  return (fen / 1_000_000).toFixed(2);
}

/** 万元 → 分（用于用户输入） */
export function wanYuanToFen(wanYuan: number): number {
  return Math.round(wanYuan * 1_000_000);
}
