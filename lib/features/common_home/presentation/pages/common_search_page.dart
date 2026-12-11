import 'package:taksh_e_commerce/core/analytics/meta_events.dart';
import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/core/image_search/image_search.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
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

  /// A photo to search with right away (camera button elsewhere in the app).
  final String? initialImagePath;

  const CommonSearchPage({super.key, this.initialQuery, this.initialImagePath});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CommonSearchCubit>(),
      child: _CommonSearchView(initialQuery: initialQuery, initialImagePath: initialImagePath),
    );
  }
}

class _CommonSearchView extends StatefulWidget {
  final String? initialQuery;
  final String? initialImagePath;

  const _CommonSearchView({this.initialQuery, this.initialImagePath});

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
      final image = widget.initialImagePath;
      if (image != null && image.isNotEmpty) {
        _onImage(image);
      } else if (_text.text.trim().isNotEmpty) {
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

  /// The last photo searched with, so "retry" can send it again.
  String? _lastImage;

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

  /// A photo picked here or on another screen: search with it. The words the
  /// server read from the photo go in the box, so the customer can adjust them.
  Future<void> _onImage(String imagePath) async {
    _lastImage = imagePath;
    _debounce?.cancel();
    _focus.unfocus();
    _text.clear();
    setState(() {});
    final cubit = context.read<CommonSearchCubit>();
    await cubit.searchImage(readCatalogLocation(context).location, imagePath);
    if (!mounted) return;
    final keyword = cubit.state.byImage ? cubit.state.keyword : '';
    if (keyword.isNotEmpty && _text.text.isEmpty) {
      _text.value = TextEditingValue(text: keyword, selection: TextSelection.collapsed(offset: keyword.length));
      setState(() {});
    }
  }

  void _run(String value) {
    if (!mounted) return;
    final snapshot = readCatalogLocation(context);
    _searchedKey = snapshot.location.key;
    context.read<CommonSearchCubit>().search(snapshot.location, value);
  }

  /// Location key of the last search, so results follow a new address.
  String? _searchedKey;

  void _onLocation(CatalogLocation location) {
    if (_searchedKey == null || location.key == _searchedKey) return;
    if (_text.text.trim().isEmpty) return;
    _run(_text.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CatalogLocationListener(
      onChanged: _onLocation,
      child: Scaffold(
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
              MetaEvents.instance.search(v);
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
                  ImageSearchButton(onPicked: _onImage),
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
          if (!state.active) {
            return SingleChildScrollView(
              child: HomeMessageView(icon: Icons.search_rounded, title: l10n.homeSearchPrompt, body: ''),
            );
          }
          if (state.loading && state.results.isEmpty) {
            if (state.byImage) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: HomeDesign.brandGreen),
                    const SizedBox(height: 16),
                    Text(l10n.imageSearchLooking, style: HomeDesign.caption, textAlign: TextAlign.center),
                  ],
                ),
              );
            }
            return Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen));
          }
          if (state.error != null) {
            return SingleChildScrollView(
              child: HomeErrorView(
                offline: state.offline,
                message: state.error!,
                onRetry: () => state.byImage && _lastImage != null ? _onImage(_lastImage!) : _run(_text.text),
              ),
            );
          }
          if (state.results.isEmpty) {
            return SingleChildScrollView(
              child: HomeMessageView(
                icon: state.noProductInImage ? Icons.image_not_supported_outlined : Icons.search_off_rounded,
                title: l10n.noProductsFound,
                body: state.noProductInImage ? l10n.imageSearchNoProduct : l10n.homeProductNotHere,
              ),
            );
          }
          return Column(
            children: [
              if (state.loading) LinearProgressIndicator(minHeight: 2, color: HomeDesign.brandGreen),
              // Photo search: say what was searched for.
              if (state.byImage && state.keyword.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      Icon(Icons.photo_camera_outlined, size: 16, color: HomeDesign.brandGreen),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.imageSearchResultsFor(state.detected ?? state.keyword),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeDesign.caption,
                        ),
                      ),
                    ],
                  ),
                ),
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
    ),
    );
  }
}
