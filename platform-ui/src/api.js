// Fetch helpers for calling the Student App Builder platform backend.

const JSON_HEADERS = {
  'Content-Type': 'application/json',
};

// Parse JSON responses and throw readable errors on non-2xx status codes.
async function handleJsonResponse(response) {
  const data = await response.json().catch(() => null);
  if (!response.ok) {
    const message = data?.error || `Request failed with status ${response.status}`;
    const error = new Error(message);
    error.details = data;
    throw error;
  }
  return data;
}

// Fetch the list of available project packs.
export async function getPacks() {
  const response = await fetch('/api/packs');
  return handleJsonResponse(response);
}

// Fetch the starter preset JSON for a project pack (for example, 'crud').
export async function getPackPreset(type) {
  const response = await fetch(`/api/packs/${encodeURIComponent(type)}/preset`);
  return handleJsonResponse(response);
}

// Validate a project spec and return { valid, errors }.
export async function validateSpec(spec) {
  const response = await fetch('/api/validate', {
    method: 'POST',
    headers: JSON_HEADERS,
    body: JSON.stringify(spec),
  });
  return handleJsonResponse(response);
}

export async function previewSpec(spec) {
  const response = await fetch('/api/preview', { method: 'POST', headers: JSON_HEADERS, body: JSON.stringify(spec) });
  return handleJsonResponse(response);
}

// Generate the project ZIP and trigger a browser file download.
export async function generateZip(spec) {
  const response = await fetch('/api/generate', {
    method: 'POST',
    headers: JSON_HEADERS,
    body: JSON.stringify(spec),
  });

  if (!response.ok) {
    const data = await response.json().catch(() => null);
    throw new Error(data?.error || `Generation failed with status ${response.status}`);
  }

  // Extract filename from Content-Disposition if provided.
  const disposition = response.headers.get('Content-Disposition') || '';
  const match = disposition.match(/filename="([^"]+)"/);
  const filename = match ? match[1] : 'student-app.zip';

  const blob = await response.blob();
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = filename;
  document.body.appendChild(link);
  link.click();
  link.remove();
  URL.revokeObjectURL(url);
}
