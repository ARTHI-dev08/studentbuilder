// Displays and manages records for a single entity in ${project.appName}.
import { useEffect, useState } from 'react';
import { listAll, remove } from './api.js';
import EntityForm from './EntityForm.jsx';
import ConfirmDialog from './ConfirmDialog.jsx';

// Format a field value for display inside the table.
function formatCellValue(field, value) {
  if (field.type === 'boolean') {
    if (value === true) return 'Yes';
    if (value === false) return 'No';
    return '—';
  }
  if (value === null || value === undefined || value === '') {
    return '—';
  }
  if (field.type === 'link') {
    return (
      <a href={String(value)} target="_blank" rel="noreferrer">
        {String(value)}
      </a>
    );
  }
  return String(value);
}

export default function EntityPage({ entity }) {
  const [records, setRecords] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [formOpen, setFormOpen] = useState(false);
  const [editingRecord, setEditingRecord] = useState(null);
  const [deleteTarget, setDeleteTarget] = useState(null);
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(1);
  const [toast, setToast] = useState('');

  // Only show columns marked with showInList = true.
  const listFields = entity.fields.filter((field) => field.showInList);
  const matching = records.filter(record =>
    listFields.some(field => String(record[field.name] ?? '').toLowerCase().includes(search.toLowerCase()))
  );
  const pageCount = Math.max(1, Math.ceil(matching.length / 10));
  const visible = matching.slice((page - 1) * 10, page * 10);

  async function loadRecords() {
    setLoading(true);
    setError('');
    try {
      const data = await listAll(entity.apiPath);
      setRecords(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.message || 'Could not load records. Please check that the backend is running.');
    } finally {
      setLoading(false);
    }
  }

  // Reload records whenever the user switches to a different entity.
  useEffect(() => {
    setFormOpen(false);
    setEditingRecord(null);
    setDeleteTarget(null);
    setSearch('');
    setPage(1);
    loadRecords();
  }, [entity.apiPath]);

  function handleAddNew() {
    setEditingRecord(null);
    setFormOpen(true);
  }

  function handleEdit(record) {
    setEditingRecord(record);
    setFormOpen(true);
  }

  function handleSaved() {
    setFormOpen(false);
    setEditingRecord(null);
    loadRecords();
    setToast('Record saved.');
  }

  function handleCancelForm() {
    setFormOpen(false);
    setEditingRecord(null);
  }

  async function handleConfirmDelete() {
    if (!deleteTarget) return;
    try {
      await remove(entity.apiPath, deleteTarget.id);
      setDeleteTarget(null);
      loadRecords();
      setToast('Record deleted.');
    } catch (err) {
      setDeleteTarget(null);
      setError(err.message || 'Could not delete the record.');
    }
  }

  return (
    <section className="entity-page">
      <div className="page-header">
        <h2>{entity.label}</h2>
        <button type="button" className="btn btn-primary" onClick={handleAddNew}>
          Add new
        </button>
      </div>

      <div className="table-toolbar">
        <label htmlFor="record-search">Search {entity.label}</label>
        <input id="record-search" type="search" value={search} placeholder="Search visible columns..." onChange={event => { setSearch(event.target.value); setPage(1); }} />
        <span>{matching.length} records</span>
      </div>
      {toast && <div className="toast" role="status">{toast}<button type="button" aria-label="Dismiss notification" onClick={() => setToast('')}>×</button></div>}

      {error && (
        <div className="alert alert-error" role="alert">
          {error}
        </div>
      )}

      {loading ? (
        <p className="status-message">Loading {entity.label.toLowerCase()} records...</p>
      ) : records.length === 0 ? (
        <p className="status-message">
          No {entity.label.toLowerCase()} records yet. Click &quot;Add new&quot; to create one.
        </p>
      ) : matching.length === 0 ? (
        <p className="status-message">No records match your search. Try another term.</p>
      ) : (
        <div className="table-wrapper">
          <table className="data-table">
            <thead>
              <tr>
                {listFields.map((field) => (
                  <th key={field.name}>{field.label}</th>
                ))}
                <th className="actions-col">Actions</th>
              </tr>
            </thead>
            <tbody>
              {visible.map((record) => (
                <tr key={record.id}>
                  {listFields.map((field) => (
                    <td key={field.name}>{formatCellValue(field, record[field.name])}</td>
                  ))}
                  <td className="actions-cell">
                    <button
                      type="button"
                      className="btn btn-secondary"
                      onClick={() => handleEdit(record)}
                    >
                      Edit
                    </button>
                    <button
                      type="button"
                      className="btn btn-danger"
                      onClick={() => setDeleteTarget(record)}
                    >
                      Delete
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      {matching.length > 10 && <nav className="pagination" aria-label="List pages">
        <button type="button" className="btn btn-secondary" disabled={page === 1} onClick={() => setPage(page - 1)}>Previous</button>
        <span>Page {page} of {pageCount}</span>
        <button type="button" className="btn btn-secondary" disabled={page === pageCount} onClick={() => setPage(page + 1)}>Next</button>
      </nav>}

      {formOpen && (
        <EntityForm
          entity={entity}
          record={editingRecord}
          onSaved={handleSaved}
          onCancel={handleCancelForm}
        />
      )}

      {deleteTarget && (
        <ConfirmDialog
          message={`Are you sure you want to delete this ${r"${entity.label.toLowerCase()}"} record?`}
          onConfirm={handleConfirmDelete}
          onCancel={() => setDeleteTarget(null)}
        />
      )}
    </section>
  );
}
