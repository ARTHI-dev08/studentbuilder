import { useEffect, useRef, useState } from 'react';
import { generateZip, getPackPreset, previewSpec, validateSpec } from './api.js';

const fieldTypes = ['text', 'longText', 'number', 'email', 'phone', 'date', 'boolean', 'dropdown', 'link'];
const sectionTypes = ['hero', 'about', 'skills', 'projects', 'experience', 'education', 'contact', 'links', 'customText'];
const themes = { crud: ['light', 'dark', 'ocean', 'forest'], portfolio: ['aurora', 'minimal', 'sunset'] };
const quickFields = [
  ['fullName', 'Full Name', 'text'], ['email', 'Email', 'email'], ['phone', 'Phone', 'phone'],
  ['description', 'Description', 'longText'], ['website', 'Website', 'link'],
];
const blankField = (name = 'newField', label = 'New Field', type = 'text') => ({
  name, label, type, required: false, placeholder: '', defaultValue: '', min: null, max: null,
  unique: false, showInList: true, options: [],
});
const cleanName = (prefix, items) => {
  let index = 1;
  let candidate = prefix;
  while (items.some(item => item.name.toLowerCase() === candidate.toLowerCase())) candidate = prefix + ++index;
  return candidate;
};
const getChildren = (spec, sel) => {
  const root = spec.projectType === 'portfolio' ? spec.pages : spec.entities;
  const item = root?.[sel.index];
  const section = item?.sections?.[sel.sectionIndex];
  return { root, item, section, fields: spec.projectType === 'portfolio' ? section?.fields : item?.fields };
};
const title = value => value?.replace(/([A-Z])/g, ' $1').replace(/^./, char => char.toUpperCase()) || '';

function Icon({ name, size = 18 }) {
  const paths = {
    grid: <><rect x="2" y="2" width="8" height="8" rx="2"/><rect x="14" y="2" width="8" height="8" rx="2"/><rect x="2" y="14" width="8" height="8" rx="2"/><rect x="14" y="14" width="8" height="8" rx="2"/></>,
    page: <><path d="M5 2h9l5 5v15H5z"/><path d="M14 2v6h5M8 13h8M8 17h6"/></>,
    section: <><rect x="2" y="3" width="20" height="18" rx="2"/><path d="M2 9h20M7 14h10M7 17h7"/></>,
    field: <><path d="M3 7h18M7 3v18M3 17h18"/></>,
    arrow: <path d="M4 12h16m-6-6 6 6-6 6"/>,
    code: <path d="m8 5-6 7 6 7m8-14 6 7-6 7"/>,
  };
  return <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{paths[name]}</svg>;
}

function Outline({ spec, selected, select, add, remove, move, errors }) {
  const drag = useRef(null);
  const portfolio = spec.projectType === 'portfolio';
  const root = portfolio ? spec.pages : spec.entities;
  const badge = name => errors.some(error => error.toLowerCase().includes((name || '').toLowerCase())) ? <b className="error-dot" aria-label="Validation error">!</b> : null;
  const row = (kind, label, value, sel, path, depth, extra) => <div key={path.join('-')} className={'outline-row depth-' + depth + (selected.kind === kind && selected.index === sel.index && selected.sectionIndex === sel.sectionIndex && selected.fieldIndex === sel.fieldIndex ? ' chosen' : '')}
    draggable onDragStart={() => { drag.current = { kind, path }; }} onDragOver={event => event.preventDefault()} onDrop={event => { event.preventDefault(); if (drag.current?.kind === kind) move(drag.current.path, path); }}>
    <button type="button" className="tree-item" onClick={() => select(sel)}><Icon name={kind === 'entity' ? 'grid' : kind === 'page' ? 'page' : kind === 'section' ? 'section' : 'field'} /><span>{label || value || 'Untitled'}</span><small>{kind}</small>{badge(value)}</button>
    {extra}
  </div>;
  return <aside className="outline panel" aria-label="Structure outline">
    <div className="panel-title"><div><span className="eyebrow">WORKSPACE</span><h2>Structure</h2></div><button className="icon-button" title="Project settings" onClick={() => select({ kind: 'project' })}>⚙</button></div>
    <div className="tree-root"><Icon name="grid" /> <strong>{spec.app.name || 'Your project'}</strong><small>project</small></div>
    {root?.length ? root.map((item, index) => <div key={index}>
      {row(portfolio ? 'page' : 'entity', item.label, item.name, { kind: portfolio ? 'page' : 'entity', index }, [index], 0,
        <button className="mini-add" title={portfolio ? 'Add section' : 'Add field'} onClick={() => add(portfolio ? 'section' : 'field', index)}>+ Add {portfolio ? 'section' : 'field'}</button>)}
      {portfolio ? item.sections?.map((section, sectionIndex) => <div key={sectionIndex}>
        {row('section', section.label, section.name, { kind: 'section', index, sectionIndex }, [index, sectionIndex], 1,
          <button className="mini-add" title="Add field" onClick={() => add('field', index, sectionIndex)}>+ Add field</button>)}
        {section.fields?.map((field, fieldIndex) => row('field', field.label, field.name, { kind: 'field', index, sectionIndex, fieldIndex }, [index, sectionIndex, fieldIndex], 2))}
      </div>) : item.fields?.map((field, fieldIndex) => row('field', field.label, field.name, { kind: 'field', index, fieldIndex }, [index, fieldIndex], 1))}
    </div>) : <p className="empty-hint">Start by adding {portfolio ? 'a page' : 'an entity'}.</p>}
    <button className="outline-add" onClick={() => add(portfolio ? 'page' : 'entity')}>+ Add {portfolio ? 'page' : 'entity'}</button>
    {selected.kind !== 'project' && <button className="quiet-danger" onClick={remove}>Remove selected {selected.kind}</button>}
    <div className="legend"><strong>Structure guide</strong><p><b>Page</b> groups content · <b>Section</b> is a block on a page · <b>Field</b> holds a value · <b>Entity</b> stores records.</p><span>Drag rows to reorder them.</span></div>
  </aside>;
}

