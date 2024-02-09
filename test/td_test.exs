defmodule TDTest do
  use ExUnit.Case
  doctest TD

  test "greets the world" do
    assert TD.hello() == :world
  end
end
