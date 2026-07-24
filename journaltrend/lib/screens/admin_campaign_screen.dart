import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/glass_card.dart';

class AdminCampaignScreen extends StatefulWidget {
  const AdminCampaignScreen({super.key});

  @override
  State<AdminCampaignScreen> createState() => _AdminCampaignScreenState();
}

class _AdminCampaignScreenState extends State<AdminCampaignScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isSending = false;
  
  // To listen to past campaigns
  late final DatabaseReference _campaignsRef;

  @override
  void initState() {
    super.initState();
    _campaignsRef = FirebaseDatabase.instance.ref('campaigns');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  Future<void> _sendCampaign() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      _showSnackBar('Title and Body are required.', isError: true);
      return;
    }

    setState(() => _isSending = true);

    try {
      final auth = context.read<AuthProvider>();
      
      await _campaignsRef.push().set({
        'title': title,
        'body': body,
        'timestamp': ServerValue.timestamp,
        'sentBy': auth.user?.email ?? 'Unknown Admin',
        'status': 'Pending Backend Processing', 
      });

      _showSnackBar('Campaign queued successfully!');
      _titleController.clear();
      _bodyController.clear();
    } catch (e) {
      _showSnackBar('Failed to queue campaign: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: AppBar(
        title: Text('Admin: Campaigns', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Create Notification Campaign'),
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    style: GoogleFonts.inter(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Notification Title',
                      labelStyle: GoogleFonts.inter(color: Colors.white70),
                      prefixIcon: const Icon(Icons.notifications, color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.1),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _bodyController,
                    style: GoogleFonts.inter(color: Colors.white),
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Notification Body',
                      alignLabelWithHint: true,
                      labelStyle: GoogleFonts.inter(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.1),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSending ? null : _sendCampaign,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isSending
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Send Campaign', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Past Campaigns'),
            GlassCard(
              padding: const EdgeInsets.all(0),
              child: StreamBuilder<DatabaseEvent>(
                stream: _campaignsRef.orderByChild('timestamp').onValue,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
                  }
                  if (snapshot.hasError) {
                    return Padding(padding: const EdgeInsets.all(16), child: Text('Error loading campaigns.', style: GoogleFonts.inter(color: Colors.redAccent)));
                  }

                  if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
                    return Padding(padding: const EdgeInsets.all(32), child: Center(child: Text('No campaigns sent yet.', style: GoogleFonts.inter(color: Colors.white70))));
                  }

                  final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                  final campaigns = data.entries.map((e) {
                    final map = e.value as Map<dynamic, dynamic>;
                    map['id'] = e.key;
                    return map;
                  }).toList();
                  
                  // Sort newest first
                  campaigns.sort((a, b) => (b['timestamp'] as int? ?? 0).compareTo(a['timestamp'] as int? ?? 0));

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: campaigns.length,
                    separatorBuilder: (ctx, idx) => const Divider(color: Colors.white24, height: 1),
                    itemBuilder: (context, index) {
                      final item = campaigns[index];
                      final date = item['timestamp'] != null 
                          ? DateTime.fromMillisecondsSinceEpoch(item['timestamp']).toString().substring(0, 16)
                          : 'Unknown date';
                      return ListTile(
                        title: Text(item['title'] ?? '', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['body'] ?? '', style: GoogleFonts.inter(color: Colors.white70)),
                            const SizedBox(height: 4),
                            Text('Sent: $date | Status: ${item['status']}', style: GoogleFonts.inter(color: Colors.white54, fontSize: 11)),
                          ],
                        ),
                        leading: const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.campaign, color: Colors.amber)),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
