import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/core/utils/status_utils.dart';
import 'package:shop_hub/data/models/order_model.dart';
import 'package:shop_hub/state/order_providers.dart';
import 'package:shop_hub/ui/admin/admin_order_details_screen.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';

class AdminOrdersView extends ConsumerWidget {
  const AdminOrdersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(allOrdersProvider);

    return ordersState.when(
      data: (orders) {
        if (orders.isEmpty) {
          return const EmptyView(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message: 'New orders will appear here in real time.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _AdminOrderTile(order: orders[index]),
        );
      },
      loading: () => const LoadingView(message: 'Loading orders…'),
      error: (error, _) => ErrorView(
        message: 'Could not load orders: $error',
        onRetry: () => ref.invalidate(allOrdersProvider),
      ),
    );
  }
}

class _AdminOrderTile extends StatelessWidget {
  const _AdminOrderTile({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AdminOrderDetailsScreen(orderId: order.orderId),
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
                  Expanded(
                    child: Text(
                      order.userName.isEmpty ? 'Customer' : order.userName,
                      style: Theme.of(context).textTheme.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    Formatters.shortDate(order.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Text(
                    '${order.items.length} item(s) · ${Formatters.currency(order.totalAmount)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  StatusBadge(
                    label: 'Payment: ${order.paymentStatus}',
                    color: StatusUtils.paymentColor(order.paymentStatus),
                  ),
                  StatusBadge(
                    label: order.orderStatus,
                    color: StatusUtils.orderColor(order.orderStatus),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Txn: ${order.paymentDetails.transactionId.isEmpty ? '—' : order.paymentDetails.transactionId}'
                '   •   Sender: ${order.paymentDetails.senderNumber.isEmpty ? '—' : order.paymentDetails.senderNumber}',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
