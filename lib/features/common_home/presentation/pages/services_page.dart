import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/widgets/home_service_content.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// The home services module (the old home's "Services" tab), opened from the
/// Services tile of the common home: the service cards straight under the app
/// bar (no hero banner on top).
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
      backgroundColor: AppBackground.scaffold(context, _pageBg),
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
            SliverToBoxAdapter(child: HomeServiceContent(key: ValueKey(_reload))),
          ],
        ),
      ),
    );
  }
}
