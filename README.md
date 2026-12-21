# Ocean application

A new application on [Ocean](https://github.com/Letshark/ocean), a PHP
framework driven by a Rust runtime. The build checks the code as
strictly as a compiler: an application with a type error, an unhandled
error case or an unbound dependency does not build.

## Create it

With PHP 8.5.12 and Composer:

```sh
composer create-project letshark/ocean-skeleton my-app
```

Or with Docker only:

```sh
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/work" -w /work \
  registry.letshark.com/ocean:0.1-build composer create-project letshark/ocean-skeleton my-app
```

## Run it while you work

`sea dev` builds the application, serves it, and builds again on every
change. In Ocean's build image, from the application's root:

```sh
docker run --rm -it --user "$(id -u):$(id -g)" -v "$PWD:/app" -p 8080:8080 \
  registry.letshark.com/ocean:0.1-build sea dev -- --listen=0.0.0.0:8080
curl localhost:8080/hello/Ocean
```

Under Docker Desktop, with the application on a Windows or macOS
directory, add `--poll` after `sea dev`: such a mount does not report
changes. With `sea` and `ocean-runtime` built from Ocean's sources and
on your `PATH`, run `sea dev` directly.

## Layout

| Path | Content |
| --- | --- |
| `src/` | The application, namespace `App\`, one directory per feature |
| `ocean.toml` | How strictly the build judges the code |
| `Dockerfile` | The production image |
| `build/` | What `sea build` writes: the routes, the compiled container, the worker script (not committed) |

`src/Greeting` is one feature, `GET /hello/{name}`, written as Ocean
applications are (Action-Domain-Responder, one slice per endpoint):

| File | Role |
| --- | --- |
| `Greeting.php` | The domain's answer |
| `GreetingError.php` | Every way the domain can refuse, as an enum |
| `SayHello/SayHelloAction.php` | The endpoint: `#[Route]`, the route's parameter in, a Response out |
| `SayHello/SayHelloHandler.php` | The domain rule, returning `Result<Greeting, GreetingError>` |
| `SayHello/SayHelloResponder.php` | The HTTP answer for the greeting and for each error case |

```sh
curl localhost:8080/hello/Ocean        # 200 Hello, Ocean!
curl localhost:8080/hello/%20          # 422 a name cannot be blank
```

## Build for production

```sh
docker build -t my-app .
docker run --read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges -p 8080:8080 my-app
```

The image installs what `composer.lock` records, so commit it; then it
runs `sea build`, and does not build unless the application passes. It
runs Ocean's runtime on a distroless base, as a non-root user,
with one PHP worker per CPU the container may use. Docker reports it
healthy once a worker is ready, and `docker stop` lets requests in
flight finish. Arguments after the image name replace
`--artifact=/app/build`, so repeat it with them:

```sh
docker run ... my-app --artifact=/app/build --workers=4
```

`docker build --build-arg OCEAN_RUNTIME=registry.letshark.com/ocean:0.1-slim`
builds on Debian slim instead, with a shell.

## License

MIT, see `LICENSE`.
