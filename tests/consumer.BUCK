[
    cxx_test(
        name = target,
        srcs = ["header.cc"],
        deps = ["nlohmann_json//:" + target],
    )
    for target in ["json", "singleheader-json"]
]
