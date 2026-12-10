import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/home_service.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// How a service the admin switched off looks everywhere: grey, faded, a
/// "Currently unavailable" badge on top, and it takes no taps.
class ServiceDisabledLook extends StatelessWidget {
  final bool disabled;
  final Widget child;

  const ServiceDisabledLook({super.key, required this.disabled, required this.child});

  static const ColorFilter _grey = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    if (!disabled) return child;
    final label = AppLocalizations.of(context)?.serviceUnavailable ?? 'Currently unavailable';
    return Semantics(
      enabled: false,
      label: label,
      child: Stack(
        children: [
          IgnorePointer(
            child: Opacity(
              opacity: 0.55,
              child: ColorFiltered(colorFilter: _grey, child: child),
            ),
          ),
          Positioned(
            top: 6,
            left: 6,
            right: 6,
            child: Align(
              alignment: Alignment.topLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xE6333333),
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Colours and icon of one service card, picked by the service's slug.
class ServiceCardStyle {
  final IconData icon;

  /// Accent gradient (button, glow, icon).
  final List<Color> gradient;

  /// Soft wash behind the picture.
  final Color surface;

  /// Slightly stronger tint for the picture area's second stop.
  final Color surfaceDeep;

  const ServiceCardStyle({
    required this.icon,
    required this.gradient,
    required this.surface,
    required this.surfaceDeep,
  });

  Color get accent => gradient.first;

  static const _bySlug = <String, ServiceCardStyle>{
    'courier': ServiceCardStyle(
      icon: Icons.local_shipping_rounded,
      gradient: [Color(0xFFF97316), Color(0xFFFFA45C)],
      surface: Color(0xFFFFF4EB),
      surfaceDeep: Color(0xFFFFE3CC),
    ),
    'electric': ServiceCardStyle(
      icon: Icons.electrical_services_rounded,
      gradient: [Color(0xFF1976D2), Color(0xFF4FC3F7)],
      surface: Color(0xFFEFF7FF),
      surfaceDeep: Color(0xFFD6EAFD),
    ),
    'plumb': ServiceCardStyle(
      icon: Icons.plumbing_rounded,
      gradient: [Color(0xFF0F9D8A), Color(0xFF4DD0C1)],
      surface: Color(0xFFEBFAF7),
      surfaceDeep: Color(0xFFCFF1EA),
    ),
    'salon': ServiceCardStyle(
      icon: Icons.content_cut_rounded,
      gradient: [Color(0xFFC2185B), Color(0xFFF06292)],
      surface: Color(0xFFFFF0F6),
      surfaceDeep: Color(0xFFFCD9E8),
    ),
    'clean': ServiceCardStyle(
      icon: Icons.cleaning_services_rounded,
      gradient: [Color(0xFF2E7D4F), Color(0xFF66BB6A)],
      surface: Color(0xFFEFF9F1),
      surfaceDeep: Color(0xFFD5EFDB),
    ),
  };

  static const fallback = ServiceCardStyle(
    icon: Icons.home_repair_service_rounded,
    gradient: [Color(0xFF6D28D9), Color(0xFFA78BFA)],
    surface: Color(0xFFF5F1FF),
    surfaceDeep: Color(0xFFE6DCFD),
  );

  /// Style of a service: matched on a part of its slug (courier-booking,
  /// electrician, plumber, salon-parlor, ...), else the purple one.
  static ServiceCardStyle forSlug(String slug) {
    final s = slug.toLowerCase();
    if (s.contains('parlor') || s.contains('beauty')) return _bySlug['salon']!;
    for (final entry in _bySlug.entries) {
      if (s.contains(entry.key)) return entry.value;
    }
    return fallback;
  }
}

/// Modern service card: a tinted picture area with the service's picture (or
/// icon) and duration, then name, short description, starting price and a
/// round "go" button. Fills the size its parent gives it.
class ServiceCard extends StatefulWidget {
  final HomeService service;
  final VoidCallback onTap;

  /// Lines of description under the name (0 hides it, for small rails).
  final int descriptionLines;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
    this.descriptionLines = 2,
  });

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final style = ServiceCardStyle.forSlug(service.slug);
    final description = service.displayDescription;
    const radius = BorderRadius.all(Radius.circular(22));

    return ServiceDisabledLook(
      disabled: !service.isActive,
      child: AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: style.accent.withValues(alpha: 0.14),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            // A switched-off service takes no taps.
            onTap: service.isActive ? widget.onTap : null,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: style.surfaceDeep),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 11, child: _Visual(service: service, style: style)),
                  Expanded(
                    flex: 10,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeDesign.productName.copyWith(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (widget.descriptionLines > 0) ...[
                            const SizedBox(height: 3),
                            Text(
                              description.isNotEmpty ? description : service.category.name,
                              maxLines: widget.descriptionLines,
                              overflow: TextOverflow.ellipsis,
                              style: HomeDesign.caption.copyWith(height: 1.3, fontSize: 11),
                            ),
                          ],
                          const Spacer(),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(child: _Price(service: service, style: style)),
                              _GoButton(style: style),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _Visual extends StatelessWidget {
  final HomeService service;
  final ServiceCardStyle style;

  const _Visual({required this.service, required this.style});

  @override
  Widget build(BuildContext context) {
    final image = service.primaryImageUrl;
    final icon = Center(
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: style.gradient,
          ),
          boxShadow: [
            BoxShadow(
              color: style.accent.withValues(alpha: 0.30),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(style.icon, color: Colors.white, size: 28),
      ),
    );
    final duration = service.duration.trim();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.surface, style.surfaceDeep],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Soft decorative bubbles.
          Positioned(
            right: -22,
            top: -26,
            child: _Bubble(size: 86, color: style.accent.withValues(alpha: 0.10)),
          ),
          Positioned(
            left: -14,
            bottom: -20,
            child: _Bubble(size: 54, color: Colors.white.withValues(alpha: 0.65)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: image != null
                ? CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => icon,
                    errorWidget: (_, __, ___) => icon,
                  )
                : icon,
          ),
          if (duration.isNotEmpty)
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule_rounded, size: 11, color: style.accent),
                    const SizedBox(width: 3),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 90),
                      child: Text(
                        duration,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeDesign.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: HomeDesign.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final Color color;

  const _Bubble({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _Price extends StatelessWidget {
  final HomeService service;
  final ServiceCardStyle style;

  const _Price({required this.service, required this.style});

  @override
  Widget build(BuildContext context) {
    if (service.serviceCharge <= 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Starts at',
          style: HomeDesign.caption.copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
        ),
        Text(
          '₹${formatServicePrice(service.serviceCharge)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HomeDesign.price.copyWith(fontSize: 15.5, color: HomeDesign.ink),
        ),
      ],
    );
  }
}

class _GoButton extends StatelessWidget {
  final ServiceCardStyle style;

  const _GoButton({required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style.gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: style.accent.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(Icons.arrow_forward_rounded, size: 17, color: Colors.white),
    );
  }
}

/// 99 -> "99", 99.5 -> "99.50".
String formatServicePrice(double value) {
  if (value == value.truncateToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}
