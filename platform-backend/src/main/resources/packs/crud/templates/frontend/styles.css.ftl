/* Clean admin styles and themes for ${project.appName} (${project.theme} theme). */

:root, [data-theme='light'] {
  --bg: #f4f6f9; --surface: #ffffff; --sidebar-bg: #1e293b; --sidebar-text: #e2e8f0;
  --sidebar-active: #3b82f6; --text: #0f172a; --muted: #64748b; --border: #e2e8f0;
  --primary: #2563eb; --primary-hover: #1d4ed8; --danger: #dc2626; --danger-hover: #b91c1c;
  --error-bg: #fef2f2; --error-text: #b91c1c;
}

[data-theme='dark'] {
  --bg: #0f172a; --surface: #1e293b; --sidebar-bg: #020617; --sidebar-text: #e2e8f0;
  --sidebar-active: #38bdf8; --text: #f1f5f9; --muted: #94a3b8; --border: #334155;
  --primary: #38bdf8; --primary-hover: #0ea5e9; --danger: #ef4444; --danger-hover: #dc2626;
  --error-bg: #450a0a; --error-text: #fca5a5;
}

[data-theme='ocean'] {
  --bg: #f0f9ff; --surface: #ffffff; --sidebar-bg: #0c4a6e; --sidebar-text: #e0f2fe;
  --sidebar-active: #0284c7; --text: #082f49; --muted: #475569; --border: #bae6fd;
  --primary: #0284c7; --primary-hover: #0369a1; --danger: #dc2626; --danger-hover: #b91c1c;
  --error-bg: #fef2f2; --error-text: #b91c1c;
}

[data-theme='forest'] {
  --bg: #f0fdf4; --surface: #ffffff; --sidebar-bg: #14532d; --sidebar-text: #dcfce7;
  --sidebar-active: #16a34a; --text: #052e16; --muted: #4b5563; --border: #bbf7d0;
  --primary: #15803d; --primary-hover: #166534; --danger: #dc2626; --danger-hover: #b91c1c;
  --error-bg: #fef2f2; --error-text: #b91c1c;
}

*, *::before, *::after { box-sizing: border-box; }

body {
  margin: 0;
  font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif;
  background: var(--bg);
  color: var(--text);
}

.app-shell {
  display: flex;
  min-height: 100vh;
  background: var(--bg);
  color: var(--text);
}

.sidebar {
  position: fixed;
  top: 0; left: 0; bottom: 0;
  width: 240px;
  background: var(--sidebar-bg);
  color: var(--sidebar-text);
  padding: 20px 14px;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.app-title { margin: 0; font-size: 1.15rem; font-weight: 700; padding: 0 8px; display:flex; align-items:center; gap:9px; }
.sidebar-nav { display: flex; flex-direction: column; gap: 6px; }

.nav-link {
  display:flex;align-items:center;gap:10px;
  text-align: left;
  background: transparent;
  color: var(--sidebar-text);
  border: none;
  border-radius: 8px;
  padding: 10px 12px;
  font-size: 0.95rem;
  cursor: pointer;
}

.nav-link:hover { background: rgba(255, 255, 255, 0.1); }
.nav-link.active { background: var(--sidebar-active); color: #ffffff; font-weight: 600; }

.main-content {
  margin-left: 240px;
  flex: 1;
  padding: 32px;
  max-width: 1200px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.page-header h2 { margin: 0; font-size: 1.5rem; }

.btn {
  border: 1px solid transparent;
  border-radius: 6px;
  padding: 8px 14px;
  font-size: 0.9rem;
  font-weight: 500;
  cursor: pointer;
}

.btn:disabled { opacity: 0.6; cursor: not-allowed; }
.btn-primary { background: var(--primary); color: #ffffff; }
.btn-primary:hover:not(:disabled) { background: var(--primary-hover); }
.btn-secondary { background: var(--surface); color: var(--text); border-color: var(--border); }
.btn-danger { background: var(--danger); color: #ffffff; }
.btn-danger:hover:not(:disabled) { background: var(--danger-hover); }

.table-wrapper {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 8px;
  overflow-x: auto;
}

.data-table { width: 100%; border-collapse: collapse; }
.data-table th, .data-table td {
  text-align: left;
  padding: 12px 14px;
  border-bottom: 1px solid var(--border);
}

.data-table th {
  font-size: 0.85rem;
  color: var(--muted);
  text-transform: uppercase;
  letter-spacing: 0.03em;
}

.actions-col, .actions-cell { white-space: nowrap; width: 1%; }
.actions-cell .btn + .btn { margin-left: 8px; }
.status-message { color: var(--muted); padding: 24px 0; }
.table-toolbar{display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin:0 0 16px}.table-toolbar label{font-weight:600}.table-toolbar input{min-width:240px;max-width:390px;flex:1;padding:10px 12px;border:1px solid var(--border);border-radius:8px;background:var(--surface);color:var(--text)}.table-toolbar span{color:var(--muted)}.pagination{display:flex;align-items:center;justify-content:flex-end;gap:12px;padding:18px 0}.toast{position:fixed;bottom:24px;right:24px;z-index:60;display:flex;align-items:center;gap:20px;padding:14px 18px;border-radius:10px;background:var(--sidebar-bg);color:var(--sidebar-text);box-shadow:0 10px 30px #0003}.toast button{border:0;background:transparent;color:inherit;font-size:1.3rem}
.alert { padding: 10px 14px; border-radius: 6px; margin-bottom: 16px; }
.alert-error { background: var(--error-bg); color: var(--error-text); }

.modal-backdrop {
  position: fixed;
  inset: 0;
  background: rgba(15, 23, 42, 0.55);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 16px;
  z-index: 50;
}

.modal {
  background: var(--surface);
  color: var(--text);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 24px;
  width: 100%;
  max-width: 480px;
  max-height: 90vh;
  overflow-y: auto;
}

.modal h3, .modal-message { margin-top: 0; }
.modal-actions { display: flex; justify-content: flex-end; gap: 10px; margin-top: 20px; }

.form-field { display: flex; flex-direction: column; gap: 6px; margin-bottom: 14px; }
.form-field-checkbox { flex-direction: row; align-items: center; justify-content: space-between; }
.form-field label { font-size: 0.9rem; font-weight: 500; }
.required-mark, .field-error { color: var(--error-text); font-size: 0.85rem; }

.form-field input:not([type='checkbox']),
.form-field select,
.form-field textarea {
  width: 100%;
  padding: 8px 10px;
  border: 1px solid var(--border);
  border-radius: 6px;
  background: var(--surface);
  color: var(--text);
  font: inherit;
}

:focus-visible{outline:3px solid var(--primary);outline-offset:3px}

@media (max-width: 768px) {
  .sidebar { position: static; width: 100%; }
  .app-shell { flex-direction: column; }
  .main-content { margin-left: 0; padding: 20px; }
}
