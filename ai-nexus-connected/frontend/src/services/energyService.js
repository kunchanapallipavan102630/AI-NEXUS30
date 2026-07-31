import api from './api'; export const energyService={list:p=>api.get('/energy/',{params:p}).then(r=>r.data)};
