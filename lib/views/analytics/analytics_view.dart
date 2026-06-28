import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';
import '../../viewmodels/analytics_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/skeleton_loader.dart';

class AnalyticsView extends ConsumerStatefulWidget {
  const AnalyticsView({Key? key}) : super(key: key);

  @override
  ConsumerState<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends ConsumerState<AnalyticsView> {
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
  int _activeMonthlyIndex = -1;
  int _touchedPieIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsProvider.notifier).loadDashboardAnalytics();
    });
  }

  // Returns standard distinct visual colors for each category
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'shopping':
        return LuminousTheme.primary; // Electric Lime
      case 'food':
        return LuminousTheme.success; // Lime Green
      case 'transport':
        return const Color(0xFFC0C1FF); // Pale Indigo
      case 'housing':
        return const Color(0xFF4F51DD); // Digital Blue
      case 'entertainment':
        return const Color(0xFFFFB4AB); // Coral Pink
      case 'groceries':
        return const Color(0xFFDCE2F7); // Slate Blue
      default:
        return LuminousTheme.secondaryText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(analyticsProvider);

    final summary = state.summary;
    final totalBalance = (summary?['total_balance'] as num?)?.toDouble() ?? 0.0;
    final totalIncome = (summary?['total_income'] as num?)?.toDouble() ?? 0.0;
    final totalExpense = (summary?['total_expense'] as num?)?.toDouble() ?? 0.0;

    return Scaffold(
      body: state.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: LuminousTheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Compiling analytics portfolio...',
                    style: GoogleFonts.plusJakartaSans(color: LuminousTheme.secondaryText),
                  )
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20.0, 60.0, 20.0, 120.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(
                    'Analytics',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Advanced cash velocity & breakdowns',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: LuminousTheme.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Analytics Summary KPIs row
                  Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          title: 'Net Asset Value',
                          value: _currencyFormat.format(totalBalance),
                          growth: '+12.4%',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          title: 'Monthly Cash Burn',
                          value: _currencyFormat.format(totalExpense),
                          growth: '-6.2%',
                          isNegative: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 1. Line Chart Widget (Monthly spending velocity)
                  Text(
                    'Cash Flow Trajectory',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Velocity (6 Months)',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // Line legends
                            Row(
                              children: [
                                _buildLegendIndicator(color: LuminousTheme.success, label: 'Income'),
                                const SizedBox(width: 12),
                                _buildLegendIndicator(color: const Color(0xFF9E00FF), label: 'Expense'),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 200,
                          child: LineChart(
                            _buildLineChartData(state.monthlyVelocity),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 2. Pie Chart Widget (Category breakdown)
                  Text(
                    'Expense Breakdowns',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      children: [
                        Text(
                          'Category Distribution',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        state.categoryAnalytics.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(40.0),
                                child: Text(
                                  'No expense logs logged this month.',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: LuminousTheme.secondaryText.withOpacity(0.5),
                                  ),
                                ),
                              )
                            : Row(
                                children: [
                                  // The Pie Chart itself
                                  Expanded(
                                    flex: 4,
                                    child: SizedBox(
                                      height: 160,
                                      child: PieChart(
                                        PieChartData(
                                          pieTouchData: PieTouchData(
                                            touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                              setState(() {
                                                if (!event.isInterestedForInteractions ||
                                                    pieTouchResponse == null ||
                                                    pieTouchResponse.touchedSection == null) {
                                                  _touchedPieIndex = -1;
                                                  return;
                                                }
                                                _touchedPieIndex = pieTouchResponse
                                                    .touchedSection!.touchedSectionIndex;
                                              });
                                            },
                                          ),
                                          borderData: FlBorderData(show: false),
                                          sectionsSpace: 4,
                                          centerSpaceRadius: 40,
                                          sections: _buildPieChartSections(state.categoryAnalytics),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Rankings and Legend breakdown on right
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: state.categoryAnalytics.take(4).map<Widget>((cat) {
                                        final String name = cat['category'];
                                        final double amt = (cat['amount'] as num).toDouble();
                                        final double pct = (cat['percentage'] as num).toDouble();
                                        final color = _getCategoryColor(name);

                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 10.0),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  color: color,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  name,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: LuminousTheme.onBackground,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                '${pct.toStringAsFixed(0)}%',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: LuminousTheme.secondaryText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String growth,
    bool isNegative = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: LuminousTheme.surfaceLow.withOpacity(0.65),
        borderRadius: BorderRadius.circular(24.0),
        border: LuminousTheme.glassBorder,
        boxShadow: LuminousTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: LuminousTheme.secondaryText.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                isNegative ? Icons.arrow_downward : Icons.arrow_upward,
                size: 14,
                color: isNegative ? LuminousTheme.error : LuminousTheme.success,
              ),
              const SizedBox(width: 4),
              Text(
                growth,
                style: GoogleFonts.plusJakartaSans(
                  color: isNegative ? LuminousTheme.error : LuminousTheme.success,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendIndicator({required Color color, required String label}) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // fl_chart configurations for spending velocity lines
  LineChartData _buildLineChartData(List<dynamic> velocity) {
    if (velocity.isEmpty) return LineChartData();

    final List<FlSpot> incomeSpots = [];
    final List<FlSpot> expenseSpots = [];

    for (int i = 0; i < velocity.length; i++) {
      final inc = (velocity[i]['income'] as num).toDouble();
      final exp = (velocity[i]['expense'] as num).toDouble();
      incomeSpots.add(FlSpot(i.toDouble(), inc));
      expenseSpots.add(FlSpot(i.toDouble(), exp));
    }

    return LineChartData(
      lineTouchData: LineTouchData(
        handleBuiltInTouches: true,
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: LuminousTheme.surfaceHigh,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              return LineTooltipItem(
                _currencyFormat.format(spot.y),
                GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();
          },
        ),
      ),
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= velocity.length) return const SizedBox();
              
              // Extract month name (substring of YYYY-MM)
              final String monthString = velocity[index]['month'];
              final String monthName = DateFormat('MMM').format(
                DateTime.parse('$monthString-01'),
              );

              return Text(
                monthName,
                style: GoogleFonts.plusJakartaSans(
                  color: LuminousTheme.secondaryText.withOpacity(0.6),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        // Income Line (Green)
        LineChartBarData(
          spots: incomeSpots,
          isCurved: true,
          color: LuminousTheme.success,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: LuminousTheme.success.withOpacity(0.05),
          ),
        ),
        // Expense Line (Purple Gradient)
        LineChartBarData(
          spots: expenseSpots,
          isCurved: true,
          color: const Color(0xFF9E00FF),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF9E00FF).withOpacity(0.05),
          ),
        ),
      ],
    );
  }

  // Pie slices config
  List<PieChartSectionData> _buildPieChartSections(List<dynamic> categories) {
    return List.generate(categories.length, (i) {
      final cat = categories[i];
      final String name = cat['category'];
      final double val = (cat['amount'] as num).toDouble();
      final double pct = (cat['percentage'] as num).toDouble();
      final isTouched = i == _touchedPieIndex;
      final radius = isTouched ? 50.0 : 40.0;
      final fontSize = isTouched ? 14.0 : 11.0;
      final color = _getCategoryColor(name);

      return PieChartSectionData(
        color: color,
        value: val,
        title: '${pct.toStringAsFixed(0)}%',
        radius: radius,
        titleStyle: GoogleFonts.plusJakartaSans(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: LuminousTheme.surfaceBase,
        ),
      );
    });
  }
}
