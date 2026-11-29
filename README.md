# API da Copa Fechamento de Areia (Ruby on Rails + PostgreSQL)

Back-end da aplicação de inscrições. É uma API JSON (Rails em modo API) que o front-end Vue consome.
Substitui o uso direto do Supabase: **toda a regra de negócio fica no servidor** e o banco só é acessado por aqui.

> Os nomes de pastas `app/`, `models/`, `controllers/`, `db/migrate/` são convenção fixa do Rails e não podem
> ser traduzidos. Tudo que é nosso (classes, tabelas, colunas, rotas, mensagens) está em português.

## Como rodar

Requisitos: Ruby 3.2+ e PostgreSQL 14+.

```bash
bundle install
cp .env.exemplo .env            # defina ADMIN_EMAIL e ADMIN_SENHA (primeiro administrador)
bin/rails db:create db:migrate db:seed
bin/rails server                # http://localhost:3000
bin/rails test                  # roda os testes (rode db:migrate antes)
```

### No Windows (PowerShell)

1. Instale o **Ruby+Devkit 3.3 ou superior** (rubyinstaller.org; no final, aceite rodar o `ridk install`) e o **PostgreSQL 16** (guarde a senha do usuário `postgres`).
2. Abra o PowerShell **dentro da pasta que contém o arquivo `Gemfile`** e rode:

```powershell
Copy-Item .env.exemplo .env      # depois edite o .env: DB_SENHA, ADMIN_EMAIL e ADMIN_SENHA
bundle install
ruby bin/rails db:create db:migrate db:seed
ruby bin/rails server
```

No Windows use `ruby bin/rails ...` no lugar de `bin/rails ...`. Teste em http://localhost:3000/saude (deve mostrar `{"status":"ok"}`).
Este projeto **não usa npm nem yarn**; eles são só do front-end Vue (que roda em outra porta, 5173).

O `db:seed` cria os 3 lotes (preços e datas do evento), a configuração e o primeiro administrador.
Pode rodar mais de uma vez: não sobrescreve ajustes feitos depois.

Outros administradores:
`bin/rails administradores:criar NOME="Maria" EMAIL=maria@exemplo.com SENHA="uma-senha-longa"`
`bin/rails administradores:trocar_senha EMAIL=maria@exemplo.com SENHA="nova-senha-longa"`

## Estrutura

```
app/
  models/            Lote, Configuracao, Equipe, Atleta, Gasto, Administrador, Sessao, Auditoria
  services/inscricoes/registrar.rb   Regra da inscrição (prazo, vagas, preço, duplicidade)
  controllers/api/v1/                Rotas públicas (lote, inscrição, login)
  controllers/api/v1/administracao/  Rotas da organização (exigem login)
  serializadores/                    Formato do JSON de cada recurso
config/routes.rb                     Todas as rotas
config/initializers/                 CORS, limite de requisições, plurais em português
db/migrate/                          Criação do banco (9 migrations)
db/seeds.rb                          Lotes, configuração e primeiro administrador
test/                                41 testes (models, regra de inscrição e API)
```

## Banco de dados

```mermaid
erDiagram
  lotes ||--o{ equipes : "preço vigente"
  equipes ||--|{ atletas : "2 ou 3"
  administradores ||--o{ sessoes : "logins"
  administradores ||--o{ auditorias : "ações"
  administradores ||--o{ gastos : "lançou"
  administradores ||--o{ equipes : "confirmou pagamento"
  configuracoes }o--o| lotes : "lote manual"
```

| Tabela | Para que serve |
|---|---|
| `lotes` | Número, rótulo, preço por atleta e período (início/fim). Antes ficava fixo no código. |
| `configuracoes` | Linha única: lote manual, inscrições abertas/fechadas, limite de equipes, versão dos termos. |
| `equipes` | Inscrição: categoria, valor, protocolo, status de pagamento, situação (ativa/cancelada), aceite dos termos. |
| `atletas` | Ficha de cada atleta (inclui saúde e contato de emergência). Apagada junto com a equipe. |
| `gastos` | Despesas do evento. |
| `administradores`, `sessoes` | Login da organização (senha com bcrypt; token guardado só como hash). |
| `auditorias` | Quem fez o quê (pagamento, cancelamento, edição, lote, gasto, login). |

