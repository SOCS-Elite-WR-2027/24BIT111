import 'package:flutter/material.dart';
import '../models/workshop.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final WorkshopStatus status;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(status.name));
  }
}
