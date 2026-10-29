import "@testing-library/jest-dom/vitest";

// jsdom no implementa el desplazamiento de la ventana (crear orden sube al mensaje).
window.scrollTo = (() => undefined) as typeof window.scrollTo;
