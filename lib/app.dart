import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/accessibility.dart';
import 'core/app_settings_controller.dart';
import 'core/design_tokens.dart';
import 'core/document_file_service.dart';
import 'features/library/library_controller.dart';
import 'features/shell/app_shell.dart';

class JianxiReaderApp extends StatefulWidget {
  const JianxiReaderApp({super.key, this.documentService});

  final DocumentLibraryService? documentService;

  @override
  State<JianxiReaderApp> createState() => _JianxiReaderAppState();
}

class _JianxiReaderAppState extends State<JianxiReaderApp> {
  bool _initialSettingsApplied = false;
  bool _initialSettingsApplyScheduled = false;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSettingsController>(
          create: (_) => AppSettingsController()..load(),
        ),
        ChangeNotifierProvider<LibraryController>(
          create: (_) => LibraryController(
            documentService: widget.documentService ?? DocumentFileService(),
          )..loadDocuments(),
        ),
      ],
      child:
          Selector<
            AppSettingsController,
            ({bool isLoaded, ThemeMode themeMode, String? appFontFamily})
          >(
            selector: (_, s) => (
              isLoaded: s.isLoaded,
              themeMode: s.themeMode,
              appFontFamily: s.appFontFamilyValue,
            ),
            builder: (context, selection, _) {
              if (selection.isLoaded &&
                  !_initialSettingsApplied &&
                  !_initialSettingsApplyScheduled) {
                _initialSettingsApplyScheduled = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  setState(() {
                    _initialSettingsApplied = true;
                    _initialSettingsApplyScheduled = false;
                  });
                });
              }
              return MaterialApp(
                title: '简兮阅读器',
                debugShowCheckedModeBanner: false,
                locale: const Locale('zh', 'CN'),
                supportedLocales: const [Locale('zh', 'CN')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                theme: AppTheme.light(fontFamily: selection.appFontFamily),
                darkTheme: AppTheme.dark(fontFamily: selection.appFontFamily),
                themeMode: selection.themeMode,
                themeAnimationDuration: _initialSettingsApplied
                    ? AppMotion.normal
                    : Duration.zero,
                themeAnimationCurve: AppMotion.standard,
                builder: (context, child) {
                  final media = MediaQuery.maybeOf(context);
                  final content = child ?? const SizedBox.shrink();
                  if (media == null) return content;
                  return MediaQuery(
                    data: media.copyWith(
                      textScaler: AppAccessibility.clampTextScaler(
                        media.textScaler,
                      ),
                    ),
                    child: content,
                  );
                },
                home: const AppShell(),
              );
            },
          ),
    );
  }
}
