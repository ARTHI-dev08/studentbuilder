// Displays the field list for the selected entity with Edit and Delete actions.

export default function FieldList({ fields, onEditField, onDeleteField }) {
  if (!fields || fields.length === 0) {
    return (
      <p className="empty-fields">
        No fields yet. Use a quick-add chip or click &quot;Add field&quot; above.
      </p>
    );
  }

  return (
    <div className="table-wrapper">
      <table className="field-table">
        <thead>
          <tr>
            <th>Label</th>
            <th>Type</th>
            <th>Required</th>
            <th>Show in List</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          {fields.map((field, index) => (
            <tr key={`${field.name}-${index}`}>
              <td>{field.label || field.name}</td>
              <td><code>{field.type}</code></td>
              <td>{field.required ? 'Yes' : 'No'}</td>
              <td>{field.showInList ? 'Yes' : 'No'}</td>
              <td className="field-actions">
                <button
                  type="button"
                  className="btn btn-secondary btn-xs"
                  onClick={() => onEditField(index)}
                >
                  Edit
                </button>
                <button
                  type="button"
                  className="btn btn-danger btn-xs"
                  onClick={() => onDeleteField(index)}
                >
                  Delete
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
