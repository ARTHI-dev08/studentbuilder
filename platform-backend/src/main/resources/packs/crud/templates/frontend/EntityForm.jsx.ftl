// Add and edit modal form for ${project.appName} entities.
import { useEffect, useRef, useState } from 'react';
import { create, update } from './api.js';

const INPUT_TYPES = { text: 'text', email: 'email', phone: 'tel', date: 'date', link: 'url' };

// Build initial form state from an existing record or field defaults.
function buildInitialValues(fields, record) {
  const initial = {};
  for (const field of fields) {
    if (record) {
      initial[field.name] = field.type === 'boolean' ? Boolean(record[field.name]) : (record[field.name] ?? '');
    } else if (field.type === 'boolean') {
      initial[field.name] = field.defaultValue === 'true';
    } else {
      initial[field.name] = field.defaultValue ?? '';
    }
  }
  return initial;
}

// Convert form state into the JSON payload expected by the backend.
function buildPayload(fields, values) {
  const payload = {};
  for (const field of fields) {
    const raw = values[field.name];
    if (field.type === 'boolean') {
      payload[field.name] = Boolean(raw);
    } else if (field.type === 'number') {
      payload[field.name] = raw === '' || raw === null || raw === undefined ? null : Number(raw);
    } else {
      payload[field.name] = raw === '' ? null : raw;
    }
  }
  return payload;
}

// Render the appropriate input control for a single field type.
function FieldInput({ field, value, onChange }) {
  if (field.type === 'longText') {
    return (
      <textarea
        id={field.name}
        name={field.name}
        rows={3}
        value={value}
        required={field.required}
        placeholder={field.placeholder || ''}
        onChange={(e) => onChange(field.name, e.target.value)}
      />
    );
  }
  if (field.type === 'boolean') {
    return (
      <input
        id={field.name}
        name={field.name}
        type="checkbox"
        checked={Boolean(value)}
        onChange={(e) => onChange(field.name, e.target.checked)}
      />
    );
  }
  if (field.type === 'dropdown') {
    return (
      <select
        id={field.name}
        name={field.name}
        value={value}
        required={field.required}
        onChange={(e) => onChange(field.name, e.target.value)}
      >
        <option value="">Select {field.label}...</option>
        {(field.options || []).map((opt) => (
          <option key={opt} value={opt}>{opt}</option>
        ))}
      </select>
    );
  }
  return (
    <input
      id={field.name}
      name={field.name}
      type={INPUT_TYPES[field.type] || 'text'}
      pattern={field.type === 'email' ? '^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$' : undefined}
      title={field.type === 'email' ? 'Enter a valid email address with a domain (e.g. name@college.edu)' : undefined}
      step={field.type === 'number' ? 'any' : undefined}
      min={field.type === 'number' && field.min !== null ? field.min : undefined}
      max={field.type === 'number' && field.max !== null ? field.max : undefined}
      value={value}
      required={field.required}
      placeholder={field.placeholder || ''}
      onChange={(e) => onChange(field.name, e.target.value)}
    />
  );
}

export default function EntityForm({ entity, record, onSaved, onCancel }) {
  const formRef = useRef(null);
  useEffect(() => { formRef.current?.querySelector('input,textarea,select')?.focus(); }, []);
  const isEditing = Boolean(record);
  const [values, setValues] = useState(() => buildInitialValues(entity.fields, record));
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [fieldErrors, setFieldErrors] = useState({});

  function handleChange(name, val) {
    setValues((prev) => ({ ...prev, [name]: val }));
    if (fieldErrors[name]) {
      setFieldErrors((prev) => ({ ...prev, [name]: '' }));
    }
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setSaving(true);
    setError('');
    setFieldErrors({});
    try {
      const payload = buildPayload(entity.fields, values);
      if (isEditing) {
        await update(entity.apiPath, record.id, payload);
      } else {
        await create(entity.apiPath, payload);
      }
      onSaved();
    } catch (err) {
      setError(err.message || 'Could not save the record.');
      setFieldErrors(err.fieldErrors || {});
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="modal-backdrop" role="presentation">
      <form ref={formRef} className="modal entity-form" onSubmit={handleSubmit} aria-label={`${r"${isEditing ? 'Edit' : 'Add'} ${entity.label}"}`} onKeyDown={event => { if (event.key === 'Escape') onCancel(); }}>
        <h3>{isEditing ? `Edit ${r"${entity.label}"}` : `Add ${r"${entity.label}"}`}</h3>

        {error && <div className="alert alert-error" role="alert">{error}</div>}

        {entity.fields.map((field) => (
          <div key={field.name} className={`form-field${r"${field.type === 'boolean' ? ' form-field-checkbox' : ''}"}`}>
            <label htmlFor={field.name}>
              {field.label}
              {field.required && <span className="required-mark"> *</span>}
            </label>
            <FieldInput field={field} value={values[field.name]} onChange={handleChange} />
            {fieldErrors[field.name] && <span className="field-error">{fieldErrors[field.name]}</span>}
          </div>
        ))}

        <div className="modal-actions">
          <button type="button" className="btn btn-secondary" onClick={onCancel} disabled={saving}>
            Cancel
          </button>
          <button type="submit" className="btn btn-primary" disabled={saving}>
            {saving ? 'Saving...' : 'Save'}
          </button>
        </div>
      </form>
    </div>
  );
}
