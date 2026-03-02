"""
爬虫数据模型 — 与 TypeScript types/index.ts 保持一致
"""
from datetime import datetime
from typing import Optional
from pydantic import BaseModel


class PriceRecordCreate(BaseModel):
    car_id: str
    region: str
    transaction_price: int      # 分
    freebies: list[str] = []
    source: str = "scraper"
    source_url: Optional[str] = None
    recorded_at: datetime


class CarRecord(BaseModel):
    brand: str
    model: str
    year: int
    trim: Optional[str] = None
    msrp: int                   # 分
    body_type: Optional[str] = None
    fuel_type: Optional[str] = None
    slug: str
