// Seed script: reads photos/ directory, creates Firestore draft documents,
// and uploads images to Firebase Storage.
//
// Usage (against emulator — starts Auth/Firestore/Storage emulators first):
//   dart run scripts/seed.dart --emulator
//
// Filename convention: Brand_TeaName.jpg or Brand_Series_TeaName.jpg
// Numeric-only filenames (e.g. 1000130331.jpg) are treated as unnamed drafts.
//
// Dependencies (dev_dependencies in pubspec.yaml):
//   http: any

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

// ---------------------------------------------------------------------------
// Config
// ---------------------------------------------------------------------------

const _photosDir = 'photos';
const _projectId = 'tea-maniac';
const _storageBucket = '$_projectId.firebasestorage.app';
// Web API key (client-safe, from firebase_options.dart Android config)
const _webApiKey = 'AIzaSyCvLAuV41y61ev2RJr_hBD5S7slJLq6ZpI';

// Emulator endpoints
const _authEmulatorBase = 'http://127.0.0.1:9099';
const _firestoreEmulatorBase =
    'http://127.0.0.1:8080/v1/projects/$_projectId/databases/(default)/documents';
const _storageEmulatorBase =
    'http://127.0.0.1:9199/v0/b/$_storageBucket/o';

// Production endpoints
const _authProductionBase = 'https://identitytoolkit.googleapis.com/v1';
const _firestoreBase =
    'https://firestore.googleapis.com/v1/projects/$_projectId/databases/(default)/documents';
const _storageBase =
    'https://firebasestorage.googleapis.com/v0/b/$_storageBucket/o';

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

// Usage:
//   dart run scripts/seed.dart --emulator
//   dart run scripts/seed.dart --email seed@tea-maniac.local --password <pwd>
Future<void> main(List<String> args) async {
  final useEmulator = args.contains('--emulator');

  // Parse --email / --password for production mode
  String? email;
  String? password;
  for (var i = 0; i < args.length - 1; i++) {
    if (args[i] == '--email') email = args[i + 1];
    if (args[i] == '--password') password = args[i + 1];
  }

  if (!useEmulator && (email == null || password == null)) {
    stderr.writeln(
      'Production mode requires --email and --password.\n'
      'Usage:\n'
      '  dart run scripts/seed.dart --emulator\n'
      '  dart run scripts/seed.dart --email <e> --password <p>',
    );
    exit(1);
  }

  final firestoreBase = useEmulator ? _firestoreEmulatorBase : _firestoreBase;
  final storageBase = useEmulator ? _storageEmulatorBase : _storageBase;

  print('Tea Maniac Seed Script');
  print('Mode: ${useEmulator ? "Emulator" : "Production"}');
  print('Photos directory: $_photosDir');

  final dir = Directory(_photosDir);
  if (!dir.existsSync()) {
    stderr.writeln('ERROR: Directory "$_photosDir" not found. Run from project root.');
    exit(1);
  }

  String? authToken;
  if (useEmulator) {
    print('\nSetting up emulator admin auth...');
    authToken = await _setupEmulatorAdmin();
  } else {
    print('\nSigning in to production Firebase...');
    authToken = await _signInProduction(email!, password!);
    print('  signed in\n');
  }

  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => _isImage(f.path))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  print('\nFound ${files.length} image files.\n');

  int created = 0;
  int failed = 0;

  for (final file in files) {
    final meta = _parseMeta(file.path);
    print('Processing: ${file.path}');
    print('  name="${meta.name}", brand="${meta.brand}"');

    try {
      final storagePath = 'tea_bags/${meta.docId}/main.jpg';
      final imageUrl = await _uploadImage(
        storageBase: storageBase,
        localFile: file,
        storagePath: storagePath,
        useEmulator: useEmulator,
        authToken: authToken,
      );

      await _createTeaBagDocument(
        firestoreBase: firestoreBase,
        meta: meta,
        imageUrl: imageUrl,
        authToken: authToken,
      );

      print('  ✓ created (doc: ${meta.docId})');
      created++;
    } catch (e) {
      stderr.writeln('  ✗ failed: $e');
      failed++;
    }
  }

  print('\nDone. Created: $created, Failed: $failed');

  print('\nSeeding reference data (brands and tags)...');
  await _seedReferenceData(
    firestoreBase: firestoreBase,
    authToken: authToken,
  );
}

// ---------------------------------------------------------------------------
// Emulator auth setup
// ---------------------------------------------------------------------------

