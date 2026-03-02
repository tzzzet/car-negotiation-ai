import { NextRequest, NextResponse } from "next/server";

// POST /api/price-records/submit — 用户上报成交价
// Phase 1: 接入数据库写入
export async function POST(request: NextRequest) {
  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: "请求格式错误" }, { status: 400 });
  }

  // TODO Phase 1: 数据校验 + 写入数据库
  console.log("收到价格上报:", body);

  return NextResponse.json({
    success: true,
    message: "Phase 1: 数据库写入待实现",
  });
}
