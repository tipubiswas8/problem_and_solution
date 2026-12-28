import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("My App")),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: Container(
                  width: constraints.maxWidth > 600 ? 400 : double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: const Text("Responsive App", textAlign: TextAlign.center),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
