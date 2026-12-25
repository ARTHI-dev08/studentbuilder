// Main admin layout for ${project.appName} with sidebar navigation between entities.
import { useState } from 'react';
import EntityPage from './EntityPage.jsx';

// Entity metadata generated from your app specification.
const ENTITIES = [
<#list project.sections as section>
  {
    name: '${section.name?js_string}',
    label: '${section.label?js_string}',
    apiPath: '${section.apiPath?js_string}',
    fields: [
<#list section.fields as f>
      {
        name: '${f.name?js_string}',
        label: '${f.label?js_string}',
        type: '${f.type?js_string}',
        placeholder: '${f.placeholder?js_string}',
        defaultValue: '${f.defaultValue?js_string}',
        htmlInputType: '${f.htmlInputType?js_string}',
        required: ${f.required?c},
        unique: ${f.unique?c},
        showInList: ${f.showInList?c},
        min: <#if f.hasMin>${f.min?c}<#else>null</#if>,
        max: <#if f.hasMax>${f.max?c}<#else>null</#if>,
        options: [<#list f.options as opt>'${opt?js_string}'<#sep>, </#list>],
      },
</#list>
    ],
  },
</#list>
];

export default function App() {
  // Track which entity is currently selected in the sidebar.
  const [selectedName, setSelectedName] = useState(ENTITIES[0]?.name || '');
  const selectedEntity = ENTITIES.find((entity) => entity.name === selectedName) || ENTITIES[0];

  return (
    <div className="app-shell" data-theme="${project.theme?js_string}">
      <aside className="sidebar">
        <div className="sidebar-header">
          <h1 className="app-title"><svg width="26" height="26" viewBox="0 0 24 24" fill="none" aria-hidden="true"><rect x="2" y="2" width="9" height="9" rx="2" stroke="currentColor" strokeWidth="2"/><rect x="13" y="2" width="9" height="9" rx="2" stroke="currentColor" strokeWidth="2"/><rect x="2" y="13" width="9" height="9" rx="2" stroke="currentColor" strokeWidth="2"/><rect x="13" y="13" width="9" height="9" rx="2" stroke="currentColor" strokeWidth="2"/></svg> ${project.appName?html}</h1>
        </div>
        <nav className="sidebar-nav" aria-label="Entities">
          {ENTITIES.map((entity) => (
            <button
              key={entity.name}
              type="button"
              className={`nav-link${r"${entity.name === selectedEntity?.name ? ' active' : ''}"}`}
              onClick={() => setSelectedName(entity.name)}
            >
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M5 5h14v14H5zM8 9h8M8 13h8" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/></svg>{entity.label}
            </button>
          ))}
        </nav>
      </aside>

      <main className="main-content">
        {selectedEntity ? (
          <EntityPage entity={selectedEntity} />
        ) : (
          <p>No entities configured.</p>
        )}
      </main>
    </div>
  );
}
