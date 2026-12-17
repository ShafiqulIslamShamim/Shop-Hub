import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/core/utils/validators.dart';
import 'package:shop_hub/data/models/product_model.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';

class ProductEditorScreen extends ConsumerStatefulWidget {
  const ProductEditorScreen({super.key, this.product});

  final ProductModel? product;

  @override
  ConsumerState<ProductEditorScreen> createState() =>
      _ProductEditorScreenState();
}

class _ProductEditorScreenState extends ConsumerState<ProductEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _colorsController;
  late final TextEditingController _sizesController;
  late final TextEditingController _imagesController;

  late bool _inStock;
  late String _previewUrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _titleController = TextEditingController(text: product?.title ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(2),
    );
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _colorsController = TextEditingController(
      text: product?.colors.join(', ') ?? '',
    );
    _sizesController = TextEditingController(
      text: product?.sizes.join(', ') ?? '',
    );
    _imagesController = TextEditingController(
      text: product?.imageUrls.join('\n') ?? '',
    );
    _inStock = product?.inStock ?? true;
    _previewUrl = product?.primaryImage ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _colorsController.dispose();
    _sizesController.dispose();
    _imagesController.dispose();
    super.dispose();
  }

  List<String> _split(String value) => value
      .split(RegExp(r'[,\n]'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();

  /// Image URLs are entered one per line and may legally contain commas.
  List<String> _splitLines(String value) => value
      .split(RegExp(r'\r?\n'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();

  void _updatePreview(String value) {
    final urls = _splitLines(value);
    setState(() => _previewUrl = urls.isEmpty ? '' : urls.first);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final urls = _splitLines(_imagesController.text);
    if (urls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one image URL')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final existing = widget.product;
      final product = ProductModel(
        productId: existing?.productId ?? '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        colors: _split(_colorsController.text),
        sizes: _split(_sizesController.text),
        imageUrls: urls,
        inStock: _inStock,
        createdAt: existing?.createdAt,
      );

      final service = ref.read(firestoreServiceProvider);
      if (existing == null) {
        await service.addProduct(product);
      } else {
        await service.updateProduct(product);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(existing == null ? 'Product added' : 'Product updated'),
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save product: $error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit product' : 'Add product')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text(
              'Image preview',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 200,
                width: double.infinity,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: ProductImage(
                  url: _previewUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 200,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              Validators.isImgBbViewerUrl(_previewUrl)
                  ? 'ImgBB page links (ibb.co/...) are webpages, not images. Copy the Direct link (https://i.ibb.co/...) instead.'
                  : 'Paste direct image URLs below (one per line). For ImgBB, use the Direct link (i.ibb.co/...).',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Validators.isImgBbViewerUrl(_previewUrl)
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Title',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) => Validators.requiredField(value, 'Title'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixIcon: Icon(Icons.attach_money),
              ),
              validator: Validators.positiveNumber,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.description_outlined),
              ),
              validator: (value) =>
                  Validators.requiredField(value, 'Description'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _colorsController,
              decoration: const InputDecoration(
                labelText: 'Colors (comma separated)',
                hintText: 'Red, Black, Blue',
                prefixIcon: Icon(Icons.palette_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sizesController,
              decoration: const InputDecoration(
                labelText: 'Sizes / variants (comma separated, optional)',
                hintText: 'S, M, L, XL',
                prefixIcon: Icon(Icons.straighten),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imagesController,
              maxLines: 4,
              onChanged: _updatePreview,
              decoration: const InputDecoration(
                labelText: 'Image URLs (one per line)',
                hintText: 'https://i.ibb.co/.../photo.jpg',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.image_outlined),
              ),
              validator: (value) {
                final urls = _splitLines(value ?? '');
                if (urls.isEmpty) return 'At least one image URL is required';
                for (final url in urls) {
                  final error = Validators.url(url);
                  if (error != null) return error;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('In stock'),
              value: _inStock,
              onChanged: (value) => setState(() => _inStock = value),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                _saving
                    ? 'Saving…'
                    : isEditing
                    ? 'Save changes'
                    : 'Add product',
              ),
            ),
            const SizedBox(height: 12),
            if (widget.product != null)
              Text(
                'Created ${Formatters.date(widget.product!.createdAt)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
