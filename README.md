<div align="center">

<h1>Laravel for Classic ASP</h1>

<p><strong>Laravel-style web development with Classic ASP.</strong><br>
Built with VBScript for Windows and IIS.</p>

<p>
  <a href="https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml"><img src="https://img.shields.io/badge/Windows%20CI-GitHub%20Actions-2F3A4A?style=flat-square" alt="Windows CI on GitHub Actions"></a>
  <img src="https://img.shields.io/badge/Classic%20ASP-VBScript-D92D20?style=flat-square" alt="Classic ASP with VBScript">
  <img src="https://img.shields.io/badge/32--bit-ready-6B7280?style=flat-square" alt="32-bit ready">
  <img src="https://img.shields.io/badge/AI--first-yes-ff2d20?style=flat-square" alt="AI-first">
  <img src="https://img.shields.io/badge/understanding-optional-lightgrey?style=flat-square" alt="Understanding optional">
</p>

<p>
  <a href="#about-laravel-for-asp">About</a> ·
  <a href="#why-asp">Why ASP?</a> ·
  <a href="#getting-started">Getting Started</a> ·
  <a href="#a-taste-of-laravel-for-asp">A Taste</a> ·
  <a href="#cli">CLI</a> ·
  <a href="#philosophy">Philosophy</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="#acknowledgments">Acknowledgments</a>
</p>

</div>

---

> [!IMPORTANT]
> **Laravel for ASP is an unofficial, satirical project.** It is not affiliated with, endorsed by, or connected to Laravel or Laravel Holdings Inc. "Laravel" is used here purely for parody and commentary.

---

## About Laravel for ASP

Laravel for ASP is a small Laravel-inspired MVC framework for Classic ASP and VBScript. IIS hosts it, COM provides the dependencies, and the application pool stays comfortably 32-bit. The included `User` application demonstrates web pages, form submission, and a JSON API.

I first learned to program with Classic ASP and VBScript. Back then, everything I wrote in ASP was spaghetti code. Ten years after moving from ASP to Laravel, I can finally write elegant ASP code with AI!!!

## Why ASP?

Classic ASP (Active Server Pages) was introduced by Microsoft in 1996 as its first server-side scripting environment for dynamic web pages. IIS runs `.asp` files on Windows to generate those pages. ASP.NET succeeded it in 2002, but Classic ASP still runs in many long-lived enterprise systems.

## Getting Started

Requires Windows with IIS, Classic ASP, [IIS URL Rewrite](https://www.iis.net/downloads/microsoft/url-rewrite), and the 32-bit Microsoft Jet OLE DB provider.

1. Create and populate a new sample database from the project root:

   ```bat
   artisan db:create
   artisan migrate
   artisan db:seed
   ```

2. Point an IIS site at `public/`. Enable **32-Bit Applications** for its application pool and **Enable Parent Paths** for ASP. Give the site's anonymous identity read access to the project and modify access to `database/` and its `.mdb` file.
3. To use the API, set `LARAVEL_ASP_API_KEY` on the application pool to a private random value, then recycle the pool. For example, in elevated PowerShell:

   ```powershell
   & "$env:windir\System32\inetsrv\appcmd.exe" set apppool 'DefaultAppPool' "/+environmentVariables.[name='LARAVEL_ASP_API_KEY',value='REPLACE_WITH_RANDOM_KEY']"
   ```

4. Open the site's URL. Send the configured key as `X-API-Key` when calling API routes.

Only `public/` is served by IIS. Application code lives in `app/`, `routes/`, and `resources/`; framework code lives in `framework/src/`.

## A taste of Laravel for ASP

### Routing

Web and API routes point to controller actions. Middleware can be attached to individual routes.

```vbscript
' routes/web.asp
RouteGet "/users/{id}", webUsersHandler, "Show"
RoutePost "/users", webUsersHandler, "Store"

' routes/api.asp
RouteGet "/api/users", apiUsersHandler, "Index"
RouteMiddleware apiAuth
```

### Models

The `User` model uses a small query builder backed by ADO and an Access database.

```vbscript
Public Function All()
    Dim query
    Set query = DB.Table("users")
    All = query.Fetch()
End Function
```

### Controllers

Controller actions pass model data to views.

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

Middleware wraps a request and can add headers to the response. The API routes use `Authenticate` to check `X-API-Key`.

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

Blade-inspired views escape `{{ }}` values, loop with `@foreach`, and provide `@csrf` for forms.

```html
@foreach (user in users)
    <li>{{ user.Name }}</li>
@endforeach

@csrf
```

### Migrations

Migration files define `Up` and `Down` methods. `artisan migrate` applies pending migrations.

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

Run `artisan` from the project root in Command Prompt. The batch file uses 32-bit `cscript.exe`:

```bat
artisan
```

| Command | Purpose |
| --- | --- |
| `db:create` | Create the database file if it does not exist |
| `db:seed` | Add the demo users; running it again adds them again |
| `make:controller ReportController` | Create `app/Http/Controllers/ReportController.asp` |
| `make:migration create_posts_table` | Create a timestamped migration in `database/migrations/` |
| `migrate` | Run pending migrations from `database/migrations/` |
| `migrate:fresh` | Recreate the database and run migrations; deletes all existing data |
| `route:list` | Show registered routes |

After generating a controller, include it in `public/index.asp` and register its route in `routes/`. Existing controller files are never overwritten.

## Philosophy

Laravel for ASP keeps Laravel's familiar application structure while using the simplest approach that works in Classic ASP. Its API follows Laravel conventions where VBScript allows it.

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
| Migrations | ✅ Shipped, basic migrate command |
| Artisan CLI | ✅ Shipped, basic commands |

## Acknowledgments

Inspired by [Laravel](https://laravel.com/) and [Laravel COBOL](https://github.com/pihedy/laravel-cobol).

---

<div align="center">

<sub>Laravel for ASP is an unofficial satirical project and is not affiliated with Laravel or Laravel Holdings Inc.</sub>

</div>
