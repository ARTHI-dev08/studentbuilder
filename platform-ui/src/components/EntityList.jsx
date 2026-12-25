// Left sidebar list of entities with add, rename, select, remove, and error badges.
import { useState } from 'react';

const IDENTIFIER_REGEX = /^[a-zA-Z][a-zA-Z0-9_]*$/;

export default function EntityList({
  entities,
  selectedIndex,
  validationErrors,
  onSelect,
  onAddEntity,
  onRenameEntity,
  onRemoveEntity,
}) {
  const [newName, setNewName] = useState('');
  const [adding, setAdding] = useState(false);
  const [renamingIndex, setRenamingIndex] = useState(null);
  const [renameValue, setRenameValue] = useState('');
  const [nameError, setNameError] = useState('');

  function entityHasError(entityName) {
    const target = `entity '${(entityName || '').toLowerCase()}'`;
    return validationErrors.some((err) => err.toLowerCase().includes(target));
  }

  function handleAddSubmit(e) {
    e.preventDefault();
    const trimmed = newName.trim();
    if (!IDENTIFIER_REGEX.test(trimmed)) {
      setNameError('Use letters, digits, or underscores, starting with a letter.');
      return;
    }
    setNameError('');
    onAddEntity(trimmed);
    setNewName('');
    setAdding(false);
  }

  function startRename(index, currentName) {
    setRenamingIndex(index);
    setRenameValue(currentName);
    setNameError('');
  }

  function handleRenameSubmit(e, index) {
    e.preventDefault();
    const trimmed = renameValue.trim();
    if (!IDENTIFIER_REGEX.test(trimmed)) {
      setNameError('Use letters, digits, or underscores, starting with a letter.');
      return;
    }
    setNameError('');
    onRenameEntity(index, trimmed);
    setRenamingIndex(null);
  }

  return (
    <div className="entity-list-panel">
      <div className="panel-header">
        <h3>Entities</h3>
        <button
          type="button"
          className="btn btn-primary btn-sm"
          onClick={() => {
            setAdding((prev) => !prev);
            setNameError('');
          }}
        >
          Add another entity
        </button>
      </div>

      {adding && (
        <form className="inline-name-form" onSubmit={handleAddSubmit}>
          <input
            type="text"
            value={newName}
            placeholder="e.g. Course"
            onChange={(e) => setNewName(e.target.value)}
            autoFocus
          />
          <button type="submit" className="btn btn-primary btn-sm">Add</button>
          <button type="button" className="btn btn-secondary btn-sm" onClick={() => setAdding(false)}>
            Cancel
          </button>
        </form>
      )}

      {nameError && <p className="inline-error">{nameError}</p>}

      <ul className="entity-items">
        {entities.map((entity, index) => {
          const isSelected = index === selectedIndex;
          const hasErr = entityHasError(entity.name);

          return (
            <li key={`${entity.name}-${index}`} className={`entity-item${isSelected ? ' selected' : ''}`}>
              {renamingIndex === index ? (
                <form className="inline-name-form" onSubmit={(e) => handleRenameSubmit(e, index)}>
                  <input
                    type="text"
                    value={renameValue}
                    onChange={(e) => setRenameValue(e.target.value)}
                    autoFocus
                  />
                  <button type="submit" className="btn btn-primary btn-sm">Save</button>
                  <button
                    type="button"
                    className="btn btn-secondary btn-sm"
                    onClick={() => setRenamingIndex(null)}
                  >
                    Cancel
                  </button>
                </form>
              ) : (
                <>
                  <button
                    type="button"
                    className="entity-select-btn"
                    onClick={() => onSelect(index)}
                  >
                    <span>{entity.label || entity.name}</span>
                    {hasErr && <span className="error-badge" title="Has validation errors">!</span>}
                  </button>
                  <div className="entity-actions">
                    <button
                      type="button"
                      className="btn btn-secondary btn-xs"
                      onClick={() => startRename(index, entity.name)}
                    >
                      Rename
                    </button>
                    <button
                      type="button"
                      className="btn btn-danger btn-xs"
                      onClick={() => onRemoveEntity(index)}
                    >
                      Remove
                    </button>
                  </div>
                </>
              )}
            </li>
          );
        })}
      </ul>
    </div>
  );
}
