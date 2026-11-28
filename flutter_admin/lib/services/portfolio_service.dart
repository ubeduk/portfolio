import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class PortfolioService {
  PortfolioService(this._client);

  final SupabaseClient _client;

  // --- Profile ---
  Future<Map<String, dynamic>?> fetchProfile() async {
    return await _client.from('profile').select().eq('id', 'main').maybeSingle();
  }

  Future<void> upsertProfile(Map<String, dynamic> data) async {
    await _client.from('profile').upsert({
      ...data,
      'id': 'main',
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // --- Projects ---
  Future<List<Map<String, dynamic>>> fetchProjects() async {
    final res = await _client
        .from('projects')
        .select()
        .order('sort_order', ascending: true);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> saveProject(Map<String, dynamic> data, {String? id}) async {
    if (id == null) {
      await _client.from('projects').insert(data);
    } else {
      await _client.from('projects').update(data).eq('id', id);
    }
  }

  Future<void> deleteProject(String id) async {
    await _client.from('projects').delete().eq('id', id);
  }

  // --- Experiences ---
  Future<List<Map<String, dynamic>>> fetchExperiences() async {
    final res = await _client
        .from('experiences')
        .select()
        .order('sort_order', ascending: true);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> saveExperience(Map<String, dynamic> data, {String? id}) async {
    if (id == null) {
      await _client.from('experiences').insert(data);
    } else {
      await _client.from('experiences').update(data).eq('id', id);
    }
  }

  Future<void> deleteExperience(String id) async {
    await _client.from('experiences').delete().eq('id', id);
  }

  // --- Skills ---
  Future<List<Map<String, dynamic>>> fetchSkills() async {
    final res = await _client
        .from('skills')
        .select()
        .order('sort_order', ascending: true);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> saveSkill(Map<String, dynamic> data, {String? id}) async {
    if (id == null) {
      await _client.from('skills').insert(data);
    } else {
      await _client.from('skills').update(data).eq('id', id);
    }
  }

  Future<void> deleteSkill(String id) async {
    await _client.from('skills').delete().eq('id', id);
  }

  // --- Contacts ---
  Future<List<Map<String, dynamic>>> fetchContacts() async {
    final res = await _client
        .from('contacts')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> toggleContactRead(String id, bool isRead) async {
    await _client.from('contacts').update({'is_read': isRead}).eq('id', id);
  }

  Future<void> deleteContact(String id) async {
    await _client.from('contacts').delete().eq('id', id);
  }

  // --- AI Queries ---
  Future<List<Map<String, dynamic>>> fetchAiQueries() async {
    final res = await _client
        .from('ai_queries')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> deleteAiQuery(String id) async {
    await _client.from('ai_queries').delete().eq('id', id);
  }

  // --- Resume Storage Upload ---
  Future<String> uploadResume(Uint8List bytes, String fileName) async {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = 'resume_${DateTime.now().millisecondsSinceEpoch}_$safeName';
    await _client.storage.from('resumes').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'application/pdf',
            upsert: true,
          ),
        );
    return _client.storage.from('resumes').getPublicUrl(path);
  }
}