// Creates a seed-admin user in the Auth Emulator, registers them as admin in
// Firestore Emulator (using the emulator's rule-bypass header), and returns
// the ID token to authenticate Storage and Firestore requests.
Future<String> _setupEmulatorAdmin() async {
  // 1. Sign up (or sign in if already exists) in Auth Emulator.
  final signUpUri = Uri.parse(
    '$_authEmulatorBase/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-api-key',
  );
  var resp = await http.post(
    signUpUri,
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'email': 'seed-admin@local.test',
      'password': 'seed-password-42',
      'returnSecureToken': true,
    }),
  );

  // If email already registered, sign in instead.
  if (resp.statusCode != 200) {
    final signInUri = Uri.parse(
      '$_authEmulatorBase/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake-api-key',
    );
    resp = await http.post(
      signInUri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': 'seed-admin@local.test',
        'password': 'seed-password-42',
        'returnSecureToken': true,
      }),
    );
  }

  if (resp.statusCode != 200) {
    throw Exception('Auth Emulator auth failed (${resp.statusCode}): ${resp.body}');
  }

  final data = json.decode(resp.body) as Map<String, dynamic>;
  final uid = data['localId'] as String;
  final idToken = data['idToken'] as String;

  // 2. Create /admins/{uid} document using Firestore Emulator admin bypass.
  //    "Authorization: Bearer owner" bypasses security rules in the emulator.
  final adminUri = Uri.parse(
    '$_firestoreEmulatorBase/admins?documentId=$uid',
  );
  final adminResp = await http.post(
    adminUri,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer owner',
    },
    body: json.encode({
      'fields': {'role': {'stringValue': 'seed-admin'}},
    }),
  );

  if (adminResp.statusCode != 200) {
    throw Exception('Failed to create admin doc (${adminResp.statusCode}): ${adminResp.body}');
  }

  print('  uid: $uid');
  print('  admin doc created\n');
  return idToken;
}

// ---------------------------------------------------------------------------
// Production auth
// ---------------------------------------------------------------------------

Future<String> _signInProduction(String email, String password) async {
  final uri = Uri.parse(
    '$_authProductionBase/accounts:signInWithPassword?key=$_webApiKey',
  );
  final resp = await http.post(
    uri,
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'email': email,
      'password': password,
      'returnSecureToken': true,
    }),
  );

  if (resp.statusCode != 200) {
    throw Exception('Sign-in failed (${resp.statusCode}): ${resp.body}');
  }

  final data = json.decode(resp.body) as Map<String, dynamic>;
  return data['idToken'] as String;
}

// ---------------------------------------------------------------------------
// Filename parsing
// ---------------------------------------------------------------------------

class _TeaMeta {
  final String docId;
  final String name;
  final String brand;
  final String fileName;

  const _TeaMeta({
    required this.docId,
    required this.name,
    required this.brand,
    required this.fileName,
  });
}

_TeaMeta _parseMeta(String filePath) {
  final fileName = filePath.split(Platform.pathSeparator).last;
  final stem = fileName.contains('.') ? fileName.split('.').first : fileName;
  final docId = stem.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '-');

  if (RegExp(r'^\d+$').hasMatch(stem)) {
    return _TeaMeta(docId: docId, name: 'Tea #$stem', brand: '', fileName: fileName);
  }

  final parts = stem.split('_');
  if (parts.length >= 2) {
    return _TeaMeta(
      docId: docId,
      name: parts.sublist(1).join(' '),
      brand: parts[0],
      fileName: fileName,
    );
  }

  return _TeaMeta(docId: docId, name: stem, brand: '', fileName: fileName);
}

// ---------------------------------------------------------------------------
// Storage upload
// ---------------------------------------------------------------------------

Future<String> _uploadImage({
  required String storageBase,
  required File localFile,
  required String storagePath,
  required bool useEmulator,
  String? authToken,
}) async {
  final encodedPath = Uri.encodeComponent(storagePath);
  final uri = Uri.parse('$storageBase/$encodedPath?uploadType=media');

  final bytes = await localFile.readAsBytes();
  final headers = <String, String>{'Content-Type': 'image/jpeg'};
  if (authToken != null) headers['Authorization'] = 'Bearer $authToken';

  final response = await http.post(uri, headers: headers, body: bytes);

  if (response.statusCode != 200) {
    throw HttpException(
      'Storage upload failed (${response.statusCode}): ${response.body}',
    );
  }

  if (useEmulator) {
    return '$storageBase/$encodedPath?alt=media';
  }
  final data = json.decode(response.body) as Map<String, dynamic>;
  final token = (data['downloadTokens'] as String).split(',').first;
  return '$storageBase/$encodedPath?alt=media&token=$token';
}

// ---------------------------------------------------------------------------
// Reference data seeding (brands + tags)
// ---------------------------------------------------------------------------

const _seedBrands = [
  'Dilmah',
  'Twinings',
  'Ahmad Tea',
  'Lipton',
  'Basilur',
  'Greenfield',
];

const _seedTags = [
  'black',
  'green',
  'herbal',
  'oolong',
  'rooibos',
  'white',
  'organic',
  'loose',
];

