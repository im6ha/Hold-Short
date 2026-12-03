import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/pro/logic/pro_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// "One-time Pro unlock" card with the price and the purchase button.
class PriceCard extends StatelessWidget {
  const PriceCard({super.key, required this.state});

  final ProState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final cubit = context.read<ProCubit>();
    final priceStyle = t.display.copyWith(fontSize: 26, fontWeight: FontWeight.w600);

    Widget price;
    switch (state.priceStatus) {
      case PriceStatus.loading:
        price = Text(AppStrings.priceLoading, style: priceStyle.copyWith(color: p.textSecondary));
      case PriceStatus.ready:
        price = Text(state.price ?? '', style: priceStyle);
      case PriceStatus.failure:
        price = Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.priceUnavailable,
                style: priceStyle.copyWith(color: p.textSecondary),
              ),
            ),
            TextButton(
              onPressed: cubit.load,
              style: TextButton.styleFrom(foregroundColor: p.cyan),
              child: const Text(AppStrings.retry),
            ),
          ],
        );
    }

    final canPurchase = state.priceStatus == PriceStatus.ready && !state.isBusy;

    return AppCard(
      color: p.elevated,
      borderColor: p.amberTint,
      radius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.oneTimeUnlock, style: t.heading),
          const SizedBox(height: 8),
          price,
          const SizedBox(height: 6),
          Text(AppStrings.oneTimePayment, style: t.caption),
          const SizedBox(height: 18),
          PrimaryButton(
            label: AppStrings.unlockPro,
            isLoading: state.activity == ProActivity.purchasing,
            onPressed: canPurchase ? cubit.purchase : null,
          ),
        ],
      ),
    );
  }
}
