// Portfolio content is kept in content.json so students can edit copy without JSX.
import { useState } from 'react';
import content from './content.json';

const sections = content.pages.flatMap(page => page.sections);
const text = (section, name, fallback = '') => section.fields.find(field => field.name === name)?.value || fallback;
const lines = value => value.split('\n').map(item => item.trim()).filter(Boolean);

function Contact({ section }) {
  const [status, setStatus] = useState('');
  const [sending, setSending] = useState(false);
  async function submit(event) {
    event.preventDefault();
    setSending(true);
    setStatus('');
    const form = new FormData(event.currentTarget);
    const data = Object.fromEntries(form.entries());
    try {
      const response = await fetch('/api/messages', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) });
      if (!response.ok) throw new Error('Message could not be sent. Please try again.');
      event.currentTarget.reset();
      setStatus('Message sent. Thank you!');
    } catch (error) {
      setStatus(error.message);
    } finally {
      setSending(false);
    }
  }
  return <form onSubmit={submit} className="contact-form">
    {section.fields.map(field => <label key={field.name}>{field.label}
      {field.type === 'longText' ? <textarea name={field.name} required={field.required} placeholder={field.placeholder} /> :
        <input name={field.name} type={field.type === 'email' ? 'email' : 'text'} required={field.required} placeholder={field.placeholder} />}
    </label>)}
    <button className="button primary" disabled={sending}>{sending ? 'Sending…' : 'Send message ↗'}</button>
    <p role="status">{status}</p>
  </form>;
}

function Section({ section }) {
  const description = text(section, 'description', section.fields.map(field => field.value).filter(Boolean).join(' · '));
  if (section.type === 'hero') return <section id={section.name} className="hero">
    <span className="eyebrow">✦ AVAILABLE FOR NEW OPPORTUNITIES</span>
    <h1>{text(section, 'headline', content.appName)}</h1>
    <p className="hero-copy">{text(section, 'description', 'I build thoughtful digital experiences.')}</p>
    <a className="button primary" href="#projects">Explore my work <span aria-hidden="true">↗</span></a>
    <span className="hero-orb" aria-hidden="true" />
  </section>;
  if (section.type === 'contact') return <section id={section.name} className="content-section contact-section"><div className="section-heading"><span className="eyebrow">LET'S CONNECT</span><h2>{section.label}</h2><p>Have a project in mind? Send a note.</p></div><Contact section={section} /></section>;
  if (section.type === 'projects') return <section id={section.name} className="content-section"><div className="section-heading"><span className="eyebrow">SELECTED WORK</span><h2>{section.label}</h2></div><div className="card-grid">{section.fields.map((field, index) => <article className="project-card" key={field.name}><div className="card-art" aria-hidden="true">{String(index + 1).padStart(2, '0')}</div><div className="card-body"><span className="eyebrow">PROJECT {String(index + 1).padStart(2, '0')}</span><h3>{field.label}</h3><p>{field.value}</p></div></article>)}</div></section>;
  if (section.type === 'skills') return <section id={section.name} className="content-section"><div className="section-heading"><span className="eyebrow">TOOLKIT</span><h2>{section.label}</h2></div><div className="chips">{section.fields.flatMap(field => lines(field.value || field.label)).map((skill, index) => <span className="chip" key={index}>{skill}</span>)}</div></section>;
  if (section.type === 'experience' || section.type === 'education') return <section id={section.name} className="content-section"><div className="section-heading"><span className="eyebrow">JOURNEY</span><h2>{section.label}</h2></div><div className="timeline">{section.fields.map(field => <article key={field.name} className="timeline-item"><h3>{field.label}</h3><p>{field.value}</p></article>)}</div></section>;
  if (section.type === 'links') return <section id={section.name} className="content-section"><div className="section-heading"><h2>{section.label}</h2></div><div className="links">{section.fields.map(field => <a key={field.name} href={field.value} target="_blank" rel="noreferrer">{field.label} ↗</a>)}</div></section>;
  return <section id={section.name} className="content-section prose"><div className="section-heading"><span className="eyebrow">A LITTLE ABOUT ME</span><h2>{section.label}</h2></div><p>{description}</p></section>;
}

export default function App() {
  const [light, setLight] = useState(content.theme === 'minimal');
  return <div className="site" data-theme={content.theme} data-mode={light ? 'light' : 'dark'}>
    <a className="skip-link" href="#main">Skip to content</a>
    <header className="site-header"><a href="#main" className="brand" aria-label={content.appName + ' home'}><span className="brand-mark">✦</span>{content.appName}</a><nav aria-label="Main navigation">{sections.filter(section => section.type !== 'hero').map(section => <a key={section.name} href={'#' + section.name}>{section.label}</a>)}</nav><button className="theme-toggle" onClick={() => setLight(!light)} aria-label={light ? 'Switch to dark mode' : 'Switch to light mode'} title="Toggle theme">{light ? '☾' : '☼'}</button></header>
    <main id="main">{sections.map(section => <Section key={section.name} section={section} />)}</main>
    <footer><span>© {new Date().getFullYear()} {content.appName}</span><span>Designed and built with care · <a href="#main">Back to top ↑</a></span></footer>
  </div>;
}
