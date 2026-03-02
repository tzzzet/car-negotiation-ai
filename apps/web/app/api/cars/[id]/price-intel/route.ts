import { NextRequest, NextResponse } from "next/server";

// GET /api/cars/[id]/price-intel — 获取某车型价格情报
// Phase 1: 接入真实数据库
export async function GET(
  _request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const { id } = await params;

  // TODO Phase 1: 替换为真实数据库查询
  return NextResponse.json({
    carId: id,
    priceIntel: null,
    message: "Phase 1: 价格情报查询待实现",
  });
}
