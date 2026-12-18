import 'package:flutter/material.dart';

import '../../models/vehicle.dart';
import '../../models/service_record.dart';
import '../../repository/service_repository.dart';
import '../../repository/currency_repository.dart';
import '../../repository/exchange_rate_repository.dart';

class AddServiceScreen extends StatefulWidget {
  final Vehicle vehicle;

  const AddServiceScreen({super.key, required this.vehicle});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final titleController = TextEditingController();
  final workshopController = TextEditingController();
  final costController = TextEditingController();
  final notesController = TextEditingController();

  late final TextEditingController mileageController;
  late String currency;

  DateTime serviceDate = DateTime.now();
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    mileageController = TextEditingController(
      text: widget.vehicle.mileage.toString(),
    );

    currency = CurrencyRepository.currentCurrency;
  }

  @override
  void dispose() {
    titleController.dispose();
    workshopController.dispose();
    costController.dispose();
    notesController.dispose();
    mileageController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: serviceDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (selected != null && mounted) {
      setState(() => serviceDate = selected);
    }
  }

  Future<void> saveService() async {
    if (isSaving) return;

    final mileage = int.tryParse(mileageController.text.trim());

    final originalCost = double.tryParse(
      costController.text.trim().replaceAll(',', '.'),
    );

    if (titleController.text.trim().isEmpty ||
        mileage == null ||
        mileage < 0 ||
        originalCost == null ||
        !originalCost.isFinite ||
        originalCost < 0) {
      showMessage('Please check the service details');
      return;
    }

    final rate = ExchangeRateRepository.getRate(currency);

    if (rate == null || !rate.isFinite || rate <= 0) {
      showMessage('Exchange rate unavailable. Try again or select EUR.');
      return;
    }

    final costInEuro = originalCost / rate;

    if (!costInEuro.isFinite) {
      showMessage('Invalid service cost');
      return;
    }

    final record = ServiceRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      date: serviceDate,
      mileage: mileage,
      cost: costInEuro,
      workshop: workshopController.text.trim(),
      notes: notesController.text.trim(),
      currency: currency,
      originalCost: originalCost,
      exchangeRate: rate,
    );

    setState(() => isSaving = true);

    try {
      await ServiceRepository.addService(widget.vehicle.id, record);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMessage('Error saving service: $e');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    bool numeric = false,
    bool decimal = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        enabled: !isSaving,
        maxLines: maxLines,
        keyboardType: numeric
            ? TextInputType.numberWithOptions(decimal: decimal)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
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
      appBar: AppBar(title: const Text('Add Service Record')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.build_circle, size: 64, color: Colors.amber),

          const SizedBox(height: 16),

          Text(
            widget.vehicle.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 30),

          buildField('Service Title', titleController),

          buildField('Workshop', workshopController),

          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month, color: Colors.amber),
              title: const Text('Service Date'),
              subtitle: Text(
                '${serviceDate.day}/${serviceDate.month}/${serviceDate.year}',
              ),
              trailing: const Icon(Icons.edit_calendar),
              onTap: isSaving ? null : selectDate,
            ),
          ),

          const SizedBox(height: 16),

          buildField('Mileage (km)', mileageController, numeric: true),

          DropdownButtonFormField<String>(
            initialValue: currency,
            decoration: InputDecoration(
              labelText: 'Payment Currency',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'EUR', child: Text('EUR - Euro')),
              DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar')),
              DropdownMenuItem(
                value: 'GBP',
                child: Text('GBP - British Pound'),
              ),
            ],
            onChanged: isSaving
                ? null
                : (value) {
                    if (value != null) {
                      setState(() => currency = value);
                    }
                  },
          ),

          const SizedBox(height: 16),

          buildField(
            'Service Cost ($currency)',
            costController,
            numeric: true,
            decimal: true,
          ),

          buildField('Notes / Work Performed', notesController, maxLines: 5),

          const SizedBox(height: 20),

          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : saveService,
              icon: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isSaving ? 'Saving...' : 'Save Service Record'),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
