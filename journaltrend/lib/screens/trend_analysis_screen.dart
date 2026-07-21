import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/search_provider.dart';

class TrendAnalysisScreen extends StatefulWidget {
  const TrendAnalysisScreen({super.key});

  @override
  State<TrendAnalysisScreen> createState() => _TrendAnalysisScreenState();
}

class _TrendAnalysisScreenState extends State<TrendAnalysisScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchProvider>();

    if (provider.currentTopic.isEmpty) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF1E1E2F)],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_rounded, size: 80, color: Colors.indigoAccent.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text(
                    'No Search Topic Yet',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Search for a topic first to analyze research trends.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (provider.isLoadingTrends) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF1E1E2F)],
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(color: Colors.indigoAccent),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1F2937)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Research Analytics',
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Insights for: ',
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.white60),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.indigoAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.indigoAccent.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        provider.currentTopic,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.tealAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 1. Publication Trend Chart
                _buildPublicationsTrendCard(provider),
                const SizedBox(height: 20),

                // 2. Top Authors Chart
                _buildTopAuthorsCard(provider),
                const SizedBox(height: 20),

                // 3. Journal Shares Chart
                _buildJournalSharesCard(provider),
                const SizedBox(height: 20),

                // 4. Author Productivity vs Impact Chart
                _buildAuthorProductivityCard(provider),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 1. Publication Trend Card (Line Chart)
  Widget _buildPublicationsTrendCard(SearchProvider provider) {
    final data = provider.yearlyTrends.where((d) {
      final y = int.tryParse(d.label);
      return y != null && y >= 2000 && y <= DateTime.now().year;
    }).toList();

    if (data.isEmpty) {
      return _buildEmptyChartCard('Publications per Year', 'No yearly trend data available.');
    }

    final double maxY = (data.map((d) => d.count).reduce((a, b) => a > b ? a : b) * 1.2).toDouble();
    final years = data.map((d) => int.parse(d.label)).toList();
    final double minX = years.reduce((a, b) => a < b ? a : b).toDouble();
    final double maxX = years.reduce((a, b) => a > b ? a : b).toDouble();

    return Card(
      color: Colors.white.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1. Publications per Year',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              'Tracking the growth of academic output over time',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            'Year ${spot.x.toInt()}: ${spot.y.toInt()} pubs',
                            GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.white.withValues(alpha: 0.05),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 5,
                        getTitlesWidget: (value, meta) {
                          final intYear = value.toInt();
                          if (intYear == 2025) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              intYear.toString(),
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: minX,
                  maxX: maxX,
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: data.map((d) {
                        final y = int.parse(d.label).toDouble();
                        return FlSpot(y, d.count.toDouble());
                      }).toList(),
                      isCurved: true,
                      color: Colors.tealAccent,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.tealAccent.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. Top Authors Card (Bar Chart)
  Widget _buildTopAuthorsCard(SearchProvider provider) {
    final data = provider.topAuthors.take(8).toList();

    if (data.isEmpty) {
      return _buildEmptyChartCard('Top Contributing Authors', 'No authors data available.');
    }

    final double maxY = (data.map((d) => d.count).reduce((a, b) => a > b ? a : b) * 1.2).toDouble();

    return Card(
      color: Colors.white.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '2. Top Contributing Authors',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              'Ranking authors by number of publications in this area',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  maxY: maxY,
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          int idx = value.toInt();
                          if (idx >= 0 && idx < data.length) {
                            String name = data[idx].label;
                            if (name.contains(',')) {
                              name = name.split(',')[0];
                            } else if (name.split(' ').length > 2) {
                              name = name.split(' ').last;
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Transform.rotate(
                                angle: -0.3,
                                child: Text(
                                  name,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 8),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                        reservedSize: 40,
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${data[group.x.toInt()].label}\n${rod.toY.toInt()} papers',
                          GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                  barGroups: data.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.count.toDouble(),
                          gradient: const LinearGradient(
                            colors: [Colors.indigoAccent, Colors.purpleAccent],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          width: 18,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Journal Shares Card (Donut Chart)
  Widget _buildJournalSharesCard(SearchProvider provider) {
    final rawData = provider.topJournals.take(5).toList();
    if (rawData.isEmpty) {
      return _buildEmptyChartCard('Journal Distribution', 'No journal data available.');
    }

    final colors = [
      Colors.indigoAccent,
      Colors.tealAccent,
      Colors.amberAccent,
      Colors.pinkAccent,
      Colors.purpleAccent,
    ];

    return Card(
      color: Colors.white.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '3. Journal Distribution',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              'Distribution of articles across leading scientific venues',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 40,
                        sections: rawData.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final val = entry.value;
                          return PieChartSectionData(
                            color: colors[idx % colors.length],
                            value: val.count.toDouble(),
                            title: '${val.count}',
                            radius: 35,
                            titleStyle: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: rawData.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final val = entry.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: colors[idx % colors.length],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  val.label,
                                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                                  overflow: TextOverflow.ellipsis,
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
            ),
          ],
        ),
      ),
    );
  }

  // 4. Author Productivity vs Impact Card (Scatter Plot)
  Widget _buildAuthorProductivityCard(SearchProvider provider) {
    final points = provider.authorImpactPoints;

    if (points.isEmpty) {
      return _buildEmptyChartCard('Author Productivity vs Impact', 'No productivity vs impact data available.');
    }

    final double maxX = (points.map((p) => p.paperCount).reduce((a, b) => a > b ? a : b) + 1).toDouble();
    final double maxY = (points.map((p) => p.totalCitations).reduce((a, b) => a > b ? a : b) * 1.1).toDouble();

    double xInterval = 1;
    if (maxX > 20) {
      xInterval = 5;
    } else if (maxX > 10) {
      xInterval = 2;
    }

    return Card(
      color: Colors.white.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '4. Author Productivity vs Impact',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              'Scatter plot mapping Paper Count (X) to Citation Sum (Y)',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: ScatterChart(
                ScatterChartData(
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (value) => FlLine(color: Colors.white.withValues(alpha: 0.05)),
                    getDrawingVerticalLine: (value) => FlLine(color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 45,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 9),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: xInterval,
                        getTitlesWidget: (value, meta) {
                          if (value != value.toInt().toDouble() || value.toInt() % xInterval.toInt() != 0) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              '${value.toInt()} pub(s)',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 9),
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: maxX,
                  minY: 0,
                  maxY: maxY,
                  scatterTouchData: ScatterTouchData(
                    touchTooltipData: ScatterTouchTooltipData(
                      getTooltipItems: (touchedSpot) {
                        final matching = points.where((p) =>
                            p.paperCount == touchedSpot.x.toInt() &&
                            p.totalCitations == touchedSpot.y.toInt()).toList();
                        if (matching.isNotEmpty) {
                          final names = matching.map((p) => p.authorName).join('\n');
                          return ScatterTooltipItem(
                            '$names\n${touchedSpot.x.toInt()} paper(s), ${touchedSpot.y.toInt()} citation(s)',
                            textStyle: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        }
                        return null;
                      },
                    ),
                  ),
                  scatterSpots: points.map((p) {
                    return ScatterSpot(
                      p.paperCount.toDouble(),
                      p.totalCitations.toDouble(),
                      dotPainter: FlDotCirclePainter(
                        radius: 6,
                        color: Colors.yellowAccent,
                        strokeWidth: 1.5,
                        strokeColor: Colors.black,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyChartCard(String title, String message) {
    return Card(
      color: Colors.white.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            Center(child: Text(message, style: const TextStyle(color: Colors.white60))),
          ],
        ),
      ),
    );
  }
}
