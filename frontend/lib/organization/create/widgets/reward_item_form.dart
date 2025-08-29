import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class RewardItemData {
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController pointsController;
  String rewardType;
  XFile? coverImage;

  RewardItemData({
    required this.nameController,
    required this.descriptionController,
    required this.pointsController,
    this.rewardType = 'Voucher',
    this.coverImage,
  });
}

class RewardItemForm extends StatefulWidget {
  final RewardItemData data;
  final VoidCallback onRemove;
  final bool canRemove;
  final List<String> rewardTypes;

  const RewardItemForm({
    super.key,
    required this.data,
    required this.onRemove,
    required this.canRemove,
    required this.rewardTypes,
  });

  @override
  State<RewardItemForm> createState() => _RewardItemFormState();
}

class _RewardItemFormState extends State<RewardItemForm> {
  final _picker = ImagePicker();

  Future<void> _pickCoverImage() async {
    final img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (img != null) {
      setState(() {
        widget.data.coverImage = img;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return Material(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: data.rewardType,
                    decoration: const InputDecoration(
                      labelText: 'Reward Type',
                      border: OutlineInputBorder(),
                    ),
                    items: widget.rewardTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        data.rewardType = val ?? data.rewardType;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                if (widget.canRemove)
                  IconButton(
                    onPressed: widget.onRemove,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Remove reward',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: data.nameController,
              decoration: const InputDecoration(
                labelText: 'Reward Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.card_giftcard),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter reward name';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: data.descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter description';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: data.pointsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Points',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.star),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter points';
                if (int.tryParse(v) == null) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickCoverImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Cover Image'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                if (data.coverImage != null)
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 80,
                        child: Image.file(
                          File(data.coverImage!.path),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
