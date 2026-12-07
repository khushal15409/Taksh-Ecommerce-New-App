import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/home_mode_cubit.dart';

/// Shows the common screen or the old one, as the remote `home_mode` switch
/// says. Until the switch is known it shows a light loader (on a first launch
/// at most [HomeModeCubit.firstLaunchWait]); anything unexpected means legacy.
class HomeModeGate extends StatefulWidget {
  final WidgetBuilder common;
  final WidgetBuilder legacy;

  const HomeModeGate({super.key, required this.common, required this.legacy});

  @override
  State<HomeModeGate> createState() => _HomeModeGateState();
}

class _HomeModeGateState extends State<HomeModeGate> {
  HomeModeCubit? _cubit;

  @override
  void initState() {
    super.initState();
    if (getIt.isRegistered<HomeModeCubit>()) {
      _cubit = getIt<HomeModeCubit>()..load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    if (cubit == null) return widget.legacy(context);
    return BlocBuilder<HomeModeCubit, HomeModeState>(
      bloc: cubit,
      buildWhen: (a, b) => a.ready != b.ready || a.useCommon != b.useCommon,
      builder: (context, state) {
        if (!state.ready) {
          return const ColoredBox(
            color: HomeDesign.page,
            child: Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.6, color: HomeDesign.brandGreen),
              ),
            ),
          );
        }
        return state.useCommon ? widget.common(context) : widget.legacy(context);
      },
    );
  }
}
