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
          <h1 className="app-title">${project.appName?html}</h1>
        </div>
        <nav className="sidebar-nav" aria-label="Entities">
          {ENTITIES.map((entity) => (
            <button
              key={entity.name}
              type="button"
              className={`nav-link${r"${entity.name === selectedEntity?.name ? ' active' : ''}"}`}
              onClick={() => setSelectedName(entity.name)}
            >
              {entity.label}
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
