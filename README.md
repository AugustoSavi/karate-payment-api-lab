# karate-payment-api-lab

Testes Karate (API/E2E) da Payment API, **separados do repo da aplicação**
(`spring-payment-api-lab`) para o time de QA editar os cenários
(`src/test/resources/com/example/payment/karate/*.feature`) sem tocar no
código da app.

Estes testes **não** sobem a aplicação: eles chamam a URL de um pod em
execução no momento (local, port-forward ou túnel SSH para o Galaxy A50).

## Como rodar contra o pod no k3s (Galaxy A50)

NodePort não é alcançável pela tailnet neste aparelho (ver AGENTS.md §6/§7.2),
então o caminho validado é túnel SSH para o NodePort 30082 da payment-api:

```sh
# terminal 1: túnel para o pod em execução
ssh -p 8022 -fN -L 8082:127.0.0.1:30082 u0_a260@galaxy-a50

# terminal 2: testes contra esse pod (a chave crua fica só no seu shell —
# a aplicação guarda apenas o SHA-256 dela; nunca commitar a chave)
export PAYMENT_API_KEY=<chave-fornecida-pelo-operador>
mvn test -DbaseUrl=http://localhost:8082
# equivalente: mvn test -DapiKey=<chave> -DbaseUrl=http://localhost:8082
```

Outras formas de apontar a URL (mesma precedência):

1. `mvn test -DbaseUrl=http://...`
2. variável de ambiente `KARATE_BASE_URL`
3. default `http://localhost:8080` (app local / port-forward)

A chave de API dos endpoints `/ledger/**` resolve por `-DapiKey=...` ou
pela variável `PAYMENT_API_KEY`; sem ela (ou com chave errada) os cenários
esperam HTTP 401 — evidência cobrindo a autenticação da API.

Validação executada contra o pod vivo no A50 (2026-12-15, via túnel SSH
para o NodePort 30082): **11/11 cenários verdes** (7 de `ping.feature` +
4 de `ledger.feature`), já com a imagem com Spring Security, MariaDB em
least-privilege (`SELECT, INSERT`) e Redis exigindo AUTH. Detalhe de
Karate: o header do `Background` valeria só para a primeira requisição
do cenário, por isso o `ledger.feature` usa `configure headers` para
aplicar a chave em todas — e o caminho desconhecido passou a esperar
401 (deny-by-default fail-closed), não mais 404.

## Notas

- JDK 21. Não precisa de Docker/Testcontainers.
- Os cenários de ledger geram usuário e chaves de idempotência únicos a
  cada execução (`java.util.UUID`), então podem rodar repetidamente contra
  o mesmo pod/banco sem colisão; o saldo conferido é sempre do usuário
  descartável criado no cenário.
- `src/test/resources/openapi.yaml` é a cópia-fixture do contrato para o
  cenário que confere os paths `/ping` e `/whoami` (a fonte da verdade
  versionada continua sendo a do repo da aplicação).
