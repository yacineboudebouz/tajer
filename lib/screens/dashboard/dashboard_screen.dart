import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../core/utils/page_transitions.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/animated_counter.dart';
import '../../widgets/common/pressable_scale.dart';
import '../../widgets/common/staggered_entrance.dart';
import '../categories/categories_screen.dart';
import '../pos/pos_screen.dart';
import '../products/products_screen.dart';
import '../sales/sales_history_screen.dart';
import '../settings/settings_screen.dart';
import '../statistics/statistics_screen.dart';
import '../../widgets/common/tajer_app_bar.dart';
import '../../widgets/common/app_navigation_bar.dart';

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

  final List<Widget> _screens = [
    const _HomeTab(),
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

  void _goToPos() =>
      Navigator.push(context, workspaceRoute((_) => const PosScreen()));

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
    final reduceMotion = context.reduceMotion;
    final fabDuration = reduceMotion ? Duration.zero : AppDurations.medium;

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
      floatingActionButton: _currentIndex == 0
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: fabDuration,
              curve: AppCurves.pop,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: FloatingActionButton(
                heroTag: 'pos_fab',
                onPressed: _goToPos,
                child: const Icon(AppIcons.pos),
              ),
            )
          : null,
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: TajerAppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.pos),
            onPressed: () => Navigator.push(
              context,
              workspaceRoute((_) => const PosScreen()),
            ),
          ),
        ],
      ),
      body: Consumer2<SalesProvider, SettingsProvider>(
        builder: (context, salesProvider, settingsProvider, _) {
          final formatCurrency = settingsProvider.formatCurrency;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _QuickStatsCard(
                  title: l10n.todayRevenue,
                  value: salesProvider.getTodayRevenue(),
                  formatter: formatCurrency,
                  icon: AppIcons.calendar,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: l10n.today,
                        value: salesProvider.getTodaySalesCount().toDouble(),
                        formatter: (v) => v.toInt().toString(),
                        subtitle: l10n.salesCount,
                        icon: AppIcons.receipt,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: l10n.thisWeek,
                        value: salesProvider.getWeekRevenue(),
                        formatter: formatCurrency,
                        subtitle: l10n.revenue,
                        icon: AppIcons.calendar,
                        color: theme.colorScheme.tertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(l10n.quickActions, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _QuickActionGrid(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickStatsCard extends StatelessWidget {
  final String title;
  final double value;
  final String Function(double) formatter;
  final IconData icon;
  final Color color;

  const _QuickStatsCard({
    required this.title,
    required this.value,
    required this.formatter,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedCounter(
                    value: value,
                    formatter: formatter,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final double value;
  final String Function(double) formatter;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.formatter,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedCounter(
              value: value,
              formatter: formatter,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final actions = <_QuickActionData>[
      _QuickActionData(
        icon: AppIcons.pos,
        label: l10n.pos,
        onTap: () =>
            Navigator.push(context, workspaceRoute((_) => const PosScreen())),
      ),
      _QuickActionData(
        icon: AppIcons.addProduct,
        label: l10n.addProduct,
        onTap: () =>
            Navigator.push(context, detailRoute((_) => const ProductsScreen())),
      ),
      _QuickActionData(
        icon: AppIcons.category,
        label: l10n.categoryTitle,
        onTap: () => Navigator.push(
          context,
          detailRoute((_) => const CategoriesScreen()),
        ),
      ),
      _QuickActionData(
        icon: AppIcons.backup,
        label: l10n.backup,
        onTap: () =>
            Navigator.push(context, detailRoute((_) => const SettingsScreen())),
      ),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        for (var i = 0; i < actions.length; i++)
          StaggeredEntrance(
            index: i,
            child: _QuickActionTile(
              icon: actions[i].icon,
              label: actions[i].label,
              onTap: actions[i].onTap,
            ),
          ),
      ],
    );
  }
}

class _QuickActionData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PressableScale(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'quick_action_${icon.codePoint}',
                child: Icon(icon, size: 32, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
