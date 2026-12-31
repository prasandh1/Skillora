import 'package:flutter_test/flutter_test.dart';
import 'package:skillora/models/community_request.dart';
import 'package:skillora/models/skill.dart';
import 'package:skillora/providers/request_provider.dart';
import 'package:skillora/providers/skill_provider.dart';
import 'package:skillora/services/request_service.dart';
import 'package:skillora/services/skill_service.dart';

class _FakeSkillService extends SkillService {
  _FakeSkillService(this._items);

  final List<Skill> _items;

  @override
  Stream<List<Skill>> watchSkills() => Stream.value(List<Skill>.from(_items));

  @override
  Future<List<Skill>> fetchSkills() async => List<Skill>.from(_items);

  @override
  Future<Skill> createSkill(Skill skill) async {
    final created = skill.copyWith(id: 'created-${_items.length + 1}');
    _items.insert(0, created);
    return created;
  }

  @override
  Future<void> updateSkill(Skill skill) async {
    final idx = _items.indexWhere((e) => e.id == skill.id);
    if (idx != -1) _items[idx] = skill;
  }

  @override
  Future<void> deleteSkill(String skillId) async {
    _items.removeWhere((e) => e.id == skillId);
  }
}

class _FakeRequestService extends RequestService {
  _FakeRequestService(this._items);

  final List<CommunityRequest> _items;

  @override
  Stream<List<CommunityRequest>> watchRequests() => Stream.value(List<CommunityRequest>.from(_items));

  @override
  Future<List<CommunityRequest>> fetchRequests() async => List<CommunityRequest>.from(_items);

  @override
  Future<CommunityRequest> createRequest(CommunityRequest request) async {
    final created = request.copyWith(id: 'req-${_items.length + 1}');
    _items.insert(0, created);
    return created;
  }

  @override
  Future<void> updateRequestStatus(String requestId, RequestStatus status) async {
    final idx = _items.indexWhere((e) => e.id == requestId);
    if (idx != -1) _items[idx] = _items[idx].copyWith(status: status);
  }

  @override
  Future<void> deleteRequest(String requestId) async {
    _items.removeWhere((e) => e.id == requestId);
  }
}

void main() {
  final now = DateTime(2026, 12, 31);

  test('SkillProvider filters by query, category, availability, and location', () async {
    final service = _FakeSkillService([
      Skill(
        id: '1',
        name: 'Flutter Coaching',
        category: 'Technology',
        description: 'Build Android apps with Flutter.',
        providerId: 'u1',
        providerName: 'Priya',
        experienceYears: 3,
        availability: 'Weekends',
        location: 'RS Puram',
        createdAt: now,
        updatedAt: now,
      ),
      Skill(
        id: '2',
        name: 'South Indian Cooking',
        category: 'Cooking',
        description: 'Learn traditional home recipes.',
        providerId: 'u2',
        providerName: 'Kavya',
        experienceYears: 6,
        availability: 'Evenings',
        location: 'Peelamedu',
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    final provider = SkillProvider(skillService: service);
    await provider.refresh();
    expect(provider.totalSkills, 2);
    expect(provider.uniqueProvidersCount, 2);

    provider.setSearchQuery('flutter');
    expect(provider.filteredSkills.length, 1);
    expect(provider.filteredSkills.first.id, '1');

    provider.clearFilters();
    provider.setCategory('Cooking');
    expect(provider.filteredSkills.length, 1);
    expect(provider.filteredSkills.first.id, '2');

    provider.clearFilters();
    provider.setAvailability('Weekends');
    provider.setLocationFilter('RS Puram');
    expect(provider.filteredSkills.length, 1);

    final denyEdit = await provider.updateSkill(
      provider.skills.first,
      currentUserId: 'another-user',
    );
    expect(denyEdit, isNotNull);

    provider.dispose();
  });

  test('RequestProvider tracks statuses and enforces ownership', () async {
    final service = _FakeRequestService([
      CommunityRequest(
        id: 'r1',
        title: 'Fix bike brake',
        description: 'Need quick adjustment for rear bicycle brake.',
        category: 'Home Repair',
        location: 'Gandhipuram',
        authorId: 'u1',
        authorName: 'Arun',
        status: RequestStatus.pending,
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    final provider = RequestProvider(requestService: service);
    await provider.refresh();
    expect(provider.pendingCount, 1);
    expect(provider.openRequestsCount, 1);
    expect(provider.completedRequestsCount, 0);

    final denied = await provider.updateStatus(
      provider.requests.first,
      RequestStatus.completed,
      currentUserId: 'u2',
    );
    expect(denied, isNotNull);

    final allowed = await provider.updateStatus(
      provider.requests.first,
      RequestStatus.completed,
      currentUserId: 'u1',
    );
    expect(allowed, isNull);
    expect(provider.completedRequestsCount, 1);
    expect(provider.openRequestsCount, 0);

    provider.dispose();
  });
}
