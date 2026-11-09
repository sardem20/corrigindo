from repositories.documento_repository import DocumentoRepository
from services.serializacao import linha_para_dict

class DocumentosProximosVencimentoService:
    def execute(self):
        return [linha_para_dict(item) for item in DocumentoRepository.proximos_vencimentos()]
