from models.veiculo import Veiculo

class ListarVeiculosService:
    def execute(self, usuario_id=None):
        return [veiculo.to_dict() for veiculo in Veiculo.listar(usuario_id)]
