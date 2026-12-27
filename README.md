# TD

TD lets Elixir applications call [TDLib’s JSON API](https://core.telegram.org/tdlib/docs/td__json__client_8h.html) through an Erlang native implemented function (NIF). Pass requests as JSON binaries or iodata. TD returns JSON binaries.

## Installation

You need Elixir 1.16 or later, Erlang development headers, a C11 compiler, Make, and [TDLib](https://github.com/tdlib/td#building). Install the TDLib headers and the `libtdjson` shared library before compiling. The library must also be available at runtime.

On macOS, run `brew install tdlib`. The build finds Homebrew’s installation automatically. If you installed TDLib in a custom location, set `TDLIB_PREFIX` to the directory containing `include/` and `lib/` before compiling.

Add TD to your dependencies in `mix.exs` and run `mix deps.get`.

```elixir
{:td, github: "ruslandoga/td", branch: "master"}
```

## Try it without a Telegram account

Run `iex -S mix` and ask TDLib for its version.

```elixir
TD.execute(~s({"@type":"getOption","name":"version"}))
# => ~s({"@type":"optionValueString","value":"1.8.72"})
```

The version depends on your installation. Only use `TD.execute/1` for [methods that TDLib can run synchronously](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_option.html).

## Asynchronous requests

Create a client and tag the request with `@extra` so you can identify its reply.

```elixir
id = TD.create_client_id()
TD.send(id, ~s({"@type":"getOption","name":"version","@extra":"check-version"}))
```

Use one process to call `TD.recv(1.0)` in a loop for **all clients**. Each call waits up to one second and returns a JSON binary or `nil`. Updates can arrive before the reply. Process them in order, route messages by `@client_id`, and look for `"@extra":"check-version"` in the reply.

To shut down, call `TD.send(id, ~s({"@type":"close"}))` for each client. Keep receiving until each client reports `authorizationStateClosed`.

## Development

```sh
mix deps.get
mix format --check-formatted
mix test
MIX_ENV=docs mix docs
```

The tests use the local TDLib library. They require no Telegram credentials or network access.
