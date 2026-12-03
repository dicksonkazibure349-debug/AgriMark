
import 'package:material_ui/material_ui.dart';
import 'screens/add_crop_screen.dart';
import 'services/crop_service.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'services/profile_service.dart';

void main() => runApp(const AgriMarkApp());

const green = Color(0xFF176B3A);
const lightGreen = Color(0xFFEAF4EC);
const background = Color(0xFFF7F9F6);
const dark = Color(0xFF183326);

class AgriMarkApp extends StatelessWidget {
  const AgriMarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriMark',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}

class Crop {
  final String name;
  final String quantity;
  final String farmer;
  final String location;
  final String price;
  final String unit;
  final IconData icon;
  final Color color;

  const Crop({
    required this.name,
    required this.quantity,
    required this.farmer,
    required this.location,
    required this.price,
    required this.unit,
    required this.icon,
    required this.color,
  });
}

final List<Crop> initialCrops = [
  const Crop(
    name: 'Mahindi',
    quantity: '—',
    farmer: 'Juma Mussa',
    location: 'Morogoro',
    price: '900',
    unit: 'kg',
    icon: Icons.grass,
    color: Color(0xFFEAF2D5),
  ),
  const Crop(
    name: 'Nyanya',
    quantity: '—',
    farmer: 'Amina Salum',
    location: 'Iringa',
    price: '1,500',
    unit: 'kg',
    icon: Icons.local_florist,
    color: Color(0xFFFCE8E5),
  ),
  const Crop(
    name: 'Vitunguu',
    quantity: '—',
    farmer: 'Peter Mwakyusa',
    location: 'Mbeya',
    price: '2,200',
    unit: 'kg',
    icon: Icons.spa,
    color: Color(0xFFF1E8F8),
  ),
  const Crop(
    name: 'Ndizi',
    quantity: '—',
    farmer: 'Neema Joseph',
    location: 'Kagera',
    price: '12,000',
    unit: 'mkungu',
    icon: Icons.eco,
    color: Color(0xFFE5F2D9),
  ),
];


String cropCategory(String name) {
  final value = name.toLowerCase();

  if (['mahindi', 'mchele', 'mpunga', 'mtama', 'ulezi',
       'ngano', 'shayiri', 'maharage'].any(value.contains)) {
    return 'Nafaka';
  }

  if (['nyanya', 'vitunguu', 'karoti', 'spinachi', 'mchicha',
       'kabichi', 'bilinganya', 'pilipili', 'matango'].any(value.contains)) {
    return 'Mboga';
  }

  if (['ndizi', 'embe', 'chungwa', 'parachichi', 'tikiti',
       'nanasi', 'papai', 'zabibu'].any(value.contains)) {
    return 'Matunda';
  }

  if (['mihogo', 'miogo', 'viazi', 'kiazi', 'magimbi',
       'viazi vitamu'].any(value.contains)) {
    return 'Mizizi';
  }

  return '';
}

class MainShell extends StatefulWidget {
  final VoidCallback onLogout;

  const MainShell({super.key, required this.onLogout});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final List<Crop> _crops = List.of(initialCrops);

  @override
  void initState() {
    super.initState();
    _loadCrops();
  }

  Future<void> _loadCrops() async {
    try {
      final data = await CropService.getCrops();
      if (!mounted) return;

      final savedCrops = data.map((item) {
        return Crop(
          name: item['name']?.toString() ?? '',
          quantity: item['quantity']?.toString() ?? '0',
          farmer: item['farmerName']?.toString() ?? 'Mkulima',
          location: item['location']?.toString() ?? '',
          price: item['price']?.toString() ?? '0',
          unit: item['unit']?.toString() ?? 'Kg',
          icon: Icons.grass,
          color: const Color(0xFFEAF2D5),
        );
      }).toList();

      setState(() {
        for (final crop in savedCrops.reversed) {
          _crops.insert(0, crop);
        }
      });
    } catch (e) {
      debugPrint('Imeshindwa kupakua mazao: $e');
    }
  }

