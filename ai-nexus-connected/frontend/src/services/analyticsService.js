import api from './api'; export const analyticsService={get:()=>api.get('/analytics/').then(r=>r.data),predictions:p=>api.get('/predictions/',{params:p}).then(r=>r.data)};
