import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:getxify/getxify.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/devices/device_utility.dart';
import '../../../../utils/popups/dialogs.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../../utils/widgets/texts/highlighted_text.dart';

class InviteUserCard extends StatefulWidget {
  final Contact contact;
  final String searchQuery;
  final Function(Contact) onContactSelected;
  final VoidCallback onInvite;

  const InviteUserCard({
    super.key,
    required this.contact,
    this.searchQuery = '',
    required this.onContactSelected,
    required this.onInvite,
  });

  @override
  State<InviteUserCard> createState() => InviteUserCardState();
}

class InviteUserCardState extends State<InviteUserCard> {
  bool isSelected = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: isSelected ? 4 : 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: isSelected ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()) : null,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        borderRadius: BorderRadius.circular(15),
        splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
        onLongPress: () {
          setState(() {
            isSelected = !isSelected;
            if (isSelected) {
              widget.onContactSelected(widget.contact);
            }
          });
        },
        child: Ink(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.grey),
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            borderRadius: BorderRadius.circular(15),
            splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
            onTap: () async {
              await _showLoadingAndSendInvite(context, widget.contact);
              setState(() {
                isSelected = !isSelected;
                if (isSelected) {
                  widget.onContactSelected(widget.contact);
                }
              });
            },
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: DeviceUtils.getScreenHeight(context) * .055,
                    height: DeviceUtils.getScreenHeight(context) * .055,
                    decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey, borderRadius: BorderRadius.circular(DeviceUtils.getScreenHeight(context) * .03)),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(ChatifyVectors.profile, width: DeviceUtils.getScreenHeight(context) * .055, height: DeviceUtils.getScreenHeight(context) * .055),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HighlightedText(
                          text: widget.contact.displayName ?? '',
                          query: widget.searchQuery,
                          style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, overflow: TextOverflow.ellipsis),
                        ),
                        Text(widget.contact.phones.isNotEmpty ? widget.contact.phones.first.number : S.of(context).noPhone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _showLoadingAndSendInvite(context, widget.contact),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.transparent),
                      overlayColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.pressed)) {
                          return colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.2 * 255).toInt());
                        }
                        return ChatifyColors.transparent;
                      }),
                      foregroundColor: WidgetStateProperty.all(colorsController.getColor(colorsController.selectedColorScheme.value)),
                      shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                      padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                    ),
                    child: Text(S.of(context).invite, style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showLoadingAndSendInvite(BuildContext context, Contact contact) async {
    await Dialogs.showCustomDialog(context: context, message: S.of(context).loading, duration: const Duration(seconds: 2));
    _sendInvite(contact);
  }

  Future<void> _sendInvite(Contact contact) async {
    final phoneNumber = contact.phones.isNotEmpty ? contact.phones.first.number : null;

    if (phoneNumber != null) {
      final intent = AndroidIntent(
        action: 'android.intent.action.VIEW',
        data: 'sms:$phoneNumber',
        arguments: {
          'sms_body': 'Привет! Приглашаю тебя присоединиться к нашему чату!',
        },
      );

      try {
        await intent.launch();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).unableOpenMessagesApp)));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).contactContainPhoneNumber)));
    }
  }
}

