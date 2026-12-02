
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const adminPhone = '+918409524596';
const adminLoginEmail = 'mkg8409524596@mkgshopqr.app';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyDQn-y5mxf-vajXnQGxHLVc9PoripT5Hkk',
      appId: '1:294348914317:android:3fe5c281effe08140d2cc4',
      messagingSenderId: '294348914317',
      projectId: 'mkg-shop-qr-39f93',
      storageBucket: 'mkg-shop-qr-39f93.firebasestorage.app',
    ),
  );
  runApp(const MKGApp());
}

class MKGApp extends StatelessWidget {
  const MKGApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MKG Shop QR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data == null
              ? const LoginPage()
              : const MainPage();
        },
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController();
  final password = TextEditingController();
  String message = '';
  bool busy = false;
  bool isRegister = false;

  String get loginEmail => 'mkg${phone.text.trim()}@mkgshopqr.app';

  Future<void> submit() async {
    final number = phone.text.trim();
    final pass = password.text;
    if (!RegExp(r'^\d{10}$').hasMatch(number)) {
      setState(() => message = '10 अंकों का मोबाइल नंबर लिखें');
      return;
    }
    if (pass.length < 6) {
      setState(() => message = 'पासवर्ड कम से कम 6 अक्षर का रखें');
      return;
    }
    if (isRegister && '+91$number' == adminPhone) {
      setState(() => message = 'Admin अकाउंट केवल पहले से बनाए गए अकाउंट से लॉगिन कर सकता है');
      return;
    }

    setState(() {
      busy = true;
      message = '';
    });
    try {
      if (isRegister) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: loginEmail,
          password: pass,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: loginEmail,
          password: pass,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        switch (e.code) {
          case 'email-already-in-use':
            message = 'यह मोबाइल नंबर पहले से रजिस्टर है। लॉगिन करें।';
            break;
          case 'user-not-found':
          case 'wrong-password':
          case 'invalid-credential':
            message = 'मोबाइल नंबर या पासवर्ड गलत है';
            break;
          case 'weak-password':
            message = 'पासवर्ड मजबूत रखें (कम से कम 6 अक्षर)';
            break;
          case 'operation-not-allowed':
            message = 'Firebase में Email/Password लॉगिन चालू करना बाकी है';
            break;
          default:
            message = e.message ?? 'लॉगिन नहीं हुआ। दोबारा कोशिश करें।';
        }
      });
    } catch (_) {
      if (mounted) setState(() => message = 'समस्या आई। इंटरनेट जाँचकर फिर कोशिश करें।');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MKG Shop QR')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(Icons.storefront, size: 75, color: Colors.deepOrange),
          const Text(
            'दुकानदार लॉगिन / रजिस्ट्रेशन',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: phone,
            maxLength: 10,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'मोबाइल नंबर',
              prefixText: '+91 ',
              border: OutlineInputBorder(),
            ),
          ),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'पासवर्ड',
              helperText: 'कम से कम 6 अक्षर',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: Colors.red)),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(
              busy
                  ? 'प्रतीक्षा करें...'
                  : (isRegister ? 'नया अकाउंट बनाएँ' : 'लॉगिन करें'),
            ),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => setState(() {
                      isRegister = !isRegister;
                      message = '';
                    }),
            child: Text(
              isRegister
                  ? 'पहले से अकाउंट है? लॉगिन करें'
                  : 'नए दुकानदार हैं? रजिस्ट्रेशन करें',
            ),
          ),
          const Text(
            'अब SMS OTP की जरूरत नहीं है। मोबाइल नंबर और पासवर्ड से लॉगिन होगा।',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MKG Shop QR'),
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: user.email == adminLoginEmail
          ? const AdminPage()
          : ShopPage(uid: user.uid),
    );
  }
}

class ShopPage extends StatelessWidget {
  final String uid;
  const ShopPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('shops')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data();

