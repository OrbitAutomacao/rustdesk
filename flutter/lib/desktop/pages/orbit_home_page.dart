import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

const kOrbitOptionTechnician = 'orbit-technician';
const kOrbitInstallerUrl =
    'https://github.com/OrbitAutomacao/rustdesk/releases/latest/download/Orbit-Suporte-Remoto-Windows-x64.exe';
const _kOrbitWhatsApp = '5598991962723';

const _kNavy = Color(0xFF1D3573);
const _kCyan = Color(0xFF10B4E4);
const _kWhatsApp = Color(0xFF1FA855);

Uri orbitWhatsAppUri(String id) => Uri.https('api.whatsapp.com', '/send', {
      'phone': _kOrbitWhatsApp,
      'text': id.trim().isEmpty
          ? 'Olá, preciso de suporte.'
          : 'Olá, preciso de suporte. Meu ID é ${id.trim()}',
    });

/// First screen of the Orbit client for whoever receives support. The full
/// RustDesk screen stays available to the technician.
class OrbitHomePage extends StatelessWidget {
  const OrbitHomePage({
    Key? key,
    required this.logo,
    required this.id,
    required this.status,
    required this.cards,
    required this.onCopy,
    required this.onWhatsApp,
    required this.onTechnician,
    required this.onSettings,
  }) : super(key: key);

  final Widget logo;
  final String id;
  final Widget status;
  final List<Widget> cards;
  final VoidCallback onCopy;
  final VoidCallback onWhatsApp;
  final VoidCallback onTechnician;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final idColor = isDark ? Colors.white : _kNavy;
    final softText = theme.textTheme.bodyMedium?.color?.withOpacity(0.75);
    return Container(
      color: theme.colorScheme.background,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: logo),
                      const SizedBox(height: 20),
                      Text(
                        'Informe este ID ao suporte',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: softText),
                      ),
                      const SizedBox(height: 8),
                      _buildId(idColor, isDark),
                      const SizedBox(height: 10),
                      Text(
                        'Quando o técnico chamar, clique em Aceitar para liberar o acesso.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: softText),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: onWhatsApp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _kWhatsApp,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.chat_outlined, size: 20),
                          label: const Text('Chamar o suporte no WhatsApp',
                              style: TextStyle(fontSize: 15)),
                        ),
                      ),
                      ...cards,
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Row(
              children: [
                Expanded(child: status),
                TextButton(
                    onPressed: onSettings, child: const Text('Configurações')),
                TextButton(
                    onPressed: onTechnician,
                    child: const Text('Área do técnico')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildId(Color idColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      decoration: BoxDecoration(
        color: _kCyan.withOpacity(isDark ? 0.16 : 0.08),
        border: Border.all(color: _kCyan.withOpacity(0.6)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: AutoSizeText(
              id.isEmpty ? '...' : id,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 42, fontWeight: FontWeight.w600, color: idColor),
            ),
          ),
          IconButton(
            onPressed: id.isEmpty ? null : onCopy,
            tooltip: 'Copiar ID',
            icon: Icon(Icons.copy_outlined, color: idColor),
          ),
        ],
      ),
    );
  }
}

/// Outlined notice used for "new version" and "install".
class OrbitNotice extends StatelessWidget {
  const OrbitNotice(
      {Key? key,
      required this.text,
      required this.button,
      required this.onPressed})
      : super(key: key);

  final String text;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(text, style: const TextStyle(fontSize: 13)),
          TextButton(onPressed: onPressed, child: Text(button)),
        ],
      ),
    );
  }
}
