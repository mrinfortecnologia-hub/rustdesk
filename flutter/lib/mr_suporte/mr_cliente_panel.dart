// MR SUPORTE — MR INFOR
//
// Modificação do RustDesk (AGPL-3.0). Arquivo novo: tela simplificada exibida
// nos perfis "Cliente" e "Serviço" (builds somente-recebimento).
// Veja MR-SUPORTE/MODIFICACOES.md.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:provider/provider.dart';

const Color kMrAzul = Color(0xFF1F86AF);
const Color kMrCinza = Color(0xFF575755);
const Color kMrFundo = Color(0xFFF3F5F7);
const Color kMrOk = Color(0xFF2E9E5B);
const Color kMrAviso = Color(0xFFC77D0A);
const Color kMrErro = Color(0xFFC0392B);

/// A senha temporária só tem efeito se o aprovador aceitar senha. No perfil
/// Cliente a autorização é por clique (approve-mode=click): o RustDesk ignora a
/// senha, então exibi-la confundiria o cliente. Mude para `true` apenas junto
/// com a mudança de approve-mode em src/mr_suporte_profile.rs.
const bool kMrMostrarSenhaTemporaria = false;

/// `true` nos builds MR SUPORTE que só recebem conexões (Cliente e Serviço).
bool mrSuporteIsRecebimento() {
  return bind.isIncomingOnly() && bind.mainGetAppNameSync().startsWith('MR-SUPORTE');
}

bool _isServico() => bind.mainGetAppNameSync() == 'MR-SUPORTE-ACESSO';

class MrClientePanel extends StatelessWidget {
  const MrClientePanel({Key? key}) : super(key: key);

  static const double largura = 340;

  @override
  Widget build(BuildContext context) {
    final servico = _isServico();
    return Container(
      width: largura,
      color: kMrFundo,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      child: Consumer<ServerModel>(
        builder: (context, model, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.asset('assets/mr_logo.png', height: 70, fit: BoxFit.contain),
            const SizedBox(height: 10),
            const Text(
              'MR SUPORTE',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: kMrCinza),
            ),
            const SizedBox(height: 18),
            _CartaoValor(
              rotulo: 'Seu ID de acesso',
              valor: model.serverId.text,
              rotuloBotao: 'Copiar ID',
              aoCopiar: () => _copiar(model.serverId.text),
            ),
            if (kMrMostrarSenhaTemporaria && !servico) ...[
              const SizedBox(height: 12),
              _CartaoValor(
                rotulo: 'Senha temporária',
                valor: model.serverPasswd.text,
                rotuloBotao: 'Copiar senha',
                aoCopiar: () => _copiar(model.serverPasswd.text),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              servico
                  ? 'Este computador está habilitado para atendimento remoto '
                      'pela equipe da MR INFOR.'
                  : kMrMostrarSenhaTemporaria
                      ? 'Informe seu ID e senha à equipe da MR INFOR para '
                          'receber atendimento.'
                      : 'Informe seu ID à equipe da MR INFOR para receber '
                          'atendimento. Quando o técnico se conectar, uma janela '
                          'pedirá a sua autorização: clique em Aceitar.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, height: 1.4, color: kMrCinza),
            ),
            const SizedBox(height: 16),
            _IndicadorConexao(status: model.connectStatus),
          ],
        ),
      ),
    );
  }

  static void _copiar(String texto) {
    final limpo = texto.trim();
    if (limpo.isEmpty) return;
    Clipboard.setData(ClipboardData(text: limpo));
    showToast('Copiado');
  }
}

class _CartaoValor extends StatelessWidget {
  final String rotulo;
  final String valor;
  final String rotuloBotao;
  final VoidCallback aoCopiar;

  const _CartaoValor({
    required this.rotulo,
    required this.valor,
    required this.rotuloBotao,
    required this.aoCopiar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD9DEE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(rotulo,
              style: const TextStyle(fontSize: 13, color: Color(0xFF7A7F85))),
          const SizedBox(height: 4),
          SelectableText(
            valor.isEmpty ? '…' : valor,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: kMrAzul),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: valor.isEmpty ? null : aoCopiar,
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(rotuloBotao,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: kMrAzul,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IndicadorConexao extends StatelessWidget {
  final int status;
  const _IndicadorConexao({required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color cor;
    late final String texto;
    if (status < 0) {
      cor = kMrErro;
      texto = 'Sem conexão com o servidor. Verifique a internet.';
    } else if (status == 0) {
      cor = kMrAviso;
      texto = 'Conectando…';
    } else {
      cor = kMrOk;
      texto = 'Pronto para atendimento';
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(texto,
              style: TextStyle(
                  fontSize: 13.5, fontWeight: FontWeight.w600, color: cor)),
        ),
      ],
    );
  }
}
