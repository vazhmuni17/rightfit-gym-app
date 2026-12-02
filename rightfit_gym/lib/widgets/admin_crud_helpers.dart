import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_colors.dart';

enum CrudFieldType { text, dropdown, image }

class CrudField {
  final String key;
  final String label;
  final String initial;
  final TextInputType keyboardType;
  final bool requiredField;
  final List<String>? options;
  final CrudFieldType type;

  const CrudField({
    required this.key,
    required this.label,
    this.initial = '',
    this.keyboardType = TextInputType.text,
    this.requiredField = true,
    this.options,
    this.type = CrudFieldType.text,
  });
}

int intValue(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

double doubleValue(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

Future<Map<String, dynamic>?> showCrudForm(
  BuildContext context, {
  required String title,
  required List<CrudField> fields,
  Map<String, dynamic>? extra,
}) async {
  final formKey = GlobalKey<FormState>();
  final data = <String, dynamic>{};

  // Initialize data with initial values
  for (final f in fields) {
    data[f.key] = f.initial;
  }

  return await showDialog<Map<String, dynamic>>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.card,
            title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: fields.map((f) {
                      if (f.type == CrudFieldType.image) {
                        final String currentPath = data[f.key] ?? '';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () async {
                                  final file = await ImagePicker().pickImage(source: ImageSource.gallery);
                                  if (file != null) {
                                    setDialogState(() => data[f.key] = file.path);
                                  }
                                },
                                child: Container(
                                  height: 100,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColors.bg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                    image: currentPath.isNotEmpty 
                                      ? (currentPath.startsWith('http') 
                                          ? DecorationImage(image: NetworkImage(currentPath), fit: BoxFit.cover)
                                          : DecorationImage(image: FileImage(File(currentPath)), fit: BoxFit.cover))
                                      : null,
                                  ),
                                  child: currentPath.isEmpty 
                                    ? const Icon(Icons.add_a_photo, color: AppColors.muted) 
                                    : null,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final bool isDropdown = f.type == CrudFieldType.dropdown || (f.options != null && f.options!.isNotEmpty);

                      if (isDropdown) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: DropdownButtonFormField<String>(
                            value: f.options!.contains(data[f.key])
                                ? data[f.key] 
                                : (f.options!.contains(f.initial) ? f.initial : f.options!.first),
                            dropdownColor: AppColors.card,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: f.label,
                              labelStyle: const TextStyle(color: AppColors.muted),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            items: f.options!.map((opt) => DropdownMenuItem(
                              value: opt,
                              child: Text(opt, style: const TextStyle(color: Colors.white)),
                            )).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() => data[f.key] = val);
                              }
                            },
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TextFormField(
                          initialValue: f.initial,
                          keyboardType: f.keyboardType,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: f.label,
                            labelStyle: const TextStyle(color: AppColors.muted),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          onChanged: (val) => data[f.key] = val.trim(),
                          validator: f.requiredField
                              ? (v) => (v == null || v.trim().isEmpty) ? '${f.label} is required' : null
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, null),
                child: const Text('Cancel', style: TextStyle(color: AppColors.muted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    if (extra != null) data.addAll(extra);
                    Navigator.pop(dialogContext, data);
                  }
                },
                child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<bool> confirmDelete(BuildContext context, String title) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.card,
            title: const Text('Delete Confirmation'),
            content: Text('Delete $title?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Delete'),
              ),
            ],
          );
        },
      ) ??
      false;
}

void showAppMessage(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.red : AppColors.green,
    ),
  );
}
