import 'package:getxify/getxify.dart';
import '../models/group_model.dart';

class CurrentGroupController extends GetxController {
  final Rxn<GroupModel> _currentGroup = Rxn<GroupModel>();

  GroupModel? get currentGroup => _currentGroup.value;

  void setGroup(GroupModel group) {
    _currentGroup.value = group;
  }

  void clearGroup() {
    _currentGroup.value = null;
  }
}

