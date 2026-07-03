import 'dart:convert';
import 'dart:io';

void main() async {
  final client = HttpClient();
  const anonKey = 'sb_publishable_fLVIXe8CFQW-wOuXBEUydg_pallGhYf';
  const baseUrl = 'https://kmsvhxymbiywifxarimm.supabase.co';

  Future<void> test(String table) async {
    print('\n=== GET $table ===');
    final uri = Uri.parse('$baseUrl/rest/v1/$table?limit=1');
    final req = await client.getUrl(uri);
    req.headers.set('apikey', anonKey);
    req.headers.set('Authorization', 'Bearer $anonKey');
    req.headers.set('Accept', 'application/json');
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    print('Status: ${resp.statusCode}  Body: $body');
  }

  await test('jam_pelajaran');
  await test('kelas');
  await test('guru');
  client.close();
}
