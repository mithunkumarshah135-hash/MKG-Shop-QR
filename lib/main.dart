

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  runApp(const MKGShopQR());
}

class MKGShopQR extends StatelessWidget {
  const MKGShopQR({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MKG Shop QR',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController controller =
      TextEditingController();

  String qrData = '';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MKG SHOP QR'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 25),
            const Icon(
              Icons.qr_code_2,
              size: 100,
              color: Colors.blue,
            ),
            const Text(
              'Welcome to MKG Shop QR',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Enter Shop Name or Link',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    qrData = controller.text.trim();
                  });
                }
              },
              child: const Text('Create QR Code'),
            ),
            const SizedBox(height: 25),
            if (qrData.isNotEmpty) ...[
              QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 220,
              ),
              const SizedBox(height: 15),
              const Text(
                'Your QR Code is Ready!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
