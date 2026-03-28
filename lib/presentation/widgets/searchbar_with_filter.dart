import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/core/theme/app_theme.dart';
import 'package:makla_easy/presentation/providers/restaurant_providers.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SearchBarWithFilter extends ConsumerStatefulWidget {
  const SearchBarWithFilter({super.key});

  @override
  ConsumerState<SearchBarWithFilter> createState() =>
      _SearchBarWithFilterState();
}

class _SearchBarWithFilterState extends ConsumerState<SearchBarWithFilter> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final notifier = ref.read(searchQueryProvider.notifier);
      notifier.state = _controller.text;
      setState(() => _hasText = _controller.text.isNotEmpty);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.cardColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.18),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Search icon ──────────────────────────────────────────
          Icon(Icons.search_rounded,
              color: isDark ? Colors.white54 : Colors.grey, size: 20),
          const SizedBox(width: 8),

          // ── Text field ───────────────────────────────────────────
          Expanded(
            child: TextField(
              controller: _controller,
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: '${l10n.search}...',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white54 : Colors.grey,
                  fontSize: 14,
                ),
                fillColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),

          // ── Clear / filter button ────────────────────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _hasText
                ? GestureDetector(
                    key: const ValueKey('clear'),
                    onTap: _clear,
                    child: const Icon(Icons.close_rounded,
                        color: Colors.grey, size: 20),
                  )
                : Container(),
            // Container(
            //     key: const ValueKey('filter'),
            //     height: 34,
            //     width: 34,
            //     decoration: const BoxDecoration(
            //       color: AppTheme.primaryColor,
            //       shape: BoxShape.circle,
            //     ),
            //     child: const Icon(
            //       Icons.tune_rounded,
            //       color: Colors.white,
            //       size: 18,
            //     ),
            //   ),
          ),
        ],
      ),
    );
  }
}
