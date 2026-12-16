import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/config/payment_config.dart';
import 'package:shop_hub/core/utils/validators.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/state/catalog_providers.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';

class AdminSettingsView extends ConsumerStatefulWidget {
  const AdminSettingsView({super.key});

  @override
  ConsumerState<AdminSettingsView> createState() => _AdminSettingsViewState();
}

class _AdminSettingsViewState extends ConsumerState<AdminSettingsView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _instructionsController;
  late final TextEditingController _methodsController;
  late final TextEditingController _payNowMethodsController;
  late final TextEditingController _numbersController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final config =
        ref.read(paymentConfigProvider).value ?? PaymentConfigDefaults.config;
    _instructionsController = TextEditingController(text: config.instructions);
    _methodsController = TextEditingController(text: config.methods.join(', '));
    _payNowMethodsController = TextEditingController(
      text: config.payNowMethods.join(', '),
    );
    _numbersController = TextEditingController(
      text: config.numbers.entries
          .map((entry) => '${entry.key}=${entry.value}')
          .join('\n'),
    );
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    _methodsController.dispose();
    _payNowMethodsController.dispose();
    _numbersController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final methods = _methodsController.text
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (methods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one payment method')),
      );
      return;
    }

    final payNowMethods = _payNowMethodsController.text
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (payNowMethods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one Pay now provider')),
      );
      return;
    }

    final numbers = <String, String>{};
    for (final line in _numbersController.text.split(RegExp(r'[\r\n]+'))) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final index = trimmed.indexOf('=');
      if (index <= 0) continue;
      numbers[trimmed.substring(0, index).trim()] = trimmed
          .substring(index + 1)
          .trim();
    }
    if (numbers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one payment number')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(firestoreServiceProvider)
          .savePaymentConfig(
            PaymentConfig(
              instructions: _instructionsController.text.trim(),
              methods: methods,
              payNowMethods: payNowMethods,
              numbers: numbers,
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Payment settings saved')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save settings: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final configState = ref.watch(paymentConfigProvider);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text(
            'Payment instructions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          configState.when(
            data: (_) => const Text(
              'These details are shown to users at checkout. Edits apply immediately.',
            ),
            loading: () => const LoadingView(),
            error: (error, _) => Text('Using defaults: $error'),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _instructionsController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Instructions',
              alignLabelWithHint: true,
            ),
            validator: (value) =>
                Validators.requiredField(value, 'Instructions'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _methodsController,
            decoration: const InputDecoration(
              labelText: 'Payment methods (comma separated)',
              hintText: 'Pay now, Cash on Delivery',
            ),
            validator: (value) => Validators.requiredField(value, 'Methods'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _payNowMethodsController,
            decoration: const InputDecoration(
              labelText: 'Pay now providers (comma separated)',
              hintText: 'bKash, Nagad, Bank Transfer',
            ),
            validator: (value) =>
                Validators.requiredField(value, 'Pay now providers'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _numbersController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Numbers / accounts (one per line, Method=Number)',
              hintText: 'bKash=01700-000000',
              alignLabelWithHint: true,
            ),
            validator: (value) => Validators.requiredField(value, 'Numbers'),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Saving…' : 'Save payment settings'),
          ),
        ],
      ),
    );
  }
}
