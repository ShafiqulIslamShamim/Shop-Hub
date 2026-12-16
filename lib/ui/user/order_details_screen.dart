import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/state/order_providers.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';
import 'package:shop_hub/ui/widgets/order_details_view.dart';

class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: state.when(
        data: (order) {
          if (order == null) {
            return const EmptyView(title: 'Order not found');
          }
          return OrderDetailsView(order: order);
        },
        loading: () => const LoadingView(message: 'Loading order…'),
        error: (error, _) => ErrorView(
          message: 'Could not load order: $error',
          onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
        ),
      ),
    );
  }
}
