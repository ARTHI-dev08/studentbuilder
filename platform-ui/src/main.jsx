// Entry point mounting the Student App Builder React UI.
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import App from './BuilderApp.jsx';
import './builder.css';

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <App />
  </StrictMode>
);
