// Tela inicial do sinosDesk: tudo centralizado, no visual do sistema da Sinos Service.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/formatter/id_formatter.dart';
import 'package:flutter_hbb/desktop/pages/connection_page.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

const _navy = Color(0xFF0B1F3C);
const _blue = Color(0xFF0A84FF);
const _blueDark = Color(0xFF0262C9);
const _page = Color(0xFFF4F7FC);
const _border = Color(0xFFCDD8E8);
const _width = 580.0;

const _blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_blue, _blueDark]);

class SinosHome extends StatefulWidget {
  const SinosHome({Key? key, required this.helpCards}) : super(key: key);

  final Widget helpCards;

  @override
  State<SinosHome> createState() => _SinosHomeState();
}

class _SinosHomeState extends State<SinosHome> with WindowListener {
  final _idController = IDTextEditingController();

  @override
  void initState() {
    super.initState();
    Get.put<IDTextEditingController>(_idController);
    windowManager.addListener(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final lastRemoteId = await bind.mainGetLastRemoteId();
      if (mounted && _idController.text.isEmpty) {
        _idController.id = lastRemoteId;
      }
    });
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    if (Get.isRegistered<IDTextEditingController>()) {
      Get.delete<IDTextEditingController>();
    }
    _idController.dispose();
    super.dispose();
  }

  @override
  void onWindowClose() {
    super.onWindowClose();
    bind.mainOnMainWindowClose();
  }

  void _connect() => connect(context, _idController.id);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: MyTheme.lightTheme,
      child: Material(
        color: _page,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Stack(
                  children: [
                    const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 176,
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                          _navy,
                          Color(0xFF0B3A78),
                          Color(0xFF0872E8)
                        ])))),
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [
                          const SizedBox(height: 18),
                          Image.asset('assets/logo_dark.png',
                              width: 250, height: 80, fit: BoxFit.contain),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints:
                                const BoxConstraints(maxWidth: _width),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildIdCard(),
                                  const SizedBox(height: 14),
                                  _buildConnectCard(),
                                  widget.helpCards,
                                  const SizedBox(height: 14),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: _border),
            const ColoredBox(
              color: Colors.white,
              child: OnlineStatusWidget(hideServerTip: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdCard() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: _blueGradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(
              color: Color(0x59034696), blurRadius: 24, offset: Offset(0, 10))
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -22,
            bottom: -22,
            child: Icon(Icons.desktop_windows_outlined,
                size: 128, color: Colors.white.withOpacity(0.12)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: SizedBox(
              width: double.infinity,
              child: Consumer<ServerModel>(
                builder: (context, model, child) => _buildIdContent(model),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdContent(ServerModel model) {
    const white = TextStyle(color: Colors.white);
    // Vazio no modo padrão (aceitar por clique); aparece se escolherem senha.
    final showPassword = model.approveMode != 'click' &&
        model.verificationMethod != kUsePermanentPassword;
    void copy(String text) {
      Clipboard.setData(ClipboardData(text: text));
      showToast(translate("Copied"));
    }

    return Column(
      children: [
        Text('SEU ID',
            style: white.copyWith(
                fontSize: 13,
                letterSpacing: 1,
                fontWeight: FontWeight.w700)),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: model.serverId,
          builder: (context, value, child) => FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value.text,
                style: white.copyWith(
                    fontSize: 46,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 2),
        Material(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => copy(model.serverId.text),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.copy, size: 13, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Copiar',
                      style: white.copyWith(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text.rich(
          const TextSpan(
            text: 'Informe essa numeração para o suporte da ',
            children: [
              TextSpan(
                  text: 'Sinos Service',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
          style: white.copyWith(fontSize: 14),
        ),
        if (showPassword)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: model.serverPasswd,
            builder: (context, value, child) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SelectableText('Senha: ${value.text}',
                    style: white.copyWith(fontSize: 15)),
                IconButton(
                  tooltip: translate('Refresh Password'),
                  icon:
                      const Icon(Icons.refresh, size: 18, color: Colors.white),
                  onPressed: () => bind.mainUpdateTemporaryPassword(),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildConnectCard() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A10203C), blurRadius: 14, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: const BoxDecoration(
              gradient:
                  LinearGradient(colors: [Color(0xFFE6F1FF), Colors.white]),
              border: Border(left: BorderSide(color: _blue, width: 4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.desktop_windows_outlined, size: 17, color: _blue),
                SizedBox(width: 8),
                Text('Acessar outro computador',
                    style: TextStyle(
                        color: _navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _idController,
                    autocorrect: false,
                    enableSuggestions: false,
                    inputFormatters: [IDTextInputFormatter()],
                    style: const TextStyle(fontSize: 17, color: _navy),
                    decoration: InputDecoration(
                      hintText: translate('Enter Remote ID'),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFD),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 13),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(color: _border)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(color: _blue, width: 2)),
                    ),
                    onSubmitted: (_) => _connect(),
                  ).workaroundFreezeLinuxMint(),
                ),
                const SizedBox(width: 10),
                Ink(
                  height: 42,
                  decoration: BoxDecoration(
                      gradient: _blueGradient,
                      borderRadius: BorderRadius.circular(9)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: _connect,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Text(translate('Connect'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward,
                              size: 16, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
