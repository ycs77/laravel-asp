# Laravel ASP

> Build tomorrow's applications with yesterday's technology.

Laravel-inspired web development, powered by Classic ASP and VBScript.

Inspired by [Laravel COBOL](https://github.com/pihedy/laravel-cobol), Laravel ASP brings a familiar approach to a different era of web development. Classic ASP with VBScript was the first language Lucas, the project's author, learned to program in. This project is a return to where it all started.

## Status

The first MVC example serves `Hello World` from a model, controller, and view through `public/index.asp`. IIS runtime verification of this change is pending. See the [TODO](#todo) table for feature status.

## Getting Started

You'll need Windows with IIS and the Classic ASP feature enabled. This is Classic ASP, not ASP.NET.

1. Enable IIS and its **ASP** feature under **Application Development Features** in Windows Features.
2. Create a test site in IIS and point its physical path to this repository's `public` folder, which contains `index.asp` and `web.config`. If you're working in WSL, copy the `public` folder to a local Windows folder first.
3. Give the site's application pool identity read access to that folder.
4. Start the site and visit `http://localhost:<port>/`, using the port configured for your site. The included `web.config` sets `index.asp` as the default document.

Expected response:

```text
Hello World
```

Serve the file through IIS; opening it directly or using a static file server won't execute ASP.

If `/index.asp` works but `/` returns HTTP 403.14, make sure the included `web.config` is in the site's physical root. Directory browsing is not required.

Windows containers require a compatible Windows host; a Docker setup is not available yet.

## Windows CI

The [Windows CI workflow](.github/workflows/windows-ci.yml) runs on pushes and pull requests and can be started manually from the Actions tab. It sets up IIS with Classic ASP on Windows Server 2022 and checks that `/` returns HTTP 200, `text/plain`, and `Hello World`. It also checks that MVC source files cannot be requested directly.

The existing Hello World check passed on GitHub Actions. The MVC change has not yet been verified there.

## TODO

| Laravel feature | Laravel ASP counterpart | Status |
| --- | --- | --- |
| Routing | Match and dispatch requests | In progress; only the root page is wired |
| Controller | `WelcomeController` handles the root page | In progress; awaiting IIS verification |
| View | `welcome.asp` renders the response | In progress; awaiting IIS verification |
| Model | `WelcomeModel` supplies the greeting | In progress; awaiting IIS verification |
| Request / Response | Wrappers around ASP request and response objects | Deferred for now |
| Middleware | Request processing pipeline | Deferred for now |
| Blade | Template rendering beyond a static ASP include | Deferred for now |
| Query Builder | Parameterized ADO queries | Deferred for now |
| Artisan | `Asptisan` CLI through Windows Script Host | Deferred for now |
| Example application | Todo CRUD example | Deferred for now |

Windows container packaging and a project website are also deferred for now. Working examples and setup instructions will be documented as features are verified.

## Credits

- [Laravel](https://laravel.com/) — for the framework conventions and developer experience that inspired this project.
- [Laravel COBOL](https://github.com/pihedy/laravel-cobol) by [pihedy](https://github.com/pihedy) — for the inspiration to bring Laravel to another language.

---

An independent project. Not affiliated with or endorsed by Laravel.
