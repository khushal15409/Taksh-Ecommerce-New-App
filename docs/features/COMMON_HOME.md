# Feature: Common Home (one dashboard for Quick and Standard)

**Path:** `lib/features/common_home/`
**Related:** home (legacy homes, shared models and widgets), cart, shops, home_service, address
**Backend:** `taksh-admin` → `app/Http/Controllers/Api/CommonCatalogController.php`, `app/Services/Catalog/ProductVariantResolver.php`

> **Current state (2026-12):** this feature is built. It is off until the admin sets
> **App dashboard → Customer app home → Common**. With the switch on `legacy`
> (the default), the app is exactly as before.

---

## Purpose

One home for Quick (30-min) and Standard products. The admin can create a product
as "both". That makes two linked products (same `product_group_id`). For every
product the **server** decides which version the customer sees:

| Customer location | Shown |
|-------------------|-------|
| A Quick seller is within 10 km | the Quick version |
| No Quick seller nearby | the linked Standard version |
| Neither version can be delivered | the product is hidden |

The app never decides Quick or Standard itself. Each card reads its own
`is_express_30` / `delivery_type`, and that also picks the cart bucket.

---

## Remote switch: `home_mode`

`GET /api/app/home-config` → `{home_mode, quick_radius_km, delivery_labels:{quick, standard}}`

- `HomeModeCubit` (app-wide singleton) reads the copy saved in SharedPreferences
  (`home_config_v1`), then refreshes it from the server. On a first launch it waits
  at most 4 s for the server.
- `HomeModeGate` (on `/home`, `/categories`, `/search`) shows the common or the legacy page.
- **Safe by default:** no answer, an error or an unknown value all mean `legacy`.
- **Fallback:** if the common dashboard fails twice in a row with a server error,
  `fallBackToLegacy()` switches this session back to the old home.

---

## Layers

```
domain/   HomeConfig, CommonDashboard, CommonCategory, CommonProductPage, CatalogLocation
          CommonCatalogRepository + use cases (GetHomeConfig, GetCommonDashboard,
          GetCommonCategories, GetCommonProducts, SearchCommonProducts, ResolveCommonProduct)
data/     CommonCatalogRemoteDataSource(Impl), CommonCatalogRepositoryImpl
di/       registerCommonHomeDependencies
presentation/
  bloc/   HomeBloc (HomeLoadRequested / HomeRefreshRequested → Initial/Loading/Loaded/Error)
  cubit/  HomeModeCubit, CommonListingCubit, CommonSearchCubit
  pages/  CommonHomePage, CommonCategoriesPage, CommonSearchPage, ServicesPage, HomeModeGate
  widgets/ header, hero tiles, category strip/cards, product card/rail/grid,
           delivery tag, popular services, recommended shops, states (skeleton/empty/error)
  catalog_location.dart   where the customer is (never invented)
  home_navigation.dart    product / view-all / banner taps
```

Design tokens (colours, gradients, spacing, text styles) are in `lib/core/theme/home_design.dart`.

---

## Location

`readCatalogLocation(context)` uses the same order as the rest of the app:
selected address → saved address → place picked as a guest → device location.
It sends only coordinates and a pincode that really exist. There are **no
hardcoded fallback coordinates**. With no location, the server returns Standard
products only, and the home shows a "Set location" card.

The home reloads when the address, the guest location, the sign-in state or the
device location changes. `HomeBloc` drops the answer of an older request, so a
quick address change never shows the products of the previous place.

---

## Home layout (server order)

Header (logo, "Deliver to City - PIN", bell, cart badge) → search bar → Services and
Shop tiles → then the sections of `GET /api/common/dashboard`, in the order they come:

| Section | Drawn as |
|---------|----------|
| `Logo` | hidden (the header has the logo) |
| `Categories` | icon strip with a scroll indicator |
| `Banners` | carousel; `middle` banners go under their `after_section_name`, `bottom` at the end |
| `content_type = categories` | "Shop by Category" cards |
| `content_type = banners` | carousel |
| known `design` (premium, hot deals, …) | `DesignedProductSection` (legacy home widget) |
| `rows > 1` | product grid |
| else | product rail |

Then come **Popular Services** (home-service categories) and **Recommended Shops**
(nearest first with distance, when a location is known). Every state is handled:
skeleton while loading, error/offline with retry, empty, and no location.

---

## Product cards

`CommonProductCard`: discount pill, wishlist heart, image, out-of-stock overlay,
**delivery tag** (green bolt "Quick delivery", or grey truck with the admin's
Standard label, e.g. "Delivery in 2-4 days"), name, price, struck MRP, and an orange +.

`ProductAddToCartButton(isQuickDelivery: product.isQuick)`: a Quick product goes to
the express (`30_min`) cart and a Standard one to the normal cart. Cart, buckets and
checkout are **unchanged**.

The legacy `ProductCard` also prefers `product.isExpress30` when the server sends it.
This fixes Standard products on "View all" going into the Quick cart.

---

## Categories, search, shops

- **Categories** (`CommonCategoriesPage`): one list without Quick/Standard tabs. It has a
  parent rail, sub-category chips, and a paginated grid (`GET /common/products?category_id=`).
- **Search** (`CommonSearchPage`): debounced. Quick and Standard results are mixed, best match
  first (`GET /common/search`); `?q=` pre-fills it.
- **Shops** (`ShopsPage`, both modes): sends the location. A "Nearest" sort (the default
  when coordinates are known) shows each shop's distance, with a bolt when it does Quick.
- **Services** (`/services`): the unchanged home-service content on its own page.

---

## Tests

`test/features/common_home/common_home_test.dart` covers:

- delivery fields of `ProductModel`
- `homeSectionKindOf`
- `HomeConfig` defaults
- `CatalogLocation`
- `HomeBloc`: stale answers dropped, failed refresh, offline
- `HomeModeCubit`: first launch, saved copy, fallback
- `CommonListingCubit` paging

---

## Rollout checklist

1. Deploy the backend and run the migration (`product_group_id`).
2. `php artisan products:link-twins` (dry run) → check → `--apply`.
3. Admin: create the dashboard sections with type **both**, and set the delivery labels.
4. Switch **Customer app home → Common** on staging and test it. Switch back to **Legacy** at any time.
