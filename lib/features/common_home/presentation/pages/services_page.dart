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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeDesign.page,
      appBar: AppBar(
        backgroundColor: HomeDesign.page,
        surfaceTintColor: HomeDesign.page,
        title: Text(AppLocalizations.of(context)!.homeServicesPageTitle, style: HomeDesign.sectionTitle),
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
