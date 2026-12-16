# Recognizing and Decomposing Semi-Clifford Gates

**Yanzhi Li, Gavin Sibley, and Yichen Sun**  
MATH 440 · University of Michigan · Mentor Junaid Aftab

For a third-level gate $U$, let $K_U$ consist of the Pauli labels whose operators remain Pauli under conjugation by $U$, up to phase. A semi-Clifford certificate consists of $n$ independent, mutually commuting labels in $K_U$. The notebooks check this criterion on two qutrits. The paper compares de Silva’s search with Aftab’s kernel method, measuring both the time to find a certificate and the time to construct and verify a decomposition.

## Two-qutrit notebooks

This repository contains the notebooks, their shared implementation in `clifford.py`, and an executed SageMath 10.10 run in `results/linux-sage-10.10/`. The paper’s benchmark drivers require the separate research workspace listed below.

From the repository root in Ubuntu or WSL2, run the setup script once if SageMath and Jupyter are not configured. Then execute the verification script.

```bash
bash Setup-Ubuntu.sh
bash Verify-Notebooks.sh
```

The verifier saves executed copies in a new directory under `results/`. To inspect the computations interactively, run `bash Start-Jupyter.sh` and select the SageMath kernel.

| Notebook | What to check |
| --- | --- |
| `Section3_Membership_Test.ipynb` | Verify Pauli identities and test membership in the third level of the Clifford hierarchy. |
| `Section4_Symplectic_Data.ipynb` | Recover the generator actions and check reconstruction on all 81 labels. |
| `Section5_Symplectic_Kernel.ipynb` | Compare exhaustive enumeration with filtration and test whether the kernel contains its symplectic orthogonal complement. |

**Conventions.** Labels have order $(x_1,x_2,z_1,z_2)$ over $\mathbb F_3$. With $ZX=\omega XZ$ and $\omega=e^{2\pi i/3}$, the notebooks use $W(x,z)=\omega^{-x\cdot z/2}X^xZ^{-z}$. Division by two takes place in the field. The conjugation exponents $r_{ij}$ do not fix the scalar phases $\alpha_i$ of the lifts.

**Reference check.** For the Clifford-modified cubic gate, the archived log gives successive dimensions $4,3,3,2$. The kernel equals its symplectic orthogonal complement and has basis $(1,0,0,0)$ and $(0,0,0,1)$. The single-state sign and basis-state transposition fail the third-level membership test, so the notebooks skip recognition for both.


## Additional computations

- Open [Section5_Larger_Systems.ipynb](Section5_Larger_Systems.ipynb) in the SageMath kernel to compare enumeration with linear algebra for diagonal cubic gates on three to five qutrits. This shortcut uses the shear structure of these gates.
- Run `sage sections_4_5.sage` for an independent two-qutrit implementation. The script defines Z with the opposite exponent and uses the corresponding positive power of Z in the Weyl operator.

The automated verifier covers the three notebooks in the table. The two additional computations run separately. See [setup notes](docs/setup.md) for Windows and Ubuntu instructions. If you cloned this repository, skip archive extraction and run the setup commands from the repository root.

## Scope of the archived results

The saved SageMath outputs document the two-qutrit checks. Reproducing the paper’s timing figures also requires the following files from the separate benchmark workspace, which are absent from this snapshot.

- Certificate search requires `benchmark_vs_desilva.py` and `semiclifford_pipeline.py`.
- Dense decomposition requires `experiment/run_all.py`, `experiment/benchmark_decomposition.py`, and `experiment/sage_exact.py`.
