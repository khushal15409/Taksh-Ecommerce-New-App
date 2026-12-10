import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// What the search screen gets when it is opened from a photo (GoRouter `extra`).
class ImageSearchArgs {
  /// The picked (already resized) photo on the phone.
  final String imagePath;

  const ImageSearchArgs(this.imagePath);
}

/// Image search: the customer takes or picks a photo of a product, the server
/// reads it and the search screen lists products that look like it
/// (POST /common/image-search).
class ImageSearch {
  ImageSearch._();

  static final ImagePicker _picker = ImagePicker();

  /// Asks camera or gallery, then returns the photo's path, or null when the
  /// customer cancelled. The photo is resized here (about 1280 px, JPEG 80):
  /// enough to read a pack, small and quick to upload.
  static Future<String?> pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(l10n.imageSearch, style: HomeDesign.sectionTitle),
            ),
            ListTile(
              leading: Icon(Icons.photo_camera_outlined, color: HomeDesign.brandGreen),
              title: Text(l10n.imageSearchTakePhoto),
              onTap: () => Navigator.pop(sheet, ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: HomeDesign.brandGreen),
              title: Text(l10n.imageSearchFromGallery),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return null;

    try {
      final photo = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      return photo?.path;
    } catch (_) {
      // No camera, permission refused, ...: say so instead of failing silently.
      if (context.mounted) AppToast.error(context, l10n.imageSearchPickFailed);
      return null;
    }
  }

  /// Opens the search screen and searches with the photo there.
  static void openResults(BuildContext context, String imagePath) {
    context.push(AppRoutes.search, extra: ImageSearchArgs(imagePath));
  }
}

/// Camera button for a search box, next to the mic. Tapping it asks camera or
/// gallery; the photo then goes to [onPicked], or by default opens the search
/// screen with it. Same look as [VoiceSearchButton].
class ImageSearchButton extends StatefulWidget {
  final ValueChanged<String>? onPicked;
  final Color? _color;
  final double iconSize;

  /// Pale green circle behind the icon (for search bars on white).
  final bool filled;

  const ImageSearchButton({
    super.key,
    this.onPicked,
    Color? color,
    this.iconSize = 22,
    this.filled = false,
  }) : _color = color;

  @override
  State<ImageSearchButton> createState() => _ImageSearchButtonState();
}

class _ImageSearchButtonState extends State<ImageSearchButton> {
  bool _busy = false;

  Future<void> _pick() async {
    if (_busy) return;
    _busy = true;
    try {
      final path = await ImageSearch.pick(context);
      if (path == null || !mounted) return;
      final onPicked = widget.onPicked;
      if (onPicked != null) {
        onPicked(path);
      } else {
        ImageSearch.openResults(context, path);
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.imageSearch;
    final icon = Icon(
      Icons.photo_camera_outlined,
      size: widget.iconSize,
      color: widget.filled ? HomeDesign.brandGreen : (widget._color ?? HomeDesign.brandGreen),
    );
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: IconButton(
        tooltip: label,
        onPressed: _pick,
        visualDensity: VisualDensity.compact,
        icon: widget.filled
            ? Container(
                width: widget.iconSize + 14,
                height: widget.iconSize + 14,
                decoration: BoxDecoration(color: HomeDesign.brandGreenSoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: icon,
              )
            : icon,
      ),
    );
  }
}
