import 'package:flutter/material.dart';

class VehicleActions extends StatelessWidget {
  const VehicleActions({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 2.4,
      children: [
        _action(Icons.build, "Service"),
        _action(Icons.photo_library, "Gallery"),
        _action(Icons.description, "Documents"),
        _action(Icons.inventory_2, "Parts"),
      ],
    );
  }

  Widget _action(IconData icon, String title) {
    return FilledButton.icon(
      onPressed: () {},
      icon: Icon(icon),
      label: Text(title),
    );
  }
}
