import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/app_spacing.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/home_service.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_cubit.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_state.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/pages/courier_booking_page.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/pages/general_service_page.dart';
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/banner_slots.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/widgets/service_banners_section.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/widgets/service_card.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Content widget shown in the home tab when home services are selected.
class HomeServiceContent extends StatelessWidget {
  const HomeServiceContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeServiceCubit>()..fetchServices(),
      child: const _HomeServiceContentBody(),
    );
  }
}

class _HomeServiceContentBody extends StatelessWidget {
  const _HomeServiceContentBody();

  void _openService(BuildContext context, HomeService service) {
    // A service the admin switched off does not open.
    if (!service.isActive) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => service.isCourier
            ? CourierBookingPage(service: service)
            : GeneralServicePage(service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeServiceCubit, HomeServiceState>(
      builder: (context, state) {
        if (state is HomeServiceLoading) {
          return const _LoadingView();
        }

        if (state is HomeServiceError) {
          return _ErrorView(
            message: state.message,
            onRetry: () => context.read<HomeServiceCubit>().fetchServices(),
          );
        }

        if (state is HomeServiceLoaded) {
          return _ServicesView(
            services: state.services,
            onServiceTap: (service) => _openService(context, service),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _ServicesView extends StatefulWidget {
  final List<HomeService> services;
  final void Function(HomeService service) onServiceTap;

  const _ServicesView({
    required this.services,
    required this.onServiceTap,
  });

  @override
  State<_ServicesView> createState() => _ServicesViewState();
}

class _ServicesViewState extends State<_ServicesView> {
  Map<BannerSlot, List<BannerModel>> _banners = groupBannersBySlot(const []);

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  Future<void> _loadBanners() async {
    final banners = await fetchServiceBanners();
    if (!mounted || banners.isEmpty) return;
    setState(() => _banners = groupBannersBySlot(banners));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final services = widget.services;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 640
            ? 3
            : 2;

        final mainAxisExtent = constraints.maxWidth >= 640 ? 262.0 : 244.0;

        Widget grid(List<HomeService> items) => GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            mainAxisExtent: mainAxisExtent,
          ),
          itemBuilder: (context, index) {
            final service = items[index];
            return ServiceCard(
              service: service,
              onTap: () => widget.onServiceTap(service),
            );
          },
        );

        final middle = _banners[BannerSlot.middle]!;
        final List<Widget> body;
        if (services.isEmpty) {
          body = [
            _EmptyView(subtitle: l10n.homeServicesSubtitle),
            ServiceBannersSection(banners: middle),
          ];
        } else if (middle.isEmpty) {
          body = [grid(services)];
        } else {
          // Middle banners go after the first half of the services, on a
          // whole grid row so the layout stays aligned.
          final rows = (services.length / crossAxisCount).ceil();
          final split = ((rows + 1) ~/ 2) * crossAxisCount;
          final firstHalf = services.take(split).toList();
          final secondHalf = services.skip(split).toList();
          body = [
            grid(firstHalf),
            const SizedBox(height: AppSpacing.md),
            ServiceBannersSection(banners: middle),
            if (secondHalf.isNotEmpty) grid(secondHalf),
          ];
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServiceBannersSection(banners: _banners[BannerSlot.top]!),
              ...body,
              if (_banners[BannerSlot.bottom]!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                ServiceBannersSection(banners: _banners[BannerSlot.bottom]!),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String subtitle;

  const _EmptyView({required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.design_services_rounded,
              color: HomeDesign.brandGreen,
              size: 34,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: HomeDesign.body,
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, AppSpacing.lg),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          mainAxisExtent: 244,
        ),
        itemBuilder: (context, index) {
          Widget bar(double width, double height) => Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(6),
                ),
              );
          return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.all(Radius.circular(22)),
              border: Border.all(color: HomeDesign.line),
              boxShadow: HomeDesign.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: Container(color: Colors.grey[100])),
                Expanded(
                  flex: 10,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(100, 14),
                        const SizedBox(height: 8),
                        bar(double.infinity, 10),
                        const SizedBox(height: 5),
                        bar(80, 10),
                        const Spacer(),
                        Row(
                          children: [
                            bar(56, 14),
                            const Spacer(),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
                            ),
                          ],
                        ),
                      ],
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

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: HomeDesign.brandGreen,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.couldNotLoadServices,
            textAlign: TextAlign.center,
            style: HomeDesign.headerStrong,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: HomeDesign.body,
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeDesign.brandGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
