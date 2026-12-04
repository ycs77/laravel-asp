# Laravel ASP

### The web framework for timeless applications.

Build tomorrow's applications with yesterday's technology.

[![Windows CI](https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml/badge.svg)](https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml)

Laravel ASP brings Laravel-style MVC to Classic ASP and VBScript. It runs on IIS and includes routing, controllers, middleware, views, and an ADO data layer.

## Getting Started

Requires Windows with IIS, Classic ASP, [IIS URL Rewrite](https://www.iis.net/downloads/microsoft/url-rewrite), and the 32-bit Microsoft Jet OLE DB provider.

1. Create the sample database from the project root:

   ```bat
   %WINDIR%\SysWOW64\cscript.exe //nologo tools\seed.vbs
   ```

2. Point an IIS site at `public/`. Enable **32-Bit Applications** for its application pool and **Enable Parent Paths** for ASP. Give the site's anonymous identity read access to the project and modify access to `database/` and its `.mdb` file.
3. To use the API, set `LARAVEL_ASP_API_KEY` on the application pool to a private random value, then recycle the pool. For example, in elevated PowerShell:

   ```powershell
   & "$env:windir\System32\inetsrv\appcmd.exe" set apppool 'DefaultAppPool' "/+environmentVariables.[name='LARAVEL_ASP_API_KEY',value='REPLACE_WITH_RANDOM_KEY']"
   ```

4. Open the site's URL. Send the configured key as `X-API-Key` when calling API routes.

Only `public/` is served by IIS. Application code lives in `app/`, `routes/`, and `resources/`; framework code lives in `framework/src/`.

## Example

| Route | Result |
| --- | --- |
| `GET /` | Welcome page |
| `GET /users` | User list and creation form |
| `POST /users` | Create a user and redirect to its page |
| `GET /users/{id}` | User page |
| `GET /api/users` | JSON user list, requires `X-API-Key` |
| `GET /api/users/{id}` | JSON user, requires `X-API-Key` |

Routes are defined in [`routes/web.asp`](routes/web.asp) and [`routes/api.asp`](routes/api.asp). The example uses a `User` model, Blade-inspired views, a session-backed CSRF token, and an Access database.

## Philosophy

Laravel ASP keeps Laravel's familiar application structure while using the simplest approach that works in Classic ASP. Its API follows Laravel conventions where VBScript allows it.

## Roadmap

| Laravel feature | Status |
| --- | --- |
| Routing | ✅ Shipped, GET and POST |
| Controllers | ✅ Shipped, web and API |
| HTTP Request / Response | ✅ Shipped, basic wrappers |
| Middleware | ✅ Shipped, global and route |
| HTTP Kernel | ✅ Shipped |
| Views | ✅ Shipped |
| Blade | ✅ Shipped, basic syntax |
| Models | ✅ Shipped, User example |
| Database | ✅ Shipped, ADO and Jet |
| Query Builder | ✅ Shipped, basic table queries |
| Database Seeding | ✅ Shipped |
| Validation | ✅ Shipped, basic input checks |
| Authentication | ✅ Shipped, API key |
| CSRF Protection | ✅ Shipped |
| Eloquent ORM | ⏸️ Deferred |
| Migrations | ⏸️ Deferred |
| Artisan CLI | ⏸️ Deferred |

## Acknowledgments

Inspired by [Laravel](https://laravel.com/) and [Laravel COBOL](https://github.com/pihedy/laravel-cobol). Classic ASP with VBScript was the first language the project's author learned to program in.

Laravel ASP is independent and is not affiliated with or endorsed by Laravel.
