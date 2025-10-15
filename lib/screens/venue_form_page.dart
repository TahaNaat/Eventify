import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/venue.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import '../widgets/image_picker_widget.dart';

class VenueFormPage extends StatefulWidget {
  final Venue? venue; // null for create, non-null for edit

  const VenueFormPage({super.key, this.venue});

  @override
  State<VenueFormPage> createState() => _VenueFormPageState();
}

class _VenueFormPageState extends State<VenueFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _timezoneController = TextEditingController();
  final _capacityController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _amenityController = TextEditingController();

  List<String> _amenities = [];
  List<String> _images = [];
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    if (widget.venue != null) {
      _nameController.text = widget.venue!.name;
      _addressController.text = widget.venue!.address;
      _cityController.text = widget.venue!.city;
      _countryController.text = widget.venue!.country;
      _timezoneController.text = widget.venue!.timezone;
      _capacityController.text = widget.venue!.capacity.toString();
      _contactEmailController.text = widget.venue!.contactEmail ?? '';
      _contactPhoneController.text = widget.venue!.contactPhone ?? '';
      _amenities = List.from(widget.venue!.amenities);
      _images = List.from(widget.venue!.images);
      _selectedImagePath =
          widget.venue!.images.isNotEmpty ? widget.venue!.images.first : null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _timezoneController.dispose();
    _capacityController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _imageUrlController.dispose();
    _amenityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null)
      return const Scaffold(
          body: Center(child: Text('Error: App state not found')));

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.gradientBackground.gradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back,
                          color: AppTheme.violetPrimary),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          widget.venue == null ? 'Create Venue' : 'Edit Venue',
                          style: AppTheme.heading2.copyWith(
                            foreground: Paint()
                              ..shader = AppTheme.primaryGradient.createShader(
                                const Rect.fromLTWH(0, 0, 200, 70),
                              ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.venue == null
                                  ? 'Create New Venue'
                                  : 'Update Venue Information',
                              style: AppTheme.heading3,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.venue == null
                                  ? 'Fill in the details to create a new venue'
                                  : 'Update the venue information below',
                              style: AppTheme.bodyMedium,
                            ),
                            const SizedBox(height: 24),

                            // Venue Name
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Venue Name',
                                hintText: 'Tech Hub Convention Center',
                                prefixIcon: Icon(Icons.business),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a venue name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Address
                            TextFormField(
                              controller: _addressController,
                              decoration: const InputDecoration(
                                labelText: 'Street Address',
                                hintText: '123 Main Street',
                                prefixIcon: Icon(Icons.location_on),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter an address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // City and Country Row
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _cityController,
                                    decoration: const InputDecoration(
                                      labelText: 'City',
                                      hintText: 'New York',
                                      prefixIcon: Icon(Icons.location_city),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter a city';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: TextFormField(
                                    controller: _countryController,
                                    decoration: const InputDecoration(
                                      labelText: 'Country',
                                      hintText: 'USA',
                                      prefixIcon: Icon(Icons.public),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter a country';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Timezone
                            TextFormField(
                              controller: _timezoneController,
                              decoration: const InputDecoration(
                                labelText: 'Timezone',
                                hintText: 'America/New_York',
                                prefixIcon: Icon(Icons.schedule),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a timezone';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Capacity
                            TextFormField(
                              controller: _capacityController,
                              decoration: const InputDecoration(
                                labelText: 'Capacity',
                                hintText: '100',
                                prefixIcon: Icon(Icons.people),
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a capacity';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Please enter a valid number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Contact Email
                            TextFormField(
                              controller: _contactEmailController,
                              decoration: const InputDecoration(
                                labelText: 'Contact Email (Optional)',
                                hintText: 'contact@venue.com',
                                prefixIcon: Icon(Icons.email),
                              ),
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),

                            // Contact Phone
                            TextFormField(
                              controller: _contactPhoneController,
                              decoration: const InputDecoration(
                                labelText: 'Contact Phone (Optional)',
                                hintText: '+1 (555) 123-4567',
                                prefixIcon: Icon(Icons.phone),
                              ),
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 16),

                            // Amenities Section
                            Text(
                              'Amenities',
                              style: AppTheme.heading3.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _amenityController,
                                    decoration: const InputDecoration(
                                      hintText:
                                          'Add amenity (e.g., WiFi, Parking)',
                                      prefixIcon: Icon(Icons.add),
                                    ),
                                    onFieldSubmitted: (value) => _addAmenity(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _addAmenity,
                                  child: const Text('Add'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_amenities.isNotEmpty) ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _amenities.map((amenity) {
                                  return Chip(
                                    label: Text(amenity),
                                    onDeleted: () => _removeAmenity(amenity),
                                    deleteIcon:
                                        const Icon(Icons.close, size: 16),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Images Section
                            Text(
                              'Images',
                              style: AppTheme.heading3.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 8),

                            // Image Upload
                            ImagePickerWidget(
                              currentImagePath: _selectedImagePath,
                              label: 'Venue Image',
                              width: double.infinity,
                              height: 200,
                              onImageSelected: (imagePath) {
                                setState(() {
                                  _selectedImagePath = imagePath;
                                  if (imagePath != null &&
                                      !_images.contains(imagePath)) {
                                    _images.add(imagePath);
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            // Add Image URL (Alternative)
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _imageUrlController,
                                    decoration: const InputDecoration(
                                      hintText: 'Or add image URL',
                                      prefixIcon: Icon(Icons.link),
                                    ),
                                    onFieldSubmitted: (value) => _addImage(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _addImage,
                                  child: const Text('Add'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_images.isNotEmpty) ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _images.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  return Chip(
                                    label: Text('Image ${index + 1}'),
                                    onDeleted: () => _removeImage(index),
                                    deleteIcon:
                                        const Icon(Icons.close, size: 16),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                            ],

                            const SizedBox(height: 32),

                            // Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _submitForm,
                                    child: Text(widget.venue == null
                                        ? 'Create Venue'
                                        : 'Update Venue'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addAmenity() {
    final amenity = _amenityController.text.trim();
    if (amenity.isNotEmpty && !_amenities.contains(amenity)) {
      setState(() {
        _amenities.add(amenity);
        _amenityController.clear();
      });
    }
  }

  void _removeAmenity(String amenity) {
    setState(() {
      _amenities.remove(amenity);
    });
  }

  void _addImage() {
    final imageUrl = _imageUrlController.text.trim();
    if (imageUrl.isNotEmpty && !_images.contains(imageUrl)) {
      setState(() {
        _images.add(imageUrl);
        _imageUrlController.clear();
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final appState = AppState.of(context);
      if (appState == null) return;

      final venueData = Venue(
        id: widget.venue?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        address: _addressController.text,
        city: _cityController.text,
        country: _countryController.text,
        timezone: _timezoneController.text,
        capacity: int.parse(_capacityController.text),
        contactEmail: _contactEmailController.text.isEmpty
            ? null
            : _contactEmailController.text,
        contactPhone: _contactPhoneController.text.isEmpty
            ? null
            : _contactPhoneController.text,
        amenities: _amenities,
        images: _images.isEmpty
            ? ['https://images.unsplash.com/photo-1540575467063-178a50c2df87']
            : _images,
        createdAt: widget.venue?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.venue == null) {
        appState.addVenue(venueData);
      } else {
        appState.updateVenue(venueData);
      }

      Navigator.pop(context);
    }
  }
}
