"""Run the upstream unit and ABI suites in the adapter checkout."""

_UNITS = [
    "algorithms",
    "allocator",
    "alt-string",
    "assert_macro",
    "binary_formats",
    "bjdata",
    "bson",
    "byte_container_with_subtype",
    "capacity",
    "cbor",
    "class_const_iterator",
    "class_iterator",
    "class_lexer",
    "class_parser",
    "class_parser_diagnostic_positions",
    "comparison",
    "concepts",
    "constructor1",
    "constructor2",
    "convenience",
    "conversions",
    "custom-base-class",
    "deserialization",
    "diagnostic-positions-only",
    "diagnostic-positions",
    "diagnostics",
    "disabled_exceptions",
    "element_access1",
    "element_access2",
    "hash",
    "inspection",
    "items",
    "iterators1",
    "iterators2",
    "iterators3",
    "json_patch",
    "json_pointer",
    "large_json",
    "locale-cpp",
    "merge_patch",
    "meta",
    "modifiers",
    "msgpack",
    "no-mem-leak-on-adl-serialize",
    "noexcept",
    "ordered_json",
    "ordered_map",
    "pointer_access",
    "readme",
    "reference_access",
    "regression1",
    "regression2",
    "serialization",
    "testsuites",
    "to_chars",
    "type_traits",
    "ubjson",
    "udl",
    "udt",
    "udt_macro",
    "unicode1",
    "unicode2",
    "unicode3",
    "unicode4",
    "unicode5",
    "user_defined_input",
    "windows_h",
    "wstring",
]

_ABI = {
    "config_default": ["config/default.cpp"],
    "config_noversion": ["config/noversion.cpp"],
    "config_custom": ["config/custom.cpp"],
    "diag": ["diag/diag.cpp", "diag/diag_on.cpp", "diag/diag_off.cpp"],
    "inline_ns": ["inline_ns/use_current.cpp", "inline_ns/use_v3_10_5.cpp"],
}

def upstream_tests():
    """Declare the upstream tests and return their source archive projections."""
    files = {
        "test_main": ["tests/src/unit.cpp"],
        "test_headers": [
            "tests/src",
            "tests/thirdparty/doctest",
            "tests/thirdparty/fifo_map",
            "tests/abi/include",
            "tests/abi/config",
            "tests/abi/diag",
        ],
    }
    native.http_archive(
        name = "test_data",
        urls = ["https://codeload.github.com/nlohmann/json_test_data/tar.gz/v3.1.0"],
        sha256 = "884b1e21f38cfd6a62c159f1b7e0a8f5168ae5daaa384ed4dc0c0fa6660f21bd",
        strip_prefix = "json_test_data-3.1.0",
    )
    native.prebuilt_cxx_library(
        name = "test_includes",
        header_only = True,
        header_dirs = [":source[test_headers]"],
    )
    native.cxx_library(
        name = "test_main",
        srcs = [":source[test_main]"],
        exported_headers = {"test_data.hpp": "tests/test_data.hpp"},
        exported_preprocessor_flags = [
            "-DDOCTEST_CONFIG_SUPER_FAST_ASSERTS",
            "-DJSON_TEST_KEEP_MACROS",
            "-DJSON_TEST_USING_MULTIPLE_HEADERS=1",
        ],
        exported_deps = [":json", ":test_includes"],
    )
    # Upstream reruns the comparison suite under the legacy comparison policy.
    for name in _UNITS + ["comparison_legacy"]:
        unit = "comparison" if name == "comparison_legacy" else name
        files[unit] = ["tests/src/unit-{}.cpp".format(unit)]
        flags = ["-Wno-deprecated-declarations"]
        if name == "disabled_exceptions":
            flags += ["-DJSON_NOEXCEPTION", "-fno-exceptions"]
        elif name == "comparison_legacy":
            flags.append("-DJSON_USE_LEGACY_DISCARDED_VALUE_COMPARISON=1")
        if name.startswith("unicode") or name in ["binary_formats", "bjdata", "bson", "cbor", "msgpack", "ubjson"]:
            flags.append("-O2")
        native.cxx_binary(
            name = "bin-" + name,
            srcs = [":source[{}]".format(unit)],
            compiler_flags = flags,
            deps = [":test_main"],
        )
        native.sh_test(
            name = "test-" + name,
            test = "tests/run.sh",
            args = ["$(location :bin-{})".format(name), "$(location :test_data)", "--no-skip"],
        )
    for name, paths in _ABI.items():
        target = "abi-" + name
        files[target] = ["tests/abi/" + path for path in paths]
        native.cxx_test(
            name = target,
            srcs = [":source[{}]".format(target)],
            deps = [":test_main"],
        )
    return files
