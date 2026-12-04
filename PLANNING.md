# Laravel ASP: Technical Background and Project Plan

## Project Direction

Laravel ASP explores Laravel-inspired web development using Classic ASP and VBScript. Inspired by [Laravel COBOL](https://github.com/pihedy/laravel-cobol), it aims to become a small, working framework rather than a complete Laravel port or just a static website.

Classic ASP with VBScript was the first language the author, Lucas, learned to program in. The project returns to that starting point with conventions familiar from Laravel.

Implementation decisions follow the [Implementation Principles in AGENTS.md](AGENTS.md#implementation-principles).

The current implementation is a root welcome page under `public/`, with `public/index.asp` as its entry point. `WelcomeController` returns a fixed-data `User` object to the entry point for rendering by an ASP view; there is no database connection. Windows CI verified the User-based welcome page on IIS. The application files under the repository root are a separate API draft and are not loaded by the current entry point. Everything below describes background, proposed designs, or work still to be evaluated. The README contains the user-facing roadmap.

## Classic ASP Background

Classic ASP is Microsoft's server-side web technology introduced in 1996. It runs `.asp` files, commonly mixes HTML with VBScript, and provides built-in `Request`, `Response`, `Session`, `Application`, and `Server` objects.

Database access typically uses ADO. Other capabilities often depend on Windows COM components, such as `Scripting.FileSystemObject`, MSXML, WinHTTP, or CDO, whose availability and configuration must be checked on the target system.

Classic ASP is distinct from ASP.NET and ASP.NET Core. Their runtimes and application code are not interchangeable.

### Comparison with PHP 5.6

Both can support dynamic pages, forms, sessions, authentication, and database-backed applications. The main differences are language capabilities, bundled functionality, and tooling rather than whether a website can be built at all.

| Area | Classic ASP with VBScript | PHP 5.6 |
| --- | --- | --- |
| Request data, cookies, sessions | Built-in ASP objects | Native PHP facilities |
| Database access | ADO and installed providers | PDO, MySQLi, and other extensions |
| Associative collections | `Scripting.Dictionary` | Native arrays |
| Object model | Classes with limited encapsulation; no inheritance | Inheritance, interfaces, abstract classes, and traits |
| Code organization | Includes and naming conventions | Namespaces and autoloading |
| Function composition | Named procedures and `GetRef` | Closures and variable-length arguments |
| Error handling | `On Error Resume Next` and `Err` | Exceptions with `try`, `catch`, and `finally` |
| JSON | Additional implementation or library | Built-in encoding and decoding |
| File uploads | Request-body parsing or an external component | Native upload handling |
| HTTP, email, imaging, cryptography | Commonly COM components or additional libraries | Standard functions or extensions, depending on the feature |
| Package management | No broadly adopted equivalent to Composer | Composer ecosystem |
| CLI | Windows Script Host can run standalone VBScript, but not an IIS request | Native PHP CLI |
| Deployment | Primarily Windows and IIS | Windows, Linux, and macOS |

PHP 5.6 is a historical comparison, not a migration target: it reached end of life in 2018. Classic ASP availability and support depend on the Windows environment, while VBScript is on a deprecation path. Check the chosen Windows release rather than assuming future availability.

Security still requires explicit design: ADO parameterized queries for database input, `Server.HTMLEncode` for HTML output, and a suitable, verified password-hashing implementation. A supported host does not make application code secure by itself.

## Runtime and Deployment Constraints

| Environment | Suitability |
| --- | --- |
| Windows with IIS and Classic ASP enabled | Native execution target |
| Windows Server with IIS | Candidate deployment target; verify features and support lifecycle |
| Windows containers | Possible with a compatible Windows host and image |

Windows container development introduces host/image compatibility requirements and comparatively large images. Docker Desktop must use Windows containers. Legacy dependencies may also require 32-bit application pools, specific database providers, registered COM components, or additional permissions.

A future container setup could start from Microsoft's Windows Server Core IIS image and enable the `IIS-ASP` feature. Image tags, host compatibility, feature installation, application layout, and HTTP behavior all need validation before documenting a working setup. No Dockerfile is currently provided.

## Proposed Framework Design

### Application API Draft

The root-level `routes/`, `app/`, `resources/views/`, and `database/seeders/` files show the intended application-facing API before any framework implementation. They are not included by `public/index.asp` and do not make the routes, templates, middleware, JSON responses, or database calls available. The existing welcome page under `public/app/` remains the only running example. These names and call patterns are for review before building the runtime behind them.

| Area | Proposed application call | Contract to implement later |
| --- | --- | --- |
| Routing | `Route.MapGet "/users/{id}", "UserController@Show"` | Match method and path; pass `{id}` to the action request |
| API routing | `Route.MapGet "/api/users/{id}", "ApiUserController@Show"` | Register API paths with an explicit `/api` prefix |
| Controller | `Set Show = View.Render("users.show", data)` | Receive a request and return a renderable result |
| API controller | `Set Show = HttpResponse.Json(user)` | Return a JSON response with the correct content type and status |
| Kernel | `Middleware = Array("AddAppHeader")` | Register global middleware in order |
| Middleware | `Set response = nextHandler.Handle(request)` | Pass control through an object because VBScript has no closures |
| View | `View.Render("users.show", data)` | Resolve a named view and pass a dictionary of variables |
| Blade | `{{ user.Name }}` and `@foreach (users as user)` | Escape HTML output and iterate over a collection |
| Model | `Set user = model.Find(id)` | Expose a Laravel-like model call through an instance |
| Seeder | `Set seeder = New DatabaseSeeder`, then `seeder.Run` | Insert example users from a CLI-safe entry point |
| DB | `Set query = DB.Table("users")` | Return a query object with `Fetch`, `Find`, and `Insert` methods |

VBScript cannot call static model methods such as `User::find`; the draft uses `Set model = New User` before `model.Find(id)`. VBScript also reserves `Get`, so route registration uses `MapGet` and collection queries use `Fetch`. `Fetch` returns an array of row dictionaries, while `Find` returns one row dictionary with `id`, `name`, and `email`. `Insert` accepts a `Scripting.Dictionary` of column names and values. Database provider selection, connection configuration, schema creation, parameterized ADO commands, missing-record behavior, and error handling remain runtime decisions. All supported database paths must use parameterized queries.

The API route file spells out `/api` because no route-group or automatic prefix mechanism exists yet. `ApiUserController` avoids a VBScript class-name collision with the web `UserController`; `HttpResponse.Json` avoids colliding with Classic ASP's built-in `Response` object. The future JSON response layer must serialize only intended fields, handle missing records and invalid route parameters, and set the response status and content type deliberately.

The proposed Blade syntax is a small dialect, not the PHP Blade parser. `{{ }}` must HTML-escape its value; `@foreach` has no `$` prefixes because the application language is VBScript. The draft does not specify raw output or layout semantics. Before wiring these files into IIS, the bootstrap must resolve root-level application files without exposing them as public URLs or relying on unreviewed parent-path settings. A CLI seeder must also work without ASP request objects.

### Request Lifecycle

The intended flow is a single entry point, application bootstrap, route matching, middleware, controller or handler execution, and response rendering. Friendly URLs would likely require IIS URL Rewrite; this is separate from enabling Classic ASP itself.

### Feature Candidates

| Feature | Proposed approach | Main constraint |
| --- | --- | --- |
| Routing | HTTP method and path matching with regular expressions | Rewrite configuration and route parameters |
| Request / Response | Small wrappers around native ASP objects | Keep native behavior understandable |
| Controllers | VBScript classes or named handlers | No inheritance or namespaces |
| Middleware | Explicit sequence of named procedures | No closures; define control flow carefully |
| Views | ASP includes initially, or a small template renderer | Includes are not a general dynamic loader |
| Validation | Explicit validation functions | Keep errors and input handling consistent |
| Sessions | Native ASP Session | State and deployment behavior need testing |
| Query builder | ADO with parameterized queries | Provider differences and resource cleanup |
| Model layer | Composition over a query builder | Avoid recreating a full ORM |
| Templates | Variable output, loops, conditions, and layouts | Escaping and parsing semantics |
| Service construction | Explicit factories or a dictionary | Add a container only if real usage warrants it |
| Events | Named handlers through `GetRef` | Limited callable model |
| Migrations | Ordered SQL operations through ADO | Database-specific SQL and failure handling |
| Jobs | Standalone Windows Script Host worker, possibly database-backed | ASP request objects are unavailable outside IIS |
| Inertia adapter | Implement the protocol explicitly | Requires separate integration work |

These are design options, not an implementation checklist. Select only what a concrete application use case requires, following the implementation principles above.

### VBScript Design Constraints

- Prefer composition because VBScript does not support class inheritance.
- Use consistent names in place of namespaces.
- Use explicit include lists; consider generation only if maintaining them becomes a real problem.
- Use named functions and `GetRef` where callbacks are needed.
- Handle errors deliberately with `Err`; avoid leaving broad error suppression active.
- Treat JSON support as a separate implementation decision.
- Fluent methods may return their own object, but validate actual VBScript call syntax before promising Laravel-like chains.

### Possible Directory Layout

As the framework grows beyond the current example, a Laravel-inspired layout could be:

```text
app/
    Http/
        Controllers/
        Middleware/
    Models/
bootstrap/
config/
database/
    Migrations/
    Seeders/
framework/
public/
    index.asp
resources/
    views/
routes/
storage/
    logs/
    cache/
tests/
asptisan.bat
asptisan.vbs
```

The entry point and `web.config` are in `public/`; IIS must point its site document root there. The current MVC example keeps its included source files in `public/app/` because Classic ASP resolves static includes relative to the entry point without enabling parent paths. IIS request filtering denies direct requests to that directory. Some root-level application directories now contain API drafts, but the proposed bootstrap, framework, storage, and tooling directories are not present. Storage and future application code need appropriate access controls.

## Asptisan CLI Direction

Windows Script Host can execute VBScript through `cscript.exe`, making it a candidate for command-line tooling without introducing PHP or Node.js into the framework runtime.

Potential commands include controller and model generation, migrations, a route list, and development-site management. A small batch launcher could forward arguments to a VBScript entry point.

A `serve` command would need to manage or configure IIS rather than imply VBScript includes a standalone web server. CLI code cannot rely on ASP's `Request`, `Response`, or `Server` objects. Sharing framework behavior between IIS and the CLI therefore requires an explicit boundary.

## Development and Verification Workflow

### Local Development

Windows IIS is the preferred place to verify framework behavior. WSL can remain the editing environment, with files made available to an IIS site through a deliberate deployment or copy step.

A local Windows container is an optional isolation approach, not a prerequisite. There is no need to provision a separate Windows VPS just to start the project.

### Linux-Based Coding Environments

A Linux-based coding agent can edit ASP, write documentation, and prepare tests or Windows configuration. It cannot directly run the native IIS stack or Windows containers on a Linux kernel.

Use a Windows execution target for runtime feedback. Source inspection or a substitute interpreter is not proof that an ASP page works in IIS.

### Windows CI

The [Windows CI workflow](.github/workflows/windows-ci.yml) uses a GitHub-hosted Windows Server 2022 runner. It installs IIS and Classic ASP, serves `public/` from a loopback site, and checks the HTTP status, content type, and response body at `/`. It also checks that direct requests to the MVC source files return HTTP 404. The MVC example passed these checks on GitHub Actions.

Add rewrite and database scenarios only when those features exist.

An agent with suitable repository permissions could trigger a workflow and inspect its result using the GitHub CLI. That requires a pushed revision, an appropriate workflow trigger, and authentication; unpublished local changes are not automatically available to a remote runner.

## Website Direction

Use a polished, modern presentation influenced by Laravel's design language. Keep examples executable and status claims accurate. A possible headline is:

> The web framework for timeless applications.

The existing tagline remains:

> Build tomorrow's applications with yesterday's technology.

The website should clearly identify the project as independent of Laravel. Documentation, installation steps, and examples should reflect the actual implementation rather than a prospective API. Performance claims and build badges require real measurements or completed checks.

## Suggested Delivery Order

1. Verify the existing Hello World endpoint on IIS.
2. Establish a repeatable Windows HTTP smoke test.
3. Define the front controller and add minimal routing and Request / Response handling.
4. Add controllers, middleware, and a small view layer.
5. Add parameterized database access and a Todo CRUD example.
6. Introduce CLI commands where they remove actual development friction.
7. Publish a project website and document the verified feature set.
8. Evaluate container packaging once the runtime setup is repeatable.

The largest practical constraint is access to a reliable Windows verification environment. The largest scope risk is turning a small framework into an attempt to reproduce all of Laravel. Keep both constraints visible when choosing the next feature.
