import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/checkout_section_card.dart';

/// Widget for selecting delivery address
class AddressSelectorWidget extends StatefulWidget {
  const AddressSelectorWidget({super.key});

  @override
  State<AddressSelectorWidget> createState() => _AddressSelectorWidgetState();
}

class _AddressSelectorWidgetState extends State<AddressSelectorWidget> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) =>
          current is CheckoutInitial ||
          current is AddressSelected ||
          current is CheckoutCalculated ||
          current is DeliveryOptionsLoading ||
          current is DeliveryOptionsLoaded,
      builder: (context, checkoutState) {
        Address? selectedAddress;

        if (checkoutState is AddressSelected) {
          selectedAddress = checkoutState.address;
        } else if (checkoutState is CheckoutCalculated) {
          selectedAddress =
              checkoutState.summary.selectedAddress ??
              context.read<CheckoutBloc>().selectedAddress;
        } else if (checkoutState is DeliveryOptionsLoading) {
          selectedAddress = checkoutState.selectedAddress;
        } else if (checkoutState is DeliveryOptionsLoaded) {
          selectedAddress = checkoutState.selectedAddress;
        }

        return Container(
          width: double.infinity,
          decoration: checkoutCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckoutSectionTitle(
                icon: Icons.location_on_rounded,
                title: AppLocalizations.of(context)!.deliveryAddress,
                trailing: selectedAddress != null
                    ? GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _showAddressSelector(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: HomeDesign.brandGreenSoft,
                            borderRadius: BorderRadius.circular(
                              HomeDesign.radiusPill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.edit_rounded,
                                size: 12,
                                color: HomeDesign.brandGreen,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Edit',
                                style: HomeDesign.viewAll.copyWith(
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : null,
              ),
              const Divider(height: 1, color: HomeDesign.line),
              Padding(
                padding: const EdgeInsets.all(12),
                child: selectedAddress == null
                    ? _buildNoAddressCard(context)
                    : _buildAddressCard(context, selectedAddress),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoAddressCard(BuildContext context) {
    return InkWell(
      onTap: () => _showAddressSelector(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1FAF3),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: HomeDesign.searchBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_location_alt_rounded,
                color: HomeDesign.brandGreen,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Select delivery address',
                style: HomeDesign.productName.copyWith(fontSize: 14),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: HomeDesign.inkMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, Address address) {
    final cityLine = [
      address.location.city,
      address.location.state,
    ].whereType<String>().where((e) => e.isNotEmpty).join(', ');
    final postal = address.location.postalCode ?? '';
    final cityPostal = [cityLine, postal].where((e) => e.isNotEmpty).join(' - ');
    final street = [
      address.addressLine1,
      if (address.addressLine2 != null && address.addressLine2!.isNotEmpty)
        address.addressLine2!,
    ].join(', ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showAddressSelector(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FBF8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: HomeDesign.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.home_rounded,
                  color: HomeDesign.brandGreen,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: HomeDesign.quickTagBg,
                        borderRadius: BorderRadius.circular(
                          HomeDesign.radiusPill,
                        ),
                      ),
                      child: Text(
                        address.displayLabel,
                        style: HomeDesign.tag,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      street,
                      style: HomeDesign.productName.copyWith(
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                    if (address.landmark != null &&
                        address.landmark!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Landmark: ${address.landmark}',
                        style: HomeDesign.caption.copyWith(height: 1.3),
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      cityPostal,
                      style: HomeDesign.caption.copyWith(
                        color: HomeDesign.inkSoft,
                        height: 1.3,
                      ),
                    ),
                    if (address.instructions != null &&
                        address.instructions!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF4FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 13,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                address.instructions!,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                color: HomeDesign.inkMuted,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddressSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return MultiBlocProvider(
              providers: [
                BlocProvider.value(value: context.read<CheckoutBloc>()),
                BlocProvider.value(value: context.read<AddressBloc>()),
              ],
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: HomeDesign.line),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select Address',
                          style: HomeDesign.headerStrong.copyWith(
                            fontSize: 17,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: HomeDesign.ink,
                          ),
                          onPressed: () => Navigator.pop(bottomSheetContext),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<AddressBloc, AddressState>(
                      builder: (context, state) {
                        if (state is AddressesLoaded) {
                          final addresses = state.addresses;

                          if (addresses.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 76,
                                    height: 76,
                                    decoration: const BoxDecoration(
                                      color: HomeDesign.brandGreenSoft,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.location_off_rounded,
                                      size: 36,
                                      color: HomeDesign.brandGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No addresses found',
                                    style: HomeDesign.headerStrong,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(bottomSheetContext);
                                      context.push(AppRoutes.addAddress);
                                    },
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Add Address'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: HomeDesign.brandGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      minimumSize: const Size(0, 48),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 22,
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: addresses.length + 1,
                            itemBuilder: (context, index) {
                              if (index == addresses.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(bottomSheetContext);
                                      context.push(AppRoutes.addAddress);
                                    },
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Add New Address'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: HomeDesign.brandGreen,
                                      side: const BorderSide(
                                        color: HomeDesign.brandGreen,
                                        width: 1.4,
                                      ),
                                      minimumSize: const Size(0, 48),
                                      textStyle: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                );
                              }

                              final address = addresses[index];
                              return _AddressListItem(
                                address: address,
                                onSelect: () {
                                  context.read<CheckoutBloc>().add(
                                    SelectAddressEvent(address),
                                  );
                                  Navigator.pop(bottomSheetContext);
                                },
                              );
                            },
                          );
                        }

                        return const Center(
                          child: CircularProgressIndicator(
                            color: HomeDesign.brandGreen,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _AddressListItem extends StatelessWidget {
  final Address address;
  final VoidCallback onSelect;

  const _AddressListItem({required this.address, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.tileRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: HomeDesign.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
        onTap: onSelect,
        borderRadius: HomeDesign.tileRadius,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  address.type.icon,
                  style: const TextStyle(fontSize: 21),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            address.displayLabel,
                            style: HomeDesign.productName.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: HomeDesign.quickTagBg,
                              borderRadius: BorderRadius.circular(
                                HomeDesign.radiusPill,
                              ),
                            ),
                            child: Text(
                              'DEFAULT',
                              style: HomeDesign.tag,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.shortAddress,
                      style: HomeDesign.caption.copyWith(
                        color: HomeDesign.inkSoft,
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: HomeDesign.inkMuted,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