        if (data == null) {
          return Center(
            child: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShopEditor(uid: uid),
                ),
              ),
              child: const Text('अपनी दुकान रजिस्टर करें'),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              data['approved'] == true
                  ? 'आपकी दुकान LIVE है'
                  : 'Admin की मंजूरी बाकी है',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            ShopInfo(data: data),
            if (data['approved'] == true)
              Center(
                child: QrImageView(
                  data: jsonEncode({
                    'shopId': uid,
                    'shopName': data['shopName'],
                    'mobile': data['mobile'],
                    'whatsapp': data['whatsapp'],
                    'facebook': data['facebook'],
                    'location': data['location'],
                    'website': data['website'],
                    'shopType': data['shopType'],
                    'description': data['description'],
                    'media': data['media'] ?? [],
                  }),
                  size: 220,
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShopEditor(
                    uid: uid,
                    initial: data,
                  ),
                ),
              ),
              child: const Text('दुकान एडिट करें'),
            ),
          ],
        );
      },
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('shops').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data();

            return ListTile(
              title: Text(data['shopName'] ?? 'नई दुकान'),
              subtitle: Text(
                data['approved'] == true ? 'LIVE' : 'मंजूरी बाकी',
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'approve') {
                    await doc.reference.update({'approved': true});
                  }
                  if (value == 'hide') {
                    await doc.reference.update({'approved': false});
                  }
                  if (value == 'edit' && context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShopEditor(
                          uid: doc.id,
                          initial: data,
                          isAdmin: true,
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'approve',
                    child: Text('मंजूर करके LIVE करें'),
                  ),
                  PopupMenuItem(
                    value: 'hide',
                    child: Text('LIVE बंद करें'),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('दुकान एडिट करें'),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class ShopEditor extends StatefulWidget {
  final String uid;
  final Map<String, dynamic>? initial;
  final bool isAdmin;

  const ShopEditor({
    super.key,
    required this.uid,
    this.initial,
    this.isAdmin = false,
  });

  @override
  State<ShopEditor> createState() => _ShopEditorState();
}

class _ShopEditorState extends State<ShopEditor> {
  final keys = [
    'shopName',
    'ownerName',
    'mobile',
    'whatsapp',
    'facebook',
    'location',
    'website',
    'shopType',
    'description',
  ];

  final labels = [
    'दुकान का नाम',
    'मालिक का नाम',
    'मोबाइल नंबर',
    'WhatsApp नंबर',
    'Facebook लिंक',
    'Google Maps लोकेशन लिंक',
    'वेबसाइट लिंक',
    'दुकान का प्रकार',
    'दुकान का विवरण',
  ];

  late final fields = List.generate(
    keys.length,
    (i) => TextEditingController(
      text: widget.initial?[keys[i]]?.toString() ?? '',
    ),
  );

  List<String> media = [];
  bool busy = false;

  @override
  void initState() {
    super.initState();
    media = List<String>.from(widget.initial?['media'] ?? []);
  }

  Future<void> upload(XFile file) async {
    final name =
        '${DateTime.now().microsecondsSinceEpoch}_${file.name}';

    final ref = FirebaseStorage.instance
        .ref('shops/${widget.uid}/$name');

    final task = await ref.putData(await file.readAsBytes());
    media.add(await task.ref.getDownloadURL());

    if (mounted) setState(() {});
  }

  Future<void> addPhotos() async {
    final files = await ImagePicker().pickMultiImage();
    for (final file in files) {
      await upload(file);
    }
  }

  Future<void> addVideo() async {
    final file = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
    );
    if (file != null) await upload(file);
  }

  Future<void> save() async {
    if (fields[0].text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('दुकान का नाम लिखें')),
      );
      return;
    }

    setState(() => busy = true);

    final data = <String, dynamic>{};

    for (var i = 0; i < keys.length; i++) {
      data[keys[i]] = fields[i].text.trim();
    }

    data['media'] = media;
    data['ownerUid'] = widget.initial?['ownerUid'] ?? widget.uid;
    data['approved'] = widget.initial?['approved'] ?? false;
    data['updatedAt'] = FieldValue.serverTimestamp();

    await FirebaseFirestore.instance
        .collection('shops')
        .doc(widget.uid)
        .set(data, SetOptions(merge: true));

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isAdmin ? 'Admin दुकान एडिट' : 'दुकान की जानकारी',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < keys.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: TextField(
                controller: fields[i],
                maxLines: i == 8 ? 3 : 1,
                decoration: InputDecoration(
                  labelText: labels[i],
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: addPhotos,
                icon: const Icon(Icons.photo),
                label: const Text('फोटो जोड़ें'),
              ),
              OutlinedButton.icon(
                onPressed: addVideo,
                icon: const Icon(Icons.video_library),
                label: const Text('वीडियो जोड़ें'),
              ),
            ],
          ),
          Text('मीडिया फाइलें: ${media.length}'),
          for (final url in media)
            ListTile(
              title: Text(
                url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => setState(() => media.remove(url)),
              ),
            ),
          FilledButton(
            onPressed: busy ? null : save,
            child: Text(
              busy ? 'सेव हो रहा है...' : 'जानकारी सेव करें',
            ),
          ),
        ],
      ),
    );
  }
}

class ShopInfo extends StatelessWidget {
  final Map<String, dynamic> data;

  const ShopInfo({super.key, required this.data});

