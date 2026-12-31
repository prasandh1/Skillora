import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/skill.dart';
import '../services/skill_service.dart';
import '../utils/app_error.dart';

class SkillProvider extends ChangeNotifier {
  SkillProvider({SkillService? skillService}) : _skillService = skillService ?? SkillService();

  final SkillService _skillService;
  StreamSubscription<List<Skill>>? _subscription;

  List<Skill> _skills = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedAvailability = 'All';
  String _locationFilter = '';

  List<Skill> get skills => List.unmodifiable(_skills);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedAvailability => _selectedAvailability;
  String get locationFilter => _locationFilter;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != 'All' ||
      _selectedAvailability != 'All' ||
      _locationFilter.trim().isNotEmpty;

  List<String> get availableLocations {
    final set = _skills
        .map((s) => s.location.trim())
        .where((loc) => loc.isNotEmpty)
        .toSet();
    final sorted = set.toList()..sort();
    return sorted;
  }

  List<Skill> get filteredSkills {
    final query = _searchQuery.trim().toLowerCase();
    final locQuery = _locationFilter.trim().toLowerCase();

    return _skills.where((skill) {
      if (_selectedCategory != 'All' && skill.category != _selectedCategory) {
        return false;
      }
      if (_selectedAvailability != 'All' && skill.availability != _selectedAvailability) {
        return false;
      }
      if (locQuery.isNotEmpty && !skill.location.toLowerCase().contains(locQuery)) {
        return false;
      }
      if (query.isEmpty) return true;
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

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setAvailability(String availability) {
    if (_selectedAvailability == availability) return;
    _selectedAvailability = availability;
    notifyListeners();
  }

  void setLocationFilter(String location) {
    if (_locationFilter == location) return;
    _locationFilter = location;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedAvailability = 'All';
    _locationFilter = '';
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
        _errorMessage = AppError.toUserMessage(error);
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
      _errorMessage = AppError.toUserMessage(error);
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
      return AppError.toUserMessage(error);
    }
  }

  Future<String?> updateSkill(Skill skill, {required String currentUserId}) async {
    if (!skill.isOwnedBy(currentUserId)) {
      return 'You can only edit skills that you created.';
    }
    try {
      await _skillService.updateSkill(skill);
      _skills = _skills.map((item) => item.id == skill.id ? skill : item).toList();
      notifyListeners();
      return null;
    } catch (error) {
      return AppError.toUserMessage(error);
    }
  }

  Future<String?> deleteSkill(Skill skill, {required String currentUserId}) async {
    if (!skill.isOwnedBy(currentUserId)) {
      return 'You can only delete skills that you created.';
    }
    try {
      await _skillService.deleteSkill(skill.id);
      _skills = _skills.where((item) => item.id != skill.id).toList();
      notifyListeners();
      return null;
    } catch (error) {
      return AppError.toUserMessage(error);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
