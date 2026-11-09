from repositories.manutencao_repository import ManutencaoRepository
from services.serializacao import linha_para_dict

class HistoricoManutencoesService:
    def execute(self, veiculo_id):
        return [linha_para_dict(item) for item in ManutencaoRepository.historico_por_veiculo(veiculo_id)]
