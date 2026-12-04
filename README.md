# Laravel ASP

### The web framework for timeless applications.

Build tomorrow's applications with yesterday's technology.

[![Windows CI](https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml/badge.svg)](https://github.com/ycs77/laravel-asp/actions/workflows/windows-ci.yml)

Laravel ASP brings familiar Laravel conventions to Classic ASP and VBScript. It is an early, working MVC experiment for IIS, built one feature at a time.

## Getting Started

Laravel ASP requires Windows with IIS and the **ASP** feature enabled under **Application Development Features**. It runs on Classic ASP, not ASP.NET.

1. Clone this repository and enable IIS with Classic ASP.
2. Create an IIS site whose physical path is the repository's `public` directory. If you edit in WSL, copy the entire `public` directory to a local Windows path and point IIS there.
3. Give the site's application pool identity read access to that directory.
4. Open `http://localhost:<port>/`, using the port configured for the site.

The welcome page responds with:

```text
Welcome, Ada Lovelace (ada@example.test)
```

The included `web.config` selects `index.asp` as the default document and blocks direct requests to the MVC source files. If `/index.asp` works but `/` returns HTTP 403.14, check that `web.config` is in the site's physical root.

## MVC Example

The current request path is deliberately small:

```text
GET /
  -> public/index.asp
  -> WelcomeController.Index
  -> User
  -> welcome.asp
```

[`User`](public/app/models/user.asp) is a fixed in-memory example with a name and email. [`WelcomeController`](public/app/controllers/welcome.asp) returns that object to the entry point, which makes it available to the [`welcome` view](public/app/views/welcome.asp). There is no database connection, general router, or template engine yet.

The site document root is `public/`. Classic ASP includes the MVC files from `public/app/`; IIS request filtering prevents those files from being fetched directly.

## Philosophy

Laravel ASP keeps the conventions that make a web application easy to navigate while working within the capabilities of VBScript and IIS. Application-facing names should feel familiar to Laravel developers where the language permits it. Each feature starts with a concrete use case, a small implementation, and an HTTP check against real IIS.

The project favors clear, working behavior over a broad API surface. Its roadmap describes direction, while the code and CI define what is available today.

## Roadmap

| Laravel feature | Laravel ASP counterpart | Status |
| --- | --- | --- |
| Routing | Request matching and dispatch | In progress; only `/` is wired |
| Controller | `WelcomeController` handles the welcome page | In progress; root example works |
| View | `welcome.asp` renders the response | In progress; static ASP include works |
| Model | `User` provides fixed example data | In progress; no database yet |
| Request / Response | Wrappers around ASP request and response objects | Deferred for now |
| Middleware | Request processing pipeline | Deferred for now |
| Blade | Template rendering beyond an ASP include | Deferred for now |
| Query Builder | Parameterized ADO queries | Deferred for now |
| Artisan | `Asptisan` CLI through Windows Script Host | Deferred for now |
| Example application | Todo CRUD example | Deferred for now |

Windows container packaging and a project website are also deferred for now.

## Verification

[Windows CI](.github/workflows/windows-ci.yml) installs IIS with Classic ASP on a GitHub-hosted Windows Server 2022 runner. On each push and pull request, it checks the welcome response over HTTP and verifies that direct requests to the MVC source files return HTTP 404.

## Acknowledgments

Laravel ASP is inspired by [Laravel](https://laravel.com/) and [Laravel COBOL](https://github.com/pihedy/laravel-cobol). Classic ASP with VBScript was the first language the project's author learned to program in.

Laravel ASP is an independent project and is not affiliated with or endorsed by Laravel.
