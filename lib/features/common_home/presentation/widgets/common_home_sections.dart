import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_dashboard.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/home_navigation.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/pages/services_page.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/category_widgets.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_section_header.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/nearby_shops_section.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/popular_services_section.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/product_layouts.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/promo_banner.dart';
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/home/data/models/dashboard_section_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/banner_carousel.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/banner_slots.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/designed_product_section.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/widgets/service_card.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// How one dashboard section is drawn. Pure, so it is unit tested.
enum HomeSectionKind {
  /// Not drawn (logo, or nothing in it).
  hidden,

  /// The category strip under the hero tiles (the "Categories" section).
  categoryStrip,

  /// An admin section of categories ("Shop by Category").
  categoryCards,

  /// Promotional banners (the "Banners" section, or an admin banner section).
  banners,

  /// An admin template (premium, hot deals, ...): drawn by DesignedProductSection.
  designedProducts,

  /// More than one row of products.
  productGrid,

  /// One horizontal row of products (the default).
  productRail,

  /// Services an admin picked for the section (a row of service cards).
  services,

  /// Shops an admin picked for the section (a row of shop cards).
  shops,
}

HomeSectionKind homeSectionKindOf(DashboardSectionModel section) {
  if (section.key == 'Logo') return HomeSectionKind.hidden;
  if (section.key == 'Categories') {
    return section.categories.isEmpty ? HomeSectionKind.hidden : HomeSectionKind.categoryStrip;
  }
  if (section.key == 'Banners' || section.contentType == 'banners') {
    return section.banners.isEmpty ? HomeSectionKind.hidden : HomeSectionKind.banners;
  }
  if (section.contentType == 'categories') {
    return section.categories.isEmpty ? HomeSectionKind.hidden : HomeSectionKind.categoryCards;
  }
  if (section.contentType == 'services') {
    return section.sectionServices.isEmpty ? HomeSectionKind.hidden : HomeSectionKind.services;
  }
  if (section.contentType == 'shops') {
    return section.sectionShops.isEmpty ? HomeSectionKind.hidden : HomeSectionKind.shops;
  }
  if (section.products.isEmpty) return HomeSectionKind.hidden;
  if (SectionDesign.isKnown(section.design)) return HomeSectionKind.designedProducts;
  if ((section.rows ?? 1) > 1) return HomeSectionKind.productGrid;
  return HomeSectionKind.productRail;
}

/// Every section of the common home in the server's order, then Popular
/// Services and Recommended Shops, then the bottom banners.
class CommonHomeSections extends StatelessWidget {
  final CommonDashboard dashboard;
  final CatalogLocation location;

  const CommonHomeSections({super.key, required this.dashboard, required this.location});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final children = <Widget>[];

    // Banners of the "Banners" section go to their slots: top where the section
    // is, middle under the section they name, bottom at the end.
    final bannerSection = dashboard.sections.where((s) => s.key == 'Banners').firstOrNull;
    final slots = groupBannersBySlot(bannerSection?.banners ?? const <BannerModel>[]);
    final middle = slots[BannerSlot.middle]!;
    final placedMiddle = <BannerModel>{};

    // Where the in-app promo banner goes when the admin set no top banner:
    // under the category strip (or first, without a strip).
    var promoAt = 0;
    var topBannerShown = false;

