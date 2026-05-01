import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'sheets_service.dart';
import 'shared/utils/app_logger.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final SheetsService _sheetsService = SheetsService();

  String? _token;
  String? _sheetId;
  List<List<dynamic>> _data = [];
  List<Map<String, dynamic>> _sheets = [];
  bool _isLoading = false;

  final TextEditingController itemController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _restoreLogin();
  }

  @override
  void dispose() {
    itemController.dispose();
    qtyController.dispose();
    super.dispose();
  }

  Future<void> _restoreLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      AppLogger.d('Attempting silent sign-in');
      await _authService.restoreSession();
      _token = await _authService.getAccessToken();
      AppLogger.i('Silent sign-in token: ${_token != null}');
    } catch (e, st) {
      AppLogger.w('Silent sign-in failed', error: e, stackTrace: st);
      _token = null;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> login() async {
    try {
      AppLogger.i('Starting interactive sign-in');
      final user = await _authService.signIn();
      if (user == null) {
        AppLogger.w('Sign-in cancelled by user');
        return;
      }

      _token = await _authService.getAccessToken();
      if (_token == null) {
        AppLogger.e('Missing access token after sign-in');
      } else {
        AppLogger.i('Sign-in succeeded for ${user.email}');
      }
    } catch (e, st) {
      AppLogger.e('Login failed', error: e, stackTrace: st);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> logout() async {
    setState(() {
      _isLoading = true;
    });

    await _authService.signOut();
    if (!mounted) return;

    setState(() {
      _token = null;
      _sheetId = null;
      _data = [];
      _sheets = [];
      _isLoading = false;
    });
    AppLogger.i('User signed out');
  }

  Future<void> createSheet() async {
    if (_token == null) {
      AppLogger.w('CreateSheet attempted while not signed in');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final id = await _sheetsService.createSheet(_token!);
      if (!mounted) return;
      setState(() {
        _sheetId = id;
      });
      AppLogger.i('Sheet created: $id');
    } catch (e) {
      AppLogger.e('Failed to create sheet: $e', error: e);
      return;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> fetchAllSheets() async {
    if (_token == null) {
      AppLogger.w('Fetch sheets attempted while not signed in');
      return;
    }

    AppLogger.i('Starting fetch-all-sheets flow');
    setState(() {
      _isLoading = true;
    });

    try {
      final sheets = await _sheetsService.getAllSheets(_token!);
      AppLogger.i('Fetched ${sheets.length} sheet(s) from Google Drive');

      if (!mounted) return;

      setState(() {
        _sheets = sheets;
      });
    } catch (e, st) {
      AppLogger.e('Failed to fetch sheets list', error: e, stackTrace: st);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> readData() async {
    if (_token == null || _sheetId == null) return;

    final data = await _sheetsService.readSheet(_sheetId!, _token!);

    setState(() {
      _data = data;
    });
  }

  Future<void> addItem() async {
    if (_token == null || _sheetId == null) return;

    await _sheetsService.appendRow(
      _sheetId!,
      _token!,
      [itemController.text, qtyController.text, "In Stock"],
    );

    itemController.clear();
    qtyController.clear();

    readData();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = _token != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventory App"),
        actions: [
          if (isLoggedIn)
            TextButton(
              onPressed: _isLoading ? null : logout,
              child: const Text('Sign Out'),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isLoggedIn
                    ? 'Logged in as: ${_authService.currentUser?.email ?? 'Google User'}'
                    : 'Not logged in',
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _isLoading ? null : login,
                child: const Text("Login with Google"),
              ),
              ElevatedButton(
                onPressed: !isLoggedIn || _isLoading ? null : createSheet,
                child: const Text("Create Sheet"),
              ),
              ElevatedButton(
                onPressed: !isLoggedIn || _isLoading ? null : fetchAllSheets,
                child: const Text("Fetch My Sheets"),
              ),
              ElevatedButton(
                onPressed: !isLoggedIn || _sheetId == null || _isLoading
                    ? null
                    : readData,
                child: const Text("Load Data"),
              ),
              if (_sheetId != null) Text('Active Sheet ID: $_sheetId'),
              const SizedBox(height: 12),
              Text(
                'My Sheets',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (_sheets.isEmpty)
                const Text(
                  'No sheets loaded yet. Tap "Fetch My Sheets" to load them.',
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _sheets.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final sheet = _sheets[index];
                    final sheetName =
                        sheet['name']?.toString() ?? 'Untitled Sheet';
                    final sheetId = sheet['id']?.toString() ?? 'Unknown ID';

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.table_chart),
                        title: Text(sheetName),
                        subtitle: Text(sheetId),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 16),
              TextField(
                controller: itemController,
                enabled: isLoggedIn && _sheetId != null && !_isLoading,
                decoration: const InputDecoration(labelText: "Item"),
              ),
              TextField(
                controller: qtyController,
                enabled: isLoggedIn && _sheetId != null && !_isLoading,
                decoration: const InputDecoration(labelText: "Quantity"),
              ),
              ElevatedButton(
                onPressed: !isLoggedIn || _sheetId == null || _isLoading
                    ? null
                    : addItem,
                child: const Text("Add Item"),
              ),
              const SizedBox(height: 20),
              if (_isLoading) const LinearProgressIndicator(),
              const SizedBox(height: 12),
              Text(
                'Current Sheet Rows',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (_data.isEmpty)
                const Text('No rows loaded yet.')
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _data.length,
                  itemBuilder: (context, index) {
                    final row = _data[index];
                    return ListTile(
                      title: Text(row.join(" | ")),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
