// App 路由组 layout — 所有需要用户数据的功能页共用
// Phase 3: 加入 Auth 检查
export default function AppLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="min-h-screen bg-gray-50">
      {/* Phase 1: 加入应用内导航 */}
      <main className="max-w-5xl mx-auto px-4 py-8">
        {children}
      </main>
    </div>
  );
}
