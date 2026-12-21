# goose-lit

<p>
  <a href="https://github.com/Lemon4ksan/goose-lit/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/Lemon4ksan/goose-lit/ci.yml?branch=main&style=flat-square" alt="CI"></a>
  <a href="https://github.com/Lemon4ksan/goose-lit/releases"><img src="https://img.shields.io/github/v/release/Lemon4ksan/goose-lit?style=flat-square" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache%202.0-lightgrey.svg?style=flat-square" alt="License"></a>
  <a href="https://github.com/aardappel/goose"><img src="https://img.shields.io/badge/goose-v2026.5+-1f2328.svg?style=flat-square" alt="Goose"></a>
</p>

Testing framework, LLVM-style LIT/FileCheck runner, branch coverage collector, stage profiler, coverage-guided fuzzer, wire verifier, and G-CRAP/SLOC gate tool for the [Goose programming language](https://github.com/aardappel/goose).

Supported platforms: Linux `x64`, macOS `arm64`, Windows `x64`.

## Install

Download prebuilt binaries from [Releases](https://github.com/Lemon4ksan/goose-lit/releases), or build from source:

```bash
just build
```

## Quick start

### Unit test with `lit::testkit`

```goose
import lit from "github.com/Lemon4ksan/goose-lit@v0.1.0";

fn main() {
    var r = lit::new_runner();
    var t = r.test("addition");
    t.assert_eq(2 + 2, 4);
    guard r.finish() else { exit(1); }
}
```

### LIT / FileCheck test

```goose
// RUN: goose run %s | %FileCheck %s
// CHECK: hello {{[a-z]+}}
fn main() {
    print("hello goose\n");
}
```

Run tests and checks:

```bash
goose-lit check .
goose-lit tests
```

## Components

| Subcommand / module | Scope |
| :--- | :--- |
| `lit::` (`lit.goose`) | In-process testkit (`assert_*`, `require_*`, `MockClock`, spies, alloc counters, wire verifiers `verify_split_stream` / `fuzz_payload_stream`). Imported only by tests. |
| `tests` / LIT runner | Parallel unit and `// RUN:` / `// CHECK:` runner with `%s`, `%S`, `%t`, `%FileCheck`, `%not`, `%alloc_hook`, `%prof_hook`, `%fuzz_driver`, `%cov_rt`. |
| `check` | Repository typechecking with Goose compiler diagnostics. |
| `cov` | Branch coverage instrumentation, `.gcrap-cov` merging, and LCOV output. |
| `profile` | Cycle-accurate stage profiling and benchstat diffs. |
| `fuzz` | SanitizerCoverage / libFuzzer campaigns with RSS drift and complexity checks. |
| `crap`, `gate`, `sloc` | Complexity, unproven BCE (`bce:keep`), branch coverage, packing density, and compiler smell gates. |

## Documentation

- [Full CLI and testkit guide](docs/GUIDE.md) (detailed flags, FileCheck syntax, coverage, profiling, fuzzing, and G-CRAP workflows)
- [Integration guide](docs/INTEGRATION.md)
- [Architecture](ARCHITECTURE.md), [Contributing](CONTRIBUTING.md), [Security policy](SECURITY.md)

## License

Apache License 2.0. See [LICENSE](LICENSE).

Copyright (c) 2026 Lemon4ksan (Komolov Arsenii).
