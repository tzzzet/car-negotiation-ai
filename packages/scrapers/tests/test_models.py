"""
爬虫测试骨架 — Phase 1 后期补充真实测试用例
"""
import pytest
from src.models import PriceRecordCreate


def test_price_record_model_valid():
    """价格记录模型：有效数据"""
    from datetime import datetime
    record = PriceRecordCreate(
        car_id="test-car-id",
        region="上海",
        transaction_price=14500000,  # 14.5万元
        freebies=["贴膜", "脚垫"],
        recorded_at=datetime.now(),
    )
    assert record.transaction_price == 14500000
    assert "贴膜" in record.freebies


def test_price_record_model_defaults():
    """价格记录模型：默认值"""
    from datetime import datetime
    record = PriceRecordCreate(
        car_id="test-car-id",
        region="北京",
        transaction_price=20000000,
        recorded_at=datetime.now(),
    )
    assert record.source == "scraper"
    assert record.freebies == []
