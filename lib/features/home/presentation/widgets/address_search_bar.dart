import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Search bar widget for filtering addresses
class AddressSearchBar extends StatefulWidget {
  final ValueChanged<String> onSearchChanged;

  const AddressSearchBar({
    super.key,
    required this.onSearchChanged,
  });

  @override
  State<AddressSearchBar> createState() => _AddressSearchBarState();
}

class _AddressSearchBarState extends State<AddressSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        controller: _controller,
        onChanged: (value) {
          setState(() {}); // clear button
          widget.onSearchChanged(value);
        },
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context)!.searchSavedAddresses,
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey[600]),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_controller.text.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.clear_rounded, color: Colors.grey[600]),
                  onPressed: () {
                    _controller.clear();
                    setState(() {});
                    widget.onSearchChanged('');
                  },
                ),
              VoiceSearchButton(
                onResult: (text) {
                  _controller.value = TextEditingValue(
                    text: text,
                    selection: TextSelection.collapsed(offset: text.length),
                  );
                  setState(() {});
                  widget.onSearchChanged(text);
                },
              ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
