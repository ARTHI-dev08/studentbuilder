// Root 4-step wizard for building and generating a Student App Builder project.
import { useState } from 'react';
import { getPackPreset, generateZip, validateSpec } from './api.js';

const STEPS = [
  { id: 1, title: '1. Choose type' },
  { id: 2, title: '2. App name & theme' },
  { id: 3, title: '3. Builder' },
  { id: 4, title: '4. Review & Generate' },
];

const INITIAL_SPEC = {
  projectType: 'crud',
  app: { name: 'Student Tracker', theme: 'light' },
  entities: [],
};

export default function App() {
  const [step, setStep] = useState(1);
  const [spec, setSpec] = useState(INITIAL_SPEC);
  const [loadingPreset, setLoadingPreset] = useState(false);
  const [statusMessage, setStatusMessage] = useState('');

  // Load the starter preset for the chosen pack and advance to Step 2.
  async function handleChooseType(type) {
    setLoadingPreset(true);
    setStatusMessage('');
    try {
      const preset = await getPackPreset(type);
      setSpec(preset);
      setStep(2);
    } catch (err) {
      setStatusMessage(err.message || 'Could not load preset.');
    } finally {
      setLoadingPreset(false);
    }
  }

  async function handleValidateAndGenerate() {
    setStatusMessage('');
    try {
      const result = await validateSpec(spec);
      if (!result.valid) {
        setStatusMessage(result.errors?.join(' ') || 'Spec validation failed.');
        return;
      }
      await generateZip(spec);
      setStatusMessage('ZIP downloaded!');
    } catch (err) {
      setStatusMessage(err.message || 'Failed to generate ZIP.');
    }
  }

  return (
    <div style={{ maxWidth: 900, margin: '40px auto', padding: '0 20px', fontFamily: 'system-ui, sans-serif' }}>
      <header style={{ marginBottom: 24 }}>
        <h1 style={{ margin: 0 }}>Student App Builder</h1>
        <p style={{ color: '#64748b', marginTop: 6 }}>Design your app in 4 simple steps.</p>
      </header>

      {/* Stepper */}
      <nav aria-label="Wizard steps" style={{ display: 'flex', gap: 8, marginBottom: 24, flexWrap: 'wrap' }}>
        {STEPS.map((s) => (
          <button
            key={s.id}
            type="button"
            onClick={() => setStep(s.id)}
            style={{
              padding: '8px 14px',
              borderRadius: 6,
              border: '1px solid #cbd5e1',
              background: step === s.id ? '#2563eb' : '#ffffff',
              color: step === s.id ? '#ffffff' : '#0f172a',
              cursor: 'pointer',
              fontWeight: step === s.id ? 600 : 400,
            }}
          >
            {s.title}
          </button>
        ))}
      </nav>

      {statusMessage && (
        <p role="status" style={{ padding: 12, background: '#f1f5f9', borderRadius: 6 }}>
          {statusMessage}
        </p>
      )}

      {/* Step 1: Choose type (CRUD card only for now) */}
      {step === 1 && (
        <section>
          <h2>Choose project type</h2>
          <button
            type="button"
            disabled={loadingPreset}
            onClick={() => handleChooseType('crud')}
            style={{
              textAlign: 'left',
              padding: 20,
              borderRadius: 8,
              border: '2px solid #2563eb',
              background: '#eff6ff',
              cursor: 'pointer',
              maxWidth: 320,
            }}
          >
            <strong style={{ display: 'block', fontSize: '1.1rem', marginBottom: 6 }}>CRUD App</strong>
            <span style={{ color: '#475569' }}>
              Full-stack Spring Boot + React admin app with tables, forms, and H2 database.
            </span>
          </button>
        </section>
      )}

      {/* Step 2: App name and theme (placeholder for next piece) */}
      {step === 2 && (
        <section>
          <h2>App name and theme</h2>
          <p>Current app: <strong>{spec.app?.name}</strong> ({spec.app?.theme} theme)</p>
          <div style={{ display: 'flex', gap: 8 }}>
            <button type="button" onClick={() => setStep(1)}>Back</button>
            <button type="button" onClick={() => setStep(3)}>Next</button>
          </div>
        </section>
      )}

      {/* Step 3: Builder (placeholder for next piece) */}
      {step === 3 && (
        <section>
          <h2>Builder</h2>
          <p>Entities configured: {spec.entities?.length || 0}</p>
          <div style={{ display: 'flex', gap: 8 }}>
            <button type="button" onClick={() => setStep(2)}>Back</button>
            <button type="button" onClick={() => setStep(4)}>Next</button>
          </div>
        </section>
      )}

      {/* Step 4: Review and Generate */}
      {step === 4 && (
        <section>
          <h2>Review and Generate</h2>
          <pre style={{ background: '#f8fafc', padding: 12, borderRadius: 6, overflowX: 'auto' }}>
            {JSON.stringify(spec, null, 2)}
          </pre>
          <div style={{ display: 'flex', gap: 8 }}>
            <button type="button" onClick={() => setStep(3)}>Back</button>
            <button type="button" onClick={handleValidateAndGenerate}>Generate ZIP</button>
          </div>
        </section>
      )}
    </div>
  );
}
