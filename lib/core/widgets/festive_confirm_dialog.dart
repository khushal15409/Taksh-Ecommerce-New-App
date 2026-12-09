import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/widgets/app_dialog.dart';

/// Yes / no confirmation popup in the app's [AppAlertDialog] design (used for
/// "Exit app").
///
/// Pops `true` when the confirm button is tapped and `false` for cancel or the
/// close icon, so it is a drop-in replacement for an `AlertDialog` that
/// returns a bool. (The name is kept from the earlier festive design so
/// existing callers keep working.)
class FestiveConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? note;
  final String cancelLabel;
  final String confirmLabel;
  final IconData icon;
  final AppDialogTone tone;

  const FestiveConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.note,
    required this.cancelLabel,
    required this.confirmLabel,
    this.icon = Icons.exit_to_app_rounded,
    this.tone = AppDialogTone.warning,
  });

  @override
  Widget build(BuildContext context) {
    return AppAlertDialog(
      tone: tone,
      iconData: icon,
      showClose: true,
      closeResult: false,
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          if (note != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: tone.color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_added_rounded, size: 16, color: tone.color),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      note!,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: tone.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
