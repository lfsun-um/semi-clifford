# MATH 440 · Clifford hierarchy research workspace

This workspace implements Sections 3–5 of Junaid Aftab’s *Computational Study of Semi-Clifford Gates* (`Preliminary_Ideas.pdf`), with the phase convention recorded in Lux Sun’s Sections 4–5 weekly journal. The baseline uses two qutrits, so $p=3$, $n=2$, and $d=9$.

## Check Windows and Ubuntu

In a regular PowerShell window, run:

```powershell
wsl --list --verbose
```

If you already see Ubuntu with version 2, continue below. Keep the exact distribution name shown. If Ubuntu is missing, open PowerShell as Administrator, approve the Windows prompt, and run:

```powershell
wsl --install -d Ubuntu
```

Restart Windows if prompted, then run `wsl -d Ubuntu` in regular PowerShell to finish first launch. Enter your chosen Linux username and password directly in Ubuntu. Password input is hidden. Verify again with `wsl --list --verbose`. If you already have Ubuntu but the list shows version 1, use `wsl --set-version Ubuntu 2` after saving your work. Substitute the actual distribution name if it differs.

## Install and run all three notebooks

Save the ZIP to Downloads and run these commands in regular PowerShell. If you already extracted the project, go directly to its directory.

```powershell
$documents = [Environment]::GetFolderPath('MyDocuments')
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\MATH440_Clifford_Hierarchy.zip" -DestinationPath $documents
Set-Location (Join-Path $documents 'MATH440_Clifford_Hierarchy')
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Setup-Windows.ps1
```

If your WSL2 distribution is named differently, append `-Distro Ubuntu-24.04` using the name from the WSL list. The execution-policy option applies only to the new PowerShell process. The install script checks for Ubuntu’s SageMath package first. If unavailable, it installs Miniforge under `~/.local/share/math440-miniforge` inside Ubuntu and installs SageMath and Jupyter in a dedicated `math440` environment. Enter any `sudo` password directly in the terminal. The finite-field probe prints `Finite Field of size 3` and `1`. Executed notebooks and actual timings go in a new `results/run-…` directory each time. Use the notebooks at the project root for editing and rerunning cells. The copies under results preserve outputs.

## Open and reopen Jupyter

From the same PowerShell project directory, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Setup-Windows.ps1 -Launch
```

Append the same `-Distro` option if needed. In your Windows browser, open the tokenized localhost URL from the terminal (usually port 8890). Keep the URL private. Open each notebook and check that the kernel reads **SageMath**. If prompted for a kernel, select **SageMath** and save. Stop the server with Ctrl+C and confirm if prompted. Run the launch command again, open its new URL, and reopen the three notebooks. In Section 3, run the first code cell and confirm the finite field and exact matrix checks pass. If port 8890 is occupied or the listener returns `WinError 10055`, retry with `-Launch -Port 8891` and use the actual URL printed by the server.

From an Ubuntu shell in the project directory, the corresponding commands are `bash Setup-Ubuntu.sh`, `bash Verify-Notebooks.sh`, and `bash Start-Jupyter.sh`. If SageMath works but the server launcher fails, run `source ./Sage-Environment.sh` followed by `jupyter notebook --no-browser --ip=127.0.0.1 --port=8890`. Use `jupyter kernelspec list` to check registration. If installation fails, capture the first error and the output of `wsl --list --verbose`. Omit passwords and Jupyter token URLs when sharing terminal output.

## Notebook map

| Notebook | Computation |
| --- | --- |
| Section3_Membership_Test.ipynb | Exact Pauli identities and dense tensor products, followed by positive and negative membership tests |
| Section4_Symplectic_Data.ipynb | Generator symplectic matrices and affine vectors, phase checks, and reconstruction over all 81 labels |
| Section5_Symplectic_Kernel.ipynb | Exhaustive kernel, independent filtration algorithm, and coisotropy check |

The shared implementation is in `clifford.py`. Weyl labels are ordered `(x1, x2, z1, z2)`. With $ZX=\omega XZ$ and the reference’s positive $J$ convention, $W(x,z)=\omega^{-x\cdot z/2}X^xZ^{-z}$, with exponents in the finite field. The extracted $r_{ij}$ are conjugation exponents. Scalar phases $\alpha_i$ require a consistent choice of lifts and are left unassigned.

[WSL installation](https://learn.microsoft.com/en-us/windows/wsl/install) · [SageMath installation via conda-forge](https://doc.sagemath.org/html/en/installation/conda.html)
