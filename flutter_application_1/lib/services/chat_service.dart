import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final _supabase = Supabase.instance.client;

  // Tüm sohbet odalarını getir
  Future<List<Map<String, dynamic>>> fetchConversations() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final res = await _supabase
        .from('ai_conversations')
        .select('*')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  // Belirli bir sohbetin mesajlarını getir
  Future<List<Map<String, dynamic>>> fetchMessages(String conversationId) async {
    final res = await _supabase
        .from('ai_messages')
        .select('*')
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);

    return List<Map<String, dynamic>>.from(res);
  }

  // Yeni mesaj gönder (Edge Function'ı çağırır)
  Future<Map<String, dynamic>> sendMessage(String message, String? conversationId) async {
    final response = await _supabase.functions.invoke(
      'chat-assistant',
      body: {
        'message': message,
        'conversationId': conversationId,
      },
    );

    return response.data as Map<String, dynamic>;
  }

  // Sohbeti sil
  Future<void> deleteConversation(String conversationId) async {
    await _supabase
        .from('ai_conversations')
        .delete()
        .eq('id', conversationId);
  }

  // Plan Odasını Getir veya Oluştur
  Future<String> ensurePlanRoom() async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');

    // Önce var mı diye kontrol et
    final existRes = await _supabase
        .from('ai_conversations')
        .select('id')
        .eq('user_id', user.id)
        .eq('title', 'Plan Odası')
        .limit(1);

    if (existRes != null && existRes.isNotEmpty) {
      return existRes.first['id'] as String;
    }

    // Yoksa oluştur
    final newRes = await _supabase
        .from('ai_conversations')
        .insert({
          'user_id': user.id,
          'title': 'Plan Odası',
          'context_type': 'general'
        })
        .select('id')
        .single();
        
    return newRes['id'] as String;
  }
}
