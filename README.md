# Laravel ASP

### The web framework for timeless applications.

Build tomorrow's applications with yesterday's technology.

[![Windows CI](https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml/badge.svg)](https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml)

Laravel ASP brings familiar Laravel conventions to Classic ASP and VBScript. It is an early MVC framework for IIS with routing, controllers, middleware, views, and a small ADO data layer.

## Getting Started

You'll need Windows with IIS, **Classic ASP**, the [IIS URL Rewrite module](https://www.iis.net/downloads/microsoft/url-rewrite), and the 32-bit Microsoft Jet OLE DB provider. This project runs on Classic ASP, not ASP.NET.

1. Clone the repository. From its root, create and seed the sample Access database using 32-bit Windows Script Host:

   ```bat
   %WINDIR%\SysWOW64\cscript.exe //nologo tools\seed.vbs
   ```

2. Create an IIS site whose physical path is this repository's `public` directory. Enable **32-Bit Applications** on its application pool and **Enable Parent Paths** in the site's ASP settings. Give the site's anonymous identity read access to the project directory and modify access to `database` and its `.mdb` file so Jet can write data and its lock file. If editing in WSL, copy `app`, `framework`, `routes`, `resources`, `public`, and `database/laravel-asp.mdb` into the same Windows project directory.
3. Set `LARAVEL_ASP_API_KEY` on the IIS application pool to a private random value, then recycle the pool. For example, in an elevated PowerShell session, replace the pool name and key below:

   ```powershell
   & "$env:windir\System32\inetsrv\appcmd.exe" set apppool 'DefaultAppPool' "/+environmentVariables.[name='LARAVEL_ASP_API_KEY',value='REPLACE_WITH_RANDOM_KEY']"
   ```

4. Start the site and visit `http://localhost:<port>/`, using the site's configured port.

Application code stays in the root-level `app`, `routes`, and `resources` directories; framework code lives in `framework/src`. The `public` directory contains only the front controller and IIS configuration. The `.mdb` file stays at `database/laravel-asp.mdb` outside the IIS document root. The included `web.config` routes requests through `index.asp`; parent-path includes require the IIS site setting above.

## MVC Example

The sample application serves these routes:

| Path | Result |
| --- | --- |
| `GET /` | Welcome page for the first seeded user |
| `GET /users` | HTML user list and new-user form |
| `POST /users` | Create a user, then redirect to its detail page |
| `GET /users/{id}` | HTML user detail |
| `GET /api/users` | JSON user list; requires `X-API-Key` |
| `GET /api/users/{id}` | JSON user detail; requires `X-API-Key` |

Routes live in [`routes/web.asp`](routes/web.asp) and [`routes/api.asp`](routes/api.asp). Controllers in [`app/Http/Controllers`](app/Http/Controllers) call the [`User` model](app/Models/User.asp), which reads records through the ADO-backed `DB.Table("users")` API. The [HTTP kernel](app/Http/Kernel.asp) runs global middleware before a controller. Web controllers return named views from [`resources/views`](resources/views); API controllers return JSON responses.

Routes pass controller objects and action names, such as `RouteGet "/users/{id}", webUsersHandler, "Show"` and `RoutePost "/users", webUsersHandler, "Store"`. `RouteMiddleware apiAuth` attaches authentication to the preceding API route. Send the configured key in an `X-API-Key` header; missing or incorrect keys receive JSON HTTP 401 responses. The database layer reads table fields into dictionaries and inserts dictionary values through ADO; the example model chooses the `users` table. The new-user form uses a session-backed `@csrf` token. Its controller checks name and email, inserts a record, then redirects to the new user's detail page.

The view renderer currently supports HTML-escaped `{{ user.Name }}` values and one-level `@foreach (users as user)` loops. The database example uses a local Access/Jet `.mdb` file seeded with two users. This is a focused subset of Laravel's conventions rather than a full Laravel API.

## Philosophy

Laravel ASP keeps application code organized around familiar Laravel concepts while respecting VBScript and IIS. The public API should stay expressive where the language permits it, and each supported feature should have a small working path verified against real IIS.

The project favors clear behavior over a broad surface area. Language-driven differences are explicit: routes use `RouteGet` and `RoutePost`, model methods are called on instances, and the template language is a small Blade-inspired dialect.

## Roadmap

| Feature | Status |
| --- | --- |
| GET routing and route parameters | ✅ Shipped |
| Web and API controllers | ✅ Shipped |
| Global middleware and HTTP kernel | ✅ Shipped |
| Route middleware and API key authentication | ✅ Shipped |
| Named views and basic Blade syntax | ✅ Shipped |
| User model, Seeder, and ADO/Jet data access | ✅ Shipped |
| POST user creation, CSRF, and basic validation | ✅ Shipped |
| Additional HTTP methods and broader validation | ⏸️ Deferred |
| Extended Blade syntax and layouts | ⏸️ Deferred |
| Database migrations and broader query builder | ⏸️ Deferred |
| Asptisan CLI | ⏸️ Deferred |
| Windows container packaging | ⏸️ Deferred |
| Project website | ⏸️ Deferred |

## Acknowledgments

Laravel ASP is inspired by [Laravel](https://laravel.com/) and [Laravel COBOL](https://github.com/pihedy/laravel-cobol). Classic ASP with VBScript was the first language the project's author learned to program in.

Laravel ASP is an independent project and is not affiliated with or endorsed by Laravel.
