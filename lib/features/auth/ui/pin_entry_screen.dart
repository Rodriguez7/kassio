import 'package:flutter/material.dart';
class PinEntryScreen extends StatelessWidget {
  final String userId;
  const PinEntryScreen({super.key, required this.userId});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('PIN Entry')));
}
