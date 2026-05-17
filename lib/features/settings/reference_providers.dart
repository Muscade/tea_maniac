import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/brand.dart';
import '../../models/tag.dart';
import '../../services/brand_service.dart';
import '../../services/tag_service.dart';

final brandsProvider = StreamProvider<List<Brand>>(
  (ref) => ref.watch(brandServiceProvider).getAll(),
);

final tagsProvider = StreamProvider<List<Tag>>(
  (ref) => ref.watch(tagServiceProvider).getAll(),
);