**O que o próprio banco garante** (mesmo que alguém tente burlar a API): categoria só `dupla`/`trio`; valores positivos;
status de pagamento e situação válidos; pago exige data de pagamento; cancelada exige data; idade, altura e peso
em faixas possíveis; sexo `Masculino`/`Feminino`; atleta não repete número na equipe; **não existem duas equipes
ativas com o mesmo nome na mesma categoria**; pedido (`codigo_pedido`) e protocolo únicos; configuração com uma única linha.

## Regras de negócio (no servidor)

- **Preço**: calculado pelo lote vigente. Nada que o navegador enviar altera o valor.
- **Lote vigente**: lote manual da organização, senão o lote da data de hoje (fuso de São Paulo).
  **Depois do último lote, as inscrições encerram** (no HTML original voltava ao 1º lote).
- **Encerramento**: organização fecha as inscrições, prazo acabou ou limite de equipes atingido → resposta `409`.
- **Composição**: dupla = 2 homens; trio misto = 2 homens + 1 mulher. Numeração e sexo são definidos pelo servidor.
- **Atleta repetido**: recusa quem já está em outra inscrição ativa (ignora acentos e maiúsculas) sem revelar a outra equipe.
- **Sem duplicar**: o mesmo `pedido` enviado duas vezes devolve a mesma inscrição (HTTP 200, em vez de 201).
- **Vagas**: inscrições são processadas em fila (trava de linha), então duas pessoas não disputam a última vaga.
- **LGPD**: a inscrição só é aceita com o aceite dos termos e as duas declarações; guardamos quando e qual versão.
  O atleta nunca recebe dados de saúde de volta; a consulta pública por protocolo não mostra atletas nem WhatsApp.

## Endpoints

Erros têm sempre o formato `{ "erro": "mensagem em português", "codigo": "...", "detalhes": [...] }`.

### Públicos

| Método e rota | O que faz |
|---|---|
| `GET /api/v1/lote_atual` | Lote vigente, preços por categoria e se as inscrições estão abertas (`motivo_encerramento`). |
| `POST /api/v1/inscricoes` | Cria a inscrição. `201` criada, `200` já existia (mesmo `pedido`), `409` encerrada, `422` dados inválidos. |
| `GET /api/v1/inscricoes/:protocolo` | O atleta consulta status e valor pelo protocolo (ex.: `CA-7K3M9XQ2`). |
| `POST /api/v1/sessao` | Login: `{ "email", "senha" }` → `{ "token", "expira_em", "administrador" }` (vale 12 h). |
| `GET /saude` | Verificação de saúde para a hospedagem. |

Exemplo de `POST /api/v1/inscricoes`:

```json
{
  "pedido": "uuid-gerado-no-front",
  "equipe": {
    "categoria": "dupla", "nome_equipe": "Areia Brava", "whatsapp": "(62) 99999-9999",
    "forma_pagamento": "PIX",
    "aceitou_termos": true, "declarou_serie_c": true, "declarou_ciencia_sol": true
  },
  "atletas": [
    { "nome": "João Silva", "idade": 28, "altura_cm": 175, "peso_kg": 75.5,
      "problema_respiratorio": "Não", "contato_emergencia": "Mãe (62) 99999-0000" },
    { "nome": "Pedro Souza", "idade": 30, "altura_cm": 180, "peso_kg": 80,
      "problema_respiratorio": "Não", "contato_emergencia": "Esposa (62) 98888-0000" }
  ]
}
```

### Organização (cabeçalho `Authorization: Bearer <token>`)

