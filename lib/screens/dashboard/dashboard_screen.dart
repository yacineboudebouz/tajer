import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../core/utils/digits.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/sale.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/animated_counter.dart';
import '../../widgets/common/app_navigation_bar.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/pressable_scale.dart';
import '../categories/categories_screen.dart';
import '../pos/pos_screen.dart';
import '../products/products_screen.dart';
import '../sales/sale_detail_screen.dart';
import '../sales/sales_history_screen.dart';
import '../settings/settings_screen.dart';
import '../statistics/statistics_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _tabController;
  late final Animation<double> _tabCurve;
  late final Animation<double> _tabFade;
  late Animation<Offset> _tabSlide;

  // A getter rather than a field so _HomeTab can receive _switchTab: the
  // Home quick actions switch tabs instead of pushing copies of tab screens.
  List<Widget> get _screens => [
    _HomeTab(onSwitchTab: _switchTab),
    const ProductsScreen(),
    const SalesHistoryScreen(),
    const StatisticsScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = AnimationController(
      vsync: this,
      duration: AppDurations.medium,
      value: 1,
    );
    _tabCurve = CurvedAnimation(
      parent: _tabController,
      curve: AppCurves.easeOut,
    );
    _tabFade = _tabCurve;
    _tabSlide = Tween<Offset>(
      begin: const Offset(0.07, 0),
      end: Offset.zero,
    ).animate(_tabCurve);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (index == _currentIndex) return;

    // Tabs sit in a row, so they move along that row: the incoming tab comes
    // from the side you are travelling towards, mirrored in RTL. The old
    // version slid everything up from below, which said nothing at all.
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final forward = index > _currentIndex ? 1.0 : -1.0;
    final offset = (isRtl ? -forward : forward) * 0.07;

    setState(() {
      _currentIndex = index;
      _tabSlide = Tween<Offset>(
        begin: Offset(offset, 0),
        end: Offset.zero,
      ).animate(_tabCurve);
    });

    if (context.reduceMotion) {
      _tabController.value = 1;
    } else {
      _tabController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: FadeTransition(
        opacity: _tabFade,
        child: SlideTransition(
          position: _tabSlide,
          child: IndexedStack(index: _currentIndex, children: _screens),
        ),
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _switchTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(AppIcons.dashboard),
            selectedIcon: const Icon(AppIcons.dashboard),
            label: l10n.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(AppIcons.products),
            selectedIcon: const Icon(AppIcons.products),
            label: l10n.products,
          ),
          NavigationDestination(
            icon: const Icon(AppIcons.sales),
            selectedIcon: const Icon(AppIcons.sales),
            label: l10n.sales,
          ),
          NavigationDestination(
            icon: const Icon(AppIcons.statistics),
            selectedIcon: const Icon(AppIcons.statistics),
            label: l10n.statistics,
          ),
          NavigationDestination(
            icon: const Icon(AppIcons.settings),
            selectedIcon: const Icon(AppIcons.settings),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;

  const _HomeTab({required this.onSwitchTab});

  void _openPos(BuildContext context) =>
      Navigator.of(context).push(workspaceRoute((_) => const PosScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Consumer3<SalesProvider, SettingsProvider, CategoryProvider>(
          builder: (context, salesProvider, settingsProvider, categories, _) {
            final formatCurrency = settingsProvider.formatCurrency;
            final localeName = Localizations.localeOf(context).toLanguageTag();

            final todayRevenue = salesProvider.getTodayRevenue();
            final todayCount = salesProvider.getTodaySalesCount();
            final avgBasket = todayCount > 0 ? todayRevenue / todayCount : 0.0;

            final points = salesProvider.summary.dailySales;
            final yesterdayCount = points.length >= 2
                ? points[points.length - 2].salesCount
                : 0;
            final delta = yesterdayCount == 0
                ? (todayCount == 0 ? 0 : 100)
                : ((todayCount - yesterdayCount) / yesterdayCount * 100)
                      .round();
            final deltaText = delta >= 0 ? '+$delta' : '$delta';
            final activeDays = points
                .where((point) => point.salesCount > 0)
                .length;

            final lastBackup = settingsProvider.settings.lastBackupAt;
            final backupSubtitle = lastBackup == null
                ? l10n.backupNever
                : l10n.backupSavedAt(
                    Digits.toLatin(
                      DateFormat.Hm(localeName).format(lastBackup),
                    ),
                  );

            final recentSales = salesProvider.sales.take(3).toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PaperHeader(onOpenPos: () => _openPos(context)),
                  const SizedBox(height: 26),
                  Text(
                    paperSmallCaps(context, l10n.todayRevenue),
                    style: paperBodyStyle(
                      context,
                      size: 11,
                      weight: FontWeight.w600,
                      color: paper.muted,
                      letterSpacing: paperCapsSpacing(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedCounter(
                    value: todayRevenue,
                    formatter: formatCurrency,
                    style: paperDisplayStyle(
                      context,
                      size: 42,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${l10n.salesCompletedCount(todayCount)} · '
                    '${l10n.avgBasket(formatCurrency(avgBasket))}',
                    style: paperBodyStyle(
                      context,
                      size: 13,
                      weight: FontWeight.w400,
                      color: paper.muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _OpenRegisterButton(
                    paper: paper,
                    label: l10n.openRegister,
                    onTap: () => _openPos(context),
                  ),
                  const SizedBox(height: 22),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatCard(
                            paper: paper,
                            label: paperSmallCaps(context, l10n.salesToday),
                            icon: AppIcons.sales,
                            value: todayCount.toDouble(),
                            formatter: (v) => v.toInt().toString(),
                            subtitle: l10n.vsYesterday(deltaText),
                            subtitleColor: delta >= 0
                                ? AppColors.deltaGreen
                                : AppColors.favorite,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            paper: paper,
                            label: paperSmallCaps(context, l10n.thisWeek),
                            icon: AppIcons.calendar,
                            value: salesProvider.getWeekRevenue(),
                            formatter: formatCurrency,
                            subtitle: l10n.activeDaysCount(activeDays),
                            subtitleColor: paper.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SectionHeader(
                    paper: paper,
                    title: l10n.quickActions,
                    trailing: paperSmallCaps(context, l10n.counterTools),
                  ),
                  const SizedBox(height: 14),
                  _QuickActionGrid(
                    paper: paper,
                    onSwitchTab: onSwitchTab,
                    openPos: () => _openPos(context),
                    categoryCount: categories.categories.length,
                    backupSubtitle: backupSubtitle,
                  ),
                  if (recentSales.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _SectionHeader(
                      paper: paper,
                      title: l10n.recentSales,
                      trailingWidget: TextButton(
                        onPressed: () => onSwitchTab(2),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.viewAll,
                          style: paperBodyStyle(
                            context,
                            size: 13,
                            weight: FontWeight.w500,
                            color: paper.muted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (var i = 0; i < recentSales.length; i++) ...[
                      _RecentSaleRow(
                        paper: paper,
                        sale: recentSales[i],
                        formatCurrency: formatCurrency,
                        localeName: localeName,
                      ),
                      if (i < recentSales.length - 1)
                        Divider(height: 1, thickness: 1, color: paper.border),
                    ],
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OpenRegisterButton extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final VoidCallback onTap;

  const _OpenRegisterButton({
    required this.paper,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: paper.ink,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.category, size: 17, color: paper.bg),
              const SizedBox(width: 9),
              Text(
                label,
                style: paperBodyStyle(
                  context,
                  size: 15,
                  weight: FontWeight.w600,
                  color: paper.bg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final IconData icon;
  final double value;
  final String Function(double) formatter;
  final String subtitle;
  final Color subtitleColor;

  const _StatCard({
    required this.paper,
    required this.label,
    required this.icon,
    required this.value,
    required this.formatter,
    required this.subtitle,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: paper.card,
        border: Border.all(color: paper.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: paperBodyStyle(
                  context,
                  size: 11,
                  weight: FontWeight.w600,
                  color: paper.muted,
                  letterSpacing: paperCapsSpacing(context),
                ),
              ),
              const Spacer(),
              Icon(icon, size: 16, color: paper.muted),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedCounter(
            value: value,
            formatter: formatter,
            style: paperDisplayStyle(
              context,
              size: 27,
              weight: FontWeight.w600,
              color: paper.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: paperBodyStyle(
              context,
              size: 12.5,
              weight: FontWeight.w400,
              color: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final PaperPalette paper;
  final String title;
  final String? trailing;
  final Widget? trailingWidget;

  const _SectionHeader({
    required this.paper,
    required this.title,
    this.trailing,
    this.trailingWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: paperDisplayStyle(
            context,
            size: 23,
            weight: FontWeight.w600,
            color: paper.ink,
          ),
        ),
        const Spacer(),
        if (trailingWidget != null)
          trailingWidget!
        else if (trailing != null)
          Text(
            trailing!,
            style: paperBodyStyle(
              context,
              size: 11,
              weight: FontWeight.w600,
              color: paper.muted,
              letterSpacing: paperCapsSpacing(context),
            ),
          ),
      ],
    );
  }
}

class _QuickActionGrid extends StatelessWidget {
  final PaperPalette paper;
  final ValueChanged<int> onSwitchTab;
  final VoidCallback openPos;
  final int categoryCount;
  final String backupSubtitle;

  const _QuickActionGrid({
    required this.paper,
    required this.onSwitchTab,
    required this.openPos,
    required this.categoryCount,
    required this.backupSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Tab indexes in _DashboardScreenState._screens: 0 home, 1 products,
    // 2 sales, 3 statistics, 4 settings.
    final actions = <_QuickActionData>[
      _QuickActionData(
        icon: AppIcons.shop,
        tint: AppColors.chipMint,
        label: l10n.posRegisterTitle,
        subtitle: l10n.posRegisterSubtitle,
        onTap: openPos,
      ),
      _QuickActionData(
        icon: AppIcons.addProduct,
        tint: AppColors.chipPeach,
        label: l10n.addProduct,
        subtitle: l10n.addProductSubtitle,
        onTap: () => onSwitchTab(1),
      ),
      _QuickActionData(
        icon: AppIcons.category,
        tint: AppColors.chipAmber,
        label: l10n.categoryTitle,
        subtitle: l10n.categoriesAislesCount(categoryCount),
        onTap: () => Navigator.push(
          context,
          detailRoute((_) => const CategoriesScreen()),
        ),
      ),
      _QuickActionData(
        icon: AppIcons.backup,
        tint: AppColors.chipGray,
        label: l10n.backup,
        subtitle: backupSubtitle,
        onTap: () => onSwitchTab(4),
      ),
    ];

    // Fixed cell height (132) at any screen width: the aspect ratio is
    // derived from the available width so tiles keep their height on narrow
    // devices instead of shrinking until their content overflows.
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = (constraints.maxWidth - 12) / 2;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: cellWidth / 132,
          children: [
            for (final action in actions)
              _QuickActionTile(paper: paper, action: action),
          ],
        );
      },
    );
  }
}

class _QuickActionData {
  final IconData icon;
  final Color tint;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionData({
    required this.icon,
    required this.tint,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });
}

class _QuickActionTile extends StatelessWidget {
  final PaperPalette paper;
  final _QuickActionData action;

  const _QuickActionTile({required this.paper, required this.action});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return PressableScale(
      onTap: action.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: paper.card,
          border: Border.all(color: paper.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: action.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(action.icon, size: 20, color: AppColors.ink),
                ),
                const Spacer(),
                Transform.flip(
                  flipX: isRtl,
                  child: Icon(
                    Icons.arrow_outward,
                    size: 15,
                    color: paper.muted,
                  ),
                ),
              ],
            ),
            // Flexible gap: absorbs spare height, collapses to zero before
            // the column can overflow.
            const Spacer(),
            Text(
              action.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: paperBodyStyle(
                context,
                size: 15,
                weight: FontWeight.w600,
                color: paper.ink,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              action.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: paperBodyStyle(
                context,
                size: 12.5,
                weight: FontWeight.w400,
                color: paper.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSaleRow extends StatelessWidget {
  final PaperPalette paper;
  final Sale sale;
  final String Function(double) formatCurrency;
  final String localeName;

  const _RecentSaleRow({
    required this.paper,
    required this.sale,
    required this.formatCurrency,
    required this.localeName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final time = Digits.toLatin(
      DateFormat.Hm(localeName).format(sale.createdAt),
    );

    return InkWell(
      onTap: () => Navigator.push(
        context,
        detailRoute((_) => SaleDetailScreen(sale: sale)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.saleNumber(sale.saleNumber),
                    style: paperBodyStyle(
                      context,
                      size: 15,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$time · ${l10n.itemsCount(sale.items.length)}',
                    style: paperBodyStyle(
                      context,
                      size: 12.5,
                      weight: FontWeight.w400,
                      color: paper.muted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatCurrency(sale.totalAmount),
              style: paperBodyStyle(
                context,
                size: 15,
                weight: FontWeight.w600,
                color: paper.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
