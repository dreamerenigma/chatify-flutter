import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getxify/getxify.dart';
import '../../../utils/constants/app_keys.dart';
import '../models/mini_apps_model.dart';
import '../../../core/enums/mini_app_status_type.dart';

class MiniAppController extends GetxController {
  MiniAppController({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final RxList<MiniAppsModel> apps = <MiniAppsModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'all'.obs;
  final Rxn<MiniAppsModel> selectedApp = Rxn<MiniAppsModel>();

  List<MiniAppsModel> get filteredApps {
    final query = searchQuery.value.trim().toLowerCase();
    final category = selectedCategory.value;

    return apps.where((app) {
      final matchesCategory = category == 'all' || app.category == category;

      final matchesQuery = query.isEmpty ||
        app.name.toLowerCase().contains(query) ||
        app.description.toLowerCase().contains(query) ||
        (app.shortDescription ?? '').toLowerCase().contains(query) ||
        app.tags.any((tag) => tag.toLowerCase().contains(query));

      return matchesCategory && matchesQuery;
    }).toList()
      ..sort((a, b) {
        final featured = (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0);

        if (featured != 0) return featured;

        return a.sortOrder.compareTo(b.sortOrder);
      });
  }

  List<MiniAppsModel> get featuredApps => apps.where((app) => app.isFeatured).toList();

  List<String> get categories {
    final result = apps.map((app) => app.category).toSet().toList()..sort();

    return ['all', ...result];
  }

  @override
  void onInit() {
    super.onInit();
    loadApps();
  }

  Future<void> loadApps({bool refresh = false}) async {
    if (refresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }

    errorMessage.value = '';

    try {
      final snapshot = await _firestore.collection(AppKeys.collection).where('status', isEqualTo: MiniAppStatusType.published.name).where('isPublic', isEqualTo: true).get();

      final result = snapshot.docs.map((doc) {
        final data = _normalizeFirestoreData(doc.data());

        return MiniAppsModel.fromJson({...data, 'id': doc.id});
      }).toList()
        ..sort((a, b) {
          final featured = (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0);

          if (featured != 0) return featured;

          return a.sortOrder.compareTo(b.sortOrder);
        });

      apps.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Не удалось загрузить мини-приложения.';
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> refreshApps() => loadApps(refresh: true);

  void search(String value) {
    searchQuery.value = value;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  MiniAppsModel? getById(String id) {
    for (final app in apps) {
      if (app.id == id) return app;
    }
    return null;
  }

  MiniAppsModel? getBySlug(String slug) {
    for (final app in apps) {
      if (app.slug == slug) return app;
    }
    return null;
  }

  Future<MiniAppsModel?> fetchById(String id) async {
    try {
      final doc =
      await _firestore.collection(AppKeys.collection).doc(id).get();

      if (!doc.exists || doc.data() == null) return null;

      final data = _normalizeFirestoreData(doc.data()!);
      final app = MiniAppsModel.fromJson({...data, 'id': doc.id});

      selectedApp.value = app;
      return app;
    } catch (_) {
      errorMessage.value = 'Не удалось загрузить мини-приложение.';
      return null;
    }
  }

  Map<String, dynamic> _normalizeFirestoreData(Map<String, dynamic> source) {
    final result = Map<String, dynamic>.from(source);

    for (final key in ['createdAt', 'updatedAt', 'publishedAt']) {
      final value = result[key];

      if (value is Timestamp) {
        result[key] = value.toDate().toUtc().toIso8601String();
      }
    }

    return result;
  }
}

