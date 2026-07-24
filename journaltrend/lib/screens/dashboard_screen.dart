import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../providers/search_provider.dart';
import '../providers/library_provider.dart';
import '../models/trend_data.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/glass_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<SearchProvider>();
    final libraryProvider = context.watch<LibraryProvider>();

    if (searchProvider.isLoadingTrends || searchProvider.isLoadingPublications) {
      return const BackgroundScaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF6366F1)),
        ),
      );
    }

    if (searchProvider.currentTopic.isEmpty) {
      return _buildLandingPage(context, libraryProvider);
    }

    return _buildDashboardStats(context, searchProvider);
  }

  Widget _buildLandingPage(BuildContext context, LibraryProvider libraryProvider) {
    return BackgroundScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Welcome to',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.white70,
                      letterSpacing: 1.2,
                    ),
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_outline_rounded, color: Colors.white),
                    ),
                    onPressed: () => context.push('/profile'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Journal Trend\nAnalyzer',
                style: GoogleFonts.outfit(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.1,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 32),
              
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Library',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${libraryProvider.savedPublications.length} Saved',
                          style: GoogleFonts.outfit(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.bookmarks_rounded,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 40),
              
              Text(
                'Quick Discover',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildTopicPill(context, 'Artificial Intelligence'),
                  _buildTopicPill(context, 'Quantum Computing'),
                  _buildTopicPill(context, 'Neuroscience'),
                  _buildTopicPill(context, 'Climate Change'),
                ],
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.go('/search');
                  },
                  icon: const Icon(Icons.search),
                  label: const Text('Start Custom Search'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopicPill(BuildContext context, String topic) {
    return InkWell(
      onTap: () {
        context.read<SearchProvider>().search(topic);
        context.go('/search');
      },
      borderRadius: BorderRadius.circular(30),
      child: GlassCard(
        borderRadius: 30,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        opacity: 0.1,
        blur: 20,
        child: Text(
          topic,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardStats(BuildContext context, SearchProvider provider) {
    return BackgroundScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Research Dashboard',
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
                            'Topic Focus: ',
                            style: GoogleFonts.inter(fontSize: 13, color: Colors.white60),
                          ),
                          Text(
                            provider.currentTopic,
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.person_outline_rounded, color: Theme.of(context).colorScheme.primary),
                    ),
                    onPressed: () => context.push('/profile'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // First row: Total Pubs (full width)
              _buildSummaryCard(
                context,
                'Total Publications',
                _formatNumber(provider.totalPublications),
                Icons.collections_bookmark_rounded,
                Theme.of(context).colorScheme.primary,
                isWide: true,
              ),
              const SizedBox(height: 16),
              // Second row: Avg Citations & Top Year
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      'Avg Citations',
                      _formatNumber(provider.averageCitations),
                      Icons.format_quote_rounded,
                      Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      'Top Year',
                      _getTopYear(provider.yearlyTrends),
                      Icons.calendar_today_rounded,
                      Colors.orangeAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Top Authors Section
              if (provider.topAuthors.isNotEmpty) ...[
                Text(
                  'Top Authors',
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 12),
                ...provider.topAuthors.take(3).map((author) => _buildListTile(context, author.label, '${_formatNumber(author.count)} Pubs', Icons.person)),
                const SizedBox(height: 24),
              ],

              // Top Journals Section
              if (provider.topJournals.isNotEmpty) ...[
                Text(
                  'Top Journals',
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 12),
                ...provider.topJournals.take(3).map((journal) => _buildListTile(context, journal.label, '${_formatNumber(journal.count)} Pubs', Icons.menu_book_rounded)),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value, IconData icon, Color color, {bool isWide = false}) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: isWide
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 36),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(title, style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
                  ],
                ),
              ],
            )
          : Column(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }

  String _getTopYear(List<TrendData> trends) {
    if (trends.isEmpty) return DateTime.now().year.toString();
    var top = trends.first;
    for (var t in trends) {
      if (t.count > top.count) top = t;
    }
    return top.label;
  }

  String _formatNumber(int number) {
    return NumberFormat.compact().format(number);
  }

  Widget _buildListTile(BuildContext context, String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 12,
        opacity: 0.05,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.white60),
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
