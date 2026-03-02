// 车型价格情报页 — Phase 1 核心页面
// URL: /car/[id] e.g. /car/byd-han-2024
interface CarPageProps {
  params: Promise<{ id: string }>;
}

export default async function CarPage({ params }: CarPageProps) {
  const { id } = await params;

  return (
    <div className="space-y-6">
      <div className="border-2 border-dashed border-gray-300 rounded-xl p-8 text-center text-gray-400">
        价格仪表盘 — Phase 1 实现 (car id: {id})
      </div>
      <div className="border-2 border-dashed border-gray-300 rounded-xl p-8 text-center text-gray-400">
        成交价区间图表 — Phase 1 实现
      </div>
      <div className="border-2 border-dashed border-gray-300 rounded-xl p-8 text-center text-gray-400">
        可要求的赠品清单 — Phase 1 实现
      </div>
      <div className="border-2 border-dashed border-gray-300 rounded-xl p-8 text-center text-gray-400">
        「生成我的谈判策略」— Phase 2 实现
      </div>
    </div>
  );
}
