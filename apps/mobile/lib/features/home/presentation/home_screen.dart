import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_providers.dart';
import '../../auth/presentation/login_screen.dart';
import '../../family/providers/family_provider.dart';
import '../../pets/providers/pet_provider.dart';
import '../../checkin/data/checkin_service.dart';
import '../../family/presentation/family_screen.dart';
import '../../pets/presentation/pets_screen.dart';
import '../../sos/presentation/sos_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  String _checkinStatus = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    ref.read(familyProvider.notifier).loadFamilies();
    ref.read(petProvider.notifier).loadPets();
    ref.read(petProvider.notifier).loadAlerts();
    _checkTodayCheckin();
  }

  void _checkTodayCheckin() async {
    final checkin = await ref.read(checkinServiceProvider).getTodayCheckin();
    if (checkin != null && mounted) {
      setState(() => _checkinStatus = checkin['status'] ?? '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final familyState = ref.watch(familyProvider);
    final petState = ref.watch(petProvider);
    final userName = authState.user?['name'] ?? 'Usuário';

    final pages = [
      _buildHomePage(userName, familyState, petState),
      const FamilyScreen(),
      const PetsScreen(),
      const SosScreen(),
      _buildProfilePage(authState),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.gray,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Família'),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Pets'),
          BottomNavigationBarItem(icon: Icon(Icons.warning), label: 'Alertas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }

  Widget _buildHomePage(String userName, FamilyState familyState, PetState petState) {
    final familyCount = familyState.families.length;
    final familyMembers = familyState.families.isNotEmpty 
        ? (familyState.families[0]['members'] as List?)?.length ?? 0 
        : 0;
    final petCount = petState.pets.length;
    final alertCount = petState.alerts.length;

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text('Bom dia, $userName',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.text)),
                  const SizedBox(height: 4),
                  const Text('Como você está hoje?',
                    style: TextStyle(fontSize: 16, color: AppColors.gray)),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _CheckinButton('😊', 'Estou bem', AppColors.success, 'good'),
                  const SizedBox(height: 12),
                  _CheckinButton('😐', 'Mais ou menos', AppColors.accent, 'normal'),
                  const SizedBox(height: 12),
                  _CheckinButton('⚠️', 'Preciso de ajuda', AppColors.danger, 'help'),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _Card(Icons.people, AppColors.secondary, 'Minha Família',
                    familyCount > 0 ? '$familyCount família(s) • $familyMembers membro(s)' : 'Toque para criar',
                    () => setState(() => _currentIndex = 1)),
                  const SizedBox(height: 12),
                  _Card(Icons.warning_rounded, AppColors.danger, 'SOS Familiar',
                    'Toque para pedir ajuda', () => setState(() => _currentIndex = 3), isSOS: true),
                  const SizedBox(height: 12),
                  _Card(Icons.pets, AppColors.accent, 'Meus Pets',
                    petCount > 0 ? '$petCount pet(s) • ${alertCount > 0 ? "$alertCount alerta(s)" : "Nenhum alerta"}' : 'Nenhum pet cadastrado',
                    () => setState(() => _currentIndex = 2)),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildProfilePage(AuthState authState) {
    final userName = authState.user?['name'] ?? 'Usuário';
    final email = authState.user?['email'] ?? '';
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Text('Perfil', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          CircleAvatar(radius: 50, backgroundColor: AppColors.primary,
            child: Text(userName[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: Colors.white))),
          const SizedBox(height: 16),
          Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(fontSize: 16, color: AppColors.gray)),
          const SizedBox(height: 32),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Nome'),
                    subtitle: Text(userName),
                  ),
                  ListTile(
                    leading: const Icon(Icons.email),
                    title: const Text('Email'),
                    subtitle: Text(email),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Sair'),
            )),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _doCheckin(String status) async {
    try {
      await ref.read(checkinServiceProvider).createCheckin(status);
      setState(() => _checkinStatus = status);
      
      final msgs = {
        'good': 'Que ótimo! Você está bem.',
        'normal': 'Tudo bem não estar bem.',
        'help': 'Vamos te ajudar!'
      };
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(status == 'good' ? Icons.favorite : Icons.warning_rounded,
                size: 64, color: status == 'good' ? AppColors.success : AppColors.danger),
              const SizedBox(height: 16),
              Text(msgs[status]!, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text('Sua família foi informada.',
                style: TextStyle(fontSize: 14, color: AppColors.gray), textAlign: TextAlign.center),
            ]),
            actions: [Center(child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Entendi')))],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e'), backgroundColor: AppColors.danger));
      }
    }
  }

  Widget _CheckinButton(String emoji, String label, Color color, String status) {
    final selected = _checkinStatus == status;
    return SizedBox(
      width: double.infinity, height: 72,
      child: ElevatedButton(
        onPressed: _checkinStatus.isEmpty ? () => _doCheckin(status) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? color.withOpacity(0.1) : Colors.white,
          foregroundColor: AppColors.text,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: selected ? color : AppColors.grayLight, width: selected ? 2 : 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          if (selected) ...[
            const Spacer(),
            const Icon(Icons.check_circle, color: AppColors.success),
          ],
        ]),
      ),
    );
  }

  Widget _Card(IconData icon, Color color, String title, String subtitle, VoidCallback onTap, {bool isSOS = false}) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Container(width: 48, height: 48,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text)),
              Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.gray)),
            ])),
            if (isSOS)
              Container(width: 56, height: 56,
                decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.sos, color: Colors.white, size: 32))
            else
              const Icon(Icons.chevron_right, color: AppColors.gray),
          ]),
        ),
      ),
    );
  }
}
