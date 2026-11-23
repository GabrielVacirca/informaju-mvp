import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';

void main() {
  test('AppTheme deve definir as cores exatas do Handoff Acesso v1.1.0', () {
    expect(AppTheme.primaryTeal, const Color(0xFF0B6B6B));
    expect(AppTheme.primaryDark, const Color(0xFF084F4F));
    expect(AppTheme.primarySoft, const Color(0xFFE6F3F1));
    expect(AppTheme.coral, const Color(0xFFFF7A5C));
    expect(AppTheme.textDark, const Color(0xFF1F2933));
    expect(AppTheme.textSecondary, const Color(0xFF46534F));
    expect(AppTheme.surface, const Color(0xFFF7FAF9));
    expect(AppTheme.paper, const Color(0xFFFFFFFF));
    expect(AppTheme.divider, const Color(0xFFD7DEDC));
    expect(AppTheme.fieldBorder, const Color(0xFF7B8985));
    expect(AppTheme.neutralSurface, const Color(0xFFF0F3F2));
  });

  test(
    'AppTheme deve definir as cores de alerta de fonte e badges do Handoff',
    () {
      expect(AppTheme.alertBackground, const Color(0xFFFFF0EB));
      expect(AppTheme.alertBorder, const Color(0xFFFF7A5C));
      expect(AppTheme.badgeBackground, const Color(0xFFE6F3F1));
    },
  );

  test(
    'AppTheme lightTheme deve ter alvos mínimos e tipografia acessível 50+',
    () {
      final theme = AppTheme.lightTheme;
      expect(theme.scaffoldBackgroundColor, AppTheme.surface);
      expect(theme.textTheme.headlineLarge?.fontSize, 28.0);
      expect(theme.textTheme.headlineLarge?.fontWeight, FontWeight.bold);
      expect(theme.textTheme.headlineMedium?.fontSize, 24.0);
      expect(theme.textTheme.bodyLarge?.fontSize, 18.0);
      expect(theme.textTheme.bodyMedium?.fontSize, 16.0);
    },
  );

  test(
    'AppTheme deve definir os tokens derivados de alto contraste da Onda 2',
    () {
      expect(AppTheme.alertForeground, const Color(0xFF9A2F19));
      expect(AppTheme.alertOutline, const Color(0xFFC4492E));
    },
  );

  test('AppTheme lightTheme deve definir temas de botoes com alvos acessiveis sem largura infinita fixa', () {
    final theme = AppTheme.lightTheme;
    final elevatedStyle = theme.elevatedButtonTheme.style;
    expect(elevatedStyle?.minimumSize?.resolve({}), const Size(48.0, 56.0));

    final textStyle = theme.textButtonTheme.style;
    expect(textStyle?.minimumSize?.resolve({}), const Size(48.0, 48.0));
    expect(textStyle?.tapTargetSize, MaterialTapTargetSize.padded);
  });

  test('AppTheme deve definir os tokens visuais da Onda 4 (Handoff v0.1.0)', () {
    expect(AppTheme.controlSurface, const Color(0xFFF0F4F8));
    expect(AppTheme.controlBorder, const Color(0xFFCBD5E1));
    expect(AppTheme.badgeNeutralBg, const Color(0xFFF1F5F9));
    expect(AppTheme.badgeNeutralText, const Color(0xFF334155));
    expect(AppTheme.orientacaoBorder, const Color(0xFF0D6E6E));
  });
}
