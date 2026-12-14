import 'package:getxify/getxify.dart';

class ExpandController extends GetxController {
  var isExpanded = false.obs;

  void toggle() {
    isExpanded.value = !isExpanded.value;
  }
}
