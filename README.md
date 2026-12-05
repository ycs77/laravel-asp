<div align="center">

<h1>Laravel for Classic ASP</h1>

<p><strong>The PHP Framework for Web Artisans — now for 1996.</strong><br>
Full-stack MVC web development with Classic ASP, VBScript, COM, and a comfortably 32-bit application pool.</p>

<p>
  <a href="https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml"><img src="https://img.shields.io/badge/Windows%20CI-GitHub%20Actions-2F3A4A?style=flat-square" alt="Windows CI on GitHub Actions"></a>
  <img src="https://img.shields.io/badge/Classic%20ASP-VBScript-D92D20?style=flat-square" alt="Classic ASP with VBScript">
  <img src="https://img.shields.io/badge/32--bit-ready-6B7280?style=flat-square" alt="32-bit ready">
  <img src="https://img.shields.io/badge/AI--first-yes-ff2d20?style=flat-square" alt="AI-first">
  <img src="https://img.shields.io/badge/understanding-optional-lightgrey?style=flat-square" alt="Understanding optional">
</p>

<p>
  <a href="#about-laravel-for-asp">About</a> ·
  <a href="#why-classic-asp">Why Classic ASP?</a> ·
  <a href="#getting-started">Getting Started</a> ·
  <a href="#a-taste-of-laravel-for-asp">A Taste</a> ·
  <a href="#cli">CLI</a> ·
  <a href="#philosophy">Philosophy</a> ·
  <a href="#roadmap">Roadmap</a>
</p>

</div>

---

> [!IMPORTANT]
> **Laravel for ASP is an unofficial, satirical project.** It is not affiliated with, endorsed by, or connected to Laravel or Laravel Holdings Inc. "Laravel" is used here purely for parody and commentary.

---

## About Laravel for ASP

Everyone is porting Laravel to Rust, Go, and even COBOL. Naturally, the next logical step for modern web engineering was to bring it home to 1996.

Laravel for ASP is a real, working, Laravel-inspired MVC framework written in Classic ASP and VBScript. IIS hosts it, COM supplies the runtime primitives, the application pool stays proudly 32-bit, and your production data rests securely inside a single Microsoft Access `.mdb` file. The bundled `User` application ships with Blade-style web pages, CSRF-protected form submissions, and an authenticated JSON API — all verified against real IIS on Windows Server.

I first learned to program with Classic ASP and VBScript. Back then, everything I wrote in ASP was spaghetti code. Ten years after moving from ASP to Laravel, I can finally write elegant ASP code with AI!!!

## Why Classic ASP?

While modern web frameworks reinvent themselves every six months, Classic ASP has been quietly powering corporate intranets since 1996. We believe the future of web development deserves a runtime that still ships inside Windows Server out of sheer institutional inertia. By combining Laravel's expressive developer experience with Classic ASP's time-tested COM architecture, we're bringing modern web conventions to a platform that never asked for them.

| Feature | PHP | Classic ASP |
| --- | --- | --- |
| **First released** | 1995 | 1996 |
| **Architecture** | 64-bit | 32-bit, as Microsoft intended |
| **Dependency management** | Composer | `<!--#include file="..."-->` in the right order |
| **Default database** | SQLite | Microsoft Access (`.mdb`) |
| **Object assignment** | `=` | `Set`, or enjoy your runtime error |
| **Runs your company's 2003 ERP** | Unlikely | Yes |
| **AI agent required** | Optional | Strongly recommended |

## Everything you love about Laravel

Laravel's developer experience, gently transplanted into a runtime that has never heard of Composer:

- 🛣️ **Expressive routing** — `RouteGet` and `RoutePost`, no `Global.asa` required
- 🧩 **Middleware** — Auth, CSRF, and `X-Understanding: optional` on every response
- 🗃️ **Eloquent-style models** — Fluent queries over an honest `.mdb` file
- 🎨 **Blade-inspired views** — `{{ }}`, `@foreach`, and `@csrf`, with zero `<% Response.Write %>` spaghetti
- 🏗️ **Migrations and seeders** — Schema version control for Microsoft Access, because standards matter
- 🛠️ **Artisan CLI** — Generators, migrations, and routes, powered by 32-bit `cscript.exe`
- 📜 **Logging** — Error logs in `storage/logs/laravel.log`, because `On Error Resume Next` is not a logging strategy
- 🪟 **Modern IIS deployment** — Only `public/` faces the web (Parent Paths politely enabled)

## Getting Started

