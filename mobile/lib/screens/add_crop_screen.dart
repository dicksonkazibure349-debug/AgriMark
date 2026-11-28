import 'package:material_ui/material_ui.dart';
import '../services/crop_service.dart';

const green = Color(0xFF176B3A);
const background = Color(0xFFF7F9F6);

class AddCropScreen extends StatefulWidget {
  const AddCropScreen({super.key});

  @override
  State<AddCropScreen> createState() => _AddCropScreenState();
}

class _AddCropScreenState extends State<AddCropScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedUnit = 'Kg';
  bool isSubmitting = false;

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Tangaza Zao',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weka zao lako sokoni',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Jaza taarifa za mazao unayotaka kuuza.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 25),

              _field(
                controller: nameController,
                label: 'Jina la zao',
                hint: 'Mfano: Mahindi',
                icon: Icons.grass,
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _field(
                      controller: quantityController,
                      label: 'Kiasi',
                      hint: 'Mfano: 500',
                      icon: Icons.scale_outlined,
                      numeric: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedUnit,
                      decoration: const InputDecoration(
                        labelText: 'Kipimo',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Kg', 'Gunia', 'Tani']
                          .map(
                            (unit) => DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedUnit = value);
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _field(
                controller: priceController,
                label: 'Bei kwa kipimo (TSh)',
                hint: 'Mfano: 900',
                icon: Icons.payments_outlined,
                numeric: true,
              ),

              const SizedBox(height: 16),

              _field(
                controller: locationController,
                label: 'Eneo la zao',
                hint: 'Mfano: Morogoro',
                icon: Icons.location_on_outlined,
              ),

              const SizedBox(height: 16),

              _field(
                controller: descriptionController,
                label: 'Maelezo ya ziada',
                hint: 'Eleza ubora au hali ya zao...',
                icon: Icons.description_outlined,
                maxLines: 4,
                required: false,
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSubmitting ? null : () async {
                    if (!formKey.currentState!.validate()) return;

                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);

                    setState(() => isSubmitting = true);

                    try {
                      await CropService.addCrop(
                        name: nameController.text.trim(),
                        quantity: quantityController.text.trim(),
                        unit: selectedUnit,
                        price: priceController.text.trim(),
                        location: locationController.text.trim(),
                        description: descriptionController.text.trim(),
                        farmerName: 'Mkulima mpya',
                      );

                      if (!mounted) return;

                      navigator.pop({
                        'name': nameController.text.trim(),
                        'quantity': quantityController.text.trim(),
                        'unit': selectedUnit,
                        'price': priceController.text.trim(),
                        'location': locationController.text.trim(),
                        'description': descriptionController.text.trim(),
                      });
                    } catch (e) {
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Imeshindwa kutangaza zao: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() => isSubmitting = false);
                      }
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    isSubmitting ? 'Inahifadhi...' : 'Endelea Kutangaza',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool numeric = false,
    bool required = true,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType:
          numeric ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: green),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return 'Tafadhali jaza sehemu hii';
        }

        if (numeric && value != null && value.isNotEmpty) {
          final number = double.tryParse(value);
          if (number == null || number <= 0) {
            return 'Weka namba sahihi';
          }
        }

        return null;
      },
    );
  }
}