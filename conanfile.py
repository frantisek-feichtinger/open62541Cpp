from conan import ConanFile

class Open62541CppConan(ConanFile):
    name = "open62541cpp"
    version = "1.0"

    settings = "os", "compiler", "build_type", "arch"

    requires = [
        "boost/1.83.0@oxsas/stable"
    ]

    default_options = {
        "boost*:shared": True
    }    

    generators = (
        "CMakeDeps",
        "CMakeToolchain"
    )

    exports_sources = "CMakeLists.txt", "src/*", "open62541/*", "common.cmake"
