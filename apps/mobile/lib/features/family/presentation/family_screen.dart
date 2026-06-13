import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/family_provider.dart';

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _memberNameController = TextEditingController();
  final _memberPhoneController = TextEditingController();
  final _memberEmailController = TextEditingController();
  final _memberBirthController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _memberNameController.dispose();
    _memberPhoneController.dispose();
    _memberEmailController.dispose();
    _memberBirthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(familyProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Minha Família', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.read(familyProvider.notifier).loadFamilies(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (state.error != null)
            Card(
              color: AppColors.danger.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  const Icon(Icons.error, color: AppColors.danger),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.error!, style: const TextStyle(color: AppColors.danger))),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => ref.read(familyProvider.notifier).loadFamilies(),
                  ),
                ]),
              ),
            ),
          if (state.isLoading && !state.isLoaded)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (!state.isLoading && state.isLoaded && state.families.isEmpty)
            _buildEmptyState()
          else if (state.families.isNotEmpty)
            _buildFamilyList(state),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 80, color: AppColors.gray),
            const SizedBox(height: 24),
            const Text('Você ainda não possui uma família.',
              style: TextStyle(fontSize: 16, color: AppColors.gray)),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity,
              child: ElevatedButton(onPressed: _showCreateFamilyDialog, child: const Text('Criar família'))),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity,
              child: OutlinedButton(onPressed: _showJoinFamilyDialog, child: const Text('Entrar com código'))),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyList(FamilyState state) {
    return Expanded(
      child: ListView.builder(
        itemCount: state.families.length,
        itemBuilder: (ctx, index) {
          final family = state.families[index];
          final members = (family['members'] as List?) ?? [];
          
          return Column(
            children: [
              if (state.inviteCode != null && index == 0)
                _buildInviteCodeCard(state.inviteCode!),
              _buildFamilyCard(family, members),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInviteCodeCard(String code) {
    return Card(
      color: AppColors.secondary.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.link, color: AppColors.secondary),
              const SizedBox(width: 8),
              const Text('Código de convite', style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => ref.read(familyProvider.notifier).clearInviteCode(),
              ),
            ]),
            const SizedBox(height: 12),
            Center(
              child: Text(code, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 6, color: AppColors.secondary)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Código copiado! Compartilhe com sua família.')));
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copiar código'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyCard(dynamic family, List members) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.people, color: AppColors.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(family['name'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    Text('${members.length} membro(s)', style: const TextStyle(color: AppColors.gray)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditFamilyDialog(family),
              ),
            ]),
            const Divider(height: 32),
            const Text('Membros:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 12),
            ...members.map((member) => _buildMemberTile(member, family['id'])),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showInviteMemberDialog,
                  icon: const Icon(Icons.person_add, size: 18),
                  label: const Text('Convidar', style: TextStyle(fontSize: 13)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ref.read(familyProvider.notifier).generateInviteCode(),
                  icon: const Icon(Icons.qr_code, size: 18),
                  label: const Text('Código', style: TextStyle(fontSize: 13)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberTile(dynamic member, String familyId) {
    final user = member['user'];
    final isOwner = member['role'] == 'owner';
    
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: isOwner ? AppColors.primary : AppColors.secondary,
        child: Text(
          (user?['name'] ?? '?')[0].toUpperCase(),
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      title: Text(user?['name'] ?? 'Desconhecido', style: const TextStyle(fontSize: 14)),
      subtitle: Text(isOwner ? '👑 Dono' : 'Membro', style: const TextStyle(fontSize: 12)),
      trailing: isOwner ? null : IconButton(
        icon: const Icon(Icons.remove_circle_outline, color: AppColors.danger, size: 20),
        onPressed: () => _showDeleteMemberDialog(familyId, member['id'], user?['name'] ?? 'Membro'),
      ),
    );
  }

  void _showCreateFamilyDialog() {
    _nameController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Criar família'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Nome da família', hintText: 'Ex: Família Martins'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.trim().isNotEmpty) {
                ref.read(familyProvider.notifier).createFamily(_nameController.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Criar'),
          ),
        ],
      ),
    );
  }

  void _showEditFamilyDialog(dynamic family) {
    _nameController.text = family['name'] ?? '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar família'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Nome da família'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.trim().isNotEmpty) {
                ref.read(familyProvider.notifier).updateFamily(family['id'], _nameController.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _showInviteMemberDialog() {
    _memberNameController.clear();
    _memberPhoneController.clear();
    _memberEmailController.clear();
    _memberBirthController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Convidar membro'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _memberNameController,
                decoration: const InputDecoration(labelText: 'Nome *', hintText: 'Nome do familiar'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _memberPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Telefone', hintText: '(11) 99999-9999'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _memberEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', hintText: 'email@exemplo.com'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _memberBirthController,
                decoration: const InputDecoration(labelText: 'Dia e mês', hintText: 'DD/MM'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (_memberNameController.text.trim().isNotEmpty) {
                ref.read(familyProvider.notifier).generateInviteCode();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Convite gerado para ${_memberNameController.text}!'), backgroundColor: AppColors.secondary));
              }
            },
            child: const Text('Gerar convite'),
          ),
        ],
      ),
    );
  }

  void _showJoinFamilyDialog() {
    _codeController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Entrar na família'),
        content: TextField(
          controller: _codeController,
          decoration: const InputDecoration(labelText: 'Código do convite', hintText: 'ABC123'),
          textCapitalization: TextCapitalization.characters,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (_codeController.text.trim().isNotEmpty) {
                ref.read(familyProvider.notifier).joinFamily(_codeController.text.trim().toUpperCase());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Entrar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteMemberDialog(String familyId, String memberId, String memberName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover membro'),
        content: Text('Tem certeza que deseja remover $memberName da família?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              ref.read(familyProvider.notifier).removeMember(familyId, memberId);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
  }
}
