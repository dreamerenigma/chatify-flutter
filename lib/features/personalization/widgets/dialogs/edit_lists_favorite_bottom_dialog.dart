import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../api/apis.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../screens/lists/add_to_list_screen.dart';

void showEditListsFavoriteBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    isScrollControlled: true,
    builder: (context) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 25),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(S.of(context).editingFavorites, style: TextStyle(fontSize: ChatifySizes.fontSizeBg, fontWeight: FontWeight.w400)),
                IconButton(
                  icon: const Icon(Icons.check_rounded, size: 25),
                  onPressed: () => {
                    Navigator.pop(context),
                  }
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                S.of(context).usePencilChangeListsChats,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.buttonSecondary, fontWeight: FontWeight.w400),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(S.of(context).includedInList, style: TextStyle(color: ChatifyColors.buttonSecondary, fontWeight: FontWeight.w400)),
            ),
            const SizedBox(height: 4),
            Material(
              color: ChatifyColors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(context, createPageRoute(AddToListScreen(user: APIs.me)));
                },
                hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey : ChatifyColors.grey,
                highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey : ChatifyColors.grey,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: context.isDarkMode ? ChatifyColors.popupColorDark : ChatifyColors.darkerGrey,
                        child: Icon(Icons.add_rounded, size: 25, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black),
                      ),
                      const SizedBox(width: 16),
                      Text(S.of(context).addPeopleOrGroups, style: TextStyle(fontSize: ChatifySizes.fontSizeMd)),
                      const Divider(height: 0, thickness: 1),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25, vertical: 14),
              child: Text(
                S.of(context).editFavoritesChangeOrderFavorites,
                textAlign: TextAlign.center,
                style: TextStyle(color: ChatifyColors.buttonSecondary, fontSize: 13, fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

