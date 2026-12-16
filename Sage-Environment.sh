#!/usr/bin/env bash
prefix="$HOME/.local/share/math440-miniforge"
if [[ -x "$prefix/envs/math440/bin/sage" ]]; then
    source "$prefix/etc/profile.d/conda.sh"
    conda activate "$prefix/envs/math440"
fi
if [[ -n "${CONDA_PREFIX:-}" && "$(command -v sage)" == "$CONDA_PREFIX/bin/sage" ]]; then
    sage_python=python
else
    sage_python=/usr/bin/python3
fi
command -v sage >/dev/null || { echo 'Run Setup-Ubuntu.sh first.' >&2; return 1; }
