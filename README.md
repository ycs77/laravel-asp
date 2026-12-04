# Laravel ASP

> Build tomorrow's applications with yesterday's technology.

Laravel-inspired web development, powered by Classic ASP and VBScript.

Inspired by [Laravel COBOL](https://github.com/pihedy/laravel-cobol), Laravel ASP brings a familiar approach to a different era of web development. Classic ASP with VBScript was the first language Lucas, the project's author, learned to program in. This project is a return to where it all started.

## Status

Every framework starts somewhere. This one starts with `Hello World`.

The project currently contains a single `public/index.asp` that writes a plain-text response. Routing, templates, database access, and command-line tools are on the roadmap.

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

The [Windows CI workflow](.github/workflows/windows-ci.yml) runs on pushes and pull requests and can be started manually from the Actions tab. It sets up IIS with Classic ASP on Windows Server 2022 and checks that `/` returns HTTP 200, `text/plain`, and `Hello World`.

The first run on GitHub Actions is pending.

## TODO

### Foundation

- [x] Document the project and local setup.
- [x] Add a minimal `public/index.asp` Hello World.
- [x] Verify HTTP 200 and the Hello World response on Windows IIS.
- [x] Add a Windows CI workflow for the IIS smoke test.
- [ ] Explore a Windows container workflow for development and deployment.

### Framework

- [ ] Define the directory structure and front controller.
- [ ] Add routing and Request / Response wrappers.
- [ ] Add controllers and middleware.
- [ ] Build a small Blade-inspired template engine.
- [ ] Explore an ADO query builder with parameterized queries.
- [ ] Explore an Asptisan CLI built on Windows Script Host.
- [ ] Build a Todo CRUD example.

### Website and Documentation

- [ ] Build a Laravel-inspired project website.
- [ ] Document working examples as features become available.

## Credits

- [Laravel](https://laravel.com/) — for the framework conventions and developer experience that inspired this project.
- [Laravel COBOL](https://github.com/pihedy/laravel-cobol) by [pihedy](https://github.com/pihedy) — for the inspiration to bring Laravel to another language.

---

An independent project. Not affiliated with or endorsed by Laravel.
