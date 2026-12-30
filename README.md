# nlohmann/json for Buckmod

Use [nlohmann/json 3.12.0](https://github.com/nlohmann/json/releases/tag/v3.12.0)
in a Buck2 project. Buck2 verifies the upstream archive and makes the selected
headers available to your target. Your project's toolchain compiles the code.

## Add the dependency

Add nlohmann/json from the official Registry in a
[Buck2 C++ Starter](https://github.com/buckmod/buck2-cpp-starter) workspace.

```sh
./buckmod add buckmod/nlohmann_json@3.12.0.1 --yes
./buck2 mod check
```

To try a local checkout in `vendor/nlohmann_json`, use
`./buckmod add buckmod/nlohmann_json --path vendor/nlohmann_json --yes` instead.

Choose one layout for all targets that share JSON values. Both provide
`<nlohmann/json.hpp>` and `<nlohmann/json_fwd.hpp>`. The names follow the
[upstream Bazel targets](https://github.com/nlohmann/json/blob/v3.12.0/BUILD.bazel).

| Target | Upstream directory | Use |
| --- | --- | --- |
| `nlohmann_json//:json` | `include/` | Default multi-header layout |
| `nlohmann_json//:singleheader-json` | `single_include/` | Amalgamated headers |

For example, copy [header.cc](tests/header.cc) into `tests/` and add the
following target to `tests/BUCK`. Run it with `./buck2 test //tests:roundtrip`.

```python
cxx_test(
    name = "roundtrip",
    srcs = ["header.cc"],
    deps = ["nlohmann_json//:json"],
)
```

When a library's public headers include JSON headers, put the dependency
in `exported_deps`. Use consistent [configuration macros](https://json.nlohmann.me/features/macros/)
across translation units. For example, `JSON_DIAGNOSTICS` changes the layout
and inline namespace of the JSON type. If a library selects this setting,
publish it with the headers through `exported_preprocessor_flags`.

## Verify the adapter

The test workspace uses Linux, DotSlash, Python 3, GNU ar and either Clang
with libc++ or GCC with libstdc++. Run the upstream suite from the repository
root. The consumer checks also need Git and Copier 9.19.3.

```sh
./buck2 mod check
./buck2 test //: -c cxx.compiler=clang --keep-going
./buck2 test //: -c cxx.compiler=gcc --keep-going
tests/consumer.sh clang
tests/consumer.sh gcc
```

The [test rules](tests/upstream.bzl) build the upstream C++23 unit and ABI
tests for a 64-bit host, including the no-exceptions and legacy comparison
variants. Each unit program runs with `--no-skip` in a temporary directory
so file-writing tests can run concurrently. The Unicode and binary format
tests can take several minutes. Only the adapter checkout declares the tests
and the [test data archive](https://github.com/nlohmann/json_test_data/tree/v3.1.0).

## Update the package

Update the source URL, archive digest and directory prefix in [BUCK](BUCK).
Compare the source lists with upstream's `tests/src/unit-*.cpp` and
`tests/abi/`, and check the data version in `cmake/download_test_data.cmake`.
Set the version in [MODULE.bzl](MODULE.bzl) to the upstream version followed
by a packaging revision starting at 1. Run `./buck2 mod resolve` and commit
the updated lock together with the manifest.
