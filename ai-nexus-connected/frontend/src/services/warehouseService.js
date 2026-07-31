import api from './api'; export const warehouseService={list:p=>api.get('/warehouse/',{params:p}).then(r=>r.data)};
