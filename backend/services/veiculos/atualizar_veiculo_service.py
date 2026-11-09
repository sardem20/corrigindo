from models.veiculo import Veiculo

class AtualizarVeiculoService:
    def execute(self, veiculo_id, marca=None, modelo=None, ano=None, placa=None, quilometragem=None):
        veiculo = Veiculo.buscar_por_id(veiculo_id)
        if not veiculo:
            raise LookupError("Veículo não encontrado.")
        if placa is not None:
            placa = placa.strip().upper().replace("-", "").replace(" ", "")
            existente = Veiculo.buscar_por_placa(placa)
            if existente and existente.id != veiculo.id:
                raise ValueError("Já existe um veículo cadastrado com esta placa.")
        return veiculo.atualizar(marca, modelo, ano, placa, quilometragem)
