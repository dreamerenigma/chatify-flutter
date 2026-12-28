import 'package:chatify/common/widgets/animations/scale_on_tap.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class CreatePasswordScreen extends StatefulWidget {
  const CreatePasswordScreen({super.key});

  @override
  State<CreatePasswordScreen> createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  bool get _hasMinLength => _passwordController.text.length >= 8;

  bool get _hasLetterAndDigit {
    final password = _passwordController.text;
    final hasLetter = RegExp(r'[a-zA-Zа-яА-ЯёЁ]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);

    return hasLetter && hasDigit;
  }

  bool get _passwordsMatch {
    return _passwordController.text.isNotEmpty && _confirmPasswordController.text.isNotEmpty && _passwordController.text == _confirmPasswordController.text;
  }

  bool get _isFormValid {
    return _hasMinLength && _hasLetterAndDigit && _passwordsMatch;
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = colorsController.getColor(colorsController.selectedColorScheme.value);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            titleSpacing: 0,
            elevation: 0,
            title: Text('Создать пароль', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPasswordField(
                        hintText: 'Пароль',
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        isVisible: _isPasswordVisible,
                        onVisibilityChanged: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildPasswordField(
                        hintText: 'Введите пароль ещё раз',
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocusNode,
                        isVisible: _isConfirmPasswordVisible,
                        onVisibilityChanged: () {
                          setState(() {
                            _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      _buildRequirement(text: 'Не меньше 8 символов', isCompleted: _hasMinLength),
                      _buildRequirement(text: 'Не меньше одной буквы и 1 цифры', isCompleted: _hasLetterAndDigit),
                      _buildRequirement(text: 'Пароли совпадают', isCompleted: _passwordsMatch),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ScaleOnTap(
                scaleFactor: 0.99,
                onTap: () {},
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isFormValid
                      ? () {
                          FocusScope.of(context).unfocus();
                        }
                      : null,
                    style: ElevatedButton.styleFrom(
                      foregroundColor: ChatifyColors.black.withValues(alpha: 0.15),
                      backgroundColor: primaryColor,
                      disabledBackgroundColor: ChatifyColors.mildNight,
                      disabledForegroundColor: ChatifyColors.white.withAlpha(150),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: Text(
                      'Сохранить',
                      style: TextStyle(color: _isFormValid ? ChatifyColors.black : ChatifyColors.steelGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required String hintText,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isVisible,
    required VoidCallback onVisibilityChanged,
  }) {
    return TextSelectionTheme(
      data: TextSelectionThemeData(
        cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
        selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
        selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: !isVisible,
        onChanged: _onPasswordChanged,
        style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
        decoration: InputDecoration(
          labelText: hintText,
          labelStyle: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          floatingLabelStyle: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
          hintText: focusNode.hasFocus ? null : hintText,
          hintStyle: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          suffixIcon: IconButton(
            onPressed: onVisibilityChanged,
            icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility, size: 21, color: ChatifyColors.darkGrey),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: ChatifyColors.darkGrey.withAlpha(100))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: ChatifyColors.darkGrey.withAlpha(100))),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorsController.getColor(colorsController.selectedColorScheme.value), width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildRequirement({required String text, required bool isCompleted}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(isCompleted ? Icons.check_circle : Icons.radio_button_unchecked, size: 19, color: isCompleted ? ChatifyColors.green : ChatifyColors.darkGrey),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.darkerGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}
