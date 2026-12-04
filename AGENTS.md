# Project Guidance

## Context

- Laravel ASP explores a Laravel-inspired microframework using Classic ASP and VBScript, not a complete Laravel port or an ASP.NET application.
- Use VBScript for the framework core and IIS as the execution environment.
- Full Eloquent, Livewire, and complete Laravel API coverage are outside the current scope.
- The running implementation is intentionally limited to a root welcome page using `WelcomeController`, a fixed-data `User` model, and an ASP view. Root-level application files are an API draft and are not loaded by `public/index.asp`. Add framework code, tooling, CI, or deployment configuration only when requested.
- When planning framework features, deployment, or verification workflows, consult [PLANNING.md](PLANNING.md) for technical background, candidate designs, and constraints. Its proposals are not verified implementations.

## Implementation Principles

- Treat this as a small experiment, not a faithful reimplementation of Laravel's internals.
- Keep application-facing APIs as close to Laravel as VBScript allows: names, call patterns, and behavior for the features the application actually uses. Document language-driven differences.
- Implement framework functionality only when a concrete application use case needs it. Roadmap entries and Laravel's feature set alone are not reasons to add code.
- For each needed feature, implement the smallest working path that satisfies that use case. Leave unused methods, options, extension points, and speculative abstractions unimplemented.
- Keep framework internals simple and direct; resembling Laravel's public API does not require copying its architecture. Preserve correctness and security on every supported path.

## Public Documentation

- Write README and other public-facing project documentation in natural English.
- Keep the tone understated and matter-of-fact. Let the contrast between modern framework conventions and Classic ASP speak for itself; omit explanations of the intended humor and labels such as parody or joke project.
- Keep implementation guidance in this file and detailed design context in `PLANNING.md`. Keep the README focused on the project, setup, and user-facing roadmap.
- Describe features as available only after implementation and runtime verification. Keep proposed features in TODO lists.

## Verification

- Verify ASP behavior through HTTP against real IIS with Classic ASP enabled. Static file servers and source checks do not establish runtime correctness.
- Ubuntu, WSL2, and Linux containers cannot run Classic ASP natively. When IIS is unavailable, report that limitation and leave runtime verification pending.
