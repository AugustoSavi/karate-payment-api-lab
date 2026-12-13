package com.example.payment.karate;

import com.intuit.karate.junit5.Karate;

/**
 * Runs every .feature in this package against the payment API instance at
 * {@code baseUrl} (system property -DbaseUrl=..., env KARATE_BASE_URL, or
 * http://localhost:8080 — see karate-config.js). Point it at the pod that is
 * running right now (port-forward / SSH tunnel / local app).
 */
class PaymentKarateTest {

  @Karate.Test
  Karate testAll() {
    return Karate.run("ping", "ledger").relativeTo(getClass());
  }
}
