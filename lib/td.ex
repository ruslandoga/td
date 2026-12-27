defmodule TD do
  @moduledoc """
  Elixir bindings for [TDLib’s JSON API](https://core.telegram.org/tdlib/docs/td__json__client_8h.html).

  Pass JSON as a binary or iodata. Both `execute/1` and `send/2` raise
  `ArgumentError` if the request contains a raw null byte.
  """
  import Kernel, except: [send: 2]

  @on_load :load_nif
  @compile {:autoload, false}

  @doc false
  def load_nif do
    path = :filename.join(:code.priv_dir(:td), ~c"td_nif")
    :erlang.load_nif(path, 0)
  end

  @doc """
  Creates a TDLib client and returns its ID.

  Updates start after the first call to `send/2`. To close the client, send
  a `close` request and keep calling `recv/1` until you get `authorizationStateClosed`.
  """
  @spec create_client_id() :: integer()
  def create_client_id, do: :erlang.nif_error(:not_loaded)

  @doc """
  Sends a JSON request to a client without waiting for the reply.

  Use `recv/1` to read the reply. TDLib copies the request’s optional
  `@extra` field into the reply so you can match the two.
  """
  @spec send(integer(), iodata()) :: :ok
  def send(_client_id, _json), do: :erlang.nif_error(:not_loaded)

  @doc """
  Runs a synchronous request and returns the JSON reply.

  TDLib returns a JSON error for methods that require a client.

      iex> reply = TD.execute(~s({"@type":"getOption","name":"version"}))
      iex> reply =~ "optionValueString"
      true
  """
  @spec execute(iodata()) :: binary()
  def execute(_json), do: :erlang.nif_error(:not_loaded)

  @doc """
  Waits up to `timeout` seconds for the next reply or update from any client.

  Returns a JSON binary with an `@client_id` field, or `nil` if no message
  is available. Use `0.0` to poll without waiting.

  Use a single receiver for all clients. Overlapping calls raise
  `ErlangError` with reason `:already_receiving`.
  """
  @spec recv(float()) :: binary() | nil
  def recv(_timeout), do: :erlang.nif_error(:not_loaded)
end
