import 'package:material_ui/material_ui.dart';
import '../../../chat/models/user_model.dart';
import '../../models/blocked_user_model.dart';
import '../cards/blocked_user_card.dart';

class BlockedUserList extends StatelessWidget {
  final List<BlockedUserModel> blockedUser;
  final UserModel user;

  const BlockedUserList({
    super.key,
    required this.blockedUser,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * .01),
      child: Column(
        children: blockedUser.map((group) {
          return BlockedUserCard(user: user);
        }).toList(),
      ),
    );
  }
}
