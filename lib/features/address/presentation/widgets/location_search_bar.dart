import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/location.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/place_suggestion.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// A search bar widget for searching locations
class LocationSearchBar extends StatefulWidget {
  final ValueChanged<String> onSearch;
  final ValueChanged<Location>? onLocationSelected;
  final List<Location> searchResults;

  /// Type-ahead suggestions (name + area). Shown instead of [searchResults]
  /// when present; picking one calls [onSuggestionSelected].
  final List<PlaceSuggestion> suggestions;
  final ValueChanged<PlaceSuggestion>? onSuggestionSelected;
  final bool isLoading;

  const LocationSearchBar({
    super.key,
    required this.onSearch,
    this.onLocationSelected,
    this.searchResults = const [],
    this.suggestions = const [],
    this.onSuggestionSelected,
    this.isLoading = false,
  });

  @override
  State<LocationSearchBar> createState() => _LocationSearchBarState();
}

class _LocationSearchBarState extends State<LocationSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showResults = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _showResults = _focusNode.hasFocus && _hasResults;
      });
    });
  }

  bool get _hasResults =>
      widget.searchResults.isNotEmpty || widget.suggestions.isNotEmpty;

  @override
  void didUpdateWidget(LocationSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchResults != oldWidget.searchResults ||
        widget.suggestions != oldWidget.suggestions) {
      setState(() {
        _showResults = _focusNode.hasFocus && _hasResults;
      });
    }
  }

  /// What the customer said: search for that place; the box takes focus
  /// again so the suggestions show when they arrive.
  void _onVoice(String text) {
    _debounce?.cancel();
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
    widget.onSearch(text);
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search field
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            border: Border.all(color: HomeDesign.searchBorder, width: 1.3),
            boxShadow: HomeDesign.cardShadow,
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            style: HomeDesign.body.copyWith(color: HomeDesign.ink, fontSize: 15),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.searchAreaStreetName,
              hintStyle: HomeDesign.searchHint,
              prefixIcon: const Icon(Icons.search_rounded, color: HomeDesign.brandGreenDark),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: HomeDesign.brandGreen),
                      ),
                    )
                  else if (_controller.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear_rounded, color: HomeDesign.inkMuted),
                      onPressed: () {
                        _controller.clear();
                        setState(() {
                          _showResults = false;
                        });
                      },
                    ),
                  VoiceSearchButton(onResult: _onVoice),
                  const SizedBox(width: 4),
                ],
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: (value) {
              _debounce?.cancel();
              // Type-ahead: suggestions from the 2nd letter ("al" -> Alpha One Mall)
              if (value.trim().length >= 2) {
                _debounce = Timer(
                  const Duration(milliseconds: 300),
                  () => widget.onSearch(value.trim()),
                );
              } else if (value.isEmpty) {
                setState(() {
                  _showResults = false;
                });
              }
            },
          ),
        ),

        // Type-ahead suggestions
        if (_showResults && widget.suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: HomeDesign.cardRadius,
              border: Border.all(color: HomeDesign.line),
              boxShadow: HomeDesign.cardShadow,
            ),
            constraints: const BoxConstraints(maxHeight: 340),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: widget.suggestions.length,
              itemBuilder: (context, index) {
                final s = widget.suggestions[index];
                return ListTile(
                  dense: true,
                  leading: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: HomeDesign.brandGreenSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.location_on_rounded, size: 18, color: HomeDesign.brandGreen),
                  ),
                  title: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: s.mainText,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: HomeDesign.ink,
                          ),
                        ),
                        if (s.secondaryText.isNotEmpty)
                          TextSpan(
                            text: '  ${s.secondaryText}',
                            style: const TextStyle(color: HomeDesign.inkMuted),
                          ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    _controller.text = s.mainText;
                    setState(() {
                      _showResults = false;
                    });
                    _focusNode.unfocus();
                    widget.onSuggestionSelected?.call(s);
                  },
                );
              },
            ),
          ),

        // Search results
        if (_showResults && widget.searchResults.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: HomeDesign.cardRadius,
              border: Border.all(color: HomeDesign.line),
              boxShadow: HomeDesign.cardShadow,
            ),
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: widget.searchResults.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: HomeDesign.line),
              itemBuilder: (context, index) {
                final location = widget.searchResults[index];
                return ListTile(
                  leading: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: HomeDesign.brandGreenSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.location_on_rounded, size: 18, color: HomeDesign.brandGreen),
                  ),
                  title: Text(
                    location.formattedAddress ?? 'Unknown location',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: HomeDesign.inkMuted,
                        ),
                  ),
                  onTap: () {
                    _controller.text = location.formattedAddress ?? '';
                    setState(() {
                      _showResults = false;
                    });
                    _focusNode.unfocus();
                    widget.onLocationSelected?.call(location);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