| Método e rota | O que faz |
|---|---|
| `DELETE /api/v1/sessao` | Logout (invalida o token). |
| `GET /api/v1/administracao/equipes` | Lista com atletas. Filtros: `busca`, `categoria` (`dupla`/`trio`), `pagamento` (`pago`/`pendente`), `situacao` (`todas`/`cancelada`; padrão: só ativas). |
| `GET /api/v1/administracao/equipes/:id` | Uma equipe. |
| `PATCH /api/v1/administracao/equipes/:id` | Corrige nome, WhatsApp, forma de pagamento e dados dos atletas (`atletas: [{ id, idade, ... }]`). |
| `PATCH /api/v1/administracao/equipes/:id/pagamento` | `{ "status_pagamento": "pago" \| "pendente" \| "reembolsado" }` (aceita também `{ "pago": true }`). |
| `POST /api/v1/administracao/equipes/:id/cancelar` | Cancela a inscrição (libera nome e atletas). |
| `GET /api/v1/administracao/resumo` | Totais de equipes, atletas, alertas de saúde e financeiro. |
| `GET` `POST` `DELETE /api/v1/administracao/gastos` | Lista, lança (`{ descricao, valor }`) e exclui gastos. |
| `GET` `PATCH /api/v1/administracao/configuracao` | `{ lote_manual: 1\|2\|3\|null, inscricoes_abertas, limite_equipes }`. |
| `GET` `PATCH /api/v1/administracao/lotes` | Preços e datas dos lotes. |
| `GET /api/v1/administracao/auditorias` | Últimas 200 ações. |

Os campos das equipes/atletas usam os mesmos nomes que o front Vue já espera
(`nome_equipe`, `categoria_label`, `lote_label`, `valor_total`, `pago`, `numero_atleta`, `altura_cm`...).

## Como ligar o front-end Vue

| Hoje (Supabase) | Passa a ser |
|---|---|
| `carregarLote` | `GET /api/v1/lote_atual` (o preço vem do servidor; o `?lote=` da URL deixa de existir) |
| `enviarInscricao` | `POST /api/v1/inscricoes` (o front precisa de uma caixa de aceite dos termos e enviar `aceitou_termos`) |
| `carregarDoBanco` | `GET .../administracao/equipes` + `.../gastos` + `.../resumo` |
| `alternarPagamento` | `PATCH .../equipes/:id/pagamento` |
| `lancarGasto` / `excluirGasto` | `POST` / `DELETE .../gastos` |
| `definirLoteManual` | `PATCH .../configuracao` |
| PIN no navegador | `POST /api/v1/sessao` e enviar o token em `Authorization` |
| Tempo real do Supabase | atualizar o painel a cada 15–30 s (ou adicionar ActionCable depois) |
| Modo offline que mostra "sucesso" | remover: se a API não responder, mostrar erro e pedir para tentar de novo |

## Segurança já incluída

Senha com bcrypt (mínimo 10 caracteres); token de login aleatório guardado só como hash e com validade de 12 h;
login que não revela se o e-mail existe; limite de requisições (login, inscrição e consulta); CORS restrito aos
endereços de `ORIGENS_PERMITIDAS`; HTTPS forçado em produção; nomes, WhatsApp, saúde e senhas filtrados dos logs;
auditoria de ações (sem guardar dados de saúde).

**Importante:** o PostgreSQL não deve ficar acessível pela internet; só a API conversa com ele.

## Produção

Defina no painel da hospedagem: `DATABASE_URL`, `SECRET_KEY_BASE` (`bin/rails secret`), `ORIGENS_PERMITIDAS`
(endereço do site), `ADMIN_EMAIL`, `ADMIN_NOME`, `ADMIN_SENHA` e `RAILS_ENV=production`.
Comando de publicação: `bin/rails db:migrate` (e `db:seed` na primeira vez). Ative o backup automático do banco.
Depois do primeiro `db:migrate`, faça commit do `db/schema.rb` que o Rails gera.

## Ainda não está incluído

Gateway de pagamento (PIX/cartão com confirmação automática), envio automático de e-mail/WhatsApp,
criptografia dos campos de saúde no banco (`encrypts`), política de retenção/exclusão de dados (LGPD),
texto oficial dos termos, paginação das listas e atualização em tempo real.
