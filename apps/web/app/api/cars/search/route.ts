import { NextRequest, NextResponse } from "next/server";

// GET /api/cars/search?q=汉&region=上海
// Phase 1: 接入真实数据库
export async function GET(request: NextRequest) {
  const { searchParams } = new URL(request.url);
  const q = searchParams.get("q");
  const region = searchParams.get("region") ?? "全国";

  if (!q || q.trim().length === 0) {
    return NextResponse.json(
      { error: "请输入车型名称" },
      { status: 400 }
    );
  }

  // TODO Phase 1: 替换为真实数据库查询
  return NextResponse.json({
    query: q,
    region,
    results: [],
    message: "Phase 1: 数据库查询待实现",
  });
}
