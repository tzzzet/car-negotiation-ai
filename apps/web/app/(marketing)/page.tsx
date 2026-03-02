// 落地页 — Phase 1 会替换为真实内容
export default function HomePage() {
  return (
    <main className="min-h-screen flex flex-col items-center justify-center p-8">
      <h1 className="text-4xl font-bold text-center mb-4">
        买车前，先知道销售的底线
      </h1>
      <p className="text-lg text-gray-500 text-center mb-8 max-w-md">
        AI 驱动的汽车谈判助手，输入车型，立刻获取真实成交价区间和谈判策略
      </p>
      {/* Phase 1: 替换为真实搜索组件 */}
      <div className="w-full max-w-lg border-2 border-dashed border-gray-300 rounded-xl p-8 text-center text-gray-400">
        搜索框 — Phase 1 实现
      </div>
    </main>
  );
}
