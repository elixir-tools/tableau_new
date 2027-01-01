defmodule TableauNewTest do
  use ExUnit.Case
  doctest TableauNew

  setup do
    dir = Path.join(System.tmp_dir!(), "tableau_new_test_#{System.unique_integer([:positive])}")
    File.mkdir!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    %{dir: dir}
  end

  for {template, args, import_deps, plugins} <- [
        {"default", [], "[]", "[]"},
        {"eex", ["--template", "eex"], "[]", "[]"},
        {"heex", ["--template", "heex"], "[]", "[Phoenix.LiveView.HTMLFormatter]"},
        {"temple", ["--template", "temple"], "[:temple]", "[]"}
      ] do
    test "generates only .formatter.exs for #{template}", %{dir: dir} do
      File.cd!(dir, fn ->
        Mix.Tasks.Tableau.New.run(["sample" | unquote(args)])

        formatter = File.read!("sample/.formatter.exs")
        assert formatter =~ "import_deps: #{unquote(import_deps)}"
        assert formatter =~ "plugins: #{unquote(plugins)}"
        refute File.exists?("sample/formatter.exs")
      end)
    end
  end
end
