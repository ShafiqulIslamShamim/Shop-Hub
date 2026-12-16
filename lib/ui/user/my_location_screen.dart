import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/core/utils/validators.dart';
import 'package:shop_hub/data/models/user_model.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/ui/user/location_picker_screen.dart';
import 'package:shop_hub/ui/widgets/location_map_view.dart';

/// Lets a customer save a default delivery location once, so checkout can
/// prefill it instead of asking for a location on every order.
class MyLocationScreen extends ConsumerStatefulWidget {
  const MyLocationScreen({super.key});

  @override
  ConsumerState<MyLocationScreen> createState() => _MyLocationScreenState();
}

class _MyLocationScreenState extends ConsumerState<MyLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  LatLng? _pin;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(currentUserProfileProvider).value?.savedLocation;
    _pin = saved == null ? null : LatLng(saved.latitude, saved.longitude);
    _addressController = TextEditingController(text: saved?.address ?? '');
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute<LatLng>(
        builder: (_) => LocationPickerScreen(initialLocation: _pin),
      ),
    );
    if (result != null && mounted) setState(() => _pin = result);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose your location on the map')),
      );
      return;
    }
    final uid =
        ref.read(currentUserProfileProvider).value?.uid ??
        ref.read(authStateProvider).value?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to save a location')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(firestoreServiceProvider)
          .saveUserLocation(
            uid,
            SavedLocation(
              latitude: _pin!.latitude,
              longitude: _pin!.longitude,
              address: _addressController.text.trim(),
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Delivery location saved')));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save location: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pin = _pin;

    return Scaffold(
      appBar: AppBar(title: const Text('My Location')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text(
              'Set your default delivery location. Checkout will use it '
              'automatically, so you only need to pick a pin once.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: pin == null
                  ? Container(
                      height: 180,
                      width: double.infinity,
                      color: scheme.surfaceContainerHighest,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.location_on_outlined,
                            size: 40,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No location selected yet',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : SizedBox(
                      height: 180,
                      width: double.infinity,
                      child: LocationMapView(
                        latitude: pin.latitude,
                        longitude: pin.longitude,
                        height: 180,
                        markerColor: scheme.primary,
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            Text(
              pin == null
                  ? 'Pick a pin on the map to begin.'
                  : Formatters.coordinates(pin.latitude, pin.longitude),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickLocation,
              icon: const Icon(Icons.map_outlined),
              label: Text(pin == null ? 'Choose on map' : 'Change on map'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Detailed address / notes',
                hintText: 'House, road, area, landmark…',
                prefixIcon: Icon(Icons.location_on_outlined),
                alignLabelWithHint: true,
              ),
              validator: (value) => Validators.requiredField(value, 'Address'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving…' : 'Save location'),
            ),
          ],
        ),
      ),
    );
  }
}
