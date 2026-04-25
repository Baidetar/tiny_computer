// main.dart  --  This file is part of tiny_computer.               
                                                                        
// Copyright (C) 2023 Caten Hu                                          
                                                                        
// Tiny Computer is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published    
// by the Free Software Foundation, either version 3 of the License,    
// or any later version.                               
                                                                         
// Tiny Computer is distributed in the hope that it will be useful,          
// but WITHOUT ANY WARRANTY; without even the implied warranty          
// of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.              
// See the GNU General Public License for more details.                 
                                                                     
// You should have received a copy of the GNU General Public License    
// along with this program.  If not, see http://www.gnu.org/licenses/.


import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tiny_computer/l10n/app_localizations.dart';
import 'package:tiny_computer/ui/pages/fast_commands.dart';
import 'package:tiny_computer/ui/pages/info_page.dart';
import 'package:tiny_computer/ui/pages/setting_page.dart';
import 'package:tiny_computer/ui/pages/terminal_page.dart';
import 'package:tiny_computer/ui/widgets/layout_widgets.dart';

import 'package:tiny_computer/workflow.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
        builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
          return MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale.fromSubtags(languageCode: 'zh'), // generic Chinese 'zh'
              Locale.fromSubtags(
                languageCode: 'zh',
                scriptCode: 'Hans',
              ), // generic simplified Chinese 'zh_Hans'
              Locale.fromSubtags(
                languageCode: 'zh',
                scriptCode: 'Hant',
              ), // generic traditional Chinese 'zh_Hant'
              Locale.fromSubtags(
                languageCode: 'zh',
                scriptCode: 'Hans',
                countryCode: 'CN',
              ), // 'zh_Hans_CN'
              Locale.fromSubtags(
                languageCode: 'zh',
                scriptCode: 'Hant',
                countryCode: 'TW',
              ), // 'zh_Hant_TW'
              Locale.fromSubtags(
                languageCode: 'zh',
                scriptCode: 'Hant',
                countryCode: 'HK',
              ), // 'zh_Hant_HK'
            ],
            theme: ThemeData(
              colorScheme: lightDynamic,
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: darkDynamic,
              useMaterial3: true,
            ),
            home: MyHomePage(title: "Tiny Computer"),
          );
        }
    );
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: AspectRatioMax1To1(child:
        Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: FractionallySizedBox(
                widthFactor: 0.4,
                child: Image(
                  image: AssetImage("images/icon.png")
                )
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
              child: ValueListenableBuilder(valueListenable: G.updateText, builder:(context, value, child) {
                return Text(value, textScaler: const TextScaler.linear(2));
              }),
            ),
            const FakeLoadingStatus(),
            const Expanded(child: Padding(padding: EdgeInsets.all(8), child: Card(child: Padding(padding: EdgeInsets.all(8), child: 
              Scrollbar(child:
                SingleChildScrollView(
                  child: InfoPage(openFirstInfo: true)
                )
              )
            ))
            ,))
          ]
        )
      )
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool bannerAdsFailedToLoad = false;
  bool isLoadingComplete = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero,() {
      _initializeWorkflow();
    });
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky, overlays: []);
  }

  Future<void> _initializeWorkflow() async {
    await Workflow.workflow();
    if (mounted) {
      setState(() {
        isLoadingComplete = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    G.homePageStateContext = context;

    return Scaffold(
      appBar: AppBar(
        title: Text(isLoadingComplete ? Util.getCurrentProp("name") : widget.title),
        actions: [
          Visibility(
              visible: isLoadingComplete,
              child: IconButton.filledTonal(
                  onPressed: () {
                    if (G.wasX11Enabled) {
                      Workflow.launchX11();
                    } else if (G.wasAvncEnabled) {
                      Workflow.launchAvnc();
                    } else {
                      Workflow.launchBrowser();
                    }
                  },
                  icon: const Icon(Icons.play_arrow),
                  tooltip: AppLocalizations.of(context)!.enterGUI))
        ],
      ),
      body: isLoadingComplete
          ? ValueListenableBuilder(
              valueListenable: G.pageIndex,
              builder: (context, value, child) {
                return IndexedStack(
                  index: G.pageIndex.value,
                  children: const [
                    TerminalPage(),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: AspectRatioMax1To1(
                        child: Scrollbar(
                          child: SingleChildScrollView(
                            restorationId: "control-scroll",
                            child: Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(16),
                                  child: FractionallySizedBox(
                                    widthFactor: 0.4,
                                    child: Image(image: AssetImage("images/icon.png")),
                                  ),
                                ),
                                FastCommands(),
                                Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Column(
                                        children: [
                                          SettingPage(),
                                          SizedBox.square(dimension: 8),
                                          InfoPage(openFirstInfo: false),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          : const LoadingPage(),
      bottomNavigationBar: ValueListenableBuilder(
        valueListenable: G.pageIndex,
        builder: (context, value, child) {
          return Visibility(
            visible: isLoadingComplete,
            child: NavigationBar(
              selectedIndex: G.pageIndex.value,
              destinations: [
                NavigationDestination(icon: const Icon(Icons.monitor), label: AppLocalizations.of(context)!.terminal),
                NavigationDestination(icon: const Icon(Icons.video_settings), label: AppLocalizations.of(context)!.control),
              ],
              onDestinationSelected: (index) {
                G.pageIndex.value = index;
              },
            ),
          );
        },
      ),
    );
  }
}
