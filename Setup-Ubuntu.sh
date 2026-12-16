#!/usr/bin/env bash
set -euo pipefail

# Run as your normal Ubuntu user. sudo asks locally for your Ubuntu password.
if ! command -v sage >/dev/null && [[ ! -x "$HOME/.local/share/math440-miniforge/envs/math440/bin/sage" ]]; then
    sudo apt update
    if apt-cache show sagemath 2>/dev/null | grep '^Package: sagemath$' >/dev/null; then
        sudo apt install -y sagemath jupyter-notebook jupyter-nbconvert
    else
        # Current Ubuntu releases may omit the SageMath package.
        [[ "$(uname -m)" == x86_64 ]] || {
            echo "The Miniforge fallback script requires x86_64." >&2
            exit 1
        }
        prefix="$HOME/.local/share/math440-miniforge"
        if [[ ! -x "$prefix/bin/conda" ]]; then
            temp_dir=$(mktemp -d)
            trap 'rm -rf -- "$temp_dir"' EXIT
            base=https://github.com/conda-forge/miniforge/releases/download/26.9.4-2
            installer=Miniforge3-26.9.4-2-Linux-x86_64.sh
            (
                cd "$temp_dir"
                curl -fLSs --retry 3 -O "$base/$installer"
                curl -fLSs --retry 3 -O "$base/$installer.sha256"
                sha256sum -c "$installer.sha256"
                bash "$installer" -b -p "$prefix"
            )
        fi
        "$prefix/bin/conda" create -y -n math440 --override-channels -c conda-forge sage notebook nbconvert
    fi
fi

if command -v sage >/dev/null && { ! command -v jupyter-nbconvert >/dev/null || ! command -v jupyter-notebook >/dev/null; }; then
    sudo apt install -y jupyter-notebook jupyter-nbconvert
fi

source "$(dirname "${BASH_SOURCE[0]}")/Sage-Environment.sh"
sage -c 'print(GF(3)); print(GF(3)(2)+GF(3)(2)); assert GF(3)(2)+GF(3)(2)==1'
if ! jupyter kernelspec list --json | "$sage_python" -c     'import json, sys; sys.exit("sagemath" not in json.load(sys.stdin)["kernelspecs"])'; then
    spec_dir=$(mktemp -d)
    trap 'rm -rf -- "${temp_dir:-}" "${spec_dir:-}"' EXIT
    "$sage_python" -c 'import sys; from sage.repl.ipython_kernel.install import SageKernelSpec; SageKernelSpec.update(prefix=sys.argv[1])' "$spec_dir"
    jupyter kernelspec install --user "$spec_dir/share/jupyter/kernels/sagemath"
fi
jupyter kernelspec list