  Future<void> openLink(String value) async {
    if (value.isEmpty) return;

    final link = value.startsWith('http') ? value : 'https://$value';
    final uri = Uri.tryParse(link);

    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data['shopName'] ?? '',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        for (final key in [
          'ownerName',
          'mobile',
          'shopType',
          'description',
        ])
          if ((data[key] ?? '').toString().isNotEmpty)
            Text('$key: ${data[key]}'),
        for (final key in [
          'whatsapp',
          'facebook',
          'location',
          'website',
        ])
          if ((data[key] ?? '').toString().isNotEmpty)
            TextButton(
              onPressed: () => openLink(
                key == 'whatsapp'
                    ? 'https://wa.me/${data[key]}'
                    : data[key].toString(),
              ),
              child: Text('खोलें: $key'),
            ),
      ],
    );
  }
}
).hasMatch(number)) {
      setState(() => message = '10 अंकों का मोबाइल नंबर लिखें');
      return;
    }
    if (pass.length < 6) {
      setState(() => message = 'पासवर्ड कम से कम 6 अक्षर का रखें');
      return;
    }
    if (isRegister && '+91$number' == adminPhone) {
      setState(() => message = 'Admin अकाउंट केवल पहले से बनाए गए अकाउंट से लॉगिन कर सकता है');
      return;
    }

    setState(() {
      busy = true;
      message = '';
    });
    try {
      if (isRegister) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: loginEmail,
          password: pass,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: loginEmail,
          password: pass,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        switch (e.code) {
          case 'email-already-in-use':
            message = 'यह मोबाइल नंबर पहले से रजिस्टर है। लॉगिन करें।';
            break;
          case 'user-not-found':
          case 'wrong-password':
          case 'invalid-credential':
            message = 'मोबाइल नंबर या पासवर्ड गलत है';
            break;
          case 'weak-password':
            message = 'पासवर्ड मजबूत रखें (कम से कम 6 अक्षर)';
            break;
          case 'operation-not-allowed':
            message = 'Firebase में Email/Password लॉगिन चालू करना बाकी है';
            break;
          default:
            message = e.message ?? 'लॉगिन नहीं हुआ। दोबारा कोशिश करें।';
        }
      });
    } catch (_) {
      if (mounted) setState(() => message = 'समस्या आई। इंटरनेट जाँचकर फिर कोशिश करें।');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MKG Shop QR')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(Icons.storefront, size: 75, color: Colors.deepOrange),
          const Text(
            'दुकानदार लॉगिन / रजिस्ट्रेशन',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: phone,
            maxLength: 10,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'मोबाइल नंबर',
              prefixText: '+91 ',
              border: OutlineInputBorder(),
            ),
          ),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'पासवर्ड',
              helperText: 'कम से कम 6 अक्षर',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: Colors.red)),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(
              busy
                  ? 'प्रतीक्षा करें...'
                  : (isRegister ? 'नया अकाउंट बनाएँ' : 'लॉगिन करें'),
            ),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => setState(() {
                      isRegister = !isRegister;
                      message = '';
                    }),
            child: Text(
              isRegister
                  ? 'पहले से अकाउंट है? लॉगिन करें'
                  : 'नए दुकानदार हैं? रजिस्ट्रेशन करें',
            ),
          ),
          const Text(
            'अब SMS OTP की जरूरत नहीं है। मोबाइल नंबर और पासवर्ड से लॉगिन होगा।',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MKG Shop QR'),
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: user.phoneNumber == adminPhone
          ? const AdminPage()
          : ShopPage(uid: user.uid),
    );
  }
}

class ShopPage extends StatelessWidget {
  final String uid;
  const ShopPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('shops')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data();

