# Project Guidance

Laravel ASP is a Laravel-inspired MVC framework built with Classic ASP and VBScript.

## Architecture & Runtime Gotchas

- **IIS boundary**: IIS serves only `public/`; application code (`app/`, `routes/`, `resources/`), framework code (`framework/src/`), `.env`, `database/laravel-asp.mdb`, and `storage/logs/` stay in the repository root and require IIS Parent Paths enabled.
- **Static include order**: Classic ASP has no autoloader. `public/index.asp` loads every framework and application file via `<!--#include file="..."-->` in dependency order. Register any new framework class, model, controller, or middleware in `public/index.asp` before files that reference it (`artisan make:controller` creates the file only).
- **32-bit execution**: Database access uses 32-bit `Microsoft.Jet.OLEDB.4.0`. IIS must run in a 32-bit application pool, and CLI/VBS scripts must run under 32-bit `%WINDIR%\SysWOW64\cscript.exe` (as wrapped by `artisan.bat`).
- **VBScript conventions**: Keep files UTF-8 (`CodePage=65001` in `public/index.asp`), use `Set` for object assignments, and preserve Laravel-like APIs in `app/`, `routes/`, and `resources/` using the most direct VBScript implementation underneath.

## Verification

- Read `.github/workflows/windows-ci.yml` before changing runtime behavior, IIS config, CLI commands, database/migrations, or tests — it is the authoritative setup and test sequence.
- Runtime behavior is verified only when the relevant CLI/VBS tests and IIS feature tests pass against real IIS (locally or via Windows CI).

## Documentation

- Write `README.md` in natural English with a **deadpan satirical tone** (inspired by `pihedy/laravel-cobol`): present Classic ASP, COM, 32-bit IIS, Access `.mdb`, and AI-first development with mock-serious enterprise confidence while keeping every technical claim and code example accurate.
- Mark a feature as `Shipped` in `README.md` only after it passes real IIS verification.
