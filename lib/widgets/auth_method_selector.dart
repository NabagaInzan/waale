import 'package:flutter/material.dart';
import 'package:traning_app/services/theme/auth_theme.dart';

/// Widget permettant de basculer entre l'authentification par email et par téléphone
class AuthMethodSelector extends StatelessWidget {
  final bool isEmailSelected;
  final Function(bool) onSelectionChanged;

  const AuthMethodSelector({
    Key? key,
    required this.isEmailSelected,
    required this.onSelectionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          // Option Email
          Expanded(
            child: GestureDetector(
              onTap: () => onSelectionChanged(true),
              child: Container(
                decoration: AuthTheme.sliderDecoration(isEmailSelected),
                child: Center(
                  child: Text(
                    'Email',
                    style: AuthTheme.sliderTextStyle(isEmailSelected),
                  ),
                ),
              ),
            ),
          ),
          // Option Téléphone
          Expanded(
            child: GestureDetector(
              onTap: () => onSelectionChanged(false),
              child: Container(
                decoration: AuthTheme.sliderDecoration(!isEmailSelected),
                child: Center(
                  child: Text(
                    'Téléphone',
                    style: AuthTheme.sliderTextStyle(!isEmailSelected),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
