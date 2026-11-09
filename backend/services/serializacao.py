from datetime import date, datetime
from decimal import Decimal

def linha_para_dict(item):
    resultado = {}
    for chave, valor in dict(item).items():
        if isinstance(valor, (date, datetime)):
            valor = valor.isoformat()
        elif isinstance(valor, Decimal):
            valor = float(valor)
        resultado[chave] = valor
    return resultado
