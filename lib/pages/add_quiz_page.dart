import 'package:flutter/material.dart';

class AddQuizPage extends StatelessWidget {
  const AddQuizPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Quiz')),
      body: const Center(child: Text('Add Quiz Page')),
    );
  }
}