function LivePreview({ spec, select }) {
  const portfolio = spec.projectType === 'portfolio';
  const root = portfolio ? spec.pages : spec.entities;
  return <div className={'preview-canvas theme-' + spec.app.theme}>
    {portfolio ? <div className="mini-site"><div className="mini-nav"><b>✦ {spec.app.name || 'Your portfolio'}</b><span>{root?.flatMap(page => page.sections || []).map(section => section.label).join('　')}</span></div>
      {root?.map((page, index) => page.sections?.map((section, sectionIndex) => <div key={index + '-' + sectionIndex} className={'mini-section mini-' + section.type} onClick={() => select({ kind: 'section', index, sectionIndex })} role="button" tabIndex={0} onKeyDown={event => { if (event.key === 'Enter') select({ kind: 'section', index, sectionIndex }); }}>
        {section.type === 'hero' ? <><small>✦ PORTFOLIO</small><h2>{section.fields?.find(field => field.name === 'headline')?.defaultValue || spec.app.name || 'Your headline'}</h2><p>{section.fields?.find(field => field.name === 'description')?.defaultValue || 'A short introduction goes here.'}</p><span className="fake-button">Explore work ↗</span></> : <><small>{section.type.toUpperCase()}</small><h3>{section.label || title(section.type)}</h3><div className="mini-content">{section.fields?.length ? section.fields.map((field, fieldIndex) => <div key={fieldIndex} onClick={event => { event.stopPropagation(); select({ kind: 'field', index, sectionIndex, fieldIndex }); }}><b>{field.label}</b><span>{field.defaultValue || field.placeholder || 'Edit this field in the inspector'}</span></div>) : <p>Add a field to fill this section.</p>}</div></>}
      </div>))}</div> : <div className="mini-admin"><div className="mini-sidebar"><b>◈ {spec.app.name || 'Your app'}</b>{root?.map((entity, index) => <button key={index} onClick={() => select({ kind: 'entity', index })}>{entity.label || entity.name}</button>)}</div><div className="mini-main"><span className="eyebrow">OVERVIEW</span><h2>{root?.[0]?.label || 'Your dashboard'}</h2><p>Manage your records in one place.</p><div className="mini-table"><div>Search records…</div><div className="mini-th">{root?.[0]?.fields?.map((field, fieldIndex) => field.showInList && <button key={field.name} onClick={() => select({ kind: 'field', index: 0, fieldIndex })}>{field.label}</button>)}</div><div className="mini-empty">Your records will appear here.</div></div></div></div>}
  </div>;
}

