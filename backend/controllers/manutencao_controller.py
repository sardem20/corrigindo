import os
from uuid import uuid4
from werkzeug.utils import secure_filename
from flask import Blueprint, jsonify, request, current_app
from services.manutencoes.criar_manutencao_service import CriarManutencaoService
from services.manutencoes.listar_manutencoes_service import ListarManutencoesService
from services.manutencoes.buscar_manutencao_service import BuscarManutencaoService
from services.manutencoes.atualizar_manutencao_service import AtualizarManutencaoService
from services.manutencoes.deletar_manutencao_service import DeletarManutencaoService
from services.manutencoes.historico_manutencoes_service import HistoricoManutencoesService

manutencao_blueprint = Blueprint("manutencao_controller", __name__)

@manutencao_blueprint.route("/manutencoes", methods=["POST"])
def criar():
    data = request.get_json() or {}
    try:
        item = CriarManutencaoService().execute(
            data.get("veiculo_id"), data.get("tipo"), data.get("descricao"),
            data.get("data_manutencao"), data.get("quilometragem"), data.get("valor", 0)
        )
        return jsonify(item.to_dict()), 201
    except (ValueError, TypeError) as e:
        return jsonify({"error": str(e)}), 400

@manutencao_blueprint.route("/manutencoes", methods=["GET"])
def listar():
    return jsonify(ListarManutencoesService().execute()), 200

@manutencao_blueprint.route("/manutencoes/<int:id>", methods=["GET"])
def buscar(id):
    item = BuscarManutencaoService().execute(id)
    if not item:
        return jsonify({"error": "Manutenção não encontrada."}), 404
    return jsonify(item), 200

@manutencao_blueprint.route("/manutencoes/<int:id>", methods=["PUT"])
def atualizar(id):
    data = request.get_json() or {}
    try:
        item = AtualizarManutencaoService().execute(
            id, data.get("tipo"), data.get("descricao"),
            data.get("data_manutencao"), data.get("quilometragem"), data.get("valor")
        )
        return jsonify(item.to_dict()), 200
    except (ValueError, TypeError) as e:
        return jsonify({"error": str(e)}), 400

@manutencao_blueprint.route("/manutencoes/<int:id>", methods=["DELETE"])
def deletar(id):
    try:
        DeletarManutencaoService().execute(id)
        return jsonify({"message": "Manutenção deletada com sucesso."}), 200
    except ValueError as e:
        return jsonify({"error": str(e)}), 404

@manutencao_blueprint.route("/veiculos/<int:veiculo_id>/manutencoes", methods=["GET"])
def historico(veiculo_id):
    return jsonify(HistoricoManutencoesService().execute(veiculo_id)), 200


@manutencao_blueprint.route("/manutencoes/<int:id>/nota-fiscal", methods=["POST"])
def anexar_nota_fiscal(id):
    from models.manutencao import Manutencao

    manutencao = Manutencao.buscar_por_id(id)
    if not manutencao:
        return jsonify({"error": "Manutenção não encontrada."}), 404

    arquivo = request.files.get("arquivo")
    if arquivo is None or not arquivo.filename:
        return jsonify({"error": "Selecione um arquivo para anexar."}), 400

    nome_original = secure_filename(arquivo.filename)
    extensao = os.path.splitext(nome_original)[1].lower()
    if extensao not in {".pdf", ".jpg", ".jpeg", ".png"}:
        return jsonify({"error": "Formato inválido. Envie PDF, JPG, JPEG ou PNG."}), 400

    conteudo = arquivo.read()
    if not conteudo:
        return jsonify({"error": "O arquivo está vazio."}), 400
    if len(conteudo) > 10 * 1024 * 1024:
        return jsonify({"error": "O arquivo deve ter no máximo 10 MB."}), 413

    pasta = os.path.join(current_app.root_path, "uploads", "notas_fiscais")
    os.makedirs(pasta, exist_ok=True)
    nome_salvo = f"{id}_{uuid4().hex}{extensao}"
    caminho = os.path.join(pasta, nome_salvo)
    with open(caminho, "wb") as destino:
        destino.write(conteudo)

    manutencao.nota_fiscal = nome_salvo
    from extensions import db
    db.session.commit()
    return jsonify({"message": "Nota fiscal anexada com sucesso.", "arquivo": nome_salvo}), 201
