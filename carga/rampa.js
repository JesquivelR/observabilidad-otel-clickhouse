// Escenario de rampa contra la API de ejemplo.
// Uso: k6 run -e URL_BASE=http://localhost:8080 carga/rampa.js
import http from 'k6/http';
import { check, sleep } from 'k6';

const base = __ENV.URL_BASE || 'http://localhost:8080';

export const options = {
  stages: [
    { duration: '30s', target: 10 },
    { duration: '1m', target: 50 },
    { duration: '30s', target: 50 },
    { duration: '30s', target: 0 },
  ],
  thresholds: {
    // Latencia: el 95% de las solicitudes debe responder en menos de 500 ms.
    http_req_duration: ['p(95)<500', 'p(99)<1000'],
    // Errores: la ruta /pagos/error falla a propósito, por eso solo se mide
    // la tasa de errores de las rutas que deben responder bien.
    'http_req_failed{ruta:pagos}': ['rate<0.01'],
    checks: ['rate>0.99'],
  },
};

export default function () {
  const pagos = http.get(`${base}/pagos`, { tags: { ruta: 'pagos' } });
  check(pagos, { 'pagos responde 200': (r) => r.status === 200 });

  const salud = http.get(`${base}/salud`, { tags: { ruta: 'salud' } });
  check(salud, { 'salud responde 200': (r) => r.status === 200 });

  // Una de cada diez iteraciones genera un error para poblar el dashboard.
  if (Math.random() < 0.1) {
    http.get(`${base}/pagos/error`, {
      tags: { ruta: 'error' },
      responseCallback: http.expectedStatuses(500),
    });
  }
  sleep(1);
}
