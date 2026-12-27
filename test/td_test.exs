defmodule TDTest do
  use ExUnit.Case
  doctest TD

  test "execute accepts iodata and returns the installed TDLib version" do
    response = TD.execute([~s({"@type":"getOption",), [~s("name":"version"})]])
    assert response =~ ~s("@type":"optionValueString")
    assert response =~ ~r/"value":"\d+\.\d+/
  end

  test "recv returns nil when the queue is empty" do
    assert TD.recv(0.0) == nil
  end

  if :erlang.system_info(:dirty_io_schedulers) > 1 do
    test "overlapping receives fail safely and release the receiver" do
      receivers =
        for _ <- 1..2 do
          Task.async(fn ->
            try do
              TD.recv(0.25)
            catch
              :error, :already_receiving -> :busy
            end
          end)
        end

      assert Enum.sort(Task.await_many(receivers)) == [:busy, nil]
      assert TD.recv(0.0) == nil
    end
  end

  test "send and recv correlate a reply with its client and request" do
    id = TD.create_client_id()
    assert is_integer(id)

    on_exit(fn ->
      TD.send(id, ~s({"@type":"close"}))
      recv_until("authorizationStateClosed")
    end)

    request = [~s({"@type":"testCallString","x":"hello",), ~s("@extra":"echo"})]
    assert :ok = TD.send(id, request)

    response = recv_until(~s("@extra":"echo"))
    assert response =~ ~s("@client_id":#{id})
    assert response =~ ~s("@type":"testString")
    assert response =~ ~s("value":"hello")
  end

  test "rejects invalid arguments before calling TDLib" do
    assert_raise ArgumentError, fn -> TD.send(:invalid, "{}") end
    assert_raise ArgumentError, fn -> TD.send(1, %{}) end
    assert_raise ArgumentError, fn -> TD.execute(42) end
    assert_raise ArgumentError, fn -> TD.recv(:infinity) end
  end

  test "rejects embedded null bytes instead of silently truncating requests" do
    assert_raise ArgumentError, fn -> TD.execute(["{}", 0, "{}"]) end
    assert_raise ArgumentError, fn -> TD.send(1, "{}\0") end
  end

  # TDLib can deliver updates before a reply and return nil during shutdown.
  defp recv_until(fragment) do
    Enum.find_value(1..50, fn _ ->
      response = TD.recv(0.1)
      if response && response =~ fragment, do: response
    end) || flunk("Timed out waiting for #{fragment}")
  end
end
