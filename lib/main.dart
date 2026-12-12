import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://afqovcbnfbcdybphvuqa.supabase.co';
const supabaseKey = 'sb_publishable_vdI6v0GrxJQcDRTeXCyrgg_L8E1xGaV';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const CreativeNotesApp());
}

final supabase = Supabase.instance.client;

class CreativeNotesApp extends StatelessWidget {
  const CreativeNotesApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CREATIVE BY YNT Notes',
        theme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF0B0D12),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF9B8CFF),
            brightness: Brightness.dark,
            surface: const Color(0xFF151821),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF1A1E29),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const AuthGate(),
      );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
        stream: supabase.auth.onAuthStateChange,
        builder: (context, snapshot) {
          if (supabase.auth.currentSession == null) return const LoginPage();
          return const NotesPage();
        },
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool isSignup = false;
  bool busy = false;
  String? error;

  Future<void> submit() async {
    setState(() { busy = true; error = null; });
    try {
      if (isSignup) {
        await supabase.auth.signUp(email: email.text.trim(), password: password.text);
      } else {
        await supabase.auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
    } on AuthException catch (e) {
      setState(() => error = e.message);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  height: 76, width: 76,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(colors: [Color(0xFF9B8CFF), Color(0xFF5A78E8)]),
                  ),
                  child: const Icon(Icons.edit_note_rounded, size: 42, color: Colors.white),
                ),
                const SizedBox(height: 28),
                const Text('Your thoughts, beautifully kept.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(isSignup ? 'Create your account' : 'Sign in to your notes', style: const TextStyle(color: Colors.white60)),
                const SizedBox(height: 28),
                TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline))),
                const SizedBox(height: 14),
                TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline))),
                if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: busy ? null : submit,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(isSignup ? 'Create account' : 'Sign in'),
                ),
                TextButton(onPressed: () => setState(() { isSignup = !isSignup; error = null; }), child: Text(isSignup ? 'Already have an account? Sign in' : 'New here? Create an account')),
                const SizedBox(height: 42),
                const Center(child: Text('CREATIVE BY YNT', style: TextStyle(letterSpacing: 3, color: Colors.white38, fontWeight: FontWeight.w700))),
              ]),
            ),
          ),
        ),
      );
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<Map<String, dynamic>> notes = [];
  bool loading = true;
  String query = '';
  String? syncMessage;

  String get cacheKey => 'notes_${supabase.auth.currentUser!.id}';

  @override
  void initState() { super.initState(); loadNotes(); }

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      try { notes = List<Map<String, dynamic>>.from(jsonDecode(cached)); } catch (_) {}
    }
    if (mounted) setState(() { loading = false; });
    await syncFromCloud();
  }

  Future<void> saveCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cacheKey, jsonEncode(notes));
  }

  Future<void> syncFromCloud() async {
    try {
      final rows = await supabase.from('notes').select('id,payload,updated_at').eq('user_id', supabase.auth.currentUser!.id).order('updated_at', ascending: false);
      final cloud = (rows as List).map((r) => Map<String, dynamic>.from(r['payload'] as Map)..['id'] = r['id']).toList();
      if (cloud.isNotEmpty || notes.isEmpty) {
        notes = cloud;
        await saveCache();
      }
      if (mounted) setState(() => syncMessage = 'Synced');
    } catch (e) {
      if (mounted) setState(() => syncMessage = 'Offline • local notes');
    }
    if (mounted) setState(() {});
  }

  Future<void> persist(Map<String, dynamic> note) async {
    final index = notes.indexWhere((n) => n['id'] == note['id']);
    if (index < 0) { notes.insert(0, note); } else { notes[index] = note; }
    await saveCache();
    setState(() {});
    try {
      await supabase.from('notes').upsert({
        'id': note['id'],
        'user_id': supabase.auth.currentUser!.id,
        'payload': note,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      if (mounted) setState(() => syncMessage = 'Synced');
    } catch (_) {
      if (mounted) setState(() => syncMessage = 'Saved on this device');
    }
  }

  Future<void> deleteNote(String id) async {
    notes.removeWhere((n) => n['id'] == id);
    await saveCache();
    setState(() {});
    try { await supabase.from('notes').delete().eq('id', id); } catch (_) {}
  }

  Future<void> editNote([Map<String, dynamic>? existing]) async {
    final title = TextEditingController(text: existing?['title'] ?? '');
    final body = TextEditingController(text: existing?['body'] ?? '');
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context, isScrollControlled: true, backgroundColor: const Color(0xFF171B26),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(existing == null ? 'New note' : 'Edit note', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          TextField(controller: title, autofocus: true, decoration: const InputDecoration(hintText: 'Title')),
          const SizedBox(height: 12),
          TextField(controller: body, minLines: 5, maxLines: 10, decoration: const InputDecoration(hintText: 'Write something...')),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(context, {'title': title.text.trim(), 'body': body.text.trim()}), child: const Text('Save note')),
        ]),
      ),
    );
    title.dispose(); body.dispose();
    if (result != null) {
      final now = DateTime.now().toIso8601String();
      await persist({'id': existing?['id'] ?? now, 'title': result['title']!, 'body': result['body']!, 'updatedAt': now});
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = notes.where((n) => '${n['title']} ${n['body']}'.toLowerCase().contains(query.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(tooltip: 'Sync', onPressed: syncFromCloud, icon: const Icon(Icons.sync_rounded)),
          IconButton(tooltip: 'Sign out', onPressed: () async { await supabase.auth.signOut(); }, icon: const Icon(Icons.logout_rounded)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => editNote(), icon: const Icon(Icons.add), label: const Text('New note')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('A little space for every idea.', style: TextStyle(color: Colors.white.withValues(alpha: .55))),
          const SizedBox(height: 14),
          TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search notes')),
          const SizedBox(height: 10),
          if (syncMessage != null) Align(alignment: Alignment.centerRight, child: Text(syncMessage!, style: const TextStyle(fontSize: 11, color: Colors.white38))),
          const SizedBox(height: 8),
          Expanded(child: loading ? const Center(child: CircularProgressIndicator()) : filtered.isEmpty
            ? Center(child: Text('No notes yet. Create your first note.', style: TextStyle(color: Colors.white.withValues(alpha: .55))))
            : ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final note = filtered[i];
                  return Card(
                    color: const Color(0xFF171B26),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      title: Text((note['title'] as String).isEmpty ? 'Untitled' : note['title'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Padding(padding: const EdgeInsets.only(top: 8), child: Text(note['body'] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis)),
                      onTap: () => editNote(note),
                      trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.white54), onPressed: () => deleteNote(note['id'])),
                    ),
                  );
                },
              )),
          const Center(child: Text('CREATIVE BY YNT', style: TextStyle(letterSpacing: 2.5, fontSize: 10, color: Colors.white30))),
        ]),
      ),
    );
  }
}
