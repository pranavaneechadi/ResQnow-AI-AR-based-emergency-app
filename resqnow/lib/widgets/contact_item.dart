import 'package:flutter/material.dart';

class ContactItem extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onRemove;
  final String? hintText;
  final int? index;

  const ContactItem({
    super.key,
    required this.controller,
    required this.onRemove,
    this.hintText,
    this.index,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveHintText = hintText ?? 
        (index != null ? 'Contact ${index! + 1}' : 'Contact name or phone');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
        ),
      ),
      child: Row(
        children: [
          // Contact icon
          Icon(
            Icons.contact_phone_outlined,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          
          // Text field
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: effectiveHintText,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
                hintStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                ),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Remove button
          IconButton(
            onPressed: onRemove,
            icon: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
              size: 20,
            ),
            tooltip: 'Remove contact',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
          ),
        ],
      ),
    );
  }
}