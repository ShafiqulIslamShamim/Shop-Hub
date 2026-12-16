import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/core/utils/status_utils.dart';
import 'package:shop_hub/data/models/order_model.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/state/order_providers.dart';
import 'package:shop_hub/ui/user/order_details_screen.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: const SafeArea(child: MyOrdersView()),
    );
  }
}

class MyOrdersView extends ConsumerWidget {
  const MyOrdersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authStateProvider).value?.uid;
    if (uid == null) {
      return const EmptyView(title: 'Sign in to see your orders');
    }

    final ordersState = ref.watch(userOrdersProvider(uid));
    return ordersState.when(
      data: (orders) {
        if (orders.isEmpty) {
          return const EmptyView(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message: 'Orders you place will appear here in real time.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _OrderTile(order: orders[index]),
        );
      },
      loading: () => const LoadingView(message: 'Loading orders…'),
      error: (error, _) => ErrorView(
        message: 'Could not load orders: $error',
        onRetry: () => ref.invalidate(userOrdersProvider(uid)),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderDetailsScreen(orderId: order.orderId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Order #${order.orderId.substring(order.orderId.length > 8 ? order.orderId.length - 8 : 0)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    Formatters.shortDate(order.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${order.items.length} item(s) · ${Formatters.currency(order.totalAmount)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  StatusBadge(
                    label: 'Payment: ${order.paymentStatus}',
                    color: StatusUtils.paymentColor(order.paymentStatus),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: order.orderStatus,
                    color: StatusUtils.orderColor(order.orderStatus),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
