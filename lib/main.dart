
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
      home: const ShopRegisterPage(),
    );
  }
}

class ShopRegisterPage extends StatefulWidget {
  const ShopRegisterPage({super.key});

  @override
  State<ShopRegisterPage> createState() =>
      _ShopRegisterPageState();
}

class _ShopRegisterPageState extends State<ShopRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final shop = TextEditingController();
  final owner = TextEditingController();
  final mobile = TextEditingController();
  final whatsapp = TextEditingController();
  final facebook = TextEditingController();
  final location = TextEditingController();
  final website = TextEditingController();
  final description = TextEditingController();

  String? qrData;

  Widget field(
    String label,
    TextEditingController controller, {
    bool required = false,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.store),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'यह जानकारी भरना जरूरी है';
          }
          return null;
        },
      ),
    );
  }

  void createQR() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      qrData = '''
MKG SHOP QR
Shop Name: ${shop.text}
Owner: ${owner.text}
Mobile: ${mobile.text}
WhatsApp: ${whatsapp.text}
Facebook: ${facebook.text}
Location: ${location.text}
Website: ${website.text}
Description: ${description.text}
''';
    });
  }

  @override
  void dispose() {
    shop.dispose();
    owner.dispose();
    mobile.dispose();
    whatsapp.dispose();
    facebook.dispose();
    location.dispose();
    website.dispose();
    description.dispose();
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
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(
                Icons.qr_code_2,
                size: 85,
                color: Colors.blue,
              ),
              const Text(
                'Register Your Shop',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 22),

              field('Shop Name', shop, required: true),
              field('Owner Name', owner, required: true),
              field(
                'Mobile Number',
                mobile,
                required: true,
                type: TextInputType.phone,
              ),
              field(
                'WhatsApp Number',
                whatsapp,
                type: TextInputType.phone,
              ),
              field('Facebook Link', facebook),
              field('Shop Location', location),
              field('Website', website),
              field('Shop Description', description),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: createQR,
                  icon: const Icon(Icons.qr_code),
                  label: const Text(
                    'REGISTER & CREATE QR',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),

              if (qrData != null) ...[
                const SizedBox(height: 25),
                const Text(
                  'Your Shop QR Code',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                QrImageView(
                  data: qrData!,
                  version: QrVersions.auto,
                  size: 240,
                ),
                const Text(
                  'MKG Shop QR Ready!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
