import 'package:cloud_firestore/cloud_firestore.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/gig_model.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../repositories/gig_repository.dart';
import '../utils/tags.dart';
import '../utils/validators.dart';
import 'location_picker_screen.dart';

String? _nullableText(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

class PublishGigScreen extends StatefulWidget {
  const PublishGigScreen({super.key, this.gig});

  /// When provided, the screen edits this gig instead of creating a new one.
  final GigModel? gig;

  @override
  State<PublishGigScreen> createState() => _PublishGigScreenState();
}

class _PublishGigScreenState extends State<PublishGigScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _tagsController;
  late final TextEditingController _neighborhoodController;
  late final TextEditingController _priceRangeController;

  LatLng? _pickedLocation;

  bool _saving = false;

  bool get _isEditing => widget.gig != null;

  @override
  void initState() {
    super.initState();
    final gig = widget.gig;
    _titleController = TextEditingController(text: gig?.title ?? '');
    _descriptionController = TextEditingController(
      text: gig?.description ?? '',
    );
    _tagsController = TextEditingController(text: gig?.tags.join(' ') ?? '');
    _neighborhoodController = TextEditingController(
      text: gig?.neighborhood ?? '',
    );
    _priceRangeController = TextEditingController(text: gig?.priceRange ?? '');
    final initialLocation = gig?.location;
    _pickedLocation = initialLocation == null
        ? null
        : LatLng(initialLocation.latitude, initialLocation.longitude);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    _neighborhoodController.dispose();
    _priceRangeController.dispose();
    super.dispose();
  }

  Future<void> _changeLocation() async {
    final result = await LocationPickerScreen.show(
      context,
      initialLocation: _pickedLocation,
    );
    if (!mounted || result == null) {
      return;
    }

    setState(() => _pickedLocation = result.location);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final tags = parseTags(_tagsController.text);
    if (tags.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Add at least one tag.')));
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    final auth = context.read<AuthProvider>();
    final profile = context.read<UserProvider>().profile;
    final currentUser = auth.user;

    if (currentUser == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('You need to sign in again.')),
      );
      return;
    }

    final city = (widget.gig?.city ?? profile?.city ?? '').trim();
    if (city.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Set your city in Profile before publishing a gig.'),
        ),
      );
      return;
    }

    final gig = GigModel(
      id: widget.gig?.id ?? '',
      ownerId: widget.gig?.ownerId ?? currentUser.uid,
      ownerName: widget.gig?.ownerName ?? profile?.displayName,
      title: _titleController.text.trim(),
      category: tags.join(','),
      description: _descriptionController.text.trim(),
      neighborhood: _nullableText(_neighborhoodController.text),
      priceRange: _nullableText(_priceRangeController.text),
      photoUrl: widget.gig?.photoUrl,
      city: city,
      location: _pickedLocation == null
          ? null
          : GeoPoint(_pickedLocation!.latitude, _pickedLocation!.longitude),
      status: widget.gig?.status ?? GigModel.statusActive,
      createdAt: widget.gig?.createdAt ?? DateTime.now(),
    );

    setState(() => _saving = true);
    final repository = context.read<GigRepository>();

    try {
      if (_isEditing) {
        await repository.updateGig(gig);
      } else {
        await repository.createGig(gig);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Could not save gig: $error')),
        );
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProvider>().profile;
    final city = (widget.gig?.city ?? profile?.city ?? '').trim();

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit gig' : 'Publish gig')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: Validators.title,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: Validators.description,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tagsController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Tags',
                    helperText:
                        'Separate tags with spaces, for example: cleaning '
                        'assembly gardening',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (parseTags(value ?? '').isEmpty) {
                      return 'Add at least one tag.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'City',
                    helperText: 'Copied from your profile',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(city.isEmpty ? 'Not set' : city),
                ),
                const SizedBox(height: 16),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Location (optional)',
                    helperText: 'Pin shown on the gigs map',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _pickedLocation == null
                              ? 'Not set'
                              : '${_pickedLocation!.latitude.toStringAsFixed(5)}, '
                                  '${_pickedLocation!.longitude.toStringAsFixed(5)}',
                        ),
                      ),
                      TextButton(
                        onPressed: _changeLocation,
                        child: const Text('Change'),
                      ),
                      if (_pickedLocation != null)
                        TextButton(
                          onPressed: () =>
                              setState(() => _pickedLocation = null),
                          child: const Text('Remove'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _neighborhoodController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Neighborhood (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceRangeController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Price range (optional)',
                    border: OutlineInputBorder(),
                  ),
                  onFieldSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Publish gig'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
