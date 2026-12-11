import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';

/// Voice search through the phone's own speech popup (Android's
/// RecognizerIntent, handled in MainActivity.kt). The popup records, so the
/// app needs no microphone permission. Elsewhere (iOS, web, phones without a
/// speech service) it is simply not offered.
class VoiceSearch {
  VoiceSearch._();

  static const MethodChannel _channel = MethodChannel('taksh/voice_search');
  static Future<bool>? _available;

  /// Whether this phone can do voice search (asked once, then remembered).
  static Future<bool> isAvailable() => _available ??= _checkAvailable();

  static Future<bool> _checkAvailable() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } catch (_) {
      return false; // no handler (e.g. tests) or the check failed
    }
  }

  /// Opens the speech popup and returns what was said, or null when the
  /// customer cancelled, nothing was heard or voice search is not possible.
  static Future<String?> listen({Locale? locale}) async {
    if (!await isAvailable()) return null;
    try {
      final text = await _channel.invokeMethod<String>('listen', {
        if (locale != null) 'locale': _languageTag(locale),
      });
      final spoken = text?.trim();
      return (spoken == null || spoken.isEmpty) ? null : spoken;
    } catch (_) {
      return null;
    }
  }

  /// "en" -> "en-IN", "hi" -> "hi-IN": Indian accents and names by default.
  static String _languageTag(Locale locale) {
    final country = locale.countryCode;
    return '${locale.languageCode}-${(country == null || country.isEmpty) ? 'IN' : country}';
  }
}

/// Mic button for a search box. Hidden when the phone has no voice search, so
/// it can go next to any search field safely. [onResult] gets the spoken text.
class VoiceSearchButton extends StatefulWidget {
  final ValueChanged<String> onResult;
  final Color? _color;
  final double iconSize;

  /// Mic colour; the theme's brand colour unless one is given.
  Color get color => _color ?? HomeDesign.brandGreen;

  /// Pale green circle behind the mic (for search bars on white).
  final bool filled;

  const VoiceSearchButton({
    super.key,
    required this.onResult,
    Color? color,
    this.iconSize = 22,
    this.filled = false,
  }) : _color = color;

  @override
  State<VoiceSearchButton> createState() => _VoiceSearchButtonState();
}

class _VoiceSearchButtonState extends State<VoiceSearchButton> {
  late final Future<bool> _available = VoiceSearch.isAvailable();
  bool _listening = false;

  Future<void> _listen() async {
    if (_listening) return;
    FocusScope.of(context).unfocus();
    setState(() => _listening = true);
    final text = await VoiceSearch.listen(locale: Localizations.maybeLocaleOf(context));
    if (!mounted) return;
    setState(() => _listening = false);
    if (text != null) widget.onResult(text);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _available,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        final icon = Icon(
          _listening ? Icons.mic_rounded : Icons.mic_none_rounded,
          size: widget.iconSize,
          color: widget.filled ? HomeDesign.brandGreen : widget.color,
        );
        return Semantics(
          button: true,
          label: 'Voice search',
          excludeSemantics: true,
          child: IconButton(
            tooltip: 'Voice search',
            onPressed: _listen,
            visualDensity: VisualDensity.compact,
            icon: widget.filled
                ? Container(
                    width: widget.iconSize + 14,
                    height: widget.iconSize + 14,
                    decoration: BoxDecoration(
                      color: HomeDesign.brandGreenSoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: icon,
                  )
                : icon,
          ),
        );
      },
    );
  }
}
