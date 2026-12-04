# Project Guidance

Laravel ASP is a small Laravel-inspired framework built with Classic ASP and VBScript. IIS serves only `public/`; application code stays in the root-level `app/`, `routes/`, and `resources/` directories.

## Principle

Keep it simple. Add the smallest working implementation for a real use case, preserve Laravel-like application APIs where VBScript permits, and avoid speculative abstractions. Keep supported paths correct and secure.

## Documentation

Write README for users in natural English. Cover setup, examples, and a roadmap organized by Laravel features. Describe features as shipped only after runtime verification.

## Checks

Develop on Linux and verify Classic ASP behavior against real IIS through Windows CI. Source inspection alone does not prove runtime behavior.
