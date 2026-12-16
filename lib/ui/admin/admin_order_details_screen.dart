import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/config/app_constants.dart';
import 'package:shop_hub/data/models/order_model.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/state/order_providers.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';
import 'package:shop_hub/ui/widgets/order_details_view.dart';

class AdminOrderDetailsScreen extends ConsumerWidget {
  const AdminOrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Order details · Admin')),
      body: state.when(
        data: (order) {
          if (order == null) {
            return const EmptyView(title: 'Order not found');
          }
          return OrderDetailsView(
            order: order,
            actions: _AdminOrderActions(order: order),
          );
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

class _AdminOrderActions extends ConsumerStatefulWidget {
  const _AdminOrderActions({required this.order});

  final OrderModel order;

  @override
  ConsumerState<_AdminOrderActions> createState() => _AdminOrderActionsState();
}

class _AdminOrderActionsState extends ConsumerState<_AdminOrderActions> {
  bool _busy = false;

  Future<void> _togglePayment() async {
    setState(() => _busy = true);
    try {
      final service = ref.read(firestoreServiceProvider);
      if (widget.order.isPaid) {
        await service.markOrderPending(widget.order.orderId);
      } else {
        await service.markOrderPaid(widget.order.orderId);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.order.isPaid
                ? 'Payment marked as Pending'
                : 'Payment marked as Paid',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update payment: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _updateStatus(String? status) async {
    if (status == null || status == widget.order.orderStatus) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(firestoreServiceProvider)
          .updateOrderStatus(widget.order.orderId, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Order status: $status')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update status: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Manage order', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: _busy ? null : _togglePayment,
          icon: Icon(
            widget.order.isPaid
                ? Icons.payment_outlined
                : Icons.check_circle_outline,
          ),
          label: Text(widget.order.isPaid ? 'Mark as Pending' : 'Mark as Paid'),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: DropdownMenu<String>(
            initialSelection: widget.order.orderStatus,
            enabled: !_busy,
            label: const Text('Order status'),
            leadingIcon: const Icon(Icons.local_shipping_outlined),
            dropdownMenuEntries: AppConstants.orderStatuses
                .map(
                  (status) =>
                      DropdownMenuEntry<String>(value: status, label: status),
                )
                .toList(),
            onSelected: _updateStatus,
          ),
        ),
      ],
    );
  }
}
