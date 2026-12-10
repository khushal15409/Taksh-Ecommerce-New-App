import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/common_search_cubit.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/home_navigation.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_states.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/product_layouts.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Search of the common mode: Quick and Standard products together, each in
/// the version available at the customer's location.
class CommonSearchPage extends StatelessWidget {
  final String? initialQuery;

  const CommonSearchPage({super.key, this.initialQuery});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CommonSearchCubit>(),
      child: _CommonSearchView(initialQuery: initialQuery),
    );
  }
}

class _CommonSearchView extends StatefulWidget {
  final String? initialQuery;

  const _CommonSearchView({this.initialQuery});

  @override
  State<_CommonSearchView> createState() => _CommonSearchViewState();
}

class _CommonSearchViewState extends State<_CommonSearchView> {
  static const _debounceTime = Duration(milliseconds: 400);

  late final TextEditingController _text = TextEditingController(text: widget.initialQuery ?? '');
  final FocusNode _focus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_text.text.trim().isNotEmpty) {
        _run(_text.text);
      } else {
        _focus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_debounceTime, () => _run(value));
    setState(() {}); // clear button
  }

  /// What the customer said: put it in the box and search right away.
  void _onVoice(String text) {
    _debounce?.cancel();
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
    _run(text);
  }

  void _run(String value) {
    if (!mounted) return;
    final snapshot = readCatalogLocation(context);
    context.read<CommonSearchCubit>().search(snapshot.location, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, HomeDesign.page),
      appBar: AppBar(
        backgroundColor: HomeDesign.page,
        surfaceTintColor: HomeDesign.page,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: HomeDesign.ink),
          onPressed: () => context.canPop() ? context.pop() : null,
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: HomeDesign.pagePadding),
          child: TextField(
            controller: _text,
            focusNode: _focus,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: (v) {
              _debounce?.cancel();
              _run(v);
            },
            style: HomeDesign.body.copyWith(color: HomeDesign.ink, fontSize: 15),
            decoration: InputDecoration(
              hintText: l10n.homeSearchHintCommon,
              hintStyle: HomeDesign.searchHint,
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              prefixIcon: Icon(Icons.search_rounded, color: HomeDesign.brandGreenDark),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_text.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: HomeDesign.inkMuted),
                      onPressed: () {
                        _text.clear();
                        _onChanged('');
                      },
                    ),
                  VoiceSearchButton(onResult: _onVoice),
                  const SizedBox(width: 4),
                ],
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                borderSide: BorderSide(color: HomeDesign.searchBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                borderSide: BorderSide(color: HomeDesign.searchBorder, width: 1.3),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                borderSide: BorderSide(color: HomeDesign.brandGreen, width: 1.6),
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<CommonSearchCubit, CommonSearchState>(
        builder: (context, state) {
          if (state.keyword.isEmpty) {
            return SingleChildScrollView(
              child: HomeMessageView(icon: Icons.search_rounded, title: l10n.homeSearchPrompt, body: ''),
            );
          }
          if (state.loading && state.results.isEmpty) {
            return Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen));
          }
          if (state.error != null) {
            return SingleChildScrollView(
              child: HomeErrorView(
                offline: state.offline,
                message: state.error!,
                onRetry: () => _run(_text.text),
              ),
            );
          }
          if (state.results.isEmpty) {
            return SingleChildScrollView(
              child: HomeMessageView(
                icon: Icons.search_off_rounded,
                title: l10n.noProductsFound,
                body: l10n.homeProductNotHere,
              ),
            );
          }
          return Column(
            children: [
              if (state.loading) LinearProgressIndicator(minHeight: 2, color: HomeDesign.brandGreen),
              Expanded(
                child: LayoutBuilder(
                  // 4 products in every row, like the dashboard's product rows.
                  builder: (context, c) => GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    gridDelegate: compactProductGridDelegate(c.maxWidth - 24),
                    itemCount: state.results.length,
                    itemBuilder: (context, i) => CompactProductCard(
                      product: state.results[i],
                      onTap: () => openCommonProduct(context, state.results[i]),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
