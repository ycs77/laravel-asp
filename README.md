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

2. Build the IIS application from PowerShell:

   ```powershell
   .\tools\build.ps1
   ```

3. Create an IIS site whose physical path is this repository's `public` directory. Enable **32-Bit Applications** on its application pool. Give the pool identity read access to `public` and modify access to the sibling `database\data` directory so Jet can create its lock file. If editing in WSL, copy both the built `public` directory and `database\data` into the same Windows project directory.
4. Start the site and visit `http://localhost:<port>/`, using the site's configured port.

`build.ps1` copies application and framework files into the generated `public/_app` directory. Run it again after changing those files. The `.mdb` file remains outside the IIS document root and is not replaced by a build. The included `web.config` routes requests through `index.asp` and blocks direct HTTP access to `_app`.

## MVC Example

The sample application serves these GET routes:

| Path | Result |
| --- | --- |
| `/` | Welcome page for the first seeded user |
| `/users` | HTML user list |
| `/users/{id}` | HTML user detail |
| `/api/users` | JSON user list |
| `/api/users/{id}` | JSON user detail |

Routes live in [`routes/web.asp`](routes/web.asp) and [`routes/api.asp`](routes/api.asp). Controllers in [`app/Http/Controllers`](app/Http/Controllers) call the [`User` model](app/Models/User.asp), which reads records through the ADO-backed `DB.Table("users")` API. The [HTTP kernel](app/Http/Kernel.asp) runs global middleware before a controller. Web controllers return named views from [`resources/views`](resources/views); API controllers return JSON responses.

The view renderer currently supports HTML-escaped `{{ user.Name }}` values and one-level `@foreach (users as user)` loops. The database example uses a local Access/Jet `.mdb` file seeded with two users. This is a focused subset of Laravel's conventions rather than a full Laravel API.

## Philosophy

Laravel ASP keeps application code organized around familiar Laravel concepts while respecting VBScript and IIS. The public API should stay expressive where the language permits it, and each supported feature should have a small working path verified against real IIS.

The project favors clear behavior over a broad surface area. Language-driven differences are explicit: GET routes use `RouteGet`, model methods are called on instances, and the template language is a small Blade-inspired dialect.

## Roadmap

| Feature | Status |
| --- | --- |
| GET routing and route parameters | ✅ Shipped |
| Web and API controllers | ✅ Shipped |
| Global middleware and HTTP kernel | ✅ Shipped |
| Named views and basic Blade syntax | ✅ Shipped |
| User model, Seeder, and ADO/Jet data access | ✅ Shipped |
| Additional HTTP methods and validation | ⏸️ Deferred |
| Extended Blade syntax and layouts | ⏸️ Deferred |
| Database migrations and broader query builder | ⏸️ Deferred |
| Asptisan CLI | ⏸️ Deferred |
| Windows container packaging | ⏸️ Deferred |
| Project website | ⏸️ Deferred |

## Acknowledgments

Laravel ASP is inspired by [Laravel](https://laravel.com/) and [Laravel COBOL](https://github.com/pihedy/laravel-cobol). Classic ASP with VBScript was the first language the project's author learned to program in.

Laravel ASP is an independent project and is not affiliated with or endorsed by Laravel.
