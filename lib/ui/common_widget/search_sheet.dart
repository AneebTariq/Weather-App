import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../provider/weather_provider.dart';
import '../../utils/app_theme.dart';


class SearchSheet extends StatefulWidget {
  const SearchSheet({super.key});

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<SearchSheet> {
  final _controller = TextEditingController();
  final _focus      = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, prov, _) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D1117),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(color: AppTheme.border, width: 0.5),
          ),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 20),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Text(
                      'SEARCH LOCATION',
                      style: GoogleFonts.rajdhani(
                        color: AppTheme.textTertiary,
                        fontSize: 11,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        prov.closeSearch();
                        Navigator.of(context).pop();
                      },
                      child: const Icon(Icons.close_rounded,
                          color: AppTheme.textTertiary, size: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Search input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller:  _controller,
                  focusNode:   _focus,
                  style: GoogleFonts.exo2(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                  ),
                  cursorColor: AppTheme.sunny,
                  decoration: InputDecoration(
                    hintText: 'City name…',
                    hintStyle: GoogleFonts.exo2(
                        color: AppTheme.textTertiary, fontSize: 16),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppTheme.textTertiary),
                    filled:      true,
                    fillColor:   AppTheme.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppTheme.border, width: 0.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppTheme.border, width: 0.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppTheme.sunny, width: 1.0),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                  onChanged: (q) => prov.search(q),
                ),
              ),
              const SizedBox(height: 12),

              // Results
              if (prov.searchResults.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: prov.searchResults.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 0,
                      thickness: 0.4,
                      color: AppTheme.border,
                    ),
                    itemBuilder: (ctx, i) {
                      final loc = prov.searchResults[i];
                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        leading: const Icon(Icons.location_on_outlined,
                            color: AppTheme.textTertiary, size: 18),
                        title: Text(
                          loc.name,
                          style: GoogleFonts.exo2(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: loc.admin1 != null || loc.country.isNotEmpty
                            ? Text(
                                [if (loc.admin1 != null) loc.admin1!, loc.country]
                                    .join(', '),
                                style: GoogleFonts.exo2(
                                    color: AppTheme.textTertiary, fontSize: 12),
                              )
                            : null,
                        onTap: () async {
                          await prov.selectLocation(loc);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                      );
                    },
                  ),
                )
              else if (_controller.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Text(
                    'No results found.',
                    style: GoogleFonts.exo2(color: AppTheme.textTertiary),
                  ),
                )
              else
                const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
