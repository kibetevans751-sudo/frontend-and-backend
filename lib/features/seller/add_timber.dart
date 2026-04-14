import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/strings.dart';
import '../../models/timber_model.dart';
import '../../providers/timber_provider.dart';

class AddTimberScreen extends StatefulWidget {
  final TimberModel? timber; // null = create mode, non-null = edit mode

  const AddTimberScreen({super.key, this.timber});

  @override
  State<AddTimberScreen> createState() => _AddTimberScreenState();
}

class _AddTimberScreenState extends State<AddTimberScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _woodTypeController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _thicknessController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();

  String _selectedUnit = 'pieces';
  final List<String> _unitOptions = ['pieces', 'cubic_meters', 'board_feet', 'tons'];
  bool _isNegotiable = true;

  final List<XFile> _images = [];
  final ImagePicker _picker = ImagePicker();

  bool get isEditMode => widget.timber != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _prefillForm();
    }
  }

  void _prefillForm() {
    final timber = widget.timber!;
    _titleController.text = timber.title;
    _descriptionController.text = timber.description;
    _woodTypeController.text = timber.timberType;
    _lengthController.text = (timber.length ?? 0).toString();
    _widthController.text = (timber.width ?? 0).toString();
    _thicknessController.text = (timber.thickness ?? 0).toString();
    _quantityController.text = timber.quantityAvailable.toString();
    _priceController.text = timber.price.toString();
    _locationController.text = timber.location;
    if (_unitOptions.contains(timber.unit)) {
      _selectedUnit = timber.unit;
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> selectedImages = await _picker.pickMultiImage();
      if (selectedImages.isNotEmpty) {
        setState(() {
          _images.addAll(selectedImages);
        });
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _woodTypeController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _thicknessController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = Provider.of<TimberProvider>(context, listen: false);

    bool success;

    if (isEditMode) {
      success = await provider.updateListing(
        id: widget.timber!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        woodType: _woodTypeController.text.trim(),
        length: double.tryParse(_lengthController.text) ?? 0.0,
        width: double.tryParse(_widthController.text) ?? 0.0,
        thickness: double.tryParse(_thicknessController.text) ?? 0.0,
        quantity: int.tryParse(_quantityController.text) ?? 1,
        unit: _selectedUnit,
        pricePerUnit: double.tryParse(_priceController.text) ?? 0.0,
        location: _locationController.text.trim(),
        images: _images.isNotEmpty ? _images : null,
        isNegotiable: _isNegotiable,
      );
    } else {
      success = await provider.createListing(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        woodType: _woodTypeController.text.trim(),
        length: double.tryParse(_lengthController.text) ?? 0.0,
        width: double.tryParse(_widthController.text) ?? 0.0,
        thickness: double.tryParse(_thicknessController.text) ?? 0.0,
        quantity: int.tryParse(_quantityController.text) ?? 1,
        unit: _selectedUnit,
        pricePerUnit: double.tryParse(_priceController.text) ?? 0.0,
        location: _locationController.text.trim(),
        images: _images,
        isNegotiable: _isNegotiable,
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditMode
              ? 'Listing updated successfully!'
              : 'Listing created successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop(true); // return true to signal refresh
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to ${isEditMode ? "update" : "create"} listing'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Listing' : AppStrings.addListing),
      ),
      body: Consumer<TimberProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Basic Information',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Image Section
                  Text(
                    isEditMode ? 'Add New Photos' : 'Photos',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),

                  // Show existing images in edit mode
                  if (isEditMode && widget.timber!.images.isNotEmpty) ...[
                    Text(
                      'Current Photos',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.timber!.images.length,
                        itemBuilder: (context, index) {
                          final img = widget.timber!.images[index];
                          return Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                              image: DecorationImage(
                                image: NetworkImage(img.image),
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Show main image thumbnail if no sub-images but primaryImageUrl exists
                  if (isEditMode &&
                      widget.timber!.images.isEmpty &&
                      widget.timber!.mainImage.isNotEmpty) ...[
                    Text(
                      'Current Photo',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 80,
                      child: Row(
                        children: [
                          Container(
                            width: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                              image: DecorationImage(
                                image: NetworkImage(widget.timber!.mainImage),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // New images picker
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _images.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _images.length) {
                          return GestureDetector(
                            onTap: _pickImages,
                            child: Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[400]!),
                              ),
                              child: const Icon(Icons.add_a_photo, color: AppColors.primary),
                            ),
                          );
                        }
                        
                        final image = _images[index];
                        
                        return Stack(
                          children: [
                            Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: kIsWeb 
                                      ? NetworkImage(image.path) 
                                      : FileImage(File(image.path)) as ImageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 12,
                              child: GestureDetector(
                                onTap: () => _removeImage(index),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (v) => v!.isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                    validator: (v) => v!.isEmpty ? 'Description is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _woodTypeController,
                    decoration: const InputDecoration(labelText: 'Wood Type (e.g., Pine)'),
                    validator: (v) => v!.isEmpty ? 'Wood Type is required' : null,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Dimensions (Meters)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _lengthController,
                          decoration: const InputDecoration(labelText: 'Length'),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _widthController,
                          decoration: const InputDecoration(labelText: 'Width'),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _thicknessController,
                          decoration: const InputDecoration(labelText: 'Thickness'),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Pricing & Inventory',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _priceController,
                          decoration: const InputDecoration(labelText: 'Price Per Unit'),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<String>(
                          value: _selectedUnit,
                          decoration: const InputDecoration(labelText: 'Unit'),
                          items: _unitOptions
                              .map((unit) => DropdownMenuItem(
                                    value: unit,
                                    child: Text(unit.replaceAll('_', ' ')),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedUnit = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Price is Negotiable'),
                    value: _isNegotiable,
                    onChanged: (val) => setState(() => _isNegotiable = val),
                    activeColor: AppColors.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Location',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(labelText: 'Location'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: provider.isLoading ? null : _submitForm,
                      child: provider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              isEditMode ? 'Update Listing' : 'Submit Listing',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
