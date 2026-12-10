import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/pages/services_page.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_section_header.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/home_service.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_cubit.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_state.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/pages/courier_booking_page.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/pages/general_service_page.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/widgets/service_card.dart' show ServiceDisabledLook;
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Icon of a service the API sent without a picture, by its slug.
IconData serviceIconFor(String slug) {
  final s = slug.toLowerCase();
  if (s.contains('courier')) return Icons.local_shipping_rounded;
  if (s.contains('electric')) return Icons.electrical_services_rounded;
  if (s.contains('plumb')) return Icons.plumbing_rounded;
  if (s.contains('salon') || s.contains('parlor') || s.contains('beauty')) return Icons.face_retouching_natural_rounded;
  if (s.contains('clean')) return Icons.cleaning_services_rounded;
  if (s.contains('ac') || s.contains('air')) return Icons.ac_unit_rounded;
  if (s.contains('pest')) return Icons.pest_control_rounded;
  if (s.contains('appliance')) return Icons.local_laundry_service_rounded;
  if (s.contains('repair') || s.contains('carpenter')) return Icons.handyman_rounded;
  return Icons.home_repair_service_rounded;
}

/// Opens a service the way the Services tab does (courier has its own flow).
/// A service the admin switched off does not open.
void openHomeService(BuildContext context, HomeService service) {
  if (!service.isActive) return;
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => service.isCourier
          ? CourierBookingPage(service: service)
          : GeneralServicePage(service: service),
    ),
  );
}

/// "Popular Services": the services the admin offers (services API). Hidden
/// while loading, on error and when there are none.
class PopularServicesSection extends StatelessWidget {
  const PopularServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeServiceCubit>()..fetchServices(),
      child: BlocBuilder<HomeServiceCubit, HomeServiceState>(
        builder: (context, state) {
          if (state is! HomeServiceLoaded || state.services.isEmpty) return const SizedBox.shrink();
          final services = state.services;
          return Padding(
            padding: const EdgeInsets.only(bottom: HomeDesign.sectionGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeSectionHeader(
                  title: AppLocalizations.of(context)!.homePopularServices,
                  onViewAll: () => context.push(ServicesPage.route),
                ),
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
                    itemCount: services.length,
                    separatorBuilder: (_, __) => const SizedBox(width: HomeDesign.itemGap),
                    itemBuilder: (context, i) => _ServiceTile(
                      service: services[i],
                      tint: HomeDesign.tint(i),
                      onTap: () => openHomeService(context, services[i]),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final HomeService service;
  final Color tint;
  final VoidCallback onTap;

  const _ServiceTile({required this.service, required this.tint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final image = service.primaryImageUrl;
    final icon = Icon(serviceIconFor(service.slug), size: 36, color: HomeDesign.brandGreenDark);
    return ServiceDisabledLook(
      disabled: !service.isActive,
      child: Container(
      decoration: const BoxDecoration(borderRadius: HomeDesign.tileRadius, boxShadow: HomeDesign.softShadow),
      child: Material(
        color: tint,
        borderRadius: HomeDesign.tileRadius,
        child: InkWell(
          onTap: service.isActive ? onTap : null,
          borderRadius: HomeDesign.tileRadius,
          child: SizedBox(
            width: 96,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              child: Column(
                children: [
                  SizedBox(
                    height: 44,
                    child: image != null
                        ? CachedNetworkImage(
                            imageUrl: image,
                            fit: BoxFit.contain,
                            errorWidget: (_, __, ___) => icon,
                          )
                        : icon,
                  ),
                  const Spacer(),
                  Text(
                    service.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: HomeDesign.tileLabel,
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
