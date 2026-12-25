// Root 4-step wizard for building and generating a Student App Builder project.
import { useEffect, useState } from 'react';
import { getPackPreset, generateZip, validateSpec } from './api.js';
import StarterPicker from './components/StarterPicker.jsx';
import EntityList from './components/EntityList.jsx';
import QuickAddChips from './components/QuickAddChips.jsx';
import FieldList from './components/FieldList.jsx';
import FieldEditor from './components/FieldEditor.jsx';

const STEPS = [
  { id: 1, title: '1. Choose type' },
  { id: 2, title: '2. App name & theme' },
  { id: 3, title: '3. Builder' },
  { id: 4, title: '4. Review & Generate' },
];

const THEMES = [
  { id: 'light', label: 'Light', bg: '#f4f6f9', accent: '#2563eb' },
  { id: 'dark', label: 'Dark', bg: '#0f172a', accent: '#38bdf8' },
  { id: 'ocean', label: 'Ocean', bg: '#f0f9ff', accent: '#0284c7' },
  { id: 'forest', label: 'Forest', bg: '#f0fdf4', accent: '#15803d' },
];

const INITIAL_SPEC = {
  projectType: 'crud',
  app: { name: 'Student Tracker', theme: 'light' },
  entities: [],
};

// Create a unique field name if the base name already exists on the entity.
function makeUniqueFieldName(baseName, existingFields) {
  const used = new Set(existingFields.map((f) => f.name.toLowerCase()));
  if (!used.has(baseName.toLowerCase())) {
    return baseName;
  }
  let counter = 2;
  while (used.has(`${baseName}${counter}`.toLowerCase())) {
    counter += 1;
  }
  return `${baseName}${counter}`;
}

