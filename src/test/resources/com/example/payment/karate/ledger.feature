Feature: Payment API ledger (live pod)

  Background:
    * url baseUrl
    # `header` valeria só para a 1ª requisição do cenário; `configure
    # headers` aplica a chave em todas (menos quando o cenário abaixo a
    # sobrescreve explicitamente para testar o 401).
    * configure headers = { 'X-API-Key': '#(apiKey)' }
    # Unique user/keys per run: scenarios are safe to re-run against the
    # same live pod/database (no collisions, balance is per-user).
    * def uuid = function(){ return java.util.UUID.randomUUID().toString() }
    * def userId = 'karate-' + uuid()

  Scenario: credit then debit moves the balance; replay is idempotent
    * def keyIn = uuid()
    * def keyOut = uuid()

    Given path 'ledger', 'entries'
    And request { userId: '#(userId)', direction: 'in', amountCents: 10000, idempotencyKey: '#(keyIn)' }
    When method POST
    Then status 200
    And match response.direction == 'in'
    And match response.amountCents == 10000
    And assert response.userHash.length == 64
    * def firstId = response.id

    Given path 'ledger', 'entries'
    And request { userId: '#(userId)', direction: 'out', amountCents: 2500, idempotencyKey: '#(keyOut)' }
    When method POST
    Then status 200
    And match response.direction == 'out'
    And match response.amountCents == 2500

    # Replay of the same idempotency key returns the original row.
    Given path 'ledger', 'entries'
    And request { userId: '#(userId)', direction: 'in', amountCents: 10000, idempotencyKey: '#(keyIn)' }
    When method POST
    Then status 200
    And match response.id == firstId

    Given path 'ledger', 'balance'
    And param userId = userId
    When method GET
    Then status 200
    And match response.balanceCents == 7500
    And assert response.userHash.length == 64

    Given path 'ledger', 'entries'
    And param userId = userId
    When method GET
    Then status 200
    And match response == '#[2]'

  Scenario: missing or wrong API key is rejected
    # Sem a chave: zera os headers default do Background nesta requisição.
    * configure headers = {}
    Given path 'ledger', 'balance'
    And param userId = userId
    When method GET
    Then status 401

    * configure headers = { 'X-API-Key': 'not-the-live-api-key' }
    Given path 'ledger', 'balance'
    And param userId = userId
    When method GET
    Then status 401

  Scenario: invalid direction is rejected
    Given path 'ledger', 'entries'
    And request { userId: '#(userId)', direction: 'sideways', amountCents: 100, idempotencyKey: '#(uuid())' }
    When method POST
    Then status 400

  Scenario: unknown user has zero balance and no entries
    Given path 'ledger', 'balance'
    And param userId = userId
    When method GET
    Then status 200
    And match response.balanceCents == 0

    Given path 'ledger', 'entries'
    And param userId = userId
    When method GET
    Then status 200
    And match response == '#[0]'
