import { apiFetch } from './client';

export function createChatRequest(message, history) {
  return {
    key: crypto.randomUUID(),
    body: JSON.stringify({ message, history }),
  };
}

export async function sendChatMessage({ key, body }) {
  return apiFetch(
    '/api/chat',
    {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Idempotency-Key': key,
      },
      body,
    },
    90000,
    true,
    true
  );
}

export async function uploadReceipt(file) {
  const formData = new FormData();
  formData.append('receipt', file);
  return apiFetch(
    '/api/upload',
    {
      method: 'POST',
      body: formData,
    },
    60000
  );
}