export default function App() {
  const [step, setStep] = useState(1);
  const [spec, setSpec] = useState(INITIAL_SPEC);
  const [presets, setPresets] = useState([]);
  const [selectedEntityIndex, setSelectedEntityIndex] = useState(0);
  const [editingFieldIndex, setEditingFieldIndex] = useState(null);
  const [validationErrors, setValidationErrors] = useState([]);
  const [statusMessage, setStatusMessage] = useState('');

  // Load CRUD starter presets whenever entering Step 3 if not loaded yet.
  useEffect(() => {
    if (step === 3 && presets.length === 0) {
      getPackPreset('crud')
        .then((data) => {
          const list = data.presets || [];
          setPresets(list);
          if (spec.entities.length === 0 && list.length > 0) {
            setSpec((prev) => ({ ...prev, entities: [structuredClone(list[0])] }));
          }
        })
        .catch((err) => setStatusMessage(err.message || 'Could not load CRUD presets.'));
    }
  }, [step, presets.length, spec.entities.length]);

  // Re-validate the spec against the backend after every change.
  useEffect(() => {
    if (step < 2) return;
    let cancelled = false;
    validateSpec(spec)
      .then((result) => {
        if (!cancelled) {
          setValidationErrors(result.valid ? [] : (result.errors || []));
        }
      })
      .catch(() => {
        // Ignore transient network errors during typing.
      });
    return () => {
      cancelled = true;
    };
  }, [spec, step]);

  async function handleChooseCrud() {
    setStatusMessage('');
    try {
      const data = await getPackPreset('crud');
      const list = data.presets || [];
      setPresets(list);
      setSpec((prev) => ({
        ...prev,
        projectType: 'crud',
        entities: prev.entities.length > 0 ? prev.entities : (list[0] ? [structuredClone(list[0])] : []),
      }));
      setStep(2);
    } catch (err) {
      setStatusMessage(err.message || 'Could not load CRUD presets.');
    }
  }

  function handleSelectStarter(preset) {
    setSpec((prev) => ({ ...prev, entities: [structuredClone(preset)] }));
    setSelectedEntityIndex(0);
    setEditingFieldIndex(null);
  }

  function handleAddEntity(name) {
    const newEntity = { name, label: name, enabled: true, fields: [] };
    setSpec((prev) => {
      const nextEntities = [...prev.entities, newEntity];
      setSelectedEntityIndex(nextEntities.length - 1);
      return { ...prev, entities: nextEntities };
    });
  }

  function handleRenameEntity(index, newName) {
    setSpec((prev) => {
      const nextEntities = prev.entities.map((ent, i) =>
        i === index ? { ...ent, name: newName, label: newName } : ent
      );
      return { ...prev, entities: nextEntities };
    });
  }

  function handleRemoveEntity(index) {
    setSpec((prev) => {
      const nextEntities = prev.entities.filter((_, i) => i !== index);
      return { ...prev, entities: nextEntities };
    });
    setSelectedEntityIndex((prevIdx) => Math.max(0, prevIdx >= index ? prevIdx - 1 : prevIdx));
    setEditingFieldIndex(null);
  }

  function updateSelectedFields(updater) {
    setSpec((prev) => {
      const nextEntities = prev.entities.map((ent, i) =>
        i === selectedEntityIndex ? { ...ent, fields: updater(ent.fields) } : ent
      );
      return { ...prev, entities: nextEntities };
    });
  }

  function handleAddField(templateField) {
    const currentFields = spec.entities[selectedEntityIndex]?.fields || [];
    const base = templateField?.name || 'newField';
    const uniqueName = makeUniqueFieldName(base, currentFields);
    const fieldToAdd = templateField
      ? { ...templateField, name: uniqueName }
      : {
          name: uniqueName,
          label: 'New Field',
          type: 'text',
          required: false,
          placeholder: '',
          defaultValue: '',
          min: null,
          max: null,
          unique: false,
          showInList: true,
          options: [],
        };
    updateSelectedFields((fields) => [...fields, fieldToAdd]);
  }

  function handleSaveField(updatedField) {
    updateSelectedFields((fields) =>
      fields.map((f, i) => (i === editingFieldIndex ? updatedField : f))
    );
    setEditingFieldIndex(null);
  }

  function handleDeleteField(fieldIndex) {
    updateSelectedFields((fields) => fields.filter((_, i) => i !== fieldIndex));
  }

  async function handleValidateAndGenerate() {
    setStatusMessage('');
    try {
      const result = await validateSpec(spec);
      if (!result.valid) {
        setValidationErrors(result.errors || []);
        setStatusMessage('Please fix the validation errors before generating.');
        return;
      }
      await generateZip(spec);
      setStatusMessage('ZIP downloaded!');
    } catch (err) {
      setStatusMessage(err.message || 'Failed to generate ZIP.');
    }
  }

  const selectedEntity = spec.entities[selectedEntityIndex] || null;

  return (
    <div className="wizard-shell">
      <header className="wizard-header">
        <h1>Student App Builder</h1>
        <p className="wizard-subtitle">Design your app in 4 simple steps.</p>
      </header>

      <nav className="stepper" aria-label="Wizard steps">
        {STEPS.map((s) => (
          <button
            key={s.id}
            type="button"
            className={`step-btn${step === s.id ? ' active' : ''}`}
            onClick={() => setStep(s.id)}
          >
            {s.title}
          </button>
        ))}
      </nav>

      {statusMessage && <p role="status" className="validation-box">{statusMessage}</p>}

      <div className="card-panel">
        {step === 1 && (
          <section>
            <h2>Choose project type</h2>
            <button type="button" className="pack-card" onClick={handleChooseCrud}>
              <strong>CRUD App</strong>
              <span>Full-stack Spring Boot + React admin app with tables, forms, and H2 database.</span>
            </button>
          </section>
        )}

        {step === 2 && (
          <section>
            <h2>App details</h2>
            <div className="form-field">
              <label htmlFor="app-name-input">App Name</label>
              <input
                id="app-name-input"
                type="text"
                value={spec.app.name}
                placeholder="e.g. Student Tracker"
                onChange={(e) =>
                  setSpec((prev) => ({ ...prev, app: { ...prev.app, name: e.target.value } }))
                }
              />
            </div>

            <div className="form-field">
              <label>Theme</label>
              <div className="theme-swatches">
                {THEMES.map((t) => (
                  <button
                    key={t.id}
                    type="button"
                    className={`swatch-btn${spec.app.theme === t.id ? ' selected' : ''}`}
                    onClick={() =>
                      setSpec((prev) => ({ ...prev, app: { ...prev.app, theme: t.id } }))
                    }
                  >
                    <span
                      className="swatch-dot"
                      style={{ background: `linear-gradient(135deg, ${t.bg} 50%, ${t.accent} 50%)` }}
                    />
                    <span>{t.label}</span>
                  </button>
                ))}
              </div>
            </div>

            <div className="wizard-footer">
              <button type="button" className="btn btn-secondary" onClick={() => setStep(1)}>Back</button>
              <button type="button" className="btn btn-primary" onClick={() => setStep(3)}>Next</button>
            </div>
          </section>
        )}

        {step === 3 && (
          <section>
            <StarterPicker presets={presets} onSelectStarter={handleSelectStarter} />

            <div className="builder-columns">
              <EntityList
                entities={spec.entities}
                selectedIndex={selectedEntityIndex}
                validationErrors={validationErrors}
                onSelect={(idx) => {
                  setSelectedEntityIndex(idx);
                  setEditingFieldIndex(null);
                }}
                onAddEntity={handleAddEntity}
                onRenameEntity={handleRenameEntity}
                onRemoveEntity={handleRemoveEntity}
              />

              <div>
                {validationErrors.length > 0 && (
                  <div className="validation-box" role="alert">
                    <strong>Please fix these issues:</strong>
                    <ul>
                      {validationErrors.map((err, idx) => (
                        <li key={idx}>{err}</li>
                      ))}
                    </ul>
                  </div>
                )}

                {selectedEntity ? (
                  <>
                    <div className="field-toolbar">
                      <QuickAddChips onQuickAdd={handleAddField} />
                      <button
                        type="button"
                        className="btn btn-primary btn-sm"
                        onClick={() => handleAddField(null)}
                      >
                        Add field
                      </button>
                    </div>
                    <FieldList
                      fields={selectedEntity.fields}
                      onEditField={(idx) => setEditingFieldIndex(idx)}
                      onDeleteField={handleDeleteField}
                    />
                  </>
                ) : (
                  <p className="empty-fields">Add or select an entity on the left to edit its fields.</p>
                )}
              </div>
            </div>

            {editingFieldIndex !== null && selectedEntity?.fields[editingFieldIndex] && (
              <FieldEditor
                field={selectedEntity.fields[editingFieldIndex]}
                onSave={handleSaveField}
                onCancel={() => setEditingFieldIndex(null)}
              />
            )}

            <div className="wizard-footer">
              <button type="button" className="btn btn-secondary" onClick={() => setStep(2)}>Back</button>
              <button type="button" className="btn btn-primary" onClick={() => setStep(4)}>Next</button>
            </div>
          </section>
        )}

        {step === 4 && (
          <section>
            <h2>Review and Generate</h2>
            <pre style={{ background: '#f8fafc', padding: 12, borderRadius: 6, overflowX: 'auto' }}>
              {JSON.stringify(spec, null, 2)}
            </pre>
            <div className="wizard-footer">
              <button type="button" className="btn btn-secondary" onClick={() => setStep(3)}>Back</button>
              <button type="button" className="btn btn-primary" onClick={handleValidateAndGenerate}>
                Generate ZIP
              </button>
            </div>
          </section>
        )}
      </div>
    </div>
  );
}
