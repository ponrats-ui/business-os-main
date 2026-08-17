import 'package:flutter/material.dart';

import 'src/app/business_os_app.dart';
import 'src/core/database/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.init();
  runApp(const BusinessOsApp());
}
