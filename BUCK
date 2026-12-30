load("//tests:upstream.bzl", "upstream_tests")

test_files = upstream_tests() if get_cell_name() == get_root_cell_name() else {}

http_archive(
    name = "source",
    urls = ["https://codeload.github.com/nlohmann/json/tar.gz/v3.12.0"],
    sha256 = "4b92eb0c06d10683f7447ce9406cb97cd4b453be18d7279320f7b2f025c10187",
    strip_prefix = "json-3.12.0",
    sub_targets = {
        "headers": ["include"],
        "single": ["single_include"],
    } | test_files,
)

prebuilt_cxx_library(
    name = "json",
    header_only = True,
    header_dirs = [":source[headers]"],
    visibility = ["PUBLIC"],
)

prebuilt_cxx_library(
    name = "singleheader-json",
    header_only = True,
    header_dirs = [":source[single]"],
    visibility = ["PUBLIC"],
)
