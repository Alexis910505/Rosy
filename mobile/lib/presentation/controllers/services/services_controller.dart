import 'package:get/get.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../data/models/service/service.dart';
import '../../../core/services/error_handler.dart';

class ServicesController extends GetxController {
  final ServiceRepository _repository = Get.find();

  final RxList<Service> services = <Service>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString selectedCategory = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  Future<void> loadServices({String? category}) async {
    try {
      isLoading.value = true;
      error.value = '';
      services.value = await _repository.getServices(category: category);
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> filterByCategory(String? category) async {
    selectedCategory.value = category ?? '';
    await loadServices(category: category);
  }
}