        if (data == null) {
          return Center(
            child: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShopEditor(uid: uid),
                ),
              ),
              child: const Text('अपनी दुकान रजिस्टर करें'),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              data['approved'] == true
                  ? 'आपकी दुकान LIVE है'
                  : 'Admin की मंजूरी बाकी है',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            ShopInfo(data: data),
            if (data['approved'] == true)
              Center(
                child: QrImageView(
                  data: jsonEncode({
                    'shopId': uid,
                    'shopName': data['shopName'],
                    'mobile': data['mobile'],
                    'whatsapp': data['whatsapp'],
                    'facebook': data['facebook'],
                    'location': data['location'],
                    'website': data['website'],
                    'shopType': data['shopType'],
                    'description': data['description'],
                    'media': data['media'] ?? [],
                  }),
                  size: 220,
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShopEditor(
                    uid: uid,
                    initial: data,
                  ),
                ),
              ),
              child: const Text('दुकान एडिट करें'),
            ),
          ],
        );
      },
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('shops').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data();

            return ListTile(
              title: Text(data['shopName'] ?? 'नई दुकान'),
              subtitle: Text(
                data['approved'] == true ? 'LIVE' : 'मंजूरी बाकी',
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'approve') {
                    await doc.reference.update({'approved': true});
                  }
                  if (value == 'hide') {
                    await doc.reference.update({'approved': false});
                  }
                  if (value == 'edit' && context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShopEditor(
                          uid: doc.id,
                          initial: data,
                          isAdmin: true,
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'approve',
                    child: Text('मंजूर करके LIVE करें'),
                  ),
                  PopupMenuItem(
                    value: 'hide',
                    child: Text('LIVE बंद करें'),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('दुकान एडिट करें'),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class ShopEditor extends StatefulWidget {
  final String uid;
  final Map<String, dynamic>? initial;
  final bool isAdmin;

  const ShopEditor({
    super.key,
    required this.uid,
    this.initial,
    this.isAdmin = false,
  });

  @override
  State<ShopEditor> createState() => _ShopEditorState();
}

class _ShopEditorState extends State<ShopEditor> {
  final keys = [
    'shopName',
    'ownerName',
    'mobile',
    'whatsapp',
    'facebook',
    'location',
    'website',
    'shopType',
    'description',
  ];

  final labels = [
    'दुकान का नाम',
    'मालिक का नाम',
    'मोबाइल नंबर',
    'WhatsApp नंबर',
    'Facebook लिंक',
    'Google Maps लोकेशन लिंक',
    'वेबसाइट लिंक',
    'दुकान का प्रकार',
    'दुकान का विवरण',
  ];

  late final fields = List.generate(
    keys.length,
    (i) => TextEditingController(
      text: widget.initial?[keys[i]]?.toString() ?? '',
    ),
  );

  List<String> media = [];
  bool busy = false;

  @override
  void initState() {
    super.initState();
    media = List<String>.from(widget.initial?['media'] ?? []);
  }

  Future<void> upload(XFile file) async {
    final name =
        '${DateTime.now().microsecondsSinceEpoch}_${file.name}';

    final ref = FirebaseStorage.instance
        .ref('shops/${widget.uid}/$name');

    final task = await ref.putData(await file.readAsBytes());
    media.add(await task.ref.getDownloadURL());

    if (mounted) setState(() {});
  }

  Future<void> addPhotos() async {
    final files = await ImagePicker().pickMultiImage();
    for (final file in files) {
      await upload(file);
    }
  }

  Future<void> addVideo() async {
    final file = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
    );
    if (file != null) await upload(file);
  }

  Future<void> save() async {
    if (fields[0].text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('दुकान का नाम लिखें')),
      );
      return;
    }

    setState(() => busy = true);

    final data = <String, dynamic>{};

    for (var i = 0; i < keys.length; i++) {
      data[keys[i]] = fields[i].text.trim();
    }

    data['media'] = media;
    data['ownerUid'] = widget.initial?['ownerUid'] ?? widget.uid;
    data['approved'] = widget.initial?['approved'] ?? false;
    data['updatedAt'] = FieldValue.serverTimestamp();

    await FirebaseFirestore.instance
        .collection('shops')
        .doc(widget.uid)
        .set(data, SetOptions(merge: true));

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isAdmin ? 'Admin दुकान एडिट' : 'दुकान की जानकारी',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < keys.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: TextField(
                controller: fields[i],
                maxLines: i == 8 ? 3 : 1,
                decoration: InputDecoration(
                  labelText: labels[i],
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: addPhotos,
                icon: const Icon(Icons.photo),
                label: const Text('फोटो जोड़ें'),
              ),
              OutlinedButton.icon(
                onPressed: addVideo,
                icon: const Icon(Icons.video_library),
                label: const Text('वीडियो जोड़ें'),
              ),
            ],
          ),
          Text('मीडिया फाइलें: ${media.length}'),
          for (final url in media)
            ListTile(
              title: Text(
                url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => setState(() => media.remove(url)),
              ),
            ),
          FilledButton(
            onPressed: busy ? null : save,
            child: Text(
              busy ? 'सेव हो रहा है...' : 'जानकारी सेव करें',
            ),
          ),
        ],
      ),
    );
  }
}

class ShopInfo extends StatelessWidget {
  final Map<String, dynamic> data;

  const ShopInfo({super.key, required this.data});

  Future<void> openLink(String value) async {
    if (value.isEmpty) return;

    final link = value.startsWith('http') ? value : 'https://$value';
    final uri = Uri.tryParse(link);

    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data['shopName'] ?? '',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        for (final key in [
          'ownerName',
          'mobile',
          'shopType',
          'description',
        ])
          if ((data[key] ?? '').toString().isNotEmpty)
            Text('$key: ${data[key]}'),
        for (final key in [
          'whatsapp',
          'facebook',
          'location',
          'website',
        ])
          if ((data[key] ?? '').toString().isNotEmpty)
            TextButton(
              onPressed: () => openLink(
                key == 'whatsapp'
                    ? 'https://wa.me/${data[key]}'
                    : data[key].toString(),
              ),
              child: Text('खोलें: $key'),
            ),
      ],
    );
  }
}