function Inspector({ spec, selected, change, add }) {
  const { item, section, fields } = getChildren(spec, selected);
  const value = selected.kind === 'project' ? spec.app : selected.kind === 'field' ? fields?.[selected.fieldIndex] : selected.kind === 'section' ? section : item;
  const update = (key, next) => change(key, next);
  if (!value) return <aside className="inspector panel"><div className="panel-title"><h2>Inspector</h2></div><p className="empty-hint">Select an item in the outline or preview to edit it.</p></aside>;
  const input = (key, label, help, kind = 'text') => <label className="inspector-field"><span>{label}</span>{kind === 'textarea' ? <textarea value={value[key] ?? ''} onChange={event => update(key, event.target.value)} /> : <input type={kind} value={value[key] ?? ''} onChange={event => update(key, kind === 'number' ? (event.target.value === '' ? null : Number(event.target.value)) : event.target.value)} />}<small>{help}</small></label>;
  return <aside className="inspector panel" aria-label="Inspector"><div className="panel-title"><div><span className="eyebrow">PROPERTIES</span><h2>{title(selected.kind)}</h2></div><span className="type-pill">{selected.kind}</span></div>
    {selected.kind === 'project' ? <>{input('name', 'App name', 'Example: Student Tracker')}<p className="help-card">Choose the project type, language and theme in the earlier steps.</p></> : <>
      {input('name', 'Identifier', 'Use letters, numbers and underscores. Start with a letter.')}
      {input('label', 'Display label', 'Text your visitors or users will see.')}
      {selected.kind === 'section' && <label className="inspector-field"><span>Section type</span><select value={value.type} onChange={event => update('type', event.target.value)}>{sectionTypes.map(type => <option key={type} value={type}>{title(type)}</option>)}</select><small>Controls how this block looks in the generated portfolio.</small></label>}
      {selected.kind === 'field' && <>
        <label className="inspector-field"><span>Field type</span><select value={value.type} onChange={event => update('type', event.target.value)}>{fieldTypes.map(type => <option key={type} value={type}>{title(type)}</option>)}</select><small>Example: Email checks for a valid address.</small></label>
        {input('placeholder', 'Placeholder', 'Example text shown before the user types.')}
        {input('defaultValue', 'Content / default value', section?.type === 'skills'
          ? 'Enter one skill per line, for example: React, Java, CSS.'
          : section?.type === 'contact'
            ? 'Optional starter value for this contact input.'
            : 'This text appears in the generated portfolio. Fill it before generating.', 'textarea')}
        <div className="inspector-pair">{input('min', 'Minimum', 'Minimum length or number.', 'number')}{input('max', 'Maximum', 'Maximum length or number.', 'number')}</div>
        {['required', 'unique', 'showInList'].map(key => <label className="check-field" key={key}><input type="checkbox" checked={Boolean(value[key])} onChange={event => update(key, event.target.checked)} /><span>{title(key)}</span></label>)}
        {value.type === 'dropdown' && <label className="inspector-field"><span>Options</span><textarea value={(value.options || []).join('\n')} onChange={event => update('options', event.target.value.split('\n').filter(Boolean))} /><small>One choice per line. Example: Science, Arts, Commerce.</small></label>}
      </>}
      {(selected.kind === 'entity' || selected.kind === 'section') && <><button className="outline-add" onClick={() => add('field', selected.index, selected.sectionIndex)}>+ Add field</button><div className="quick-add"><small>QUICK ADD</small>{quickFields.map(([name, label, type]) => <button key={name} onClick={() => add('field', selected.index, selected.sectionIndex, [name, label, type])}>+ {label}</button>)}</div></>}
      {selected.kind === 'page' && <button className="outline-add" onClick={() => add('section', selected.index)}>+ Add section</button>}
    </>}
  </aside>;
}

