# sdui-app

App Flutter do projeto **SDUI fintech** — interpreta árvores JSON do backend e renderiza telas dinamicamente, sem nenhuma tela hardcoded.

## Pré-requisitos

- Flutter 3.41.9+
- Backend `sdui-backend` rodando em `http://localhost:8080`

## Como rodar

```bash
git submodule update --init
flutter pub get
flutter run
```

## Arquitetura SDUI no cliente

```
SDUIService          ← busca GET /screens/{name} e POST /transfers
    ↓
ScreenModel          ← desserializa o payload JSON
    ↓
SDUIScreen           ← widget que busca e renderiza a tela
    ↓
SDUIRenderer         ← percorre a árvore de ComponentModel
    ↓
ComponentRegistry    ← mapeia type → Flutter Widget
    ↓
ActionDispatcher     ← NAVIGATE, SUBMIT, LOCAL_TOGGLE, SHOW_TOAST, CLOSE
```

## Rotas (fechadas — ADR-003)

| Rota | Descrição |
|---|---|
| `/home` | Tela inicial com saldo e atalhos |
| `/transfer` | Seleção de contato e valor |
| `/transfer_confirm` | Revisão antes de confirmar |
| `/transfer_success` | Recibo após transferência |
| `/extract` | Histórico de transações |
| `/login` | Reservada (sem auth real nesta fase) |
