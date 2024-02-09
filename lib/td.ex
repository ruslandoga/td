defmodule TD do
  @moduledoc "Minimal Nif [TDLib client](https://core.telegram.org/tdlib/docs/td__json__client_8h.html) wrapper"
  import Kernel, except: [send: 2]

  @on_load :load_nif
  @compile {:autoload, false}

  @doc false
  def load_nif do
    path = :filename.join(:code.priv_dir(:td), ~c"td_nif")
    :erlang.load_nif(path, 0)
  end

  @doc """
  Wrapper for [`td_create_client_id`](https://core.telegram.org/tdlib/docs/td__json__client_8h.html#a7feda953a66eee36bc207eb71a55c490)
  """
  @spec create_client_id :: integer
  def create_client_id, do: :erlang.nif_error(:not_loaded)

  @doc """
  Wrapper for [`td_send`](https://core.telegram.org/tdlib/docs/td__json__client_8h.html#aa8a6b2061559c80887af75381abdbddf)
  """
  @spec send(integer, iodata) :: :ok
  def send(_client_id, _json), do: :erlang.nif_error(:not_loaded)

  @doc """
  Wrapper for [`td_execute`](https://core.telegram.org/tdlib/docs/td__json__client_8h.html#aff3d28f8896cf0b74f7825e3198f5b3e)
  """
  @spec execute(iodata) :: binary
  def execute(_json), do: :erlang.nif_error(:not_loaded)

  @doc """
  Wrapper for [`td_receive`](https://core.telegram.org/tdlib/docs/td__json__client_8h.html#a62715bea8e41a554d1bac763c187b662)
  """
  @spec recv(float) :: binary | nil
  def recv(_timeout), do: :erlang.nif_error(:not_loaded)
end