  Future<void> _openAddCropScreen() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddCropScreen(),
      ),
    );

    if (!mounted || result == null) return;

    final newCrop = Crop(
      name: result['name'] ?? '',
      quantity: result['quantity'] ?? '0',
      farmer: 'Mkulima mpya',
      location: result['location'] ?? '',
      price: result['price'] ?? '0',
      unit: result['unit'] ?? 'Kg',
      icon: Icons.grass,
      color: const Color(0xFFEAF2D5),
    );

    setState(() {
      _crops.insert(0, newCrop);
      index = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${newCrop.name} limeongezwa sokoni!'),
        backgroundColor: green,
      ),
    );
  }

  Widget _buildPage() {
    switch (index) {
      case 0:
        return HomePage(crops: _crops);
      case 1:
        return const PlaceholderPage(
          title: 'Oda Zangu',
          icon: Icons.receipt_long,
        );
      case 2:
        return const PlaceholderPage(
          title: 'Ujumbe',
          icon: Icons.chat_bubble_outline,
        );
      case 3:
        return ProfilePage(onLogout: widget.onLogout);
      default:
        return HomePage(crops: _crops);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _buildPage()),
      floatingActionButton: index == 0
          ? FloatingActionButton.extended(
              backgroundColor: green,
              foregroundColor: Colors.white,
              onPressed: _openAddCropScreen,
              icon: const Icon(Icons.add),
              label: const Text('Weka Zao'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          setState(() => index = value);
        },
        backgroundColor: Colors.white,
        indicatorColor: lightGreen,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: green),
            label: 'Soko',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Oda',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Ujumbe',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Wasifu',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final List<Crop> crops;

  const HomePage({super.key, required this.crops});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedCategory = 0;
  String search = '';

  final categories = ['Zote', 'Nafaka', 'Mboga', 'Matunda', 'Mizizi'];

  @override
  Widget build(BuildContext context) {
    final filtered = widget.crops.where((crop) {
      final query = search.toLowerCase();

      final matchesSearch =
          crop.name.toLowerCase().contains(query) ||
          crop.location.toLowerCase().contains(query) ||
          crop.farmer.toLowerCase().contains(query);

      final matchesCategory = selectedCategory == 0 ||
          cropCategory(crop.name) == categories[selectedCategory];

      return matchesSearch && matchesCategory;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.agriculture,
                color: Colors.white,
                size: 27,
              ),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AgriMark',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  Text(
                    'Soko la Mazao ya Kilimo',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_none_rounded,
                size: 28,
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'Karibu tena 👋',
          style: TextStyle(fontSize: 15, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tafuta mazao sokoni',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          onChanged: (value) => setState(() => search = value),
          decoration: InputDecoration(
            hintText: 'Tafuta zao, mkulima au mkoa...',
            prefixIcon: const Icon(Icons.search, color: green),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 17),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF145C32), Color(0xFF39965A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kilimo chako,\nSoko lako!',
                      style: TextStyle(
                        fontSize: 23,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 9),
                    Text(
                      'Unganisha mazao yako na wanunuzi kwa urahisi.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.agriculture,
                size: 75,
                color: Colors.white,
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Makundi ya Mazao',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 13),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (context, i) => const SizedBox(width: 9),
            itemBuilder: (context, i) {
              return ChoiceChip(
                label: Text(categories[i]),
                selected: selectedCategory == i,
                selectedColor: lightGreen,
                labelStyle: TextStyle(
                  color: selectedCategory == i ? green : Colors.grey[700],
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (selected) {
                  setState(() => selectedCategory = i);
                },
                side: BorderSide(
                  color: selectedCategory == i
                      ? green
                      : Colors.transparent,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 23),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Mazao yaliyopo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
            ),
            Text(
              '${filtered.length} mazao',
              style: const TextStyle(
                color: green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: Text('Hakuna zao lililopatikana.'),
            ),
          )
        else
          ...filtered.map((crop) => CropCard(crop: crop)),
      ],
    );
  }
}

class CropCard extends StatelessWidget {
  final Crop crop;

  const CropCard({super.key, required this.crop});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEFF1ED)),
      ),
      child: Row(
        children: [
          Container(
            height: 76,
            width: 76,
            decoration: BoxDecoration(
              color: crop.color,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(crop.icon, size: 39, color: green),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  crop.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  crop.farmer,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kiasi: ${crop.quantity} ${crop.unit}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: green,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        crop.location,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'TSh ${crop.price}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),
              Text(
                'kwa ${crop.unit}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 7),
              FilledButton.tonal(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Umechagua ${crop.name}.'),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  foregroundColor: green,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 31),
                ),
                child: const Text('Nunua'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class ProfilePage extends StatefulWidget {
  final VoidCallback onLogout;

  const ProfilePage({super.key, required this.onLogout});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? user;
  bool loading = true;
  bool saving = false;
  bool editing = false;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await AuthService().getUser();
    if (!mounted) return;

    setState(() {
      user = data;
      _nameController.text = data?['fullName'] ?? '';
      _phoneController.text = data?['phoneNumber'] ?? '';
      _locationController.text = data?['location'] ?? '';
      loading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().length < 2 ||
        _phoneController.text.trim().length < 7 ||
        _locationController.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tafadhali jaza taarifa zote kwa usahihi.')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final updated = await ProfileService().updateProfile(
        fullName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        location: _locationController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        user = updated;
        editing = false;
        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Taarifa zako zimehifadhiwa kikamilifu.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imeshindikana: $e')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 48,
            backgroundColor: green,
            child: Icon(Icons.person, size: 55, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            user?['fullName'] ?? 'Mtumiaji wa AgriMark',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 25),
          if (editing) ...[
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Jina Kamili',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Namba ya Simu',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Mahali',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            _profileInfo(Icons.email_outlined, 'Barua Pepe', user?['email']),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: saving ? null : _saveProfile,
                icon: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(saving ? 'Inahifadhi...' : 'Hifadhi Mabadiliko'),
              ),
            ),
            TextButton(
              onPressed: saving
                  ? null
                  : () {
                      setState(() {
                        editing = false;
                        _nameController.text = user?['fullName'] ?? '';
                        _phoneController.text = user?['phoneNumber'] ?? '';
                        _locationController.text = user?['location'] ?? '';
                      });
                    },
              child: const Text('Ghairi'),
            ),
          ] else ...[
            _profileInfo(Icons.person_outline, 'Jina Kamili', user?['fullName']),
            _profileInfo(Icons.phone_outlined, 'Namba ya Simu', user?['phoneNumber']),
            _profileInfo(Icons.email_outlined, 'Barua Pepe', user?['email']),
            _profileInfo(Icons.location_on_outlined, 'Mahali', user?['location']),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => setState(() => editing = true),
                icon: const Icon(Icons.edit),
                label: const Text('Hariri Taarifa'),
              ),
            ),
          ],
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Toka kwenye Akaunti'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileInfo(IconData icon, String title, dynamic value) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title),
        subtitle: Text(
          value?.toString().isNotEmpty == true
              ? value.toString()
              : 'Haijawekwa',
        ),
      ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 65, color: green),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text('Huduma hii inaandaliwa.'),
        ],
      ),
    );
  }
}


class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checking = true;
  bool _authenticated = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final token = await AuthService().getToken();
    if (!mounted) return;

    setState(() {
      _authenticated = token != null && token.isNotEmpty;
      _checking = false;
    });
  }

  void _onLoginSuccess() {
    setState(() => _authenticated = true);
  }

  void _onLogout() {
    AuthService().logout().then((_) {
      if (!mounted) return;
      setState(() => _authenticated = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_authenticated) {
      return LoginScreen(onLoginSuccess: _onLoginSuccess);
    }

    return MainShell(onLogout: _onLogout);
  }
}
