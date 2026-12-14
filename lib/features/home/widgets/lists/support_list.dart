import 'package:material_ui/material_ui.dart';
import '../../../../utils/platforms/platform_utils.dart';
import '../../../bot/models/support_model.dart';
import '../../../bot/widgets/cards/support_card.dart';

class SupportList extends StatefulWidget {
  final SupportAppModel? selectedSupport;
  final List<SupportAppModel> supports;
  final Function(SupportAppModel) onSupportSelected;

  const SupportList({
    super.key,
    this.selectedSupport,
    required this.supports,
    required this.onSupportSelected,
  });

  @override
  State<SupportList> createState() => _SupportListState();
}

class _SupportListState extends State<SupportList> {
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    return widget.supports.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: EdgeInsets.only(bottom: isWindows ? 6 : 0),
          child: Column(
            children: widget.supports.map((support) {
              final isSelected = widget.selectedSupport?.id == support.id;

              return SupportCard(
                support: support,
                onSupportSelected: (_) {
                  widget.onSupportSelected(support);
                },
                isSelected: isSelected,
              );
            }).toList(),
          ),
        );
  }
}
