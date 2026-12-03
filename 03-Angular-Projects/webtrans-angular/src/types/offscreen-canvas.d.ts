// Compatibility declaration for Angular 13's TypeScript DOM library.
// Modern browsers expose the real OffscreenCanvas implementation at runtime;
// Tesseract.js includes it in an input union even though this compiler version
// does not yet declare the type.
interface OffscreenCanvas {}
