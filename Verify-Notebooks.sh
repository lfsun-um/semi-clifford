#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname "${BASH_SOURCE[0]}")"
source ./Sage-Environment.sh
mkdir -p results
run_dir=$(mktemp -d "$PWD/results/run-$(date -u '+%Y%m%dT%H%M%SZ')-XXXXXX")
exec > >(tee "$run_dir/verification.log") 2>&1
sage --version
jupyter kernelspec list
sage -c 'print(GF(3)); print(GF(3)(2)+GF(3)(2)); assert GF(3)(2)+GF(3)(2)==1'
for name in Section3_Membership_Test Section4_Symplectic_Data Section5_Symplectic_Kernel; do
    start=$SECONDS
    jupyter nbconvert --to notebook --execute --ExecutePreprocessor.kernel_name=sagemath         --ExecutePreprocessor.timeout=300 --output-dir="$run_dir" "$name.ipynb"
    "$sage_python" - "$run_dir/$name.ipynb" <<'PY'
import sys
from pathlib import Path
import nbformat

notebook = nbformat.read(sys.argv[1], as_version=4)
nbformat.validate(notebook)
assert notebook.metadata.kernelspec.name == "sagemath"
for cell in notebook.cells:
    if cell.cell_type == "code":
        assert cell.execution_count is not None
        for output in cell.outputs:
            assert output.output_type != "error"
            if output.output_type == "stream":
                print(output.text, end="")
PY
    echo "$name wall time: $((SECONDS-start)) s (includes kernel startup)"
done
echo "All notebook assertions passed. Executed copies: $run_dir"
