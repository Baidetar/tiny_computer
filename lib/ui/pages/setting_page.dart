import 'dart:math';

import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:tiny_computer/l10n/app_localizations.dart';
import 'package:tiny_computer/workflow.dart';

import 'package:avnc_flutter/avnc_flutter.dart';
import 'package:x11_flutter/x11_flutter.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final List<bool> _expandState = [false, false, false, false, false, false, false];

  double _avncScaleFactor = Util.getGlobal('avncScaleFactor') as double;

  @override
  Widget build(BuildContext context) {
    return ExpansionPanelList(
      elevation: 1,
      expandedHeaderPadding: const EdgeInsets.all(0),
      expansionCallback: (panelIndex, isExpanded) {
        setState(() {
          _expandState[panelIndex] = isExpanded;
        });
      },
      children: [
        ExpansionPanel(
          isExpanded: _expandState[0],
          headerBuilder: ((context, isExpanded) {
            return ListTile(
              title: Text(AppLocalizations.of(context)!.advancedSettings),
              subtitle: Text(AppLocalizations.of(context)!.restartAfterChange),
            );
          }),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: [
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.resetStartupCommand),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text(AppLocalizations.of(context)!.attention),
                              content: Text(AppLocalizations.of(context)!.confirmResetCommand),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: Text(AppLocalizations.of(context)!.cancel),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    await Util.setCurrentProp(
                                      'boot',
                                      Workflow.defaultBootForLocale(
                                        Localizations.localeOf(context).languageCode == 'zh',
                                      ),
                                    );
                                    G.bootTextChange.value = !G.bootTextChange.value;
                                    if (!context.mounted) return;
                                    Navigator.of(context).pop();
                                  },
                                  child: Text(AppLocalizations.of(context)!.yes),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.signal9ErrorPage),
                      onPressed: () async {
                        await D.androidChannel.invokeMethod('launchSignal9Page', {});
                      },
                    ),
                  ],
                ),
                const SizedBox.square(dimension: 8),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getCurrentProp('name'),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.containerName,
                  ),
                  onChanged: (value) async {
                    await Util.setCurrentProp('name', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
                ValueListenableBuilder(
                  valueListenable: G.bootTextChange,
                  builder: (context, v, child) {
                    return TextFormField(
                      maxLines: null,
                      initialValue: Util.getCurrentProp('boot'),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: AppLocalizations.of(context)!.startupCommand,
                      ),
                      onChanged: (value) async {
                        await Util.setCurrentProp('boot', value);
                      },
                    );
                  },
                ),
                const SizedBox.square(dimension: 8),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getCurrentProp('vnc'),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.vncStartupCommand,
                  ),
                  onChanged: (value) async {
                    await Util.setCurrentProp('vnc', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
                const Divider(height: 2, indent: 8, endIndent: 8),
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.shareUsageHint),
                const SizedBox.square(dimension: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: [
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.copyShareLink),
                      onPressed: () async {
                        final String? ip = await NetworkInfo().getWifiIP();
                        if (!context.mounted) return;
                        if (G.wasX11Enabled) {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(AppLocalizations.of(context)!.x11InvalidHint)),
                          );
                          return;
                        }
                        if (ip == null) {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(AppLocalizations.of(context)!.cannotGetIpAddress)),
                          );
                          return;
                        }
                        FlutterClipboard.copy(
                          (Util.getCurrentProp('vncUrl') as String)
                              .replaceAll(RegExp.escape('localhost'), ip),
                        ).then((value) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(AppLocalizations.of(context)!.shareLinkCopied)),
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox.square(dimension: 16),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getCurrentProp('vncUrl'),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.webRedirectUrl,
                  ),
                  onChanged: (value) async {
                    await Util.setCurrentProp('vncUrl', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getCurrentProp('vncUri'),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.vncLink,
                  ),
                  onChanged: (value) async {
                    await Util.setCurrentProp('vncUri', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
              ],
            ),
          ),
        ),
        ExpansionPanel(
          isExpanded: _expandState[1],
          headerBuilder: ((context, isExpanded) {
            return ListTile(
              title: Text(AppLocalizations.of(context)!.globalSettings),
              subtitle: Text(AppLocalizations.of(context)!.enableTerminalEditing),
            );
          }),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextFormField(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  initialValue: (Util.getGlobal('termMaxLines') as int).toString(),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.terminalMaxLines,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    return Util.validateBetween(value, 1024, 2147483647, () async {
                      await G.prefs.setInt('termMaxLines', int.parse(value!));
                    });
                  },
                ),
                const SizedBox.square(dimension: 16),
                TextFormField(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  initialValue: (Util.getGlobal('defaultAudioPort') as int).toString(),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.pulseaudioPort,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    return Util.validateBetween(value, 0, 65535, () async {
                      await G.prefs.setInt('defaultAudioPort', int.parse(value!));
                    });
                  },
                ),
                const SizedBox.square(dimension: 16),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.enableTerminal),
                  value: Util.getGlobal('isTerminalWriteEnabled') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('isTerminalWriteEnabled', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.enableTerminalKeypad),
                  value: Util.getGlobal('isTerminalCommandsEnabled') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('isTerminalCommandsEnabled', value);
                    setState(() {
                      G.terminalPageChange.value = !G.terminalPageChange.value;
                    });
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.terminalStickyKeys),
                  value: Util.getGlobal('isStickyKey') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('isStickyKey', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.keepScreenOn),
                  value: Util.getGlobal('wakelock') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('wakelock', value);
                    WakelockPlus.toggle(enable: value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                const Divider(height: 2, indent: 8, endIndent: 8),
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.restartRequiredHint),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.startWithGUI),
                  value: Util.getGlobal('autoLaunchVnc') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('autoLaunchVnc', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.reinstallBootPackage),
                  value: Util.getGlobal('reinstallBootstrap') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('reinstallBootstrap', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.getifaddrsBridge),
                  subtitle: Text(AppLocalizations.of(context)!.fixGetifaddrsPermission),
                  value: Util.getGlobal('getifaddrsBridge') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('getifaddrsBridge', value);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ),
        ExpansionPanel(
          isExpanded: _expandState[2],
          headerBuilder: ((context, isExpanded) {
            return ListTile(title: Text(AppLocalizations.of(context)!.displaySettings));
          }),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.hidpiAdvantages),
                const SizedBox.square(dimension: 16),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getGlobal('defaultHidpiOpt') as String,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.hidpiEnvVar,
                  ),
                  onChanged: (value) async {
                    await G.prefs.setString('defaultHidpiOpt', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.hidpiSupport),
                  subtitle: Text(AppLocalizations.of(context)!.applyOnNextLaunch),
                  value: Util.getGlobal('isHidpiEnabled') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('isHidpiEnabled', value);
                    _avncScaleFactor += value ? 0.5 : -0.5;
                    _avncScaleFactor = _avncScaleFactor.clamp(-1, 1);
                    G.prefs.setDouble('avncScaleFactor', _avncScaleFactor);
                    X11Flutter.setX11ScaleFactor(value ? 0.5 : 2.0);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 16),
                const Divider(height: 2, indent: 8, endIndent: 8),
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.avncAdvantages),
                const SizedBox.square(dimension: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: [
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.avncSettings),
                      onPressed: () async {
                        await AvncFlutter.launchPrefsPage();
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.aboutAVNC),
                      onPressed: () async {
                        await AvncFlutter.launchAboutPage();
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      onPressed: Util.getGlobal('avncResizeDesktop') as bool
                          ? null
                          : () async {
                              final Size s = WidgetsBinding.instance.platformDispatcher.views.first.physicalSize;
                              final double w0 = max(s.width, s.height);
                              final double h0 = min(s.width, s.height);
                              String w = (w0 * 0.75).round().toString();
                              String h = (h0 * 0.75).round().toString();
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: Text(AppLocalizations.of(context)!.resolutionSettings),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        children: [
                                          Text('${AppLocalizations.of(context)!.deviceScreenResolution} ${w0.round()}x${h0.round()}'),
                                          const SizedBox.square(dimension: 8),
                                          TextFormField(
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            initialValue: w,
                                            decoration: InputDecoration(
                                              border: OutlineInputBorder(),
                                              labelText: AppLocalizations.of(context)!.width,
                                            ),
                                            keyboardType: TextInputType.number,
                                            validator: (value) {
                                              return Util.validateBetween(value, 200, 7680, () {
                                                w = value!;
                                              });
                                            },
                                          ),
                                          const SizedBox.square(dimension: 8),
                                          TextFormField(
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            initialValue: h,
                                            decoration: InputDecoration(
                                              border: OutlineInputBorder(),
                                              labelText: AppLocalizations.of(context)!.height,
                                            ),
                                            keyboardType: TextInputType.number,
                                            validator: (value) {
                                              return Util.validateBetween(value, 200, 7680, () {
                                                h = value!;
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: Text(AppLocalizations.of(context)!.cancel),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          Util.termWrite(
                                            'sed -i -E "s@(geometry)=.*@\\1=${w}x$h@" /etc/tigervnc/vncserver-config-tmoe\n'
                                            'sed -i -E "s@^(VNC_RESOLUTION)=.*@\\1=${w}x$h@" \$(command -v startvnc)',
                                          );
                                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('${w}x$h. ${AppLocalizations.of(context)!.applyOnNextLaunch}')),
                                          );
                                          if (!context.mounted) return;
                                          Navigator.of(context).pop();
                                        },
                                        child: Text(AppLocalizations.of(context)!.save),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                      child: Text(AppLocalizations.of(context)!.avncResolution),
                    ),
                  ],
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.useAVNCByDefault),
                  subtitle: Text(AppLocalizations.of(context)!.applyOnNextLaunch),
                  value: Util.getGlobal('useAvnc') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('useAvnc', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.avncScreenResize),
                  value: Util.getGlobal('avncResizeDesktop') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('avncResizeDesktop', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                ListTile(
                  title: Text(AppLocalizations.of(context)!.avncResizeFactor),
                  onTap: () {},
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8),
                      Text('${AppLocalizations.of(context)!.avncResizeFactorValue} ${pow(4, _avncScaleFactor).toStringAsFixed(2)}x'),
                      SizedBox(height: 12),
                      Slider(
                        value: _avncScaleFactor,
                        min: -1,
                        max: 1,
                        divisions: 96,
                        onChangeEnd: (double value) {
                          G.prefs.setDouble('avncScaleFactor', value);
                        },
                        onChanged: Util.getGlobal('avncResizeDesktop') as bool
                            ? (double value) {
                                _avncScaleFactor = value;
                                setState(() {});
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox.square(dimension: 16),
                const Divider(height: 2, indent: 8, endIndent: 8),
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.termuxX11Advantages),
                const SizedBox.square(dimension: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: [
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.termuxX11Preferences),
                      onPressed: () async {
                        await X11Flutter.launchX11PrefsPage();
                      },
                    ),
                  ],
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.useTermuxX11ByDefault),
                  subtitle: Text(AppLocalizations.of(context)!.disableVNC),
                  value: Util.getGlobal('useX11') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('useX11', value);
                    if (!value && Util.getGlobal('dri3')) {
                      G.prefs.setBool('dri3', false);
                    }
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 16),
              ],
            ),
          ),
        ),
        ExpansionPanel(
          isExpanded: _expandState[3],
          headerBuilder: ((context, isExpanded) {
            return ListTile(title: Text(AppLocalizations.of(context)!.fileAccess));
          }),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(AppLocalizations.of(context)!.fileAccessHint),
                const SizedBox.square(dimension: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: [
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.requestStoragePermission),
                      onPressed: () {
                        Permission.storage.request();
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.requestAllFilesAccess),
                      onPressed: () {
                        Permission.manageExternalStorage.request();
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.fileAccessGuide),
                      onPressed: () {
                        launchUrl(
                          Uri.parse('https://gitee.com/caten/tc-hints/blob/master/pool/fileaccess.md'),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox.square(dimension: 16),
              ],
            ),
          ),
        ),
        ExpansionPanel(
          isExpanded: _expandState[4],
          headerBuilder: ((context, isExpanded) {
            return ListTile(
              title: Text(AppLocalizations.of(context)!.graphicsAcceleration),
              subtitle: Text(AppLocalizations.of(context)!.experimentalFeature),
            );
          }),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(AppLocalizations.of(context)!.graphicsAccelerationHint),
                const SizedBox.square(dimension: 16),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getGlobal('defaultVirglCommand') as String,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.virglServerParams,
                  ),
                  onChanged: (value) async {
                    await G.prefs.setString('defaultVirglCommand', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getGlobal('defaultVirglOpt') as String,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.virglEnvVar,
                  ),
                  onChanged: (value) async {
                    await G.prefs.setString('defaultVirglOpt', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.enableVirgl),
                  subtitle: Text(AppLocalizations.of(context)!.applyOnNextLaunch),
                  value: Util.getGlobal('virgl') as bool,
                  onChanged: (value) {
                    G.prefs.setBool('virgl', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 16),
                const Divider(height: 2, indent: 8, endIndent: 8),
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.turnipAdvantages),
                const SizedBox.square(dimension: 8),
                TextFormField(
                  maxLines: null,
                  initialValue: Util.getGlobal('defaultTurnipOpt') as String,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: AppLocalizations.of(context)!.turnipEnvVar,
                  ),
                  onChanged: (value) async {
                    await G.prefs.setString('defaultTurnipOpt', value);
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.enableTurnipZink),
                  subtitle: Text(AppLocalizations.of(context)!.applyOnNextLaunch),
                  value: Util.getGlobal('turnip') as bool,
                  onChanged: (value) async {
                    G.prefs.setBool('turnip', value);
                    if (!value && Util.getGlobal('dri3')) {
                      G.prefs.setBool('dri3', false);
                    }
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.enableDRI3),
                  subtitle: Text(AppLocalizations.of(context)!.applyOnNextLaunch),
                  value: Util.getGlobal('dri3') as bool,
                  onChanged: (value) async {
                    if (value && !(Util.getGlobal('turnip') && Util.getGlobal('useX11'))) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppLocalizations.of(context)!.dri3Requirement)),
                      );
                      return;
                    }
                    G.prefs.setBool('dri3', value);
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 16),
              ],
            ),
          ),
        ),
        ExpansionPanel(
          isExpanded: _expandState[5],
          headerBuilder: ((context, isExpanded) {
            return ListTile(
              title: Text(AppLocalizations.of(context)!.windowsAppSupport),
              subtitle: Text(AppLocalizations.of(context)!.experimentalFeature),
            );
          }),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(AppLocalizations.of(context)!.hangoverDescription),
                const SizedBox.square(dimension: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: [
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text('${AppLocalizations.of(context)!.installHangoverStable}（11.0）'),
                      onPressed: () async {
                        Util.termWrite('bash ~/.local/share/tiny/extra/install-hangover-stable');
                        G.pageIndex.value = 0;
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.installHangoverLatest),
                      onPressed: () async {
                        Util.termWrite('bash ~/.local/share/tiny/extra/install-hangover');
                        G.pageIndex.value = 0;
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.uninstallHangover),
                      onPressed: () async {
                        Util.termWrite('sudo apt autoremove --purge -y hangover*');
                        G.pageIndex.value = 0;
                      },
                    ),
                    OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(AppLocalizations.of(context)!.clearWineData),
                      onPressed: () async {
                        Util.termWrite('rm -rf ~/.wine');
                        G.pageIndex.value = 0;
                      },
                    ),
                  ],
                ),
                const SizedBox.square(dimension: 16),
                const Divider(height: 2, indent: 8, endIndent: 8),
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.wineCommandsHint),
                const SizedBox.square(dimension: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: (Localizations.localeOf(context).languageCode == 'zh'
                          ? D.wineCommands
                          : D.wineCommands4En)
                      .asMap()
                      .entries
                      .map<Widget>((e) {
                    return OutlinedButton(
                      style: D.commandButtonStyle,
                      child: Text(e.value['name']!),
                      onPressed: () {
                        Util.termWrite('${e.value['command']!} &');
                        G.pageIndex.value = 0;
                      },
                    );
                  }).toList(),
                ),
                const SizedBox.square(dimension: 16),
                const Divider(height: 2, indent: 8, endIndent: 8),
                const SizedBox.square(dimension: 16),
                Text(AppLocalizations.of(context)!.restartRequiredHint),
                const SizedBox.square(dimension: 8),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.switchToJapanese),
                  subtitle: const Text('システムを日本語に切り替える'),
                  value: Util.getGlobal('isJpEnabled') as bool,
                  onChanged: (value) async {
                    if (value) {
                      Util.termWrite('sudo localedef -c -i ja_JP -f UTF-8 ja_JP.UTF-8');
                      G.pageIndex.value = 0;
                    }
                    G.prefs.setBool('isJpEnabled', value);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ),
        ExpansionPanel(
          isExpanded: _expandState[6],
          headerBuilder: ((context, isExpanded) {
            return ListTile(
              title: Text(AppLocalizations.of(context)!.microphoneSupport),
              subtitle: Text(AppLocalizations.of(context)!.experimentalFeature),
            );
          }),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const SizedBox.square(dimension: 16),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.startStreaming),
                  value: G.isStreaming,
                  onChanged: (value) async {
                    if (value) {
                      await Permission.microphone.request();
                      if (await Permission.microphone.isGranted) {
                        String path = '/tmp/android_audio';
                        D.androidChannel.invokeMethod('startStreaming', {
                          'path': '${G.dataPath}/containers/${G.currentContainer}$path'
                        });
                        Util.termWrite(
                          'pactl load-module module-null-sink sink_name=AndroidSink sink_properties=device.description="Android_Audio_Stream"\n'
                          'pactl load-module module-remap-source master=AndroidSink.monitor source_name=AndroidMic source_properties=device.description="Android_Virtual_Mic"\n'
                          'pkill -f tiny_virtual_mic\n'
                          'tiny_virtual_mic $path AndroidSink &',
                        );
                        G.pageIndex.value = 0;
                      }
                    } else {
                      Util.termWrite(
                        'pactl list short modules | grep "Android" | cut -f1 | xargs -L1 pactl unload-module\n'
                        'pkill -f tiny_virtual_mic',
                      );
                      G.pageIndex.value = 0;
                      D.androidChannel.invokeMethod('stopStreaming', {});
                    }
                    G.isStreaming = value;
                    setState(() {});
                  },
                ),
                const SizedBox.square(dimension: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
