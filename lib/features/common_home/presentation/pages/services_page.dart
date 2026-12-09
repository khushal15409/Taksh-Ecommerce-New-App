import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/widgets/home_service_content.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// The home services module (the old home's "Services" tab), opened from the
/// Services tile of the common home. The services content itself is unchanged.
class ServicesPage extends StatefulWidget {
  static const String route = '/services';

  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  int _reload = 0;

  static const Color _pageBg = Color(0xFFF4F7F4);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: HomeDesign.ink),
        title: Text(
          l10n.homeServicesPageTitle,
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
        ),
      ),
      body: RefreshIndicator(
        color: HomeDesign.brandGreen,
        onRefresh: () async {
          // A new key makes the services content fetch again.
          setState(() => _reload++);
          await Future<void>.delayed(const Duration(milliseconds: 600));
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _ServicesHero(
                title: l10n.homeServices,
                body: l10n.homeServicesSubtitle,
              ),
            ),
            SliverToBoxAdapter(child: HomeServiceContent(key: ValueKey(_reload))),
          ],
        ),
      ),
    );
  }
}

/// Soft green hero card at the top of the services screen.
class _ServicesHero extends StatelessWidget {
  final String title;
  final String body;

  const _ServicesHero({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        height: 124,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: HomeDesign.servicesTile,
          ),
          borderRadius: HomeDesign.cardRadius,
          border: Border.all(color: HomeDesign.searchBorder),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
          ],
        ),
        child: ClipRRect(
          borderRadius: HomeDesign.cardRadius,
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Image.asset(
                  HomeDesign.servicesHeroAsset,
                  width: 130,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomRight,
                  errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 140, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.home_repair_service_rounded,
                        size: 18,
                        color: HomeDesign.brandGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeDesign.headerStrong.copyWith(
                        fontSize: 19,
                        color: HomeDesign.heroInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HomeDesign.heroBody,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
