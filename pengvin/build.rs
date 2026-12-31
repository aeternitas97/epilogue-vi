fn main() {
    println!("cargo::rerun-if-changed=build.rs");
    println!("cargo::rerun-if-changed=library");
    // The optional library, the same source that Windows and other Linux launchers use.
    cc::Build::new()
        .cpp(true)
        .std("c++17")
        .opt_level(2)
        .include("library")
        .flag("-fno-gnu-unique")
        .flag("-fvisibility=hidden")
        .file("library/epilogue_vi_home.cpp")
        .compile("epilogue_vi_home");
    println!("cargo::rustc-cdylib-link-arg=-Wl,-z,defs");
}
