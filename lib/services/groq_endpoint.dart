import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Where to send Groq requests. With GROQ_API_KEY in .env (local development)
/// the app calls Groq directly. Without it, requests go through the
/// `groq-chat` Edge Function so no provider key ships in the app.
({Uri uri, String token}) groqEndpoint() {
  final env = dotenv.isInitialized ? dotenv.env : const <String, String>{};
  final key = env['GROQ_API_KEY'] ?? '';
  if (key.isNotEmpty) {
    return (uri: Uri.parse('https://api.groq.com/openai/v1/chat/completions'), token: key);
  }
  String session = '';
  try {
    session = Supabase.instance.client.auth.currentSession?.accessToken ?? '';
  } catch (_) {}
  return (uri: Uri.parse('${env['SUPABASE_URL'] ?? ''}/functions/v1/groq-chat'), token: session);
}
