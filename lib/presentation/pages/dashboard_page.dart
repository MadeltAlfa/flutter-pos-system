import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../manager/transaction_provider.dart';
import '../utils/app_styles.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/page_header.dart';
import '../../core/util/app_constants.dart';

class DashboardPage extends ConsumerWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const DashboardPage({super.key, required this.scaffoldKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime now = DateTime.now();
    final DateTime todayDate = DateTime(now.year, now.month, now.day);
    final DateTime monthDate = DateTime(now.year, now.month, 1);
    final todaySales = ref.watch(dailySalesProvider(todayDate));
    final thisMonthSales = ref.watch(monthlySalesProvider(monthDate));
    final todayProfit = ref.watch(dailyProfitProvider(todayDate));
    final thisMonthProfit = ref.watch(monthlyProfitProvider(monthDate));
    final weeklySales = ref.watch(weeklySalesProvider);
    final monthlyProfits = ref.watch(monthlyProfitListProvider);

    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.isMobile(context)
                ? AppStyles.spacingMd
                : AppStyles.spacingLg,
            vertical: AppStyles.spacingMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Dashboard',
                scaffoldKey: scaffoldKey,
              ),
              SizedBox(
                height: Responsive.isDesktop(context)
                    ? AppStyles.spacingLg
                    : AppStyles.spacingMd,
              ),
              // Summary Cards Grid
              _buildSummaryGrid(
                context,
                todaySales,
                thisMonthSales,
                todayProfit,
                thisMonthProfit,
              ),
              SizedBox(
                height: Responsive.isDesktop(context)
                    ? AppStyles.spacingLg
                    : AppStyles.spacingMd,
              ),
              // Line Chart
              DashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Penjualan Harian',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppStyles.gray700,
                      ),
                    ),
                    const SizedBox(height: AppStyles.spacingMd),
                    AspectRatio(
                      aspectRatio:
                          Responsive.isMobile(context) ? 9 / 4 : 16 / 6,
                      child: _buildDailySalesChart(context, weeklySales),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: Responsive.isDesktop(context)
                    ? AppStyles.spacingLg
                    : AppStyles.spacingMd,
              ),
              // Bar Chart
              DashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Profit Bulanan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppStyles.gray700,
                      ),
                    ),
                    const SizedBox(height: AppStyles.spacingMd),
                    AspectRatio(
                      aspectRatio:
                          Responsive.isMobile(context) ? 9 / 4 : 16 / 6,
                      child: _buildMonthlyProfitChart(context, monthlyProfits),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppStyles.spacingLg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(
    BuildContext context,
    AsyncValue<double> todaySales,
    AsyncValue<double> thisMonthSales,
    AsyncValue<double> todayProfit,
    AsyncValue<double> thisMonthProfit,
  ) {
    return GridView.count(
      crossAxisCount: Responsive.isMobile(context) ? 2 : 4,
      crossAxisSpacing:
          Responsive.isMobile(context) ? AppStyles.spacingSm : AppStyles.spacingMd,
      mainAxisSpacing:
          Responsive.isMobile(context) ? AppStyles.spacingSm : AppStyles.spacingMd,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: Responsive.isMobile(context)
          ? 1.4
          : Responsive.isTablet(context)
              ? 1.8
              : 2.0,
      children: [
        _buildSummaryCard(
          context,
          title: 'Penjualan Hari Ini',
          asyncValue: todaySales,
          icon: Icons.today_rounded,
          color: AppStyles.successColor,
          iconBgColor: AppStyles.successColor.withOpacity(0.1),
        ),
        _buildSummaryCard(
          context,
          title: 'Profit Hari Ini',
          asyncValue: todayProfit,
          icon: Icons.trending_up_rounded,
          color: AppStyles.infoColor,
          iconBgColor: AppStyles.infoColor.withOpacity(0.1),
        ),
        _buildSummaryCard(
          context,
          title: 'Penjualan Bulan Ini',
          asyncValue: thisMonthSales,
          icon: Icons.calendar_month_rounded,
          color: AppStyles.warningColor,
          iconBgColor: AppStyles.warningColor.withOpacity(0.1),
        ),
        _buildSummaryCard(
          context,
          title: 'Profit Bulan Ini',
          asyncValue: thisMonthProfit,
          icon: Icons.account_balance_wallet_rounded,
          color: AppStyles.primaryColor,
          iconBgColor: AppStyles.primaryColor.withOpacity(0.1),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required AsyncValue<double> asyncValue,
    required IconData icon,
    required Color color,
    required Color iconBgColor,
  }) {
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (Responsive.isDesktop(context)) ...[
                const SizedBox(width: AppStyles.spacingSm),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppStyles.gray500,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          if (!Responsive.isDesktop(context)) ...[
            const SizedBox(height: AppStyles.spacingSm),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppStyles.gray500,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppStyles.spacingXs),
          asyncValue.when(
            data: (total) => Text(
              '${AppConstants.defaultCurrency} ${total.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: Responsive.isMobile(context) ? 16 : 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            loading: () =>
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            error: (err, stack) => Text(
              'Error',
              style: TextStyle(fontSize: 12, color: AppStyles.dangerColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailySalesChart(BuildContext context, AsyncValue<List<double>> weeklySales) {
    return weeklySales.when(
      data: (salesData) {
        final maxY = salesData.isEmpty
            ? 6.0
            : (salesData.reduce((a, b) => a > b ? a : b) * 1.3).clamp(1.0, double.infinity);

        return LineChart(
          LineChartData(
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    return LineTooltipItem(
                      '${AppConstants.defaultCurrency} ${spot.y.toStringAsFixed(0)}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            gridData: FlGridData(show: false),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                    if (value.toInt() >= 0 && value.toInt() < days.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          days[value.toInt()],
                          style: TextStyle(
                            fontSize: Responsive.isMobile(context) ? 10 : 12,
                            color: AppStyles.gray400,
                          ),
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(
                  salesData.length,
                  (i) => FlSpot(i.toDouble(), salesData[i]),
                ),
                isCurved: true,
                curveSmoothness: 0.3,
                color: AppStyles.primaryColor,
                barWidth: 2.5,
                isStrokeCapRound: true,
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppStyles.primaryColor.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                dotData: FlDotData(show: false),
              ),
            ],
            minX: 0,
            maxX: 6,
            minY: 0,
            maxY: maxY,
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(
        child: Text('Gagal memuat data', style: TextStyle(color: AppStyles.gray400)),
      ),
    );
  }

  Widget _buildMonthlyProfitChart(BuildContext context, AsyncValue<List<double>> monthlyProfits) {
    return monthlyProfits.when(
      data: (profitData) {
        final now = DateTime.now();
        final months = List.generate(5, (i) {
          final month = DateTime(now.year, now.month - (4 - i), 1);
          return DateFormat('MMM').format(month);
        });

        final maxY = profitData.isEmpty
            ? 15.0
            : (profitData.reduce((a, b) => a > b ? a : b) * 1.3).clamp(1.0, double.infinity);

        return BarChart(
          BarChartData(
            gridData: FlGridData(show: false),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < months.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          months[value.toInt()],
                          style: TextStyle(
                            fontSize: Responsive.isMobile(context) ? 10 : 12,
                            color: AppStyles.gray400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(border: const Border()),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '${AppConstants.defaultCurrency} ${rod.toY.toStringAsFixed(0)}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
            barGroups: List.generate(profitData.length, (i) {
              return _makeBarGroup(i, profitData[i], AppStyles.successColor, maxY);
            }),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(
        child: Text('Gagal memuat data', style: TextStyle(color: AppStyles.gray400)),
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y, Color color, double maxY) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 16,
          color: color.withOpacity(y > maxY * 0.5 ? 1 : 0.5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(4),
          ),
        ),
      ],
    );
  }
}
