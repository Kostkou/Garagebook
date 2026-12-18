import 'package:flutter/material.dart';

import '../../../models/vehicle.dart';
import '../../../repository/vehicle_repository.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final brandController = TextEditingController();
  final modelController = TextEditingController();
  final yearController = TextEditingController();
  final engineController = TextEditingController();
  final horsepowerController = TextEditingController();
  final colourController = TextEditingController();
  final plateController = TextEditingController();
  final vinController = TextEditingController();
  final mileageController = TextEditingController();

  @override
  void dispose() {
    brandController.dispose();
    modelController.dispose();
    yearController.dispose();
    engineController.dispose();
    horsepowerController.dispose();
    colourController.dispose();
    plateController.dispose();
    vinController.dispose();
    mileageController.dispose();
    super.dispose();
  }

  Widget buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFF1C1C1C),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  bool _isSaving = false;

Future<void> saveVehicle() async {
  if (_isSaving) return;
    final vehicle = Vehicle(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      brand: brandController.text,
      model: modelController.text,
      year: int.tryParse(yearController.text) ?? 0,
      engine: engineController.text,
      horsepower: int.tryParse(horsepowerController.text) ?? 0,
      colour: colourController.text,
      plate: plateController.text,
      vin: vinController.text,
      mileage: int.tryParse(mileageController.text) ?? 0,
      imagePath: '',
      marketValue: 0,
      originality: 100,
      favourite: false,
    );

        setState(() => _isSaving = true);

    try {
      await VehicleRepository.addVehicle(vehicle);

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving vehicle: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Add Vehicle'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          buildField("Brand", brandController),
          buildField("Model", modelController),
          buildField("Year", yearController),
          buildField("Engine", engineController),
          buildField("Horsepower", horsepowerController),
          buildField("Colour", colourController),
          buildField("Plate", plateController),
          buildField("VIN", vinController),
          buildField("Mileage", mileageController),

          const SizedBox(height: 20),

          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
             onPressed: _isSaving ? null : saveVehicle, 
              icon: const Icon(Icons.save),
              label: const Text("Save Vehicle"),
            ),
          ),
        ],
      ),
    );
  }
}
