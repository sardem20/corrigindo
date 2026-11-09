# IntelligenceCar — Front-end + Back-end

Aplicativo para cadastro de veículos e organização do histórico de manutenções, documentos e denúncias de golpes.

## Tecnologias

- **Front-end:** Flutter + Dart + Device Preview.
- **Back-end:** Python + Flask + Flask-SQLAlchemy + Flask-CORS.
- **Banco de dados:** MySQL.
- **API:** endpoints REST em `/api`.

## Estrutura

- `frontend/`: aplicativo Flutter, telas, modelos e serviço que consome a API.
- `backend/`: API Flask, controllers, services, models e repositories.
- `backend/database/create_database.sql`: criação do banco, tabelas e procedures.

## 1. Preparar o banco de dados

1. Instale e inicie o MySQL Server (8.x ou 9.x).
2. Abra o MySQL Workbench e execute o script `backend/database/create_database.sql`.
3. O script cria o banco `projeto`, as tabelas e o usuário `usuario` com senha `senha` para ambiente local. Se preferir outras credenciais, ajuste o script e a `DATABASE_URL` no `.env`.

O script pode ser executado de novo sem apagar dados.

## 2. Iniciar o back-end

Python 3.10 ou superior.

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
Copy-Item .env.example .env
python app.py
```

A API fica em `http://127.0.0.1:5000`.

### Recuperação de senha por e-mail

Sem `SMTP_HOST` preenchido no `.env`, o código de 6 dígitos aparece no terminal do `app.py`. Para enviar por e-mail, preencha:

```
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=seuemail@gmail.com
SMTP_PASSWORD=senha-de-app
SMTP_FROM=seuemail@gmail.com
```

No Gmail é preciso ativar a verificação em duas etapas e gerar uma senha de app. Reinicie o `app.py` depois de editar o `.env`. Se o envio falhar, o app mostra o erro e o motivo aparece no terminal.

### Celular físico

Coloque `API_HOST=0.0.0.0` no `.env` do backend, libere a porta 5000 no firewall e rode o app com `--dart-define=API_HOST=IP_DO_SEU_PC`.

## 3. Iniciar o front-end Flutter

```powershell
cd frontend
flutter pub get
flutter run -d chrome
```

O projeto vem só com a pasta `web`. Para rodar em emulador Android ou celular, execute antes `flutter create .` dentro de `frontend`.

Em outro computador com Flutter diferente, apague `pubspec.lock`, `build/` e `.dart_tool/` antes do `flutter pub get`.

## 4. Endereço da API no front-end

Definido em `frontend/lib/services/api_service.dart`:

- **Emulador Android:** `http://10.0.2.2:5000/api`
- **Chrome/desktop na mesma máquina:** `http://127.0.0.1:5000/api`
- **Celular físico:** `--dart-define=API_HOST=192.168.0.10`

## Observações

- A API não tem autenticação por token: qualquer cliente que alcance o servidor acessa os endpoints. Use apenas em rede local/desenvolvimento.


## Atualizações: nota fiscal e busca de oficinas

### Frontend Flutter
Na pasta `frontend`, execute:

```bash
flutter pub get
flutter run
```

A seleção de nota fiscal aceita PDF, JPG, JPEG e PNG, com limite de 10 MB. O envio é feito para a API junto ao registro da manutenção. A tela de oficinas abre uma pesquisa do Google Maps por `oficina mecânica perto de mim` usando `url_launcher`.

### Backend e banco de dados
Se o banco já existe, execute uma única vez o script `backend/database/migration_nota_fiscal.sql` no MySQL antes de iniciar a API. Em bancos novos, a coluna já está incluída em `create_database.sql`.

Os anexos enviados são armazenados em `backend/uploads/notas_fiscais/`. Inclua essa pasta nos backups do projeto e não a publique em repositórios públicos se os documentos contiverem dados pessoais.

Reinicie o backend após atualizar os arquivos Python.
