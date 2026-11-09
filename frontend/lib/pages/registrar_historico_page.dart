import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class RegistrarHistoricoPage extends StatefulWidget {
  final Future<bool> Function(
    String data, String oficina, String tipo, String km, String desc,
    Uint8List? notaFiscalBytes, String? notaFiscalNome,
  ) aoSalvar;

  const RegistrarHistoricoPage({super.key, required this.aoSalvar});

  @override
  State<RegistrarHistoricoPage> createState() => _RegistrarHistoricoPageState();
}

class _RegistrarHistoricoPageState extends State<RegistrarHistoricoPage> {
  String tipoSelecionado = 'Preventiva';
  final _dataController = TextEditingController();
  final _kmController = TextEditingController();
  final _oficinaController = TextEditingController();
  final _descController = TextEditingController();
  Uint8List? _notaFiscalBytes;
  String? _notaFiscalNome;
  bool _salvando = false;

  @override
  void dispose() {
    _dataController.dispose();
    _kmController.dispose();
    _oficinaController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selecionarNotaFiscal() async {
    try {
      final resultado = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true,
      );
      if (resultado == null || resultado.files.isEmpty) return;
      final arquivo = resultado.files.single;
      if (arquivo.bytes == null) {
        _mensagem('Não foi possível ler o arquivo selecionado.');
        return;
      }
      if (arquivo.size > 10 * 1024 * 1024) {
        _mensagem('A nota fiscal deve ter no máximo 10 MB.');
        return;
      }
      setState(() {
        _notaFiscalBytes = arquivo.bytes;
        _notaFiscalNome = arquivo.name;
      });
    } catch (e) {
      _mensagem('Erro ao selecionar arquivo: $e');
    }
  }

  void _mensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    const azulEscuro = Color(0xFF1B3D6D);
    const cinzaCard = Color(0xFFD9D9D9);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: cinzaCard, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: azulEscuro, width: 1.5)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(left: 12, top: 8),
              child: Text('Tipo:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black))),
            Row(children: [
              Radio<String>(value: 'Preventiva', groupValue: tipoSelecionado, activeColor: const Color(0xFF4A80CE),
                onChanged: (v) { if (v != null) setState(() => tipoSelecionado = v); }),
              const Text('Preventiva', style: TextStyle(color: Colors.black)),
              const SizedBox(width: 16),
              Radio<String>(value: 'Corretiva', groupValue: tipoSelecionado, activeColor: const Color(0xFF4A80CE),
                onChanged: (v) { if (v != null) setState(() => tipoSelecionado = v); }),
              const Text('Corretiva', style: TextStyle(color: Colors.black)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cinzaCard, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: azulEscuro, width: 2)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _campoTexto('Data:', 'Ex: 15/05/2026 (Use dd/mm/aaaa)', _dataController),
            _campoTexto('KM atual:', '[ 000000 km ]', _kmController),
            _campoTexto('Oficina:', '[ nome da oficina ]', _oficinaController),
            _campoTexto('Descrição:', '[ Escreva os detalhes... ]', _descController),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('Anexar Nota Fiscal:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _salvando ? null : _selecionarNotaFiscal,
          icon: const Icon(Icons.attach_file),
          label: Text(_notaFiscalNome == null ? 'Selecionar PDF ou imagem' : 'Trocar nota fiscal'),
        ),
        if (_notaFiscalNome != null) ...[
          Container(width: double.infinity, padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFEAF2FF), borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Icon(Icons.description_outlined, color: azulEscuro),
              const SizedBox(width: 8),
              Expanded(child: Text(_notaFiscalNome!, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black87))),
              IconButton(tooltip: 'Remover anexo', onPressed: _salvando ? null : () =>
                setState(() { _notaFiscalBytes = null; _notaFiscalNome = null; }),
                icon: const Icon(Icons.close, color: Colors.red)),
            ]),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A80CE),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30),
              side: const BorderSide(color: Colors.black))),
          onPressed: _salvando ? null : () async {
            if (_dataController.text.trim().length < 8 || _oficinaController.text.trim().isEmpty) {
              _mensagem('Informe uma data válida e o nome da oficina.');
              return;
            }
            setState(() => _salvando = true);
            try {
              final salvou = await widget.aoSalvar(
                _dataController.text.trim(), _oficinaController.text.trim(),
                tipoSelecionado, _kmController.text.trim(), _descController.text.trim(),
                _notaFiscalBytes, _notaFiscalNome,
              );
              if (salvou && mounted) {
                _dataController.clear(); _kmController.clear();
                _oficinaController.clear(); _descController.clear();
                setState(() { _notaFiscalBytes = null; _notaFiscalNome = null; tipoSelecionado = 'Preventiva'; });
              }
            } finally {
              if (mounted) setState(() => _salvando = false);
            }
          },
          child: _salvando
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('SALVAR MANUTENÇÃO', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        )),
      ]),
    );
  }

  Widget _campoTexto(String label, String hint, TextEditingController controller) {
    return Padding(padding: const EdgeInsets.only(bottom: 6), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
        TextField(controller: controller, style: const TextStyle(fontSize: 14, color: Colors.black),
          decoration: InputDecoration(hintText: hint,
            hintStyle: const TextStyle(color: Colors.black45, fontSize: 12),
            border: InputBorder.none, isDense: true)),
      ]));
  }
}
