import 'package:flutter/material.dart';

import '../../models/vehicle.dart';
import '../../repository/vehicle_repository.dart';
import '../../repository/currency_repository.dart';
import '../../repository/exchange_rate_repository.dart';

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
  late final TextEditingController marketValueController;

  late final String editCurrency;
  late final double editRate;
  late final String initialMarketValue;
  late double originality;
  late bool favourite;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final v = widget.vehicle;
    final selected = CurrencyRepository.currentCurrency;
    editCurrency = ExchangeRateRepository.getRate(selected) != null
        ? selected
        : "EUR";
    editRate = ExchangeRateRepository.getRate(editCurrency)!;
    initialMarketValue = (v.marketValue * editRate).toStringAsFixed(2);

    brandController = TextEditingController(text: v.brand);
    modelController = TextEditingController(text: v.model);
    yearController = TextEditingController(text: v.year.toString());
    engineController = TextEditingController(text: v.engine);
    horsepowerController = TextEditingController(text: v.horsepower.toString());
    colourController = TextEditingController(text: v.colour);
    plateController = TextEditingController(text: v.plate);
    vinController = TextEditingController(text: v.vin);
    mileageController = TextEditingController(text: v.mileage.toString());
    marketValueController = TextEditingController(text: initialMarketValue);

    originality = v.originality.toDouble().clamp(0.0, 100.0);
    favourite = v.favourite;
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
    marketValueController.dispose();

    super.dispose();
  }

  Future<void> saveChanges() async {
    if (_isSaving) return;

    final year = int.tryParse(yearController.text.trim());
    final horsepower = int.tryParse(horsepowerController.text.trim());
    final mileage = int.tryParse(mileageController.text.trim());
    final marketValue = double.tryParse(
      marketValueController.text.trim().replaceAll(',', '.'),
    );

    if (brandController.text.trim().isEmpty ||
        modelController.text.trim().isEmpty ||
        year == null ||
        year < 1886 ||
        year > DateTime.now().year + 1 ||
        horsepower == null ||
        horsepower < 0 ||
        mileage == null ||
        mileage < 0 ||
        marketValue == null ||
        !marketValue.isFinite ||
        marketValue < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please check the vehicle details')),
      );
      return;
    }

    final currentVehicle = VehicleRepository.getVehicleById(widget.vehicle.id);

    if (currentVehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle no longer available')),
      );
      return;
    }

    final updatedVehicle = currentVehicle.copyWith(
      brand: brandController.text.trim(),
      model: modelController.text.trim(),
      year: year,
      engine: engineController.text.trim(),
      horsepower: horsepower,
      colour: colourController.text.trim(),
      plate: plateController.text.trim(),
      vin: vinController.text.trim(),
      mileage: mileage,
      marketValue: marketValueController.text.trim() == initialMarketValue
          ? currentVehicle.marketValue
          : marketValue / editRate,
      originality: originality.round(),
      favourite: favourite,
    );

    setState(() => _isSaving = true);

    try {
      await VehicleRepository.updateVehicle(updatedVehicle);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving changes: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    bool numeric = false,
    bool decimal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        enabled: !_isSaving,
        keyboardType: numeric
            ? TextInputType.numberWithOptions(decimal: decimal)
            : TextInputType.text,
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
        title: const Text('Edit Vehicle'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          buildField('Brand', brandController),
          buildField('Model', modelController),
          buildField('Year', yearController, numeric: true),
          buildField('Engine', engineController),
          buildField('Horsepower', horsepowerController, numeric: true),
          buildField('Colour', colourController),
          buildField('Plate', plateController),
          buildField('VIN', vinController),
          buildField('Mileage', mileageController, numeric: true),
          buildField(
            'Market Value ($editCurrency)',
            marketValueController,
            numeric: true,
            decimal: true,
          ),

          const SizedBox(height: 12),

          Text(
            'Originality: ${originality.round()}%',
            style: const TextStyle(
              color: Colors.amber,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          Slider(
            value: originality,
            min: 0,
            max: 100,
            divisions: 100,
            activeColor: Colors.amber,
            label: '${originality.round()}%',
            onChanged: _isSaving
                ? null
                : (value) {
                    setState(() => originality = value);
                  },
          ),

          SwitchListTile(
            title: const Text('Favourite Vehicle'),
            secondary: Icon(
              favourite ? Icons.star : Icons.star_border,
              color: Colors.amber,
            ),
            value: favourite,
            onChanged: _isSaving
                ? null
                : (value) {
                    setState(() => favourite = value);
                  },
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : saveChanges,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
