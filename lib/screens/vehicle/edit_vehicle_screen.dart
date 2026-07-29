import 'package:flutter/material.dart';

import '../../models/vehicle.dart';

class EditVehicleScreen extends StatefulWidget {
  final Vehicle vehicle;

  const EditVehicleScreen({super.key, required this.vehicle});

  @override
  State<EditVehicleScreen> createState() => _EditVehicleScreenState();
}

class _EditVehicleScreenState extends State<EditVehicleScreen> {
  late final TextEditingController brandController;
  late final TextEditingController modelController;
  late final TextEditingController yearController;
  late final TextEditingController engineController;
  late final TextEditingController horsepowerController;
  late final TextEditingController colourController;
  late final TextEditingController plateController;
  late final TextEditingController vinController;
  late final TextEditingController mileageController;

  @override
  void initState() {
    super.initState();

    brandController = TextEditingController(text: widget.vehicle.brand);
    modelController = TextEditingController(text: widget.vehicle.model);
    yearController = TextEditingController(
      text: widget.vehicle.year.toString(),
    );
    engineController = TextEditingController(text: widget.vehicle.engine);
    horsepowerController = TextEditingController(
      text: widget.vehicle.horsepower.toString(),
    );
    colourController = TextEditingController(text: widget.vehicle.colour);
    plateController = TextEditingController(text: widget.vehicle.plate);
    vinController = TextEditingController(text: widget.vehicle.vin);
    mileageController = TextEditingController(
      text: widget.vehicle.mileage.toString(),
    );
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Edit Vehicle"),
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
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.save),
              label: const Text("Save Changes"),
            ),
          ),
        ],
      ),
    );
  }
}
