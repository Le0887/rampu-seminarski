import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';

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
      appBar: AppBar(title: const Text('Send POST')),
      body: Center(
        child: Column(
          spacing: 50,
          children: [
            Text('Hrana: $selectedFood | User: $username'),
            ElevatedButton(
              onPressed: () async {
                try {
                  final response = await Dio().post(
                    'https://ext-shorter-assumptions-decrease.trycloudflare.com/feed',
                    data: {
                      'food': selectedFood,
                      'username': username,
                    },
                  );
                  log('Response: ${response.data}');
                } catch (e) {
                  log('Error: $e');
                }
              },
              child: const Text('Feed Cat'),
            ),
          ],
        )
      ),
    );
  }
}