Future<void> _seedReferenceData({
  required String firestoreBase,
  String? authToken,
}) async {
  final headers = <String, String>{'Content-Type': 'application/json'};
  if (authToken != null) headers['Authorization'] = 'Bearer $authToken';

  // Fetch existing brands
  final brandsResp = await http.get(
    Uri.parse('$firestoreBase/brands'),
    headers: headers,
  );
  final existingBrandNames = <String>{};
  if (brandsResp.statusCode == 200) {
    final body = json.decode(brandsResp.body) as Map<String, dynamic>;
    final docs = (body['documents'] as List<dynamic>?) ?? [];
    for (final doc in docs) {
      final name = (doc as Map<String, dynamic>)['fields']?['name']
          ?['stringValue'] as String?;
      if (name != null) existingBrandNames.add(name);
    }
  }

  for (final brandName in _seedBrands) {
    if (existingBrandNames.contains(brandName)) {
      print('  brand "$brandName" already exists — skipping');
      continue;
    }
    final resp = await http.post(
      Uri.parse('$firestoreBase/brands'),
      headers: headers,
      body: json.encode({
        'fields': {'name': <String, dynamic>{'stringValue': brandName}},
      }),
    );
    if (resp.statusCode == 200) {
      print('  ✓ brand "$brandName" created');
    } else {
      stderr.writeln('  ✗ brand "$brandName" failed (${resp.statusCode}): ${resp.body}');
    }
  }

  // Fetch existing tags
  final tagsResp = await http.get(
    Uri.parse('$firestoreBase/tags'),
    headers: headers,
  );
  final existingTagNames = <String>{};
  if (tagsResp.statusCode == 200) {
    final body = json.decode(tagsResp.body) as Map<String, dynamic>;
    final docs = (body['documents'] as List<dynamic>?) ?? [];
    for (final doc in docs) {
      final name = (doc as Map<String, dynamic>)['fields']?['name']
          ?['stringValue'] as String?;
      if (name != null) existingTagNames.add(name);
    }
  }

  for (final tagName in _seedTags) {
    if (existingTagNames.contains(tagName)) {
      print('  tag "$tagName" already exists — skipping');
      continue;
    }
    final resp = await http.post(
      Uri.parse('$firestoreBase/tags'),
      headers: headers,
      body: json.encode({
        'fields': {'name': <String, dynamic>{'stringValue': tagName}},
      }),
    );
    if (resp.statusCode == 200) {
      print('  ✓ tag "$tagName" created');
    } else {
      stderr.writeln('  ✗ tag "$tagName" failed (${resp.statusCode}): ${resp.body}');
    }
  }
}

// ---------------------------------------------------------------------------
// Firestore document creation
// ---------------------------------------------------------------------------

Future<void> _createTeaBagDocument({
  required String firestoreBase,
  required _TeaMeta meta,
  required String imageUrl,
  String? authToken,
}) async {
  final uri = Uri.parse('$firestoreBase/tea_bags?documentId=${meta.docId}');

  final now = DateTime.now().toUtc().toIso8601String();
  final headers = <String, String>{'Content-Type': 'application/json'};
  if (authToken != null) headers['Authorization'] = 'Bearer $authToken';

  final body = json.encode({
    'fields': {
      'name': {'stringValue': meta.name},
      'brand': {'stringValue': meta.brand},
      'teaType': {'stringValue': 'unknown'},
      'variety': {'stringValue': ''},
      'country': {'stringValue': ''},
      'imageUrl': {'stringValue': imageUrl},
      'quantity': {'integerValue': 1},
      'tags': {'arrayValue': {'values': []}},
      'notes': {'stringValue': ''},
      'ratings': {'mapValue': {'fields': {}}},
      'status': {'stringValue': 'owned'},
      'searchTokens': {
        'arrayValue': {
          'values': _buildSearchTokens(meta.name, meta.brand)
              .map((t) => {'stringValue': t})
              .toList(),
        },
      },
      'createdAt': {'timestampValue': now},
      'updatedAt': {'timestampValue': now},
      'createdBy': {'stringValue': 'seed-script'},
      'isDraft': {'booleanValue': true},
    },
  });

  final response = await http.post(uri, headers: headers, body: body);

  if (response.statusCode != 200) {
    throw HttpException(
      'Firestore create failed (${response.statusCode}): ${response.body}',
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

bool _isImage(String path) {
  final lower = path.toLowerCase();
  return lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.webp');
}

List<String> _buildSearchTokens(String name, String brand) {
  final tokens = <String>{};
  for (final word in '$name $brand'.toLowerCase().split(RegExp(r'\s+'))) {
    if (word.length > 1) tokens.add(word);
  }
  return tokens.toList();
}
