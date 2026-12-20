// Small fetch helpers for calling the ${project.appName} REST API.

const JSON_HEADERS = {
  'Content-Type': 'application/json',
};

// Parse JSON safely and turn backend error payloads into readable Error objects.
async function handleResponse(response) {
  if (response.status === 204) {
    return null;
  }

  const data = await response.json().catch(() => null);

  if (!response.ok) {
    const message =
      data?.error ||
      data?.message ||
      `Request failed with status ${r"${response.status}"}`;
    const error = new Error(message);
    if (data?.fieldErrors) {
      error.fieldErrors = data.fieldErrors;
    }
    throw error;
  }

  return data;
}

// Fetch all records for an entity.
export async function listAll(apiPath) {
  const response = await fetch(apiPath);
  return handleResponse(response);
}

// Create a new record and return the saved object.
export async function create(apiPath, body) {
  const response = await fetch(apiPath, {
    method: 'POST',
    headers: JSON_HEADERS,
    body: JSON.stringify(body),
  });
  return handleResponse(response);
}

// Update an existing record by id and return the updated object.
export async function update(apiPath, id, body) {
  const response = await fetch(`${r"${apiPath}"}/${r"${id}"}`, {
    method: 'PUT',
    headers: JSON_HEADERS,
    body: JSON.stringify(body),
  });
  return handleResponse(response);
}

// Delete a record by id.
export async function remove(apiPath, id) {
  const response = await fetch(`${r"${apiPath}"}/${r"${id}"}`, {
    method: 'DELETE',
  });
  return handleResponse(response);
}
