# hl_interop

[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

Pure-H runtime and ABI interoperability library for **C++**, **V**, and **C# / .NET** (`hlc` `v0.5.0+`). Licensed under Apache-2.0.

## Modules (`src/`)

- `cpp_mangle` (`src/cpp_mangle.hln`): Itanium (`_ZN...`) and MSVC (`?...`) C++ symbol mangler and readable Itanium demangler with automatic target ABI selection (`Target.is_windows` / `Target.abi`).
- `cpp` (`src/cpp.hln`): Runtime C++ ABI bridge over `std/ffi` (`CppLib`, `CppObject` / `VTable` direct virtual method dispatch, `CppBox` `operator new`/`delete` + ctor/dtor lifecycle helpers, and zero-copy read-only STL views: `CppStringView`, `CppSpan[T]`, `CppStdVector[T]`, `CppStdStringLibstdcxx`, `CppStdStringLibcxx`, `CppStdStringMsvc`).
- `v` (`src/v.hln`): Runtime V 0.5+ bridge extending `std/interop/v` (`VLib` direct `mod__fn` / `mod__Type_method` symbol lookup, `VInterface` / `VIError`, `VMessageError`, `VOption[T]`, `VOptionPtr[T]`, and `VResult[T]` converting cleanly to H `T?` and `Result[T, String]`).
- `csharp` (`src/csharp.hln`): Pure-H C# / .NET bridge supporting both CoreCLR hosting (`DotNetHost` via dynamically probed `libhostfxr`, `[UnmanagedCallersOnly]` direct function pointers, `component_entry_point_fn`, and in-memory `load_assembly_bytes`) and NativeAOT shared libraries (`NativeAotLib`), plus `CsSpan[T]`, `CsHandle`, `HostfxrStatus`, and UTF-8/UTF-16 helpers.
- `lib` (`src/lib.hln`): Top-level barrel module importing `cpp_mangle`, `cpp`, `v`, and `csharp`.

## Testing

```sh
make test
```
