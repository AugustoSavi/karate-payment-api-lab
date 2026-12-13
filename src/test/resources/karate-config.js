(function fn() {
  // Resolution order for the base URL of the running pod:
  //   1. mvn test -DbaseUrl=http://...
  //   2. environment variable KARATE_BASE_URL
  //   3. http://localhost:8080 (local app / port-forward default)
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
  return { baseUrl: baseUrl };
})
