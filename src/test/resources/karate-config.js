(function fn() {
  // Resolution order for the base URL of the running pod:
  //   1. mvn test -DbaseUrl=http://...
  //   2. environment variable KARATE_BASE_URL
  //   3. http://localhost:8080 (local app / port-forward default)
  //
  // API key for /ledger/** (raw key only in the operator's shell/system
  // property — never commit it; the app stores only its SHA-256 hash):
  //   1. mvn test -DapiKey=...
  //   2. environment variable PAYMENT_API_KEY
  var baseUrl = null;
  try {
    if (karate.properties['baseUrl']) {
      baseUrl = karate.properties['baseUrl'];
    }
  } catch (e) { /* karate.properties unavailable */ }
  if (!baseUrl) {
    baseUrl = java.lang.System.getenv('KARATE_BASE_URL');
  }
  if (!baseUrl) {
    baseUrl = 'http://localhost:8080';
  }
  var apiKey = null;
  try {
    if (karate.properties['apiKey']) {
      apiKey = karate.properties['apiKey'];
    }
  } catch (e) { /* karate.properties unavailable */ }
  if (!apiKey) {
    apiKey = java.lang.System.getenv('PAYMENT_API_KEY');
  }
  return { baseUrl: baseUrl, apiKey: apiKey };
})