export default function BuilderApp() {
  const [step, setStep] = useState(1);
  const [spec, setSpec] = useState({ projectType: 'crud', target: 'java', app: { name: 'Student Tracker', theme: 'light' }, entities: [], pages: [] });
  const [selected, setSelected] = useState({ kind: 'project' });
  const [tab, setTab] = useState('preview');
  const [errors, setErrors] = useState([]);
  const [files, setFiles] = useState([]);
  const [status, setStatus] = useState('');
  const [presets, setPresets] = useState([]);
  const past = useRef([]);
  const future = useRef([]);
  const drag = useRef(null);
  const changeSpec = mutator => { const next = structuredClone(spec); mutator(next); past.current.push(spec); future.current = []; setSpec(next); };
  const undo = () => { if (past.current.length) { future.current.push(spec); setSpec(past.current.pop()); } };
  const redo = () => { if (future.current.length) { past.current.push(spec); setSpec(future.current.pop()); } };

  useEffect(() => {
    if (step < 4) return;
    const timer = setTimeout(() => { validateSpec(spec).then(result => setErrors(result.errors || [])).catch(() => setErrors(['Connect the platform backend to validate this spec.'])); previewSpec(spec).then(result => setFiles(result.files || [])).catch(() => setFiles([])); }, 300);
    return () => clearTimeout(timer);
  }, [spec, step]);

  async function choose(type) {
    setStatus('');
    try {
      const data = await getPackPreset(type);
      setPresets(data.presets || []);
      const starter = structuredClone(data.presets?.[0]);
      const next = { projectType: type, target: 'java', app: { name: type === 'portfolio' ? 'My Portfolio' : 'Student Tracker', theme: type === 'portfolio' ? 'aurora' : 'light' }, pages: type === 'portfolio' && starter ? [starter] : [], entities: type === 'crud' && starter ? [starter] : [] };
      setSpec(next); past.current = []; future.current = []; setSelected({ kind: 'project' }); setStep(2);
    } catch (error) { setStatus(error.message || 'Could not load a starter project. Start the platform backend and try again.'); }
  }
  function changeSelected(key, value) {
    changeSpec(next => { const { item, section, fields } = getChildren(next, selected); const target = selected.kind === 'project' ? next.app : selected.kind === 'field' ? fields[selected.fieldIndex] : selected.kind === 'section' ? section : item; target[key] = value; });
  }
  function add(kind, index, sectionIndex, quick) {
    changeSpec(next => {
      const root = next.projectType === 'portfolio' ? next.pages : next.entities;
      if (kind === 'page' || kind === 'entity') { root.push({ name: cleanName(kind === 'page' ? 'Page' : 'Entity', root), label: 'New ' + title(kind), enabled: true, ...(kind === 'page' ? { sections: [] } : { fields: [] }) }); setSelected({ kind, index: root.length - 1 }); }
      if (kind === 'section') { const sections = root[index].sections; sections.push({ name: cleanName('section', sections), label: 'New Section', type: 'about', fields: [] }); setSelected({ kind, index, sectionIndex: sections.length - 1 }); }
      if (kind === 'field') { const fields = next.projectType === 'portfolio' ? root[index].sections[sectionIndex].fields : root[index].fields; const field = quick ? blankField(...quick) : blankField(); field.name = cleanName(field.name, fields); fields.push(field); setSelected({ kind, index, sectionIndex, fieldIndex: fields.length - 1 }); }
    });
  }
  function remove() {
    changeSpec(next => { const { root, item, section } = getChildren(next, selected); if (selected.kind === 'page' || selected.kind === 'entity') root.splice(selected.index, 1); if (selected.kind === 'section') item.sections.splice(selected.sectionIndex, 1); if (selected.kind === 'field') (next.projectType === 'portfolio' ? section.fields : item.fields).splice(selected.fieldIndex, 1); });
    setSelected({ kind: 'project' });
  }
  function move(from, to) {
    if (from.length !== to.length || from.slice(0, -1).some((part, index) => part !== to[index])) return;
    changeSpec(next => { const root = next.projectType === 'portfolio' ? next.pages : next.entities; const list = from.length === 1 ? root : from.length === 2 ? (next.projectType === 'portfolio' ? root[from[0]].sections : root[from[0]].fields) : root[from[0]].sections[from[1]].fields; list.splice(to.at(-1), 0, list.splice(from.at(-1), 1)[0]); });
  }
  async function download() {
    setStatus('Validating your project…');
    try { const result = await validateSpec(spec); setErrors(result.errors || []); if (!result.valid) { setStatus('Fix the issues listed below before generating.'); return; } await generateZip(spec); setStatus('ZIP downloaded from the current design. Generate again after any edits.'); }
    catch (error) { setStatus(error.message || 'Generation failed.'); }
  }
  const steps = ['Project type', 'Language', 'App details', 'Builder', 'Review & generate'];
  return <div className="builder-app"><header className="topbar"><div className="brand"><span className="brand-icon"><Icon name="grid" size={20} /></span><span>Student<span className="brand-accent">Builder</span></span></div><span className="topbar-tag">Learn application design by building it</span><a href="#footer">About this tool</a></header>
    <main><div className={'hero-heading' + (step === 1 ? ' first-step-hero' : '')}><div><span className="eyebrow">FROM IDEA TO SOURCE CODE</span>{step === 1 ? <><h1 className="hero-title"><span>Design it.</span><span className="accent">Understand it.</span><span>Download it.</span></h1><p className="hero-subline">Design a project you understand, then download code you can explain.</p></> : <><h1>Design it. <em>Understand it.</em> Download it.</h1><p>Design a project you understand, then download code you can explain.</p></>}</div>{step === 1 ? <div className="hero-side"><span className="how-title">How it works</span><ol className="how-list">
      <li><span className="how-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg></span><span><strong>Choose a project type</strong><small>Portfolio website or CRUD application</small></span></li>
      <li><span className="how-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d="M8 5 2 12l6 7M16 5l6 7-6 7M14 3l-4 18"/></svg></span><span><strong>Pick your language</strong><small>Java Spring Boot or C# .NET</small></span></li>
      <li><span className="how-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="2"/><path d="M3 9h18M9 9v12M13 13h5M13 17h4"/></svg></span><span><strong>Design every page and field</strong><small>You decide the structure</small></span></li>
      <li><span className="how-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d="M12 3v12m-4-4 4 4 4-4M4 17v3h16v-3"/></svg></span><span><strong>Download and learn</strong><small>Every generated file is explained</small></span></li>
    </ol></div> : <div className="step-count">STEP {String(step).padStart(2, '0')} <span>/ 05</span></div>}</div>
      <nav className={'steps' + (step === 1 ? ' first-step-steps' : '')} aria-label="Builder steps">{steps.map((label, index) => <button key={label} type="button" className={step === index + 1 ? 'active' : ''} onClick={() => setStep(index + 1)}><span>{index + 1}</span>{label}</button>)}{step === 1 && <span className="steps-count">STEP 01 <span>/ 05</span></span>}</nav>
      {status && <div className="status-banner" role="status">{status}</div>}
      {step === 1 && <section className="choice-section first-step-choices"><div className="section-intro"><span className="eyebrow">01 / START HERE&nbsp; Pick a foundation. You can shape every detail in the builder.</span></div><div className="choice-grid"><button className="choice-card" onClick={() => choose('portfolio')}><div className="choice-art portfolio-art"><div><span>✦ ALEX MORGAN</span><strong>Building the<br/>future, one<br/>pixel at a time.</strong><i>Explore work ↗</i></div></div><span className="choice-icon">✦</span><h3>Developer portfolio</h3><p>Showcase your work, skills, journey and contact details in a polished site.</p><span className="card-link">Choose portfolio <Icon name="arrow" /></span></button><button className="choice-card" onClick={() => choose('crud')}><div className="choice-art crud-art"><div><b>◈ Dashboard</b><div><span>Search records…</span><span>+ Add new</span></div><hr/><p>Student　　　　 Email　　　 Branch</p><p>Alex Morgan　　 alex@college.edu　 CS</p><p>Priya Shah　　 priya@college.edu　 IT</p></div></div><span className="choice-icon">◈</span><h3>CRUD application</h3><p>Create an admin dashboard with forms, tables and a working database API.</p><span className="card-link">Choose CRUD app <Icon name="arrow" /></span></button></div></section>}
      {step === 2 && <section className="choice-section"><div className="section-intro"><span className="eyebrow">02 / CHOOSE YOUR STACK</span><h2>What language powers it?</h2><p>The same React frontend works with either backend.</p></div><div className="choice-grid language-grid">{[['java', 'Java', 'Spring Boot · JPA · H2', '☕'], ['csharp', 'C#', 'ASP.NET Core · EF Core · SQLite', '♯']].map(([id, label, detail, icon]) => <button key={id} className={'language-card ' + (spec.target === id ? 'selected' : '')} onClick={() => changeSpec(next => { next.target = id; })}><span className="language-icon">{icon}</span><span><strong>{label}</strong><small>{detail}</small></span><span className="radio-dot" /></button>)}</div><div className="step-actions"><button className="secondary" onClick={() => setStep(1)}>← Back</button><button className="primary" onClick={() => setStep(3)}>Continue <Icon name="arrow" /></button></div></section>}
      {step === 3 && <section className="details-layout"><div className="section-intro"><span className="eyebrow">03 / MAKE IT YOURS</span><h2>Give your project a name.</h2><p>Choose a color direction. You can change both later.</p></div><div className="details-card"><label>Project name<input value={spec.app.name} placeholder="e.g. Campus Companion" onChange={event => changeSpec(next => { next.app.name = event.target.value; })} /></label><div className="theme-heading"><strong>Theme</strong><p>A preview of your app's visual style.</p></div><div className="theme-grid">{themes[spec.projectType].map(theme => <button key={theme} className={'theme-option theme-' + theme + (spec.app.theme === theme ? ' chosen' : '')} onClick={() => changeSpec(next => { next.app.theme = theme; })}><span><i /><i /><i /></span><b>{title(theme)}</b></button>)}</div></div><div className="step-actions"><button className="secondary" onClick={() => setStep(2)}>← Back</button><button className="primary" onClick={() => setStep(4)}>Open builder <Icon name="arrow" /></button></div></section>}
      {step === 4 && <section className="workspace"><div className="workspace-bar"><div><span className="eyebrow">04 / DESIGN WORKSPACE</span><h2>Make it yours, piece by piece.</h2></div><div className="workspace-actions"><span>Changes saved in this session</span><button onClick={undo} disabled={!past.current.length}>↶ Undo</button><button onClick={redo} disabled={!future.current.length}>↷ Redo</button><button className="primary" onClick={() => setStep(5)}>Review <Icon name="arrow" /></button></div></div><div className="preset-row"><span>STARTER PRESETS</span>{presets.map((preset, index) => <button key={index} onClick={() => { changeSpec(next => { if (next.projectType === 'portfolio') next.pages = [structuredClone(preset)]; else next.entities = [structuredClone(preset)]; }); setSelected({ kind: 'project' }); }}>{preset.label || preset.name}</button>)}</div><div className="workspace-grid"><Outline spec={spec} selected={selected} select={setSelected} add={add} remove={remove} move={move} errors={errors} /><div className="center-panel panel"><div className="center-tabs"><button className={tab === 'preview' ? 'active' : ''} onClick={() => setTab('preview')}>◉ Live preview</button><button className={tab === 'learn' ? 'active' : ''} onClick={() => setTab('learn')}><Icon name="code" /> Learn</button><span>{spec.app.theme} theme</span></div>{tab === 'preview' ? <LivePreview spec={spec} select={setSelected} /> : <div className="learn-panel"><h3>Your project spec</h3><p>This JSON is the single input to the generator.</p><pre>{JSON.stringify(spec, null, 2)}</pre><h3>Files your project will contain</h3>{files.length ? <ul>{files.map(file => <li key={file}><code>{file}</code><span>{file.endsWith('README.md') ? 'How to run the project' : file.includes('content.json') ? 'Editable portfolio content' : file.includes('Program.cs') || file.includes('Application.java') ? 'Starts the backend' : file.includes('styles.css') ? 'Theme and layout styles' : file.includes('api') || file.includes('Controller') ? 'REST API endpoint' : 'Part of the generated app'}</span></li>)}</ul> : <p>Fix validation issues to see the file tree.</p>}</div>}</div><Inspector spec={spec} selected={selected} change={changeSelected} add={add} /></div>{errors.length > 0 && <div className="errors" role="alert"><strong>Fix these before generating</strong><ul>{errors.map((error, index) => <li key={index}>{error}</li>)}</ul></div>}</section>}
      {step === 5 && <section className="review"><div className="section-intro"><span className="eyebrow">05 / READY TO BUILD</span><h2>Review your project.</h2><p>Check the choices below, then download your ready-to-run source ZIP.</p></div><div className="review-grid"><div className="review-card"><span>PROJECT</span><strong>{spec.app.name}</strong><small>{title(spec.projectType)} · {spec.target === 'java' ? 'Java Spring Boot' : 'C# ASP.NET Core'} · {title(spec.app.theme)}</small></div><div className="review-card"><span>STRUCTURE</span><strong>{(spec.projectType === 'portfolio' ? spec.pages : spec.entities).length} {spec.projectType === 'portfolio' ? 'pages' : 'entities'}</strong><small>{spec.projectType === 'portfolio' ? spec.pages.flatMap(page => page.sections || []).length + ' sections' : spec.entities.flatMap(entity => entity.fields || []).length + ' fields'}</small></div><div className="review-card"><span>GENERATED FILES</span><strong>{files.length}</strong><small>Source files in your ZIP</small></div></div>{errors.length > 0 && <div className="errors" role="alert"><strong>Fix these issues in Builder</strong><ul>{errors.map((error, index) => <li key={index}>{error}</li>)}</ul></div>}<div className="step-actions"><button className="secondary" onClick={() => setStep(4)}>← Back to builder</button><button className="primary" onClick={download}>Generate source ZIP ↓</button></div></section>}
    </main><footer id="footer"><span>✦ StudentBuilder</span><p>Built for students who want to understand what they create.</p><small>One spec · One engine · Projects you can explain</small></footer>
  </div>;
}
