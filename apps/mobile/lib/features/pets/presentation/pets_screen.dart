import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/pet_provider.dart';

class PetsScreen extends ConsumerStatefulWidget {
  const PetsScreen({super.key});

  @override
  ConsumerState<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends ConsumerState<PetsScreen> {
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _colorController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _colorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(petProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Meus Pets', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.read(petProvider.notifier).loadAll(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (state.error != null)
            Card(
              color: AppColors.danger.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(state.error!, style: const TextStyle(color: AppColors.danger)),
              ),
            ),
          if (state.isLoading && !state.isLoaded)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (!state.isLoading && state.isLoaded && state.pets.isEmpty)
            _buildEmptyState()
          else
            _buildPetList(state),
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
            const Icon(Icons.pets, size: 80, color: AppColors.gray),
            const SizedBox(height: 24),
            const Text('Nenhum pet cadastrado ainda.',
              style: TextStyle(fontSize: 16, color: AppColors.gray)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showAddPetDialog,
                icon: const Icon(Icons.add),
                label: const Text('Cadastrar pet'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetList(PetState state) {
    return Expanded(
      child: Column(
        children: [
          // Alertas ativos
          if (state.alerts.isNotEmpty) ...[
            Card(
              color: AppColors.accent.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.warning, color: AppColors.accent),
                      const SizedBox(width: 8),
                      Text('${state.alerts.length} alerta(s) ativo(s)',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 8),
                    ...state.alerts.take(3).map((alert) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.pets, size: 20),
                      title: Text(alert['pet']?['name'] ?? 'Pet'),
                      subtitle: Text(alert['message'] ?? 'Sem mensagem', maxLines: 1),
                      trailing: TextButton(
                        onPressed: () => ref.read(petProvider.notifier).cancelAlert(alert['id']),
                        child: const Text('Cancelar', style: TextStyle(color: AppColors.danger, fontSize: 12)),
                      ),
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Botão adicionar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showAddPetDialog,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar pet'),
            ),
          ),
          const SizedBox(height: 16),

          // Lista de pets
          Expanded(
            child: ListView.builder(
              itemCount: state.pets.length,
              itemBuilder: (ctx, i) {
                final pet = state.pets[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.accent.withOpacity(0.1),
                          child: Text(
                            (pet['name'] ?? '?')[0].toUpperCase(),
                            style: const TextStyle(fontSize: 22, color: AppColors.accent, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pet['name'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              if (pet['breed'] != null && pet['breed'].toString().isNotEmpty)
                                Text(pet['breed'], style: const TextStyle(color: AppColors.gray, fontSize: 14)),
                              if (pet['color'] != null && pet['color'].toString().isNotEmpty)
                                Text('Cor: ${pet['color']}', style: const TextStyle(color: AppColors.gray, fontSize: 13)),
                            ],
                          ),
                        ),
                        // Botão de alerta
                        IconButton(
                          icon: const Icon(Icons.warning_amber, color: AppColors.accent, size: 24),
                          onPressed: () => _showLostPetDialog(pet['id'], pet['name']),
                          tooltip: 'Pet desapareceu',
                        ),
                        // Menu de opções
                        PopupMenuButton(
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(value: 'edit', child: Text('Editar')),
                            const PopupMenuItem(value: 'alerts', child: Text('Ver alertas')),
                            const PopupMenuItem(value: 'delete', child: Text('Excluir', style: TextStyle(color: AppColors.danger))),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') _showEditPetDialog(pet);
                            if (value == 'alerts') _showPetAlertsDialog(pet);
                            if (value == 'delete') _showDeletePetDialog(pet['id'], pet['name']);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddPetDialog() {
    _nameController.clear();
    _breedController.clear();
    _colorController.clear();
    _notesController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cadastrar pet'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome *', hintText: 'Ex: Thor'),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _breedController,
                decoration: const InputDecoration(labelText: 'Raça', hintText: 'Ex: Labrador'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _colorController,
                decoration: const InputDecoration(labelText: 'Cor', hintText: 'Ex: Caramelo'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Observações', hintText: 'Dicas para encontrar...'),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.trim().isNotEmpty) {
                ref.read(petProvider.notifier).createPet(
                  name: _nameController.text.trim(),
                  breed: _breedController.text.trim().isEmpty ? null : _breedController.text.trim(),
                  color: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
                  notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Cadastrar'),
          ),
        ],
      ),
    );
  }

  void _showEditPetDialog(dynamic pet) {
    _nameController.text = pet['name'] ?? '';
    _breedController.text = pet['breed'] ?? '';
    _colorController.text = pet['color'] ?? '';
    _notesController.text = pet['notes'] ?? '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar pet'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nome')),
              const SizedBox(height: 12),
              TextField(controller: _breedController, decoration: const InputDecoration(labelText: 'Raça')),
              const SizedBox(height: 12),
              TextField(controller: _colorController, decoration: const InputDecoration(labelText: 'Cor')),
              const SizedBox(height: 12),
              TextField(controller: _notesController, decoration: const InputDecoration(labelText: 'Observações'), maxLines: 2),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              ref.read(petProvider.notifier).updatePet(
                pet['id'],
                name: _nameController.text.trim(),
                breed: _breedController.text.trim().isEmpty ? null : _breedController.text.trim(),
                color: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
                notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pet atualizado!')));
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _showPetAlertsDialog(dynamic pet) {
    final alerts = ref.read(petProvider).alerts
        .where((a) => a['petId'] == pet['id'])
        .toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Alertas de ${pet['name']}'),
        content: alerts.isEmpty
            ? const Text('Nenhum alerta para este pet.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: alerts.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(alerts[i]['message'] ?? 'Sem mensagem'),
                    subtitle: Text(alerts[i]['active'] == true ? 'Ativo' : 'Cancelado'),
                    trailing: alerts[i]['active'] == true
                        ? TextButton(
                            onPressed: () {
                              ref.read(petProvider.notifier).cancelAlert(alerts[i]['id']);
                              Navigator.pop(ctx);
                            },
                            child: const Text('Cancelar'),
                          )
                        : null,
                  ),
                ),
              ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ],
      ),
    );
  }

  void _showDeletePetDialog(String petId, String petName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir pet'),
        content: Text('Tem certeza que deseja excluir $petName?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              ref.read(petProvider.notifier).deletePet(petId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$petName foi removido.')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void _showLostPetDialog(String petId, String petName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('🐾 $petName desapareceu?'),
        content: const Text('Isso criará um alerta para pessoas próximas ajudarem a encontrar seu pet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              ref.read(petProvider.notifier).createAlert(
                petId: petId,
                latitude: -23.5505,
                longitude: -46.6333,
                message: 'Ajude a encontrar $petName!',
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🚨 Alerta criado!'), backgroundColor: AppColors.accent));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            child: const Text('Criar alerta'),
          ),
        ],
      ),
    );
  }
}
