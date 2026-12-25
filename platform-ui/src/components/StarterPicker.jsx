// Displays starter entity templates loaded from GET /api/packs/crud/preset.

export default function StarterPicker({ presets, onSelectStarter }) {
  if (!presets || presets.length === 0) {
    return null;
  }

  return (
    <div className="starter-picker">
      <span className="starter-label">Start from a template:</span>
      <div className="starter-buttons">
        {presets.map((preset) => (
          <button
            key={preset.name}
            type="button"
            className="btn btn-secondary"
            onClick={() => onSelectStarter(preset)}
          >
            {preset.name}
          </button>
        ))}
      </div>
    </div>
  );
}
