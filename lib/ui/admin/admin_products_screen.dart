import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/data/models/product_model.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/state/catalog_providers.dart';
import 'package:shop_hub/ui/admin/product_editor_screen.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';

class AdminProductsView extends ConsumerWidget {
  const AdminProductsView({super.key});

  Future<void> _openEditor(BuildContext context, ProductModel? product) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProductEditorScreen(product: product),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ProductModel product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Delete "${product.title}"? This cannot be undone.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(firestoreServiceProvider).deleteProduct(product.productId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Product deleted')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not delete: $error')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(productsProvider);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: FilledButton.icon(
            onPressed: () => _openEditor(context, null),
            icon: const Icon(Icons.add),
            label: const Text('Add new product'),
          ),
        ),
        Expanded(
          child: productsState.when(
            data: (products) {
              if (products.isEmpty) {
                return const EmptyView(
                  icon: Icons.inventory_2_outlined,
                  title: 'No products yet',
                  message: 'Add your first product above.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ProductImage(
                          url: product.primaryImage,
                          width: 56,
                          height: 56,
                        ),
                      ),
                      title: Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${Formatters.currency(product.price)} · '
                        '${product.inStock ? "In stock" : "Out of stock"}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _openEditor(context, product),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => _delete(context, ref, product),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const LoadingView(message: 'Loading products…'),
            error: (error, _) => ErrorView(
              message: 'Could not load products: $error',
              onRetry: () => ref.invalidate(productsProvider),
            ),
          ),
        ),
      ],
    );
  }
}
