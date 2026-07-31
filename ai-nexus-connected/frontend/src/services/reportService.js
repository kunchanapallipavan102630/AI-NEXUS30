import api from './api'; export const reportService={list:p=>api.get('/reports/',{params:p}).then(r=>r.data)};