Requires Windows with IIS, Classic ASP, [IIS URL Rewrite](https://www.iis.net/downloads/microsoft/url-rewrite), and the 32-bit Microsoft Jet OLE DB provider.

1. Create and populate the sample Access database from the project root:

   ```bat
   artisan db:create
   artisan migrate
   artisan db:seed
   artisan key:generate
   ```

2. Point an IIS site at `public/`. Enable **32-Bit Applications** on its application pool and **Enable Parent Paths** for ASP. Grant the site's anonymous identity read access to the project root and modify access to `database/`, its `.mdb` file, and `storage/logs/`.
3. Open the site's URL. To call API routes, send the generated `API_KEY` from `.env` in the `X-API-Key` header. You can also set `API_KEY` on the application pool to override the file value.

Only `public/` is served by IIS. Application code lives in `app/`, `routes/`, and `resources/`; framework internals live in `framework/src/`. Unexpected application errors are written to `storage/logs/laravel.log`.

## A taste of Laravel for ASP

### Routing

Clean, readable web and API routes in `routes/`, with per-route middleware.

```vbscript
' routes/web.asp
RouteGet "/users/{id}", webUsersHandler, "Show"
RoutePost "/users", webUsersHandler, "Store"

' routes/api.asp
RouteGet "/api/users", apiUsersHandler, "Index"
RouteMiddleware apiAuth
```

### Models

The `User` model wraps ADO and Microsoft Jet behind a familiar query builder so your controllers never have to concatenate SQL strings by hand.

```vbscript
Public Function All()
    Dim query
    Set query = DB.Table("users")
    All = query.Fetch()
End Function
```

### Controllers

Thin controller actions fetch model data, pack it into a `Scripting.Dictionary` (VBScript's proudest data structure), and hand it off to a view.

```vbscript
Public Function Index(request)
    Dim model, users, data
    Set model = New User
    users = model.All()
    Set data = CreateObject("Scripting.Dictionary")
    data.Add "users", users

    Set Index = View.Render("users.index", data)
End Function
```

### Middleware

A classic onion-style middleware pipeline. API routes use `Authenticate` to validate `X-API-Key`, while global middleware stamps every response with the headers it deserves.

```vbscript
Public Function Handle(request, nextHandler)
    Dim response
    Set response = nextHandler.Handle(request)
    response.SetHeader "X-App", "Laravel ASP"
    response.SetHeader "X-Powered-By", "Laravel ASP"
    response.SetHeader "X-Understanding", "optional"
    Set Handle = response
End Function
```

### Blade

Template files with `.blade.asp` extensions give you HTML-escaped `{{ }}`, `@foreach` loops, and `@csrf` tokens — freeing you from mixing `<% %>` tags into `<table>` layouts like it's 1999.

```html
@foreach (user in users)
    <li>{{ user.Name }}</li>
@endforeach

@csrf
```

### Migrations

Versioned `Up` and `Down` schema changes, tracked in the database and executed with `artisan migrate`. Yes, we are running schema migrations on Microsoft Access.

```vbscript
Public Sub Up(connection)
    Set table = Schema.Table("users")
    table.Id
    table.StringColumn "name", 60
    Schema.Create table
End Sub

Public Sub Down(connection)
    Schema.Drop "users"
End Sub
```

## CLI

Run `artisan` from the project root in Command Prompt. Under the hood, `artisan.bat` invokes 32-bit `%WINDIR%\SysWOW64\cscript.exe` so Jet OLE DB stays happy:

```bat
artisan                                    & rem List commands
artisan db:create                          & rem Create the database
artisan db:seed                            & rem Insert demo users
artisan key:generate                       & rem Generate an API key in .env
artisan make:controller ReportController   & rem Generate a controller
artisan make:migration create_posts_table  & rem Generate a migration
artisan migrate                            & rem Run pending migrations
artisan migrate:fresh                      & rem Rebuild database; deletes data
artisan route:list                         & rem List routes
```

After generating a controller, add its `<!--#include-->` line to `public/index.asp` and register its route in `routes/`. Existing controller files are never overwritten.

## Philosophy

1. **AI writes the boilerplate; humans admire the architecture.** Classic ASP was never meant to have an HTTP kernel, middleware pipeline, and schema builder. Neither were humans meant to type `Set Handle = response` forty times a day.
2. **32-bit by conviction.** Microsoft Jet 4.0 has been 32-bit since the Clinton administration, and we are not about to start an argument with COM.
3. **Zero bundlers, explicit includes.** Need a class? Add `<!--#include file="..."-->` to `public/index.asp` in dependency order. Think of it as dependency injection with a manual transmission.
4. **Real IIS or it didn't happen.** Static code inspection proves nothing in Classic ASP. Every shipped feature is exercised against a live IIS instance in Windows CI.

## Roadmap

| Feature | Status |
| --- | --- |
| Routing | ✅ Shipped |
| Middleware | ✅ Shipped |
| HTTP Kernel | ✅ Shipped |
| HTTP Request / Response | ✅ Shipped |
| Controllers | ✅ Shipped |
| Models & Query Builder | ✅ Shipped |
| Migrations & Seeders | ✅ Shipped |
| Blade-inspired Views | ✅ Shipped |
| Artisan CLI | ✅ Shipped |
| Logging | ✅ Shipped |
| Eloquent Relationships | ⏳ Planned |
| Queues (Windows Task Scheduler driver) | 🤖 Left to an AI agent |
| 64-bit Jet OLE DB Support | 🚫 Blocked since 1999 |

## Acknowledgments

Inspired by [Laravel](https://laravel.com/) and [Laravel COBOL](https://github.com/pihedy/laravel-cobol).

---

<div align="center">

<sub>Laravel for ASP is an unofficial satirical project and is not affiliated with Laravel or Laravel Holdings Inc.</sub>

</div>
