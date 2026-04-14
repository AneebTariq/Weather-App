import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:upgrader/upgrader.dart';
import '../../provider/weather_provider.dart';
import '../../utils/app_theme.dart';
import '../common_widget/daily_panel.dart';
import '../common_widget/hourly_strip.dart';
import '../common_widget/search_sheet.dart';
import '../common_widget/sky_background.dart';
import '../common_widget/stats_panel.dart';
import '../common_widget/weather_orb.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UpgradeAlert(
      showReleaseNotes: true,
      dialogStyle: UpgradeDialogStyle.material,
      upgrader: Upgrader(
        durationUntilAlertAgain: const Duration(days: 1),
      ),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Consumer<WeatherProvider>(
          builder: (context, prov, _) {
            return SkyBackground(
              weather: prov.data?.current,
              child: _buildContent(context, prov),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WeatherProvider prov) {
    if (prov.isLoading) return _loadingView();
    if (prov.hasError) return _errorView(context, prov);
    if (prov.hasData) return _dataView(context, prov);
    return _loadingView();
  }

  // ── Loading ────────────────────────────────────────────────────────────────
  Widget _loadingView() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 100,
          height: 100,
        ),
        SizedBox(height: 20,),
        SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.sunny),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'READING THE SKIES',
          style: GoogleFonts.rajdhani(
            color: AppTheme.textTertiary,
            fontSize: 11,
            letterSpacing: 3.0,
          ),
        ),
      ],
    ),
  );

  // ── Error ──────────────────────────────────────────────────────────────────
  Widget _errorView(BuildContext context, WeatherProvider prov) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: AppTheme.textTertiary,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            'Unable to fetch weather',
            style: GoogleFonts.exo2(
              color: AppTheme.textSecondary,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            prov.errorMsg,
            style: GoogleFonts.exo2(color: AppTheme.textTertiary, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: prov.refresh,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.textPrimary,
              side: const BorderSide(color: AppTheme.border),
            ),
            child: Text(
              'RETRY',
              style: GoogleFonts.rajdhani(letterSpacing: 2.0),
            ),
          ),
        ],
      ),
    ),
  );

  // ── Main data view ─────────────────────────────────────────────────────────
  Widget _dataView(BuildContext context, WeatherProvider prov) {
    final data = prov.data!;
    final current = data.current;
    final accent = AppTheme.getWeatherAccent(
      current.weatherCode,
      current.isDay,
    );

    return RefreshIndicator(
      onRefresh: prov.refresh,
      color: accent,
      strokeWidth: 1.5,
      backgroundColor: AppTheme.card,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // ── Header ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: _Header(
                location: prov.location,
                dateStr: DateFormat('EEEE, MMMM d').format(DateTime.now()),
                onSearch: () => _openSearch(context),
              ),
            ),
          ),

          // ── Orb ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 16),
                WeatherOrb(weather: current, size: 272),
                const SizedBox(height: 14),
                // Condition label
                Text(
                  AppTheme.getWeatherDescription(
                    current.weatherCode,
                    current.isDay,
                  ).toUpperCase(),
                  style: GoogleFonts.rajdhani(
                    color: accent.withOpacity(0.85),
                    fontSize: 13,
                    letterSpacing: 3.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                // Humidity label under orb
                Text(
                  'Humidity  ${current.humidity}%  ·  UV  ${current.uvIndex.toStringAsFixed(1)}',
                  style: GoogleFonts.exo2(
                    color: AppTheme.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),

          // ── Hourly waveform ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: HourlyStrip(hourly: data.hourly, accentColor: accent),
          ),

          SliverToBoxAdapter(child: const SizedBox(height: 28)),

          // ── Daily forecast ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: DailyPanel(daily: data.daily, accentColor: accent),
          ),

          SliverToBoxAdapter(child: const SizedBox(height: 28)),

          // ── Stats ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: StatsPanel(weather: current, accentColor: accent),
          ),

          // ── Bottom padding ───────────────────────────────────────────
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  void _openSearch(BuildContext context) {
    context.read<WeatherProvider>().openSearch();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SearchSheet(),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final String location;
  final String dateStr;
  final VoidCallback onSearch;

  const _Header({
    required this.location,
    required this.dateStr,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateStr.toUpperCase(),
                  style: GoogleFonts.rajdhani(
                    color: AppTheme.textTertiary,
                    fontSize: 10,
                    letterSpacing: 2.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppTheme.textSecondary,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        location,
                        style: GoogleFonts.exo2(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Search button
          GestureDetector(
            onTap: onSearch,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: const Icon(
                Icons.search_rounded,
                color: AppTheme.textSecondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
