// Modal editor for all 11 attributes of a single field.
import { useState } from 'react';

const FIELD_TYPES = [
  'text',
  'longText',
  'number',
  'email',
  'phone',
  'date',
  'boolean',
  'dropdown',
  'link',
];

export default function FieldEditor({ field, onSave, onCancel }) {
  const [draft, setDraft] = useState({
    name: field.name || '',
    label: field.label || '',
    type: field.type || 'text',
    required: Boolean(field.required),
    placeholder: field.placeholder || '',
    defaultValue: field.defaultValue || '',
    min: field.min ?? '',
    max: field.max ?? '',
    unique: Boolean(field.unique),
    showInList: field.showInList !== false,
    optionsText: Array.isArray(field.options) ? field.options.join(', ') : '',
  });

  function update(key, value) {
    setDraft((prev) => ({ ...prev, [key]: value }));
  }

  function handleSubmit(e) {
    e.preventDefault();
    const parsedOptions = draft.type === 'dropdown'
      ? draft.optionsText.split(',').map((s) => s.trim()).filter(Boolean)
      : [];

    onSave({
      name: draft.name.trim(),
      label: draft.label.trim(),
      type: draft.type,
      required: draft.required,
      placeholder: draft.placeholder,
      defaultValue: draft.defaultValue,
      min: draft.min === '' ? null : Number(draft.min),
      max: draft.max === '' ? null : Number(draft.max),
      unique: draft.unique,
      showInList: draft.showInList,
      options: parsedOptions,
    });
  }

  return (
    <div className="modal-backdrop" role="presentation">
      <form className="modal field-editor-modal" onSubmit={handleSubmit}>
        <h3>Edit Field</h3>

        <div className="editor-grid">
          <div className="form-field">
            <label htmlFor="fe-name">Field Name (identifier)</label>
            <input
              id="fe-name"
              type="text"
              value={draft.name}
              onChange={(e) => update('name', e.target.value)}
              required
            />
          </div>

          <div className="form-field">
            <label htmlFor="fe-label">Label</label>
            <input
              id="fe-label"
              type="text"
              value={draft.label}
              onChange={(e) => update('label', e.target.value)}
              required
            />
          </div>

          <div className="form-field">
            <label htmlFor="fe-type">Type</label>
            <select
              id="fe-type"
              value={draft.type}
              onChange={(e) => update('type', e.target.value)}
            >
              {FIELD_TYPES.map((t) => (
                <option key={t} value={t}>{t}</option>
              ))}
            </select>
          </div>

          <div className="form-field">
            <label htmlFor="fe-placeholder">Placeholder</label>
            <input
              id="fe-placeholder"
              type="text"
              value={draft.placeholder}
              onChange={(e) => update('placeholder', e.target.value)}
            />
          </div>

          <div className="form-field">
            <label htmlFor="fe-default">Default Value</label>
            <input
              id="fe-default"
              type="text"
              value={draft.defaultValue}
              onChange={(e) => update('defaultValue', e.target.value)}
            />
          </div>

          <div className="form-field">
            <label htmlFor="fe-min">Min (length or number)</label>
            <input
              id="fe-min"
              type="number"
              step="any"
              value={draft.min}
              onChange={(e) => update('min', e.target.value)}
            />
          </div>

          <div className="form-field">
            <label htmlFor="fe-max">Max (length or number)</label>
            <input
              id="fe-max"
              type="number"
              step="any"
              value={draft.max}
              onChange={(e) => update('max', e.target.value)}
            />
          </div>
        </div>

        {draft.type === 'dropdown' && (
          <div className="form-field">
            <label htmlFor="fe-options">Dropdown Options (comma-separated)</label>
            <input
              id="fe-options"
              type="text"
              placeholder="e.g. CSE, IT, ECE, MECH"
              value={draft.optionsText}
              onChange={(e) => update('optionsText', e.target.value)}
            />
          </div>
        )}

        <div className="checkbox-row">
          <label>
            <input
              type="checkbox"
              checked={draft.required}
              onChange={(e) => update('required', e.target.checked)}
            />
            Required
          </label>
          <label>
            <input
              type="checkbox"
              checked={draft.unique}
              onChange={(e) => update('unique', e.target.checked)}
            />
            Unique
          </label>
          <label>
            <input
              type="checkbox"
              checked={draft.showInList}
              onChange={(e) => update('showInList', e.target.checked)}
            />
            Show in List
          </label>
        </div>

        <div className="modal-actions">
          <button type="button" className="btn btn-secondary" onClick={onCancel}>
            Cancel
          </button>
          <button type="submit" className="btn btn-primary">
            Save Field
          </button>
        </div>
      </form>
    </div>
  );
}
