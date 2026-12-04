import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/vehicle.dart';

class GalleryScreen extends StatefulWidget {
  final Vehicle vehicle;

  const GalleryScreen({super.key, required this.vehicle});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (image == null) return;

    setState(() {
      widget.vehicle.gallery.add(image.path);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${widget.vehicle.fullName} Gallery")),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.vehicle.gallery.length + 1,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          if (index == widget.vehicle.gallery.length) {
            return Card(
              child: InkWell(
                onTap: _pickImage,
                child: const Center(child: Icon(Icons.add_a_photo, size: 42)),
              ),
            );
          }

          return ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              File(widget.vehicle.gallery[index]),
              fit: BoxFit.cover,
            ),
          );
        },
      ),
    );
  }
}
