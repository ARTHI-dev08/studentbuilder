// One-click chips to add common pre-filled fields to the selected entity.

const QUICK_FIELDS = [
  { chipLabel: 'Name', name: 'fullName', label: 'Full Name', type: 'text', required: true, placeholder: 'e.g. Aarav Patel' },
  { chipLabel: 'Email', name: 'email', label: 'Email', type: 'email', required: true, placeholder: 'name@college.edu', unique: true },
  { chipLabel: 'Phone', name: 'phone', label: 'Phone', type: 'phone', required: false, placeholder: '+91 98765 43210' },
  { chipLabel: 'Price', name: 'price', label: 'Price', type: 'number', required: false, placeholder: '0.00', min: 0, max: null },
  { chipLabel: 'Date', name: 'date', label: 'Date', type: 'date', required: false, placeholder: '' },
];

export default function QuickAddChips({ onQuickAdd }) {
  function handleClick(template) {
    onQuickAdd({
      name: template.name,
      label: template.label,
      type: template.type,
      required: Boolean(template.required),
      placeholder: template.placeholder || '',
      defaultValue: '',
      min: template.min ?? null,
      max: template.max ?? null,
      unique: Boolean(template.unique),
      showInList: true,
      options: [],
    });
  }

  return (
    <div className="quick-add-row">
      <span className="quick-add-label">Quick add:</span>
      {QUICK_FIELDS.map((item) => (
        <button
          key={item.chipLabel}
          type="button"
          className="chip-btn"
          onClick={() => handleClick(item)}
        >
          + {item.chipLabel}
        </button>
      ))}
    </div>
  );
}
