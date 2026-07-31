import api from './api'; export const notificationService={list:p=>api.get('/notifications/',{params:p}).then(r=>r.data)};
