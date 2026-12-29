// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Lemon4ksan

// tests/failed_output_test.goose - Verifies that failed and timed-out runs show what the test printed.
// RUN: goose %s
import std;
import os;
import cli from "..";

fn run_case_file(lit_bin: const u8[:], path: const u8[:], src: const u8[:], out: u8[>..]&) -> i32 {
    assert(write_file(path, src));
    out.clear();
    // The nested runner deletes .gcrap_cmd_*.tmp files, so this capture needs another name.
    let log = ".lit/cache/failed_output_case.log";
    let rc = crap::native_exec_argv_to_file(lit_bin, path, "", "", log, 30000);
    read_file(log, out);
    delete_file(log);
    delete_file(path);
    return rc;
}

fn count_of(hay: const u8[:], needle: const u8[:]) -> i64 {
    var count: i64 = 0;
    var rem = hay;
    while rem.len > 0 {
        let at = crap::slice_index_of(rem, needle);
        guard at >= 0 else { break; }
        count += 1;
        rem = rem[at + needle.len..];
    }
    return count;
}

fn main() {
    crap::ensure_lit_cache_dir();
    let windows = crap::native_host_os() == 1;
    var lit_buf: u8[>..] = [];
    assert(crap::resolve_abs_path(if windows { "bin/goose-lit.exe" } else { "bin/goose-lit" }, lit_buf));
    let lit_bin = lit_buf[..];
    assert(file_exists(lit_bin));
    let path = ".lit/cache/failed_output_case.lit";
    var out: u8[>..] = [];

    let miss = "// RUN: echo visible-miss | %FileCheck %s\n// CHECK: absent-pattern\n";
    assert(run_case_file(lit_bin, path, miss, out) != 0);
    assert(count_of(out[..], "FileCheck input (1 line; search started at line 1):") == 1);
    assert(count_of(out[..], "> 1: visible-miss") == 1);
    assert(count_of(out[..], "FileCheck input:") == 0);
    assert(count_of(out[..], "visible-miss") == 2);

    let hang: const u8[:] = if windows { "ping -n 30 127.0.0.1 >NUL" } else { "sleep 30" };
    var src: u8[>..] = [];
    src.append("// TIMEOUT: 2\n// RUN: (echo visible-hang && ");
    src.append(hang);
    src.append(") | %FileCheck %s\n// CHECK: visible-hang\n");
    assert(run_case_file(lit_bin, path, src[..], out) != 0);
    assert(crap::slice_contains(out[..], "COMMAND TIMED OUT"));
    assert(count_of(out[..], "FileCheck input:") == 1);
    assert(count_of(out[..], "visible-hang") == 2);

    src.clear();
    src.append("// TIMEOUT: 2\n// RUN: echo visible-plain && ");
    src.append(hang);
    src.push('\n');
    assert(run_case_file(lit_bin, path, src[..], out) != 0);
    assert(crap::slice_contains(out[..], "COMMAND TIMED OUT"));
    assert(crap::slice_contains(out[..], "Output:"));
    assert(count_of(out[..], "visible-plain") == 2);

    print("FAILED_OUTPUT_OK");
}
