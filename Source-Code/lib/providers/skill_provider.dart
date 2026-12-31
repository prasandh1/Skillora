import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/skill.dart';
import '../services/skill_service.dart';

class SkillProvider extends ChangeNotifier {
  SkillProvider({SkillService? skillService}) : _skillService = skillService ?? SkillService();

  final SkillService _skillService;
  StreamSubscription<List<Skill>>? _subscription;

  List<Skill> _skills = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Skill> get skills => List.unmodifiable(_skills);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<Skill> get filteredSkills {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_skills);
    return _skills.where((skill) {
      return skill.name.toLowerCase().contains(query) ||
          skill.category.toLowerCase().contains(query) ||
          skill.providerName.toLowerCase().contains(query) ||
          skill.location.toLowerCase().contains(query) ||
          skill.description.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  int get totalSkills => _skills.length;
  int get uniqueProvidersCount =>
      _skills.map((s) => s.providerId).where((id) => id.isNotEmpty).toSet().length;

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    notifyListeners();
  }

  void startListening() {
    _subscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _skillService.watchSkills().listen(
      (items) {
        _skills = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _skills = await _skillService.fetchSkills();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addSkill(Skill skill) async {
    try {
      final created = await _skillService.createSkill(skill);
      if (!_skills.any((s) => s.id == created.id)) {
        _skills = [created, ..._skills];
        notifyListeners();
      }
      return null;
    } catch (error) {
      return error.toString();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
