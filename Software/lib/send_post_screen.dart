import 'dart:developer';
import 'package:material_ui/material_ui.dart';

class SendPostScreen extends StatelessWidget {
  final String selectedFood;
  final String username;

  const SendPostScreen({
    super.key,
    required this.selectedFood,
    required this.username
  });


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Screen')),
      body: Center(
        child: Text('Hrana: $selectedFood | User: $username'),
      ),
    );
  }
}