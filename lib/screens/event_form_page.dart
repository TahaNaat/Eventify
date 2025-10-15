import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/event.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import '../widgets/image_picker_widget.dart';

class EventFormPage extends StatefulWidget {
  final Event? event; // null for create, non-null for edit

  const EventFormPage({super.key, this.event});

  @override
  State<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  EventCategory _selectedCategory = EventCategory.conference;
  String? _selectedVenueId;
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      _titleController.text = widget.event!.title;
      _descriptionController.text = widget.event!.description;
      _locationController.text = widget.event!.location;
      _priceController.text = widget.event!.price.toString();
      _imageUrlController.text = widget.event!.imageUrl ?? '';
      _selectedImagePath = widget.event!.imageUrl;
      _selectedDate = widget.event!.date;
      _selectedTime = TimeOfDay.fromDateTime(widget.event!.date);
      _selectedCategory = widget.event!.category;
      _selectedVenueId = widget.event!.venueId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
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
                          widget.event == null ? 'Create Event' : 'Edit Event',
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
                              widget.event == null
                                  ? 'Create New Event'
                                  : 'Update Event Information',
                              style: AppTheme.heading3,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.event == null
                                  ? 'Fill in the details to create a new event'
                                  : 'Update the event information below',
                              style: AppTheme.bodyMedium,
                            ),
                            const SizedBox(height: 24),

                            // Event Title
                            TextFormField(
                              controller: _titleController,
                              decoration: const InputDecoration(
                                labelText: 'Event Title',
                                hintText: 'Tech Conference 2024',
                                prefixIcon: Icon(Icons.event),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter an event title';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Description
                            TextFormField(
                              controller: _descriptionController,
                              decoration: const InputDecoration(
                                labelText: 'Description',
                                hintText: 'Describe your event...',
                                prefixIcon: Icon(Icons.description),
                              ),
                              maxLines: 3,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a description';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Date and Time Row
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: _selectDate,
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Date',
                                        prefixIcon: Icon(Icons.calendar_today),
                                      ),
                                      child: Text(
                                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: InkWell(
                                    onTap: _selectTime,
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Time',
                                        prefixIcon: Icon(Icons.access_time),
                                      ),
                                      child:
                                          Text(_selectedTime.format(context)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Location
                            TextFormField(
                              controller: _locationController,
                              decoration: const InputDecoration(
                                labelText: 'Location',
                                hintText: '123 Main Street, City',
                                prefixIcon: Icon(Icons.location_on),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a location';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Venue Selection
                            DropdownButtonFormField<String>(
                              value: _selectedVenueId,
                              decoration: const InputDecoration(
                                labelText: 'Venue (Optional)',
                                prefixIcon: Icon(Icons.business),
                              ),
                              items: [
                                const DropdownMenuItem<String>(
                                  value: null,
                                  child: Text('No venue selected'),
                                ),
                                ...appState.venues.map((venue) {
                                  return DropdownMenuItem<String>(
                                    value: venue.id,
                                    child: Text(venue.name),
                                  );
                                }),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedVenueId = value;
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            // Category
                            DropdownButtonFormField<EventCategory>(
                              value: _selectedCategory,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                prefixIcon: Icon(Icons.category),
                              ),
                              items: EventCategory.values.map((category) {
                                return DropdownMenuItem<EventCategory>(
                                  value: category,
                                  child: Text(_getCategoryLabel(category)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedCategory = value;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 16),

                            // Price
                            TextFormField(
                              controller: _priceController,
                              decoration: const InputDecoration(
                                labelText: 'Price (\$)',
                                hintText: '0.00',
                                prefixIcon: Icon(Icons.attach_money),
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d{0,2}')),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a price';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter a valid price';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Image Upload
                            ImagePickerWidget(
                              currentImagePath: _selectedImagePath,
                              label: 'Event Image',
                              width: double.infinity,
                              height: 200,
                              onImageSelected: (imagePath) {
                                setState(() {
                                  _selectedImagePath = imagePath;
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            // Image URL (Alternative)
                            TextFormField(
                              controller: _imageUrlController,
                              decoration: const InputDecoration(
                                labelText: 'Or Image URL (Optional)',
                                hintText: 'https://example.com/image.jpg',
                                prefixIcon: Icon(Icons.link),
                              ),
                            ),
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
                                    child: Text(widget.event == null
                                        ? 'Create Event'
                                        : 'Update Event'),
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

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final appState = AppState.of(context);
      if (appState == null) return;

      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final eventData = Event(
        id: widget.event?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        date: dateTime,
        location: _locationController.text,
        price: double.parse(_priceController.text),
        category: _selectedCategory,
        venueId: _selectedVenueId,
        imageUrl: _selectedImagePath ??
            (_imageUrlController.text.isEmpty
                ? null
                : _imageUrlController.text),
        organizerId: appState.currentUser?.id ?? '',
      );

      if (widget.event == null) {
        appState.addEvent(eventData);
      } else {
        appState.updateEvent(eventData);
      }

      Navigator.pop(context);
    }
  }

  String _getCategoryLabel(EventCategory category) {
    switch (category) {
      case EventCategory.conference:
        return 'Conference';
      case EventCategory.workshop:
        return 'Workshop';
      case EventCategory.meetup:
        return 'Meetup';
      case EventCategory.festival:
        return 'Festival';
      case EventCategory.sports:
        return 'Sports';
      case EventCategory.concert:
        return 'Concert';
      case EventCategory.hackathon:
        return 'Hackathon';
      case EventCategory.other:
        return 'Other';
    }
  }
}
