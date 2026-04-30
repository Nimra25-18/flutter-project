import 'package:flutter/material.dart';
import 'package:figma_project/services/firestore_service.dart';

class ProfileDetailPage extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;

  const ProfileDetailPage({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  State<ProfileDetailPage> createState() => _ProfileDetailPageState();
}

class _ProfileDetailPageState extends State<ProfileDetailPage> {
  final FirestoreService _firestore = FirestoreService();
  bool _isLoading = true;

  // ── Personal Details ──────────────────────────────────────────────────────
  final TextEditingController _nameController  = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _isSaving = false;

  // ── Settings ──────────────────────────────────────────────────────────────
  bool _pushNotifications  = true;
  bool _dailyReminders     = true;
  bool _darkMode           = false;
  bool _allowDataAnalytics = true;

  // ── Favorites / Downloads ─────────────────────────────────────────────────
  List<String> _listItems = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _firestore.getUserDataOnce();
      if (data == null || !mounted) return;

      if (_isPersonalPage) {
        _nameController.text  = data["name"]  ?? "";
        _emailController.text = data["email"] ?? "";
        _phoneController.text = data["phone"] ?? "";
      } else if (_isSettingsPage) {
        final s = data["settings"] as Map<String, dynamic>? ?? {};
        _pushNotifications  = s["pushNotifications"]  ?? true;
        _dailyReminders     = s["dailyReminders"]     ?? true;
        _darkMode           = s["darkMode"]           ?? false;
        _allowDataAnalytics = s["allowDataAnalytics"] ?? true;
      } else if (_isFavoritesPage) {
        final raw = data["favorites"];
        _listItems = raw is List ? raw.map((e) => e.toString()).toList() : [];
      } else if (_isDownloadsPage) {
        final raw = data["downloads"];
        _listItems = raw is List ? raw.map((e) => e.toString()).toList() : [];
      }
    } catch (_) {
      // silently fail
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  bool get _isPersonalPage  => widget.title.contains("Personal") || widget.title.contains("Profile");
  bool get _isSettingsPage  => widget.title.contains("Settings");
  bool get _isFavoritesPage => widget.title.contains("Favorites");
  bool get _isDownloadsPage => widget.title.contains("Downloads");

  // ── Save Personal Details ─────────────────────────────────────────────────
  Future<void> _savePersonalDetails() async {
    final name  = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name and email cannot be empty")),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _firestore.updateProfile(name: name, email: email, phone: phone);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile updated successfully!"),
            backgroundColor: Color(0xFF8E97FD),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── Save individual setting ───────────────────────────────────────────────
  Future<void> _saveSetting(String key, bool value) async {
    try {
      final data     = await _firestore.getUserDataOnce();
      final settings = Map<String, bool>.from(
        (data?["settings"] as Map<String, dynamic>?)
            ?.map((k, v) => MapEntry(k, v as bool)) ??
            {},
      );
      settings[key] = value;
      await _firestore.updateSettings(settings);
    } catch (_) {}
  }

  // ── Remove from list (favorites or downloads) ─────────────────────────────
  Future<void> _removeItem(String item) async {
    try {
      if (_isFavoritesPage) {
        await _firestore.removeFavorite(item);
      } else {
        await _firestore.removeDownload(item);
      }
      setState(() => _listItems.remove(item));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("'$item' removed"),
            action: SnackBarAction(
              label: "Undo",
              onPressed: () async {
                if (_isFavoritesPage) {
                  await _firestore.addFavorite(item);
                } else {
                  await _firestore.addDownload(item);
                }
                setState(() => _listItems.add(item));
              },
            ),
          ),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title,
            style: const TextStyle(
                color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Color(0xFF8E97FD)))
          : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: 20.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header icon
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: widget.color.withAlpha(50),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon,
                      size: 50, color: widget.color),
                ),
              ),
              const SizedBox(height: 30),
              _buildDynamicContent(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicContent() {
    if (_isPersonalPage)  return _buildPersonalDetails();
    if (_isSettingsPage)  return _buildSettings();
    if (_isFavoritesPage || _isDownloadsPage) return _buildListPage();
    if (widget.title.contains("Subscriptions")) return _buildSubscriptions();
    return _buildHelpSupport();
  }

  // ── Personal Details ──────────────────────────────────────────────────────
  Widget _buildPersonalDetails() {
    return Column(
      children: [
        _buildTextField("Full Name",      "Enter your name",    _nameController),
        const SizedBox(height: 15),
        _buildTextField("Email Address",  "Enter your email",   _emailController,
            keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 15),
        _buildTextField("Phone Number",   "Enter phone number", _phoneController,
            keyboardType: TextInputType.phone),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.color,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            onPressed: _isSaving ? null : _savePersonalDetails,
            child: _isSaving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Save Changes",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ),
        ),
      ],
    );
  }

  // ── Settings ──────────────────────────────────────────────────────────────
  Widget _buildSettings() {
    return Column(
      children: [
        _buildToggle("Push Notifications", _pushNotifications, (val) {
          setState(() => _pushNotifications = val);
          _saveSetting("pushNotifications", val);
        }),
        const Divider(height: 30),
        _buildToggle("Daily Reminders", _dailyReminders, (val) {
          setState(() => _dailyReminders = val);
          _saveSetting("dailyReminders", val);
        }),
        const Divider(height: 30),
        _buildToggle("Dark Mode", _darkMode, (val) {
          setState(() => _darkMode = val);
          _saveSetting("darkMode", val);
        }),
        const Divider(height: 30),
        _buildToggle("Allow Data Analytics", _allowDataAnalytics, (val) {
          setState(() => _allowDataAnalytics = val);
          _saveSetting("allowDataAnalytics", val);
        }),
      ],
    );
  }

  // ── Favorites / Downloads list with swipe to remove ───────────────────────
  Widget _buildListPage() {
    if (_listItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50.0),
          child: Column(
            children: [
              Icon(widget.icon, size: 70, color: Colors.grey.shade300),
              const SizedBox(height: 20),
              Text(
                "No ${widget.title} yet",
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54),
              ),
              const SizedBox(height: 10),
              Text(
                _isFavoritesPage
                    ? "Tap the ♡ icon on any course to save it here."
                    : "Tap the ↓ icon on any course to save it here.",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text("Your ${widget.title}",
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Text("(${_listItems.length})",
                style: TextStyle(
                    fontSize: 16,
                    color: widget.color,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "Swipe left to remove",
          style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 15),
        // Swipe-to-dismiss list
        ..._listItems.map((item) => _buildDismissibleItem(item)).toList(),
      ],
    );
  }

  Widget _buildDismissibleItem(String item) {
    return Dismissible(
      key: ValueKey(item),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => _removeItem(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 10,
                offset: const Offset(0, 5))
          ],
        ),
        child: ListTile(
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: widget.color.withAlpha(50),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(widget.icon, color: widget.color),
          ),
          title: Text(item,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            _isFavoritesPage ? "Saved to favorites" : "Available offline",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          trailing: Icon(
            _isFavoritesPage ? Icons.favorite : Icons.download_done,
            color: _isFavoritesPage ? Colors.pinkAccent : widget.color,
            size: 20,
          ),
        ),
      ),
    );
  }

  // ── Subscriptions ─────────────────────────────────────────────────────────
  Widget _buildSubscriptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF8E97FD), Color(0xFF5A66D4)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Text("Premium Member",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                "Your subscription is active until\nOct 24, 2026",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF8E97FD)),
                child: const Text("Manage Subscription"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Help & Support ────────────────────────────────────────────────────────
  Widget _buildHelpSupport() {
    final issueController = TextEditingController();
    return Column(
      children: [
        TextField(
          controller: issueController,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: "How can we help?",
            hintText: "Describe your issue...",
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15)),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.color == const Color(0xFF333242)
                  ? const Color(0xFF8E97FD)
                  : widget.color,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                  Text("Request submitted! We'll get back to you."),
                  backgroundColor: Color(0xFF8E97FD),
                ),
              );
              issueController.clear();
            },
            child: const Text("Submit Request",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ),
        ),
        const SizedBox(height: 30),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("FAQ",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 15),
        _buildFAQTile("How to reset password?"),
        const SizedBox(height: 10),
        _buildFAQTile("Audio not playing"),
        const SizedBox(height: 10),
        _buildFAQTile("How to cancel subscription?"),
      ],
    );
  }

  // ── Shared widgets ────────────────────────────────────────────────────────
  Widget _buildTextField(
      String label,
      String hint,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border:
        OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  Widget _buildToggle(
      String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w500)),
        Switch(value: value, onChanged: onChanged, activeColor: widget.color),
      ],
    );
  }

  Widget _buildFAQTile(String question) {
    return ListTile(
      title: Text(question),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      tileColor: Colors.grey.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