    Widget gap(Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: HomeDesign.sectionGap),
          child: child,
        );

    Widget carousel(List<BannerModel> banners) => gap(
          BannerCarousel(
            banners: banners,
            horizontalPadding: HomeDesign.pagePadding,
            onBannerTap: (b) => openCommonBanner(context, b),
            activeDotColor: HomeDesign.brandGreen,
          ),
        );

    for (final section in dashboard.sections) {
      switch (homeSectionKindOf(section)) {
        case HomeSectionKind.hidden:
          // The banner section may still own middle / bottom banners.
          break;
        case HomeSectionKind.categoryStrip:
          children.add(gap(CategoryStrip(
            categories: section.categories,
            onTap: (c) => context.push(AppRoutes.categoriesToCategory(c.id)),
          )));
          if (promoAt == 0) promoAt = children.length;
        case HomeSectionKind.banners:
          final top = section.key == 'Banners' ? slots[BannerSlot.top]! : section.banners;
          if (top.isNotEmpty) {
            children.add(carousel(top));
            topBannerShown = true;
          }
        case HomeSectionKind.categoryCards:
          children.add(gap(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(
                title: section.key.isEmpty ? l10n.homeShopByCategory : section.key,
                onViewAll: () => context.go(AppRoutes.categories),
              ),
              CategoryCardsRow(
                categories: section.categories,
                onTap: (c) => context.push(AppRoutes.categoriesToCategory(c.id)),
              ),
            ],
          )));
        case HomeSectionKind.designedProducts:
          children.add(gap(DesignedProductSection(
            section: section,
            onProductTap: (p) => openCommonProduct(context, p),
            onViewAllTap: () => openCommonViewAll(context, section.key, section.products),
          )));
        case HomeSectionKind.productGrid:
          final perRow = (section.itemsPerRow ?? 2).clamp(2, 3);
          final shown = section.products.take(math.max(perRow, (section.rows ?? 2) * perRow)).toList();
          children.add(gap(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(
                title: section.key,
                onViewAll: () => openCommonViewAll(context, section.key, section.products),
              ),
              ProductGrid(
                products: shown,
                columns: perRow,
                onProductTap: (p) => openCommonProduct(context, p),
              ),
            ],
          )));
        case HomeSectionKind.productRail:
          children.add(gap(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(
                title: section.key,
                onViewAll: () => openCommonViewAll(context, section.key, section.products),
              ),
              ProductRail(
                products: section.products,
                onProductTap: (p) => openCommonProduct(context, p),
              ),
            ],
          )));
        case HomeSectionKind.services:
          children.add(gap(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(
                title: section.key.isEmpty ? l10n.homePopularServices : section.key,
                onViewAll: () => context.push(ServicesPage.route),
              ),
              SizedBox(
                height: 212,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding, vertical: 4),
                  clipBehavior: Clip.none,
                  itemCount: section.sectionServices.length,
                  separatorBuilder: (_, __) => const SizedBox(width: HomeDesign.itemGap),
                  itemBuilder: (context, i) => SizedBox(
                    width: 156,
                    child: ServiceCard(
                      service: section.sectionServices[i],
                      descriptionLines: 1,
                      onTap: () => openHomeService(context, section.sectionServices[i]),
                    ),
                  ),
                ),
              ),
            ],
          )));
        case HomeSectionKind.shops:
          children.add(gap(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(
                title: section.key.isEmpty ? l10n.homeRecommendedShops : section.key,
                onViewAll: () => context.push(AppRoutes.shops),
              ),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
                  itemCount: section.sectionShops.length,
                  separatorBuilder: (_, __) => const SizedBox(width: HomeDesign.itemGap),
                  itemBuilder: (context, i) => ShopCardCompact(
                    shop: section.sectionShops[i],
                    onTap: () => context.push(AppRoutes.shopDetails(section.sectionShops[i].id)),
                  ),
                ),
              ),
            ],
          )));
      }

      // Middle banners the admin placed under this section.
      final here = middle.where((b) => b.afterSectionName == section.key && !placedMiddle.contains(b)).toList();
      if (here.isNotEmpty) {
        placedMiddle.addAll(here);
        children.add(carousel(here));
      }
    }

    // Middle banners without (or with an unknown) section: after the sections.
    final unplaced = middle.where((b) => !placedMiddle.contains(b)).toList();
    if (unplaced.isNotEmpty) children.add(carousel(unplaced));

    if (!topBannerShown) {
      children.insert(promoAt, gap(HomePromoBanner(onTap: () => context.push(AppRoutes.shops))));
    }

    children.add(const PopularServicesSection());
    children.add(NearbyShopsSection(location: location));

    final bottom = slots[BannerSlot.bottom]!;
    if (bottom.isNotEmpty) children.add(carousel(bottom));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
