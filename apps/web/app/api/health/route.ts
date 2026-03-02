import { NextResponse } from "next/server";

// GET /api/health — 健康检查，CI/CD 验证用
export async function GET() {
  return NextResponse.json({
    status: "ok",
    timestamp: new Date().toISOString(),
    version: process.env.npm_package_version ?? "0.1.0",
  });
}
