// Marketing 路由组 layout — 落地页、关于页等公开页面共用
export default function MarketingLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="min-h-screen bg-white">
      {/* Phase 1: 加入导航栏 */}
      {children}
      {/* Phase 1: 加入 Footer */}
    </div>
  );
}
