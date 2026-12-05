// Prueba de humo: pocos usuarios, pocos segundos, mismos umbrales de errores.
// Uso: k6 run -e URL_BASE=http://localhost:8080 carga/smoke.js
import http from 'k6/http';
import { check, sleep } from 'k6';

const base = __ENV.URL_BASE || 'http://localhost:8080';

export const options = {
  vus: 2,
  duration: '20s',
  thresholds: {
    http_req_duration: ['p(95)<1000'],
    http_req_failed: ['rate<0.01'],
    checks: ['rate>0.99'],
  },
};

export default function () {
  const pagos = http.get(`${base}/pagos`);
  check(pagos, { 'pagos responde 200': (r) => r.status === 200 });

  const salud = http.get(`${base}/salud`);
  check(salud, { 'salud responde 200': (r) => r.status === 200 });
  sleep(1);
